require ('utilities');
require ('serverUtilities');

function Server_GameCustomMessage (game, playerID, payload, setReturnTable)
	process_WarPeaceChanges (game, playerID, payload, setReturnTable);
	process_TeamChanges (game, playerID, payload, setReturnTable);
end

function process_TeamChanges (game, playerID, payload, setReturnTable)
	if (payload.Message == 'Propose New Team' or payload.Message == 'ProposeTeamChange') then
		ProposeNewTeam (game, playerID, payload, setReturnTable);
	elseif (payload.Message == 'Decline New Team' or payload.Message == 'DeclineTeamChange') then
		DeclineNewTeam (game, playerID, payload, setReturnTable);
	elseif (payload.Message == 'Accept New Team' or payload.Message == 'AcceptTeamChange') then
		AcceptNewTeam (game, playerID, payload, setReturnTable);
	elseif (payload.Message == 'Invite Players To Team') then
		InvitePlayersToTeam (game, playerID, payload, setReturnTable);
	elseif (payload.Message == 'Leave Team' or payload.Message == 'Unteam') then
		Unteam (game, playerID, payload, setReturnTable);
	elseif (payload.Message == 'AckAlerts') then
		AckAlerts (game, playerID, payload, setReturnTable);
	-- elseif (payload.Message == 'SendAlert') then
	-- 	AlertPlayers (payload.playerIDs, payload.AlertContent); --send payload.message to all users in player.playerIDs
	elseif (payload.Message == 'Update RP data' or payload.Message == 'UpdateRPdata') then
		updateRPdata (game, playerID, payload, setReturnTable);
	end
end

function updateRPdata (game, playerID, payload, setReturnTable)
	--take payload.RolePlay_GameName and store it to Mod.PublicGameData.RolePlayData[playerID].Name, eg: Daenarys Stormborn
	--take payload.RolePlay_Title and store it to Mod.PublicGameData.RolePlayData[playerID].Title, eg: Rightful Queen of the Seven Kingdoms
	--take payload.RolePlay_Tagline and store it to Mod.PublicGameData.RolePlayData[playerID].Tagline, eg: Mother of Dragons, Breaker of Chains...
	--take payload.RolePlay_HomeTerritory and store it to Mod.PublicGameData.RolePlayData[playerID].HomeTerritory, eg: terrID of the players home terr
	--take payload.RolePlay_HomeBonus and store it to Mod.PublicGameData.RolePlayData[playerID].HomeBonus, eg: terrID of the players home bonus
	--take payload.RolePlay_VassalOf and store it to Mod.PublicGameData.RolePlayData[playerID].VassalOf, eg: playerID to whom this player is a vassal of (can't declare oneself the Lord of another player, must be declared a vassal of)
	local publicGameData = Mod.PublicGameData;
	if (publicGameData.RolePlayData == nil) then publicGameData.RolePlayData = {}; end
	if (publicGameData.RolePlayData[playerID] == nil) then publicGameData.RolePlayData[playerID] = {}; end
	if (publicGameData.RolePlayData.Teams == nil) then publicGameData.RolePlayData.Teams = {}; end
	if (payload.RPteamNum ~= NoTeam) then publicGameData.RolePlayData.Teams [payload.RPteamNum] = payload.RPteamName; end
	publicGameData.RolePlayData[playerID].Name = payload.RPname;
	publicGameData.RolePlayData[playerID].Title = payload.RPtitle;
	publicGameData.RolePlayData[playerID].Tagline = payload.RPtagline;
	publicGameData.RolePlayData[playerID].HomeTerritory = payload.RPhomeTerritory;
	publicGameData.RolePlayData[playerID].HomeBonus = payload.RPhomeBonus;
	publicGameData.RolePlayData[playerID].VassalOf = payload.RPvassalOf;
	Mod.PublicGameData = publicGameData;
	setReturnTable ({ publicGameData });
end

--query all selected players to join a team together, nothing happens unless all players accept
function ProposeNewTeam (game, playerID, payload, setReturnTable)
	print ("[PROPOSE NEW TEAM] [START] proposed by " ..playerID);
	local playerIDs = payload.PlayerIDs or {};

	if (not contains (playerIDs, playerID)) then
		error ("You can't propose a team that you're not a part of");
	end

	--A team of just yourself is the same thing as leaving the team you're on, so send Unteam instead.
	if (count (playerIDs) < 2) then
		error ("A team needs at least two players");
	end

	local seen = {};
	for _,pid in pairs (playerIDs) do
		print ("TEAM MEMBER: "..pid);
		if (seen [pid]) then
			error ("The same player was named twice in the proposed team");
		end
		seen [pid] = true;

		local gp = game.Game.Players[pid];
		if (gp == nil or gp.State ~= WL.GamePlayerState.Playing) then
			error ("You can't form a team with a player who isn't playing");
		end
	end

	--Everyone must be free of queued-up team changes, otherwise this proposal could never be executed.
	local conflict = FindConflict (game, playerIDs);
	if (conflict ~= nil) then
		setReturnTable ({ Error = conflict });
		return;
	end

	local request = {};
	request.ID = NewGuid();
	request.ProposerID = playerID;
	request.PlayerIDs = playerIDs;
	request.Accepted = {};
	request.Accepted [playerID] = true; --proposing it counts as accepting it

	--In single-player, AIs accept immediately so that the mod can be tried out.  In multi-player we never let players name an AI in the first place, since an AI would never respond.
	if (game.Settings.SinglePlayer) then
		for _,pid in pairs (playerIDs) do
			if (game.Game.Players [pid].IsAIOrHumanTurnedIntoAI) then
				-- request.Accepted [pid] = true;
			end
		end
	end

	print("[PROPOSE NEW TEAM] About to save request");
	print("[PROPOSE NEW TEAM] ProposerID=" .. tostring(playerID));
	print("[PROPOSE NEW TEAM] RequestID=" .. tostring(request.ID));

	for _,pid in pairs(request.PlayerIDs) do print("[PROPOSE NEW TEAM] Player=" .. tostring(pid)); end
	SaveRequest (request);
	WriteRequestToPlayerData (request);
	print("[PROPOSE NEW TEAM] Request written to player data");

	AlertPlayers (playerIDs, PlayerName (game, playerID) .. ' has proposed a team with members ' .. PlayerNames (game, playerIDs) .. '. Access Game/Diplo Teams mod menu to accept or decline it the proposal', playerID);

	--Everyone may have accepted already if we auto-accepted for AIs above.
	if (HasAcceptedAll (request)) then
		TeamChangeAccepted (game, request, playerID);
		setReturnTable ({ ID = request.ID, Complete = true });
	else
		setReturnTable ({ ID = request.ID, Complete = false });
	end
	print ("[PROPOSE NEW TEAM] [END]");
end

--Turns down a proposal, which cancels it for everyone.
function DeclineNewTeam (game, playerID, payload, setReturnTable)
	local request = GetRequest (payload.ID);
	if (request == nil) then
		setReturnTable ({ Error = "That team change is no longer pending" });
		return;
	end
	if (not contains (request.PlayerIDs, playerID)) then
		error ("You're not a part of that team change");
	end

	DeleteRequest (request);

	AlertPlayers (request.PlayerIDs, PlayerName (game, playerID) .. ' declined the proposed team of ' .. PlayerNames (game, request.PlayerIDs), playerID);

	setReturnTable ({ Declined = true });
end

--Agrees to a proposal.  Once everyone named in it has accepted, the team change gets queued up for the turn advance.
function AcceptNewTeam (game, playerID, payload, setReturnTable)
	local request = GetRequest (payload.ID);
	if (request == nil) then
		setReturnTable ({ Error = "That team change is no longer pending" });
		return;
	end
	if (not contains (request.PlayerIDs, playerID)) then
		error ("You're not a part of that team change");
	end

	--Work out if we're the last one to accept before we write anything, so that we don't record an acceptance that we then can't act on.
	request.Accepted [playerID] = true;
	local complete = HasAcceptedAll (request);

	if (complete) then
		local conflict = FindConflict (game, request.PlayerIDs);
		if (conflict ~= nil) then
			setReturnTable ({ Error = conflict });
			return;
		end

		TeamChangeAccepted (game, request, playerID);
	else
		SaveRequest (request);
		WriteRequestToPlayerData (request);
	end

	setReturnTable ({ Complete = complete });
end

--sends out individual invites to each player invited to the team, each can Accept/Decline individually
function InvitePlayersToTeam (game, playerID, payload, setReturnTable)
	local playerIDs = payload.PlayerIDs or {};
	-- error ("ERROR testing what this does");
	-- UI.Alert ("ALERT testing this too");
	-- print ("PRINT testing this last");

	-- if (not contains (playerIDs, playerID)) then
	-- 	error ("You can't propose a team that you're not a part of");
	-- end
	--A team of just yourself is the same thing as leaving the team you're on, so send Unteam instead.
	-- if (count (playerIDs) < 2) then
	-- 	error ("A team needs at least two players");
	-- end

	--loop through list of players, invite each player individually
	local seen = {};
	for _,pid in pairs (playerIDs) do
		if (seen [pid]) then
			error ("The same player was named twice in the proposed team");
		end
		seen [pid] = true;

		local gp = game.Game.Players [pid];
		if (gp == nil or gp.State ~= WL.GamePlayerState.Playing) then
			error ("You can't invite a player who isn't playing");
		end

		--invited player must be free of queued-up team changes, otherwise this proposal could never be executed
		local conflict = FindConflict (game, playerIDs);
		if (conflict ~= nil) then
			setReturnTable ({ Error = conflict });
			return;
		end

		-- local newTeamMembers = getTeamMembers (game, payload.TeamID, game.LatestStanding); --add all existing team members to the list of players who will form the new team
		-- table.insert (newTeamMembers, pid); --add the invited player to the list of players who will form the new team
		local request = {};
		request.ID = NewGuid();
		request.ProposerID = playerID;
		request.InvitedPlayerID = pid;
		request.TargetTeamID = payload.TeamID; --team ID the player is invited to join
		request.PlayerIDs = {pid};
		request.Accepted = false;
		-- request.Accepted [playerID] = true; --proposing it counts as accepting it

		--in SP, make AIs accept immediately; in MP, players can't invite AIs (or can they?)
		if (game.Settings.SinglePlayer) then
			for _,pid in pairs (playerIDs) do
				if (game.Game.Players [pid].IsAIOrHumanTurnedIntoAI) then request.Accepted = true; end
			end
		end

		local strRPteamName = tostring (getRPteamName (payload.TeamID));
		local strMessage = PlayerName(game, playerID) .. " has invited you to their ";
		if (strRPteamName == "nil") then strMessage = strMessage .. ("WZ Team " ..tostring (numberToLetters (payload.TeamID)));
		else strMessage = strMessage .. "team '" ..strRPteamName.. "' (WZ Team " ..tostring (numberToLetters (payload.TeamID)).. ")";
		end

		SaveRequest (request);
		WriteRequestToPlayerData (request);
		AlertPlayers (request.PlayerIDs, strMessage);

		--if AI in SP, the request will have been auto-accepted above
		if (request.Accepted == true) then
			playerInviteAccepted (game, request, playerID, pid);
			setReturnTable ({ ID = request.ID, Complete = true });
		else
			setReturnTable ({ ID = request.ID, Complete = false });
		end
	end
end

--invited player has accepted the invitation, queue the team change up for the turn advance and announce it to all players
function playerInviteAccepted (game, request, lastPlayerToActID, invitedPlayerID)
	--create a new team consisting of all the players on the current team + the invited player
	--all cards and card pieces belonging to the players of the current team will be carried over to the new team, and invited player may bring new cards to the team as well
	RecordPlayerInvite (request.PlayerIDs, request.TargetTeamID);
	DeleteRequest (request);

	local strTeamMemberNames = PlayerNames (game, request.PlayerIDs);
	-- AlertPlayers (request.PlayerIDs, 'The team of ' ..strTeamMemberNames.. ' has been accepted by all team members, and will take effect when the turn advances', lastPlayerToActID);
	AlertPlayers ({request.PlayerID}, strTeamMemberNames.. " has accepted your invitation to join your team, and will take effect when the turn advances", nil);
	AlertPlayers ({request.InvitedPlayer}, "You have accepted " .. PlayerName (game, request.PlayerID) .. "'s invitation to join their team, and will take effect when the turn advances", nil);

	--queue announcement to be shown in order list @ start of turn
	local publicGameData = Mod.PublicGameData;
	if (publicGameData.Announcements == nil) then publicGameData.Announcements = {}; end
	local eventDetails = {playerID = WL.PlayerID.Neutral, message = strTeamMemberNames.. " has accepted an invitation to join " ..PlayerName (game, request.ProposerID).. "'s team", visibility = nil};
	table.insert (publicGameData.Announcements, eventDetails);
	Mod.PublicGameData = publicGameData;
end

--leaves the team a given player is on, without needing anyone's consent
function Unteam (game, playerID, payload, setReturnTable)
	local team = TeamOfPlayer (game, playerID, LatestStanding (game));
	if (team == NoTeam) then
		error ("You're not on a team");
	end

	local playerIDs = { playerID };

	local conflict = FindConflict (game, playerIDs);
	if (conflict ~= nil) then
		setReturnTable ({ Error = conflict });
		return;
	end

	local teammates = TeammatesOf (game, playerID, LatestStanding (game));

	RecordTeamChange (playerIDs, NoTeam);

	AlertPlayers (teammates, PlayerName (game, playerID) .. ' is leaving your team, and will take effect when the turn advances', playerID);

	--queue announcement to be shown in order list @ start of turn
	local publicGameData = Mod.PublicGameData;
	if (publicGameData.Announcements == nil) then publicGameData.Announcements = {}; end
	local eventDetails = {playerID=WL.PlayerID.Neutral, message=PlayerName (game, playerID) .. ' has left their team', visibility=nil};
	table.insert (publicGameData.Announcements, eventDetails);
	Mod.PublicGameData = publicGameData;

	setReturnTable ({ Complete = true });
end

--Everyone in the request has agreed, so queue the team change up for the turn advance and tell everyone about it.
function TeamChangeAccepted (game, request, lastPlayerToActID)
	--Always move everyone onto a brand new team, even if some of them are already together on one.  Anyone who changes teams leaves their cards behind, and it'd be unfair and surprising if that depended on which team they happened to end up on.
	RecordTeamChange (request.PlayerIDs, NewTeamID (game));

	DeleteRequest (request);

	local strTeamMemberNames = PlayerNames(game, request.PlayerIDs);
	-- AlertPlayers (request.PlayerIDs, 'The team of ' ..strTeamMemberNames.. ' has been accepted by all team members, and will take effect when the turn advances', lastPlayerToActID);
	AlertPlayers (request.PlayerIDs, 'The team of ' ..strTeamMemberNames.. ' has been accepted by all team members, and will take effect when the turn advances', nil);

	--queue announcement to be shown in order list @ start of turn
	local publicGameData = Mod.PublicGameData;
	if (publicGameData.Announcements == nil) then publicGameData.Announcements = {}; end
	local eventDetails = {playerID=WL.PlayerID.Neutral, message="Team Alliance has been formed by " ..strTeamMemberNames, visibility=nil};
	table.insert (publicGameData.Announcements, eventDetails);
	Mod.PublicGameData = publicGameData;
end

--The client shows alerts and then tells us it's done with them so we don't show them twice.
function AckAlerts (game, playerID, payload, setReturnTable)
	local playerData = Mod.PlayerGameData;

	if (playerData [playerID] ~= nil and playerData [playerID].Alerts ~= nil) then
		--Only remove the alerts the client told us it saw, since we may have added more since it read them.
		playerData [playerID].Alerts = filter (playerData [playerID].Alerts, function (alert) return not contains (payload.AlertIDs or {}, alert.ID); end);
		Mod.PlayerGameData = playerData;
	end

	setReturnTable ({ Acknowledged = true });
end

function simulateTeamProposal_GOOD (game, playerID, payload, setReturnTable)
    local request = {};
    request.ID = NewGuid();
    request.ProposerID = 1;
    request.PlayerIDs = {1, playerID};
    request.Accepted = {};
    request.Accepted[1] = true;

    SaveRequest(request);
    WriteRequestToPlayerData(request);
    AlertPlayer(playerID, PlayerName(game, 1) .. " has proposed a team with you");
    setReturnTable({Message = "Team proposal created"});
end

function simulateTeamProposal (game, playerID, payload, setReturnTable)
    print ("[SIMULATE TEAM PROPOSAL] [START] simulation started " .. playerID .. ", team to be proposed by " .. payload.SendingPlayerID);

    local newPayload = {};
    newPayload.Message = "Propose New Team";
    newPayload.PlayerIDs = payload.PlayerIDs;

    for k,v in pairs (newPayload.PlayerIDs) do print ("TEAM MEMBER: " .. k .. "," .. v); end

    ProposeNewTeam (game, payload.SendingPlayerID, newPayload, setReturnTable);
    print ("[SIMULATE TEAM PROPOSAL] [END]");
end

function process_WarPeaceChanges (game, playerID, payload, setReturnTable)
	--playerID is the player that sent the event to this hook, ie: the player that is Offering/Accepting/Declining Peace, Declaring War, etc
	local publicGameData = Mod.PublicGameData;
	local playerGameData = Mod.PlayerGameData;
	local rg = {};
	if (payload.Message == "Simulate War Declaration") then
		--nothing required here, all activity occurs in Client_PresentMenuUI.lua
	elseif (payload.Message == "Simulate Team Proposal") then
		simulateTeamProposal (game, playerID, payload, setReturnTable);
		playerGameData = Mod.PlayerGameData; --reload playerGameData b/c it gets updated in simulateTeamProposal (actually in WriteRequestToPlayerData from serverUtilities.lua)
	elseif (payload.Message == "Simulate Peace Offer") then
		print ("[SIMULATE PEACE OFFER] [START]");
		local target = tonumber (payload.TargetPlayerID);
		local sender = tonumber (payload.SendingPlayerID);
		-- if (playerGameData[target].PeaceOffers[sender] == nil) then
		if (playerGameData [target].PeaceOffers == nil) then playerGameData [target].PeaceOffers = {}; end
		if (playerGameData [target].PeaceOffers [sender] == nil) then playerGameData [target].PeaceOffers [sender] = {}; end
		playerGameData [target].PeaceOffers [sender].OfferedBy = sender;
		playerGameData [target].PeaceOffers [sender].OfferedInTurn = game.Game.NumberOfTurns;
		rg.Message = "Peace Offer";
		setReturnTable (rg);
		print ("[SIMULATE PEACE OFFER] [END]");
	elseif (payload.Message == "Offer Peace") then
		local targetPlayerID = tonumber (payload.TargetPlayerID);
		if (true or game.ServerGame.Game.Players [targetPlayerID].IsAIOrHumanTurnedIntoAI == false) then
			if (playerGameData [targetPlayerID].PeaceOffers [playerID] ~= nil)then
				rg.Message = "Player ("  ..PlayerName (game, targetPlayerID).. ") already has a pending peace offer from you";
				setReturnTable(rg);
			else
				playerGameData [targetPlayerID].PeaceOffers [playerID] = {};
				playerGameData [targetPlayerID].PeaceOffers [playerID].OfferedBy = playerID;
				playerGameData [targetPlayerID].PeaceOffers [playerID].OfferedInTurn = game.Game.NumberOfTurns;
				playerGameData [playerID].PeaceOffers [targetPlayerID] = {};
				playerGameData [playerID].PeaceOffers [targetPlayerID].OfferedBy = playerID;
				playerGameData [playerID].PeaceOffers [targetPlayerID].OfferedInTurn = game.Game.NumberOfTurns;
				rg.Message = "Peace Offer (NAP) has been sent to player (" ..PlayerName (game, targetPlayerID).. ")";
				setReturnTable (rg);

				--send Alert to player, preserve PlayerGameData b/c AlertPlayer changes it also so need to save it, let AlertPlayer make changes, then recapture the changes AlertPlayer made
				Mod.PlayerGameData = playerGameData;
				AlertPlayer (playerID, "Peace Offer (NAP) has been sent to player (" ..PlayerName (game, targetPlayerID).. ")");
				playerGameData = Mod.PlayerGameData;
			end
		else
			if (game.ServerGame.Game.Players [targetPlayerID].IsAI == false) then
				--human AIs can have PeaceOffers before they turn into AI, remove the old offers
				playerGameData [playerID].PeaceOffers [targetPlayerID] = nil;
			end
			local remainingwar = {};
			for _,with in pairs (publicGameData.War [targetPlayerID]) do
				--remove the war between the 2 players that just established peace
				if (with ~= playerID) then
					remainingwar [tablelength (remainingwar)+1] = with;
				end
			end
			publicGameData.War [targetPlayerID] = remainingwar;
			remainingwar = {};
			for _,with in pairs (publicGameData.War [playerID]) do
				if (with ~= targetPlayerID) then
					remainingwar [tablelength (remainingwar)+1] = with;
				end
			end
			publicGameData.War [playerID] = remainingwar;
			rg.Message = "Peace Offer (NAP) has been accepted by the AI player (" ..PlayerName (game, targetPlayerID).. ")";

			--send noticed back to player than offered peace that it was accepted
			--send Alert to player, preserve PlayerGameData b/c AlertPlayer changes it also so need to save it, let AlertPlayer make changes, then recapture the changes AlertPlayer made
			Mod.PlayerGameData = playerGameData;
			AlertPlayer (playerID, "Peace Offer (NAP) sent to '" ..PlayerName (game, targetPlayerID).."' has been accepted, you are now in NAP");
			playerGameData = Mod.PlayerGameData;

			--queue announcement to be shown in order list @ start of turn
			if (publicGameData.Announcements == nil) then publicGameData.Announcements = {}; end
			local playerList = {playerID, targetPlayerID};
			local eventDetails = {playerID=WL.PlayerID.Neutral, message="NAP established by '" ..PlayerName (game, playerID).."' and '" ..PlayerName (game, targetPlayerID).."'", visibility=playerList};
			-- print ("[ANNOUNCEMENT PREP] playerID " ..tostring (eventDetails.playerID).. ", message '" ..tostring (eventDetails.message).. ", visibility size " ..tablelength (eventDetails.visibility));
			table.insert (publicGameData.Announcements, eventDetails);
			Mod.PublicGameData = publicGameData;
			-- print ("Mod.PublicGameData.Announcements size " ..tablelength (Mod.PublicGameData.Announcements));
			setReturnTable (rg);
		end
	elseif (payload.Message == "Accept Peace" or payload.Message == "Decline Peace" or payload.Message == "Cancel Peace Offer") then
		local targetPlayerID = tonumber (payload.TargetPlayerID);
		print ("[AP/DP/CPO] " ..tostring (payload.Message).. ", from " ..tostring (playerID).. ", to " ..tostring (targetPlayerID));
		if (playerGameData [playerID].PeaceOffers [targetPlayerID] == nil) then
			rg.Message = "Peace Offer doesn't exist, reload the Diplo Teams mod menu to refresh current status";
			AlertPlayer (targetPlayerID, "Peace Offer doesn't exist, reload the Diplo Teams mod menu to refresh current status");
			setReturnTable (rg);
		else
			if (payload.Message == "Accept Peace") then
				local remainingwar = {};
				publicGameData = Mod.PublicGameData;
				for _,with in pairs (publicGameData.War [targetPlayerID]) do
					if (with ~= playerID) then
						remainingwar [tablelength (remainingwar)+1] = with;
					end
				end
				publicGameData.War [targetPlayerID] = remainingwar;
				remainingwar = {};
				for _,with in pairs (publicGameData.War [playerID]) do
					if (with ~= targetPlayerID) then
						remainingwar [tablelength (remainingwar)+1] = with;
					end
				end
				publicGameData.War [playerID] = remainingwar;
				playerGameData [playerID].PeaceOffers [targetPlayerID] = nil;
				playerGameData [targetPlayerID].PeaceOffers [playerID] = nil;
				rg.Message = "Peace Offer from player (" ..PlayerName (game, targetPlayerID).. ") has been accepted";

				--send noticed back to player than offered peace that it was accepted
				--send Alert to player, preserve PlayerGameData b/c AlertPlayer changes it also so need to save it, let AlertPlayer make changes, then recapture the changes AlertPlayer made
				Mod.PlayerGameData = playerGameData;
				AlertPlayer (targetPlayerID, "Peace Offer sent to '" ..PlayerName (game, playerID).."' has been accepted, you are now in NAP");
				playerGameData = Mod.PlayerGameData;

				--queue announcement to be shown in order list @ start of turn
				-- if (publicGameData.Announcements == nil) then publicGameData.Announcements = {}; end
				-- local playerList = {playerID, targetPlayerID};
				-- local eventDetails = {playerID=WL.PlayerID.Neutral, message="NAP established by '" ..PlayerName (game, playerID).."' and '" ..PlayerName (game, targetPlayerID).."'", visibility=playerList};
				-- table.insert (publicGameData.Announcements, eventDetails);
				-- Mod.PublicGameData = publicGameData;

				setReturnTable (rg);
			else
				playerGameData [playerID].PeaceOffers [targetPlayerID] = nil
				playerGameData [targetPlayerID].PeaceOffers [playerID] = nil;
				local strMessage = "Peace Offer from player (" ..PlayerName (game, targetPlayerID).. ") has been declined";
				rg.Message = strMessage;
				print (rg.Message);
				setReturnTable (rg);

				--send Alert to player, preserve PlayerGameData b/c AlertPlayer changes it also so need to save it, let AlertPlayer make changes, then recapture the changes AlertPlayer made
				Mod.PlayerGameData = playerGameData;
				AlertPlayer (targetPlayerID, strMessage);
				playerGameData = Mod.PlayerGameData;
			end
		end
	elseif (payload.Message == "Send Alert") then
		Mod.PlayerGameData = playerGameData;
		AlertPlayer (payload.PlayerID, payload.AlertContent);
		playerGameData = Mod.PlayerGameData;
	elseif (payload.Message == "Alert Test") then
		if (intGlobalCounter == nil) then intGlobalCounter = 0; end
		intGlobalCounter = intGlobalCounter + 1;
		Mod.PlayerGameData = playerGameData;
		AlertPlayer (playerID, "test #" ..tostring (intGlobalCounter).. " '" ..PlayerName (game, playerID).."' how wonderful");
		playerGameData = Mod.PlayerGameData;
		if (playerGameData [playerID] == nil) then print ("[ALERT] no player data"); end
		if (playerGameData [playerID] ~= nil and playerGameData [playerID] == nil) then print ("[ALERT] no alerts"); end
		for k,v in pairs (playerGameData [playerID].Alerts or {}) do
			print ("[ALERT] " ..v.ID..", " ..v.Message);
		end
		print ("[ALERT] test; counter " ..tostring (intGlobalCounter).. ", # Alerts " ..tostring (tablelength (playerGameData [playerID].Alerts)));
	end
	Mod.PlayerGameData = playerGameData;
	Mod.PublicGameData = publicGameData;
end
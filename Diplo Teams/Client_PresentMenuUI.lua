require ('utilities');
require ('client');

function Client_PresentMenuUI (rootParent, setMaxSize, setScrollable, game, close)
	-- if (not WL.IsVersionOrHigher ("6.05")) then
	-- 	UI.Alert ("You must update your app to the latest version to use the Diplo Teams mod");
	-- 	return;
	-- end

	setMaxSize (600, 600);
	Game = game; --make these variables globally accessible
	Close = close;
	root = rootParent;

	-- if (game.Us == nil) then
		--spectator, disallow using any Diplo features but permit viewing the Diplo page/details
		--actually don't need to do anything here b/c all the buttons check for being an active player and has a check that game.Us ~= nil

		-- UI.CreateLabel (rootParent).SetText ("You are not participating in this game, Diplo Teams functions are not available to you");
		-- return;

	-- elseif (game.Game.PlayingPlayers [game.Us.ID] == nil) then
	-- 	UI.CreateLabel (rootParent).SetText ("You have been eliminated, Diplo Teams functions are not available to you");
	-- 	return;

	-- elseif (Mod.PublicGameData.War == nil) then
	-- 	UI.CreateLabel (rootParent).SetText ("Diplo Teams functions are not available during distribution stage");
	-- 	return;
	-- end

	mainmenu = UI.CreateButton (root).SetText ("Main Menu").SetOnClick (function () ShowMenu (game); end).SetColor ("#00FFFF");
	local vert = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	mainUI = vert;
	ShowMenu (game);
end

function ShowMenu (game)
	-- local existingMembers = getTeamMembers (game, 0, game.LatestStanding);
	-- print ('Team: 1, Existing members:', table.concat (existingMembers, ', '));

	DeleteUI ();
	local vert = mainUI;
	local boolActivePlayer = game.Us ~= nil and game.Us.ID ~= nil and game.Game.PlayingPlayers [game.Us.ID] ~= nil; --player is in the game & not eliminated/booted
	local boolPlayerInGame = game.Us ~= nil and game.Us.ID ~= nil and game.Game.Players [game.Us.ID] ~= nil; --player is in the game (but might be eliminated/booted)

	-- ShowTeams (vert, Game); --don't need this, can just look to the player dialog to see the teams
	if (boolActivePlayer == true) then showPendingRequests (game, vert); end

	local horz = UI.CreateHorizontalLayoutGroup (vert);
	local vertTeam = UI.CreateVerticalLayoutGroup (horz); --.SetPreferredWidth (250);
	local vertWar = UI.CreateVerticalLayoutGroup (horz); --.SetPreferredWidth (250);

	local vertRPdata = UI.CreateVerticalLayoutGroup (vert); --.SetPreferredWidth (250);
	local vertWarPeaceStatus = UI.CreateVerticalLayoutGroup (vert); --.SetPreferredWidth (250);
	--this puts Team & War panes beside each other, to revert to above/below each other, just make vertTerm = vert, vertWar = vert and ignore the horz
	showedreturnmessage = true;
	TargetPlayerBtn = nil;
	btnExecuteDeclare = nil;
	btnDeclareWar = nil;
	textelem = nil;
	btnExecuteDeclare = nil;
	btnOfferPeace = nil;
	SelectedData = {};

	if (boolActivePlayer == true) then
		showTeamActions (game, vertTeam);
		showPeaceWarActions (game, vertWar);
	end

	showRPdata (game, vertRPdata, "Edit"); --show the RP data pane in display mode (shows "Edit" on the button)

	if (boolActivePlayer == true) then showTeamPeaceWarStatus (game, vertWarPeaceStatus); end
end

--DEPRECATED - function not required, as Teams are visible in the 'Players' dialog, so no need to display them here; leaving the code here in case there is a future need for it
--Lists who's on a team with who right now.  Note that teams can change during the game, so we must ask the game rather than reading GamePlayer.Team, which is only the team they started on
function ShowTeams (vert, game)
	local teams = {};
	local teamIDs = {};
	local noTeam = {};

	for _,gp in pairs (game.Game.PlayingPlayers) do
		local teamID = TeamOfPlayer (game, gp.ID, game.LatestStanding);
		if (teamID == NoTeam) then
			table.insert (noTeam, gp.ID);
		else
			if (teams [teamID] == nil) then
				teams [teamID] = {};
				table.insert (teamIDs, teamID);
			end
			table.insert (teams[teamID], gp.ID);
		end
	end

	-- if (count(teamIDs) == 0) then
	-- 	UI.CreateLabel(vert).SetText('Nobody is currently on a team.');
	-- else
	-- 	UI.CreateLabel(vert).SetText('Teams:');
	-- 	for _,teamID in ipairs(sortedCopy(teamIDs)) do
	-- 		UI.CreateLabel(vert).SetText(' - ' .. PlayerNames(game, teams[teamID]));
	-- 	end
	-- end

	-- if (count(noTeam) > 0) then
	-- 	UI.CreateLabel(vert).SetText('Not on a team: ' .. PlayerNames(game, noTeam));
	-- end
end

function showPendingTeamProposals (vert, game)
	print("[CLIENT] Mod.PlayerGameData = " .. tostring(Mod.PlayerGameData ~= nil));

	if (Mod.PlayerGameData ~= nil) then
		print("[CLIENT] PendingTeamRequests = " .. tostring(Mod.PlayerGameData.PendingTeamRequests ~= nil));
	end

	local requests = Mod.PlayerGameData.PendingTeamRequests or {};

	print("[CLIENT] Pending request count = " .. tostring(count(requests)));

	local intNumRequests = count (requests);


	local requests = Mod.PlayerGameData.PendingTeamRequests or {};
	local intNumRequests = count (requests);

	if (intNumRequests > 0) then
		UI.CreateLabel (vert).SetText ('Team/Alliance proposals:');

		for _, request in pairs (requests) do
			local row = UI.CreateHorizontalLayoutGroup (vert);
			local strAcceptButtonText = "Accept";
			local strDeclineButtonText = "Decline";
			if (request.ProposerID == game.Us.ID) then
				strAcceptButtonText = "Offer sent";
				strDeclineButtonText = "Cancel proposal";
			end
			UI.CreateButton (row).SetText (strAcceptButtonText).SetInteractable (not HaveWeAccepted (game, request)).SetOnClick (function() SendAccept (game, request, Close); end).SetColor (getColourCode ("Button|Green"));
			UI.CreateButton (row).SetText (strDeclineButtonText).SetOnClick (function () SendDecline (game, request, Close); end).SetColor (getColourCode ("Button|Red"));
			UI.CreateLabel (row).SetText ('  ' .. PlayerName (game, request.ProposerID) .. ' proposed team: ' .. PlayerNames (game, request.PlayerIDs));
			UI.CreateLabel (row).SetText ('  ' .. getWZRPplayerName (game, request.ProposerID) .. ' proposed team: ' .. getList_WZRPplayerNames (game, request.PlayerIDs));
			UI.CreateLabel (vert).SetText ('     Status: ' .. RequestStatus (game, request));
		end
	end
	return (intNumRequests);
end

function createProposeNewTeamDialog (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize (600, 400);
	ProposeRoot = rootParent;
	ProposeClose = close;
	SelectedPlayerIDs = {};
	BuildProposeNewTeamUI ();
end

function createInvitePlayersToTeamDialog (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize (600, 400);
	ProposeRoot = rootParent;
	ProposeClose = close;
	SelectedPlayerIDs = {};
	BuildInvitePlayersToTeamUI ();
end

function getWZRPplayerName (game, playerID)
	local strWZplayerName = tostring (PlayerName (game, playerID));
	local strRPplayerName = tostring (getRPname (playerID));
	-- return (strRPplayerName.. " [" ..tostring (strWZplayerName).. "]");
	if (strRPplayerName ~= nil and strRPplayerName ~= "nil") then return (strRPplayerName.. " [" ..tostring (strWZplayerName).. "]");
	else return ("[" ..tostring (strWZplayerName).. "]");
	end
end

--shows a list of players, such as "Alice, Bob and Carol"
function getList_WZRPplayerNames (game, playerIDs)
	return joinNames (map (sortedCopy (playerIDs), function (pid) return getWZRPplayerName (game, pid); end));
end

function getRPname (playerID)
	if (Mod.PublicGameData.RolePlayData ~= nil and Mod.PublicGameData.RolePlayData[playerID] ~= nil and Mod.PublicGameData.RolePlayData[playerID].Name ~= nil) then return (Mod.PublicGameData.RolePlayData[playerID].Name);
	else return (nil);
	end
end

--display dialog to choose team players for a proposed team
function BuildProposeNewTeamUI ()
	--recreate the vert dialog each time a user is add/removed
	if (ProposeVert ~= nil and not UI.IsDestroyed (ProposeVert)) then UI.Destroy (ProposeVert); end

	ProposeVert = UI.CreateVerticalLayoutGroup (ProposeRoot).SetFlexibleWidth (1);
	UI.CreateLabel (ProposeVert).SetText ("[PROPOSE TEAM ALLIANCE]").SetColor (getColourCode ("main heading"));
	UI.CreateLabel (ProposeVert).SetText ("• Teams are full & proper War.App teams - you can see each other territories through fog, transfer/airlift units between team members, points for won games will be evenly shared among team members, etc");
	if (GameHasCards (Game.Settings)) then
		UI.CreateLabel (ProposeVert).SetText ("• When you join a team, your cards become property of the team");
		UI.CreateLabel (ProposeVert).SetText ("• If you leave a team, you forfeit all cards and card pieces, they stay behind on the team with your old teammates");
		-- UI.CreateLabel (ProposeVert).SetText ("• If you are already in a team and join a new team (even if it just adding a new player), this results in you leaving your current team, you forfeit all cards and card pieces, then join the new team and bring no cards or pieces with you to the new team");
		UI.CreateLabel (ProposeVert).SetText ("• If you invite a player who is already on another team, they will receive the invite but cannot accept until they leave their current team");
	end

	UI.CreateLabel(ProposeVert).SetText('\nSelect players to invite to form a Team Alliance. All members must accept for the new Team to take effect. Conversely, you can create a small team and invite individual players to it');

	local intMaxTeamSize = Mod.Settings.MaxTeamSize or 10000; --no setting means not defined, which means no limit (so just use 10000 b/c it's bigger than any WZ will ever be)
	UI.CreateLabel(ProposeVert).SetText('\nMaximum team size: ' ..tostring (intMaxTeamSize).. " players").SetColor ("#FFFF00");

	UI.CreateLabel (ProposeVert).SetText ('\nTeam Alliance members are:').SetColor (getColourCode ("sub-heading"));
	-- UI.CreateLabel (ProposeVert).SetText ('  • ' .. PlayerName (Game, Game.Us.ID) .. ' (you)');
	UI.CreateLabel (ProposeVert).SetText ('  • ' .. getWZRPplayerName (Game, Game.Us.ID) .. ' (you)');

	-- for _,playerID in ipairs (SelectedPlayerIDs) do
	-- 	local row = UI.CreateHorizontalLayoutGroup (ProposeVert);
	-- 	-- UI.CreateLabel (row).SetText ('  • ' .. PlayerName (Game, playerID));
	-- 	UI.CreateLabel (row).SetText ('  • ' .. getWZRPplayerName (Game, playerID));
	-- 	UI.CreateButton (row).SetText ('Remove').SetColor (getColourCode ("Button|Red")).SetOnClick (function()
	-- 		SelectedPlayerIDs = filter (SelectedPlayerIDs, function (selected) return selected ~= playerID; end);
	-- 		BuildProposeNewTeamUI ();
	-- 	end);
	-- end

	-- if (count (SelectedPlayerIDs) == 0) then
	-- 	--A team of just yourself would be the same as leaving your team, so don't let them propose one.
	-- 	UI.CreateLabel (ProposeVert).SetText ('You must select at least 1 player to propose a new team');
	-- 	--&&& actually make it possible to just create a 1-player team to establish a base team to be able to invite players to; can establish RP name/terrs/etc
	-- end

	local players = filter (Game.Game.PlayingPlayers, IsPotentialTeammate);
	local intMaxTeamSize = Mod.Settings.MaxTeamSize or 10000; --no setting means not defined, which means no limit (so just use 10000 b/c it's bigger than any WZ will ever be)
	local boolAddPlayerButtonEnabled = true;

	--check for cases of (A) no remaining players available that are a candidate for temmates remain, (B) team size is reached/exceeded
	if (count (players) == 0) then
		UI.Alert ("No players remain that you can invite to a team");
		boolAddPlayerButtonEnabled = false;
	elseif (#SelectedPlayerIDs +1 >= intMaxTeamSize) then
		UI.Alert ("Max team size of " ..tostring (intMaxTeamSize).. " has been reached");
		boolAddPlayerButtonEnabled = false;
	else
		AddPlayerClicked_ProposeNewTeam ();
	end

	UI.CreateButton (ProposeVert).SetText ('Add player').SetOnClick (AddPlayerClicked_ProposeNewTeam).SetColor (getColourCode ("Button|Light Blue")).SetInteractable (boolAddPlayerButtonEnabled);
	UI.CreateButton (ProposeVert).SetText ('Propose team').SetInteractable (count (SelectedPlayerIDs) > 0).SetColor (getColourCode ("Button|Green")).SetOnClick (submitNewTeamProposal);

	UI.CreateLabel (ProposeVert).SetText ('\nTeam Alliance members are:').SetColor (getColourCode ("sub-heading"));
	-- UI.CreateLabel (ProposeVert).SetText ('  • ' .. PlayerName (Game, Game.Us.ID) .. ' (you)');
	UI.CreateLabel (ProposeVert).SetText ('  • ' .. getWZRPplayerName (Game, Game.Us.ID) .. ' (you)');

	for _,playerID in ipairs (SelectedPlayerIDs) do
		local row = UI.CreateHorizontalLayoutGroup (ProposeVert);
		-- UI.CreateLabel (row).SetText ('  • ' .. PlayerName (Game, playerID));
		UI.CreateLabel (row).SetText ('  • ' .. getWZRPplayerName (Game, playerID));
		UI.CreateButton (row).SetText ('Remove').SetColor (getColourCode ("Button|Red")).SetOnClick (function()
			SelectedPlayerIDs = filter (SelectedPlayerIDs, function (selected) return selected ~= playerID; end);
			BuildProposeNewTeamUI ();
		end);
	end
end

--display dialog to choose team players for a proposed team
function BuildInvitePlayersToTeamUI ()
	--recreate the vert dialog each time a user is add/removed
	if (ProposeVert ~= nil and not UI.IsDestroyed (ProposeVert)) then UI.Destroy (ProposeVert); end

	ProposeVert = UI.CreateVerticalLayoutGroup (ProposeRoot).SetFlexibleWidth (1);
	UI.CreateLabel (ProposeVert).SetText ("[INVITE PLAYERS TO EXISTING ALLIANCE]").SetColor (getColourCode ("main heading"));
	UI.CreateLabel (ProposeVert).SetText ("• Teams are full & proper War.App teams - you can see each other territories through fog, transfer/airlift units between team members, points for won games will be evenly shared among team members, etc");
	UI.CreateLabel (ProposeVert).SetText ("• This operation will invite new players to your existing team");
	UI.CreateLabel (ProposeVert).SetText ("• If you invite a player who is already on another team, they will receive the invite but cannot accept until they leave their current team");
	if (GameHasCards (Game.Settings)) then
		UI.CreateLabel (ProposeVert).SetText ("• Your existing team remains intact, no cards or card pieces will be lost by existing team members");
		UI.CreateLabel (ProposeVert).SetText ("• The players you're inviting may bring cards and/or card pieces with them into the team, but they may forfeit any cards or card pieces they currently have if they are leaving a team");
	end

	UI.CreateLabel (ProposeVert).SetText ('\nSelect players to invite to your existing Team Alliance. Each invited player can Accept or Decline individually');

	local intMaxTeamSize = Mod.Settings.MaxTeamSize or 10000; --no setting means not defined, which means no limit (so just use 10000 b/c it's bigger than any WZ will ever be)
	UI.CreateLabel (ProposeVert).SetText ('\nMaximum team size: ' ..tostring (intMaxTeamSize).. " players").SetColor ("#FFFF00");
	UI.CreateLabel (ProposeVert).SetText ("You can invite as many players as you like, but invited players will be unable to join once the max team size is reached");

	local players = filter (Game.Game.PlayingPlayers, IsPotentialTeammate);
	local intMaxTeamSize = Mod.Settings.MaxTeamSize or 10000; --no setting means not defined, which means no limit (so just use 10000 b/c it's bigger than any WZ will ever be)
	local boolAddPlayerButtonEnabled = true;

	--check for cases of (A) no remaining players available that are a candidate for temmates remain, (B) team size is reached/exceeded
	if (count (players) == 0) then
		UI.Alert ("No players remain that you can invite to a team");
		boolAddPlayerButtonEnabled = false;
	-- elseif (#SelectedPlayerIDs +1 >= intMaxTeamSize) then
	-- 	UI.Alert ("Max team size of " ..tostring (intMaxTeamSize).. " has been reached");
	-- 	boolAddPlayerButtonEnabled = false;
	else
		AddPlayerClicked_InvitePlayers ();
	end

	UI.CreateButton (ProposeVert).SetText ('Add player').SetOnClick (AddPlayerClicked_ProposeNewTeam).SetColor (getColourCode ("Button|Light Blue")).SetInteractable (boolAddPlayerButtonEnabled);
	UI.CreateButton (ProposeVert).SetText ('Invite players').SetInteractable (count (SelectedPlayerIDs) > 0).SetColor (getColourCode ("Button|Green")).SetOnClick (submitPlayerInvitations);

	UI.CreateLabel (ProposeVert).SetText ('\nPlayer invite list:').SetColor (getColourCode ("sub-heading"));
	-- UI.CreateLabel (ProposeVert).SetText ('  • ' .. PlayerName (Game, Game.Us.ID) .. ' (you)');
	-- UI.CreateLabel (ProposeVert).SetText ('  • ' .. getWZRPplayerName (Game, Game.Us.ID) .. ' (you)');

	for _,playerID in ipairs (SelectedPlayerIDs) do
		local row = UI.CreateHorizontalLayoutGroup (ProposeVert);
		-- UI.CreateLabel (row).SetText ('  • ' .. PlayerName (Game, playerID));
		UI.CreateLabel (row).SetText ('  • ' .. getWZRPplayerName (Game, playerID));
		UI.CreateButton (row).SetText ('Remove').SetColor (getColourCode ("Button|Red")).SetOnClick (function()
			SelectedPlayerIDs = filter (SelectedPlayerIDs, function (selected) return selected ~= playerID; end);
			-- SelectedPlayerIDs = filter (SelectedPlayerIDs, function (selected) print ("[invite check] " .. selected ", " .. TeamOfPlayer (Game, selected, Game.LatestStanding).. ", " .. tostring (TeamOfPlayer (Game, selected, Game.LatestStanding) == NoTeam)); return TeamOfPlayer (Game, selected, Game.LatestStanding) == NoTeam; end);
			BuildInvitePlayersToTeamUI ();
		end);
	end

	if (count (SelectedPlayerIDs) == 0) then
		--A team of just yourself would be the same as leaving your team, so don't let them propose one.
		UI.CreateLabel (ProposeVert).SetText('Add at least one other player before inviting');
	end
end

function AddPlayerClicked_ProposeNewTeam ()
	local players = filter (Game.Game.PlayingPlayers, IsPotentialTeammate);

	if (count (players) == 0) then
		UI.Alert ("No players remain that can be added to the team");
		return;
	end

	table.sort (players, function (a, b) return a.DisplayName (nil, false) < b.DisplayName (nil, false); end);
	UI.PromptFromList ("Select a player to add to the team or click cancel to stop selecting players\n\nIf you're looking to create a Team with someone you're currently at war with, you need to Offer Peace (NAP) first", map (players, PlayerButton_ProposeNewTeam));
end

function AddPlayerClicked_InvitePlayers ()
	local players = filter (Game.Game.PlayingPlayers, IsPotentialTeammate);
	local intMaxTeamSize = Mod.Settings.MaxTeamSize or 10000; --no setting means not defined, which means no limit (so just use 10000 b/c it's bigger than any WZ will ever be)

	--
	if (count (players) == 0) then
		UI.Alert ("No players remain that you can invite to a team");
		return;
	-- elseif (#SelectedPlayerIDs +1 >= intMaxTeamSize) then
	-- 	UI.Alert ("Max team size of " ..tostring (intMaxTeamSize).. " has been reached");
	-- 	return;
	end

	table.sort (players, function (a, b) return a.DisplayName (nil, false) < b.DisplayName (nil, false); end);
	UI.PromptFromList ("Select a player to invite to the team or click cancel to stop selecting players\n\nIf you're looking to invite a player you're currently at war with, you need to Offer Peace (NAP) first", map (players, PlayerButton_InvitePlayers));
end

--determines if this is a player we can ask to join a new team; can only propose a new team to players who you are at peace with; if at war, must offer Peace (NAP) first, then propose a team after they accept the NAP
-- function IsPotentialTeammate (player)
-- 	if (player.ID == Game.Us.ID) then return false; end; --we're always on the team we propose

-- 	if (contains (SelectedPlayerIDs, player.ID)) then return false; end; --already selected

-- 	if (player.State ~= WL.GamePlayerState.Playing) then return false; end; --skip players who aren't alive anymore, or that declined the game.

-- 	-- print ("CLIENT game check: ".. tostring (Game.ClientGame ~= nil));
-- 	-- print ("SERVER game check: ".. tostring (Game.ServerGame ~= nil));
-- 	-- print ("InWar check: ".. tostring (Game.Us.ID).. " vs " ..tostring (player.ID).. " == " ..tostring (InWar (Game.Us.ID, player.ID) == true));
-- 	if (InWar (Game.Us.ID, player.ID) == true) then return false; end; --skip players where local player is already at war with -- must first arrange a NAP with them before can Team with them

-- 	--An AI would never respond to a proposal, so don't allow naming one in multi-player. In single-player they accept automatically so the mod can be tried out.
-- 	if (player.IsAIOrHumanTurnedIntoAI and not Game.Settings.SinglePlayer) then return false; end;

-- 	return true;
-- end

--determines if this is a player we can ask to join the team
function IsPotentialTeammate (player)
	if (player.ID == Game.Us.ID) then return false; end; --we're always on the team we propose
	if (contains (SelectedPlayerIDs, player.ID)) then return false; end; --player already included in the proposed team, don't show again
	if (player.State ~= WL.GamePlayerState.Playing) then return false; end; --skip players who aren't alive anymore, or that declined the game
	if (atWarWithPlayer (player.ID, Game.Us.ID) == true) then return false; end; --skip players the local player is at war with; must establish NAP first
	-- if (TeamOfPlayer (Game, player.ID, Game.LatestStanding) ~= NoTeam) then return false; end; --skip players who are already on another team; they must first leave that team
	if (TeamOfPlayer (Game, player.ID, Game.LatestStanding) ~= NoTeam and TeamOfPlayer (Game, player.ID, Game.LatestStanding) == TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding)) then return false; end; --skip players who are already on another team; they must first leave that team

	-- print ("CLIENT game check: ".. tostring (Game.ClientGame ~= nil));
	-- print ("SERVER game check: ".. tostring (Game.ServerGame ~= nil));
	-- print ("InWar check: ".. tostring (Game.Us.ID).. " vs " ..tostring (player.ID).. " == " ..tostring (InWar (Game.Us.ID, player.ID) == true));
	if (InWar (Game.Us.ID, player.ID) == true) then return false; end; --skip players where local player is already at war with -- must first arrange a NAP with them before can Team with them

	--An AI would never respond to a proposal, so don't allow naming one in multi-player. In single-player they accept automatically so the mod can be tried out.
	if (player.IsAIOrHumanTurnedIntoAI and not Game.Settings.SinglePlayer) then return false; end;

	return true;
end

function submitNewTeamProposal ()
	if (count (SelectedPlayerIDs) == 0) then
		UI.Alert ("You must invite at least 1 player to create a new Team. If you want to leave the team you're on, close this and use \"Leave current team\" instead.");
		return;
	end

	local playerIDs = { Game.Us.ID };
	for _,playerID in ipairs (SelectedPlayerIDs) do
		table.insert (playerIDs, playerID);
	end

	local payload = {};
	payload.Message = 'Propose New Team';
	payload.PlayerIDs = playerIDs;

	--Close the propose dialog and the menu behind it, since what they're showing is about to be out of date.
	local closeBoth = function()
		-- ProposeClose();
		-- Close();
	end

	SendTeamMessage (Game, 'Proposing team...', payload, closeBoth, function(returnValue)
		if (returnValue.Complete) then
			return 'The Team Alliance of ' .. PlayerNames (Game, playerIDs) .. ' takes effect when the turn advances';
		else
			return 'Proposal was sent. If everyone accepts it, it will take effect at the start of the following turn';
		end
	end);
end

function submitPlayerInvitations ()
	if (count (SelectedPlayerIDs) == 0) then UI.Alert ("You must invite at least 1 player"); return; end

	local playerIDs = {};
	for _,playerID in ipairs (SelectedPlayerIDs) do
		table.insert (playerIDs, playerID);
	end

	local payload = {};
	payload.Message = 'Invite Players To Team';
	payload.PlayerIDs = playerIDs;
	payload.TeamID = TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding);

	--Close the propose dialog and the menu behind it, since what they're showing is about to be out of date.
	local closeBoth = function()
		-- ProposeClose();
		-- Close();
	end

	SendTeamMessage (Game, 'Inviting players...', payload, closeBoth, function (returnValue)
		if (returnValue.Complete) then
			return 'The following players have accepted the invitation to join your Team Alliance: ' .. PlayerNames (Game, playerIDs) .. '\n\nThe new team composition takes effect when the turn advances';
		else
			return 'Invitations to join your Team Alliance has been sent to: ' .. PlayerNames (Game, playerIDs) .. '\n\nIf they accept, the new team composition will take effect at the start of the following turn';
		end
	end);
end

function OpenOfferPeace()
	DeleteUI ();
	local vert = UI.CreateVerticalLayoutGroup (mainUI);
	UI.CreateLabel (vert).SetText ("[OFFER PEACE (NAP)]").SetColor (getColourCode ("main heading"));
	UI.CreateLabel (vert).SetText ("• You can propose a Non-Aggresion Pact (NAP) to players you are at war with");
	UI.CreateLabel (vert).SetText ("• This puts you into a state of Peace, whereby neither player can attack each other");
	UI.CreateLabel (vert).SetText ("• In order to attack a player you are at peace with, you must Declare War\n");

	local horz = UI.CreateHorizontalLayoutGroup (vert);
	local horz = UI.CreateHorizontalLayoutGroup (vert);
	local horz = UI.CreateHorizontalLayoutGroup (vert);
	textelem = UI.CreateLabel (horz).SetText ("Offer peace to: ");
	TargetPlayerBtn = UI.CreateButton (horz).SetText ("Select player...").SetOnClick (TargetPlayerClickedOfferPeace);
	btnOfferPeace = UI.CreateButton (vert).SetText ("Offer Peace (NAP)").SetOnClick (commitofferpeace).SetColor (getColourCode ("Button|Green"));
	TargetPlayerClickedOfferPeace ();
end

function commitofferpeace()
	local offerto = TargetPlayerBtn.GetText ();
	if (offerto == "Select player...") then
		UI.Alert ("You need to choose a player first");
	else
		local payload = {};
		payload.Message = "Offer Peace";
		payload.TargetPlayerID = SelectedData [1];
		Game.SendGameCustomMessage ("Sending request...", payload, function (returnvalue)
			showedreturnmessage = false;
			-- UI.Alert(returnvalue.Message);
			end);
		TargetPlayerBtn.SetText ("Select player...");
	end
end

function TargetPlayerClickedOfferPeace ()
	if (Mod.PublicGameData.War ~= nil and Mod.PublicGameData.War [Game.Us.ID] ~= nil) then
		local options = {};
		for _, player in pairs (Game.Game.PlayingPlayers) do
			for _, with in pairs (Mod.PublicGameData.War [Game.Us.ID]) do
				if (tostring (with) == tostring (player.ID)) then
					table.insert (options, player);
				end
			end
		end

		table.sort (options, function (a, b) return a.DisplayName (nil, false) < b.DisplayName (nil, false); end);
		UI.PromptFromList ("Select a player to offer peace to", map (options, PlayerButton_OfferPeace));
	end
end

function PlayerButton_OfferPeace (player)
	local name = player.DisplayName (nil, false);
	local ret = {};

	if (WL.IsVersionOrHigher("5.41.0")) then
		ret["player"] = player.ID;
	else
		ret["text"] = name;
	end

	ret["selected"] = function()
		SelectedData [1] = player.ID;
		TargetPlayerBtn.SetText (name);
	end
	return ret;
end

-- 	elseif (payload.Message == 'UpdateRPdata') then
-- 		updateRPdata (game, playerID, payload, setReturnTable);
-- 	end
-- end

--strEditMode=="Edit" indicates to use textboxes to let player update the data; otherwise indicates to just use labels (uneditable)
function showRPdata (game, vert, strEditMode)
	local vertRPdata = UI.CreateVerticalLayoutGroup (vert);
	-- if (game.Us == nil or game.Us.ID == nil) then return; end
	local boolPlayerInGame = game.Us ~= nil and game.Us.ID ~= nil and game.Game.Players [game.Us.ID] ~= nil;

	local publicGameData = Mod.PublicGameData;
	local horz = UI.CreateHorizontalLayoutGroup (vertRPdata);
	UI.CreateLabel (horz).SetText ("- - - - - - - RP Data - - - - - - -").SetColor ("#FFFF00");

	--if not a player in the game, skip over all the fields that show RP data about local player
	if (boolPlayerInGame == true) then
		if (publicGameData.RolePlayData == nil) then publicGameData.RolePlayData = {}; end
		if (publicGameData.RolePlayData [game.Us.ID] == nil) then publicGameData.RolePlayData [game.Us.ID] = {}; end
		local intWZteamNum = TeamOfPlayer (game, game.Us.ID, game.LatestStanding);
		if (publicGameData.RolePlayData.Teams) == nil then publicGameData.RolePlayData.Teams = {}; publicGameData.RolePlayData.Teams [NoTeam] = nil; end --initialize team names; set NoTeam (-1) to nil -- no one can name "no team"
		local strRPteamName = publicGameData.RolePlayData.Teams [intWZteamNum]; --(intWZteamNum == NoTeam and nil) or tostring (publicGameData.RolePlayData.Teams [intWZteamNum]);

		btnRPdataSaveEdit = UI.CreateButton (horz).SetText (strEditMode).SetOnClick (
			function ()
				if (strEditMode == "Edit") then
					-- btnRPdataSaveEdit.SetText ("Save");
					UI.Destroy (vertRPdata);
					showRPdata (game, vert, "Save");
					-- showRPdata (game, vert, nil);
				elseif (strEditMode == "Save") then
					local payload = {};
					payload.Message = "Update RP data";
					payload.RPteamName = (intWZteamNum == NoTeam and nil) or (intWZteamNum ~= NoTeam and tboxRPteamName.GetText ());
					payload.RPteamNum = intWZteamNum;
					payload.RPname = tboxRPname.GetText ();
					payload.RPtitle = tboxRPtitle.GetText ();
					payload.RPtagline = tboxRPtagline.GetText ();
					game.SendGameCustomMessage ("Sending RP data", payload,
						function (returnvalue)
							-- showedreturnmessage = false;
							-- UI.Alert (returnvalue.Message);
							-- btnRPdataSaveEdit.SetText ("Refresh");
							UI.Destroy (vertRPdata);
							showRPdata (game, vert, "Refresh");
						end
					);
				else
					--it must be "Refresh", just reload the form and set text back to Edit
					UI.Destroy (vertRPdata);
					-- btnRPdataSaveEdit.SetText ("Edit");
					showRPdata (game, vert, "Edit");
				end
			end
		); --.SetColor ("#00FFFF");

		local boolEditMode = strEditMode == "Save"; --if we're in "Save" mode, display editable fields for the local player
		if (strEditMode == "Refresh") then
			UI.CreateLabel (vertRPdata).SetText ("Hit refresh button to see updated data");
		else
			tboxRPteamName = showControlsLabelOrText (vertRPdata, tboxRPteamName, "Team Name", tostring (strRPteamName), boolEditMode, intWZteamNum ~= NoTeam); --set to non-interactable of player isn't on a WZ Team
			-- if (intWZteamNum == NoTeam) then tboxRPteamName.SetInteractable (false); end --if player isn't on a team, disable this textbox
			tboxRPname = showControlsLabelOrText (vertRPdata, tboxRPname, "Name", tostring (publicGameData.RolePlayData[game.Us.ID].Name), boolEditMode, true);
			tboxRPtitle = showControlsLabelOrText (vertRPdata, tboxRPtitle, "Title", tostring (publicGameData.RolePlayData[game.Us.ID].Title), boolEditMode, true);
			tboxRPtagline = showControlsLabelOrText (vertRPdata, tboxRPtagline, "Tagline", tostring (publicGameData.RolePlayData[game.Us.ID].Tagline), boolEditMode, true);
			UI.CreateLabel (vertRPdata).SetText ("Home territory/bonus: " .. tostring ("tbd")); --Mod.PublicGameData.RolePlayData[game.Us.ID].));
			UI.CreateLabel (vertRPdata).SetText ("Vassals: " .. tostring ("tbd")); --Mod.PublicGameData.RolePlayData[game.Us.ID].));
		end
	end

	UI.CreateButton (horz).SetText ("All Players").SetOnClick (function () game.CreateDialog (createShowAllPlayerRPdataDialog); end);
end

function showControlsLabelOrText (vert, tboxObject, strFieldName, strTextContent, boolEditMode, boolInteractable)
	local horz = UI.CreateHorizontalLayoutGroup (vert);
	if (boolEditMode == true) then UI.CreateLabel (horz).SetText (strFieldName .. ":"); tboxObject = UI.CreateTextInputField (horz).SetText (tostring (strTextContent)).SetInteractable (boolInteractable).SetFlexibleWidth (1).SetPreferredWidth (300); return (tboxObject);
	else UI.CreateLabel (horz).SetText (strFieldName .. ": " .. tostring (strTextContent));
	end
	return (nil);
end

function createShowAllPlayerRPdataDialog (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize (600, 500);
	local vertTeams = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	local tblTeams_Verts = {}; --use to hold vert object for each team to group the info for all players on a single team together
	local vertNoTeam = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	UI.CreateLabel (vertNoTeam).SetText ("- - Unteamed players - -").SetColor (getColourCode ("subheading"));

	-- local vertNoRPdata_Teams = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	-- local tblNoRPdata_Teams_Verts = {}; --use to hold vert object for each team to group the info for all players on a single team together
	-- local vertNoRPdata_NoTeam = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	local publicGameData = Mod.PublicGameData;
	if (publicGameData.RolePlayData == nil) then publicGameData.RolePlayData = {}; end
	if (publicGameData.RolePlayData [game.Us.ID] == nil) then publicGameData.RolePlayData [game.Us.ID] = {}; end
	if (publicGameData.RolePlayData.Teams == nil) then publicGameData.RolePlayData.Teams = {}; end
	for playerID, player in pairs (game.Game.Players) do
		local RPdata = publicGameData.RolePlayData [playerID];
		local intWZteamNum = TeamOfPlayer (game, playerID, game.LatestStanding);
		local strWZteamLetters = numberToLetters (intWZteamNum);
		local strRPteamName = publicGameData.RolePlayData.Teams [intWZteamNum];
		local vertContainer = vertNoTeam; --the vert container to write this user's data into, separate verts for Teams vs Solo players; default to NoTeam vert

		-- if (intWZteamNum == intNoTeam) then vertContainer = vertNoTeam;
		-- 	--no RP data defined for this player
		-- 	vertContainer = intWZteamNum == intNoTeam and vertNoRPdata_NoTeam or vertNoRPdata_Teams;
		-- 	UI.CreateLabel (vertContainer).SetText ("• [" ..player.DisplayName (nil, false).. "/WZ Team " ..tostring (strWZteamLetters).. "]");
		-- 	-- UI.CreateLabel (vertContainer).SetText ("• [" ..player.DisplayName (nil, false).. "/WZ Team " ..tostring (strWZteamLetters).. "] RP Team: " ..tostring (strRPteamName).. ", [no data]");
		if (intWZteamNum ~= intNoTeam) then
			if (tblTeams_Verts [intWZteamNum] == nil) then
				tblTeams_Verts [intWZteamNum] = UI.CreateVerticalLayoutGroup (vertTeams).SetFlexibleWidth (1);
				UI.CreateLabel (tblTeams_Verts [intWZteamNum]).SetText ("- - RP Team: " ..tostring (strRPteamName).. " [WZ Team " ..tostring (strWZteamLetters).. "] - -").SetColor (getColourCode ("subheading"));
			end
			vertContainer = tblTeams_Verts [intWZteamNum];
		end

		local horzPlayerInfo = UI.CreateHorizontalLayoutGroup (vertContainer);
		if (RPdata == nil) then
			--no RP data defined for this player
			--create label
			UI.CreateLabel (horzPlayerInfo).SetText ("• [" ..player.DisplayName (game.LatestStanding, false).. "]");
		else
			UI.CreateLabel (horzPlayerInfo).SetText ("• ");
			if (RPdata.Name ~= nil and RPdata.Name ~= "nil") then
				UI.CreateLabel (horzPlayerInfo).SetText ("RP Name: ");
				UI.CreateLabel (horzPlayerInfo).SetText (tostring (RPdata.Name).. " ").SetColor (getColourCode ("minor heading"));
			end
			UI.CreateLabel (horzPlayerInfo).SetText ("[" ..player.DisplayName (game.LatestStanding, false).. "]");
			-- UI.CreateLabel (horzPlayerInfo).SetText (" [" ..player.DisplayName (nil, false).. "], Title: " ..tostring (RPdata.Title).. ", Tagline: " ..tostring (RPdata.Tagline));
			if (RPdata.Title ~= nil and RPdata.Title ~= "nil") then UI.CreateLabel (vertContainer).SetText ("          • Title: " ..tostring (RPdata.Title)); end
			if (RPdata.Tagline ~= nil and RPdata.Tagline ~= "nil") then UI.CreateLabel (vertContainer).SetText ("          • Tagline: " ..tostring (RPdata.Tagline)); end
		end

		-- 	-- vertContainer = intWZteamNum == intNoTeam and vertNoTeam or vertTeams;
		-- 	local horzPlayerInfo = UI.CreateHorizontalLayoutGroup (vertContainer);
		-- 	-- UI.CreateLabel (horzPlayerInfo).SetText ("• [" ..player.DisplayName (nil, false).. "/WZ Team " ..tostring (strWZteamLetters).. "] RP Team: " ..tostring (strRPteamName).. ", Name: " ..tostring (RPdata.Name).. ", Title: " ..tostring (RPdata.Title).. ", Tagline: " ..tostring (RPdata.Tagline));
		-- 	-- UI.CreateLabel (vertContainer).SetText ("• [" ..player.DisplayName (nil, false).. "/WZ Team " ..tostring (strWZteamLetters).. "] RP Team: " ..tostring (strRPteamName).. ", Name: " ..tostring (RPdata.Name).. ", Title: " ..tostring (RPdata.Title).. ", Tagline: " ..tostring (RPdata.Tagline));
		-- 	-- UI.CreateLabel (vertContainer).SetText ("• RP Name: " ..tostring (RPdata.Name).. " [" ..player.DisplayName (nil, false).. "], Title: " ..tostring (RPdata.Title).. ", Tagline: " ..tostring (RPdata.Tagline));
		-- 	UI.CreateLabel (horzPlayerInfo).SetText ("• RP Name: ");
		-- 	UI.CreateLabel (horzPlayerInfo).SetText (tostring (RPdata.Name)).SetColor (getColourCode ("minor heading"));
		-- 	UI.CreateLabel (horzPlayerInfo).SetText (" [" ..player.DisplayName (nil, false).. "], Title: " ..tostring (RPdata.Title).. ", Tagline: " ..tostring (RPdata.Tagline));
		-- end
	end
end

--display proposals local player is included in that nobody has declined yet
function showPendingRequests (game, vert)
	if (game.Us == nil) then return; end;
	UI.CreateLabel (vert).SetText ("- - - - - - - PENDING REQUESTS - - - - - - -").SetColor ("#FFFF00");
	local lblPendingRequestsMessage = UI.CreateLabel (vert);
	local intNumPeaceOffers = showPeaceOffers (game, vert);
	local intNumTeamProposals = showPendingTeamProposals (vert, game);
	if (intNumPeaceOffers + intNumTeamProposals <= 0) then lblPendingRequestsMessage.SetText ("You have no pending Peace Offers (NAP) or Team Proposals"); end
end

function showTeamActions (game, vertTeam)
	-- UI.CreateLabel (vert).SetText ("[TEAM OPTIONS]").SetColor ("#FFFF00");
	-- UI.CreateLabel (vert).SetText ("- - - - - - -").SetColor ("#FFFF00");
	-- UI.CreateLabel (vertTeam).SetText ("- - - - - - - TEAM ACTIONS - - - - - - -").SetColor ("#FFFF00");
	UI.CreateLabel (vertTeam).SetText ("- - TEAM ACTIONS - -").SetColor ("#FFFF00");

	local intWZteamNum = TeamOfPlayer (game, game.Us.ID, game.LatestStanding);
	if (TeamOfPlayer (game, game.Us.ID, game.LatestStanding) == NoTeam) then UI.CreateLabel (vertTeam).SetText ("Solo (not on a team)");
	else
		local strRPteamName = tostring (getRPteamName (intWZteamNum));
		if (strRPteamName == "nil") then UI.CreateLabel (vertTeam).SetText ("On WZ Team " ..tostring (numberToLetters (intWZteamNum)));
		else UI.CreateLabel (vertTeam).SetText ("On team '" ..strRPteamName.. "' (WZ Team " ..tostring (numberToLetters (intWZteamNum)).. ")");
		end
	end

	UI.CreateButton (vertTeam).SetText ('Propose new team').SetInteractable (TeamOfPlayer (game, game.Us.ID, game.LatestStanding) == NoTeam).SetOnClick (function() game.CreateDialog (createProposeNewTeamDialog); end);
	UI.CreateButton (vertTeam).SetText ('Invite players to team').SetInteractable (TeamOfPlayer (game, game.Us.ID, game.LatestStanding) ~= NoTeam).SetOnClick (function() game.CreateDialog (createInvitePlayersToTeamDialog); end);
	btnLeaveTeam = UI.CreateButton (vertTeam).SetText ('Leave current team').SetInteractable (TeamOfPlayer (game, game.Us.ID, game.LatestStanding) ~= NoTeam).SetOnClick (
		function()
			if (lblLeaveTeamWarning.GetText () == "") then
				btnLeaveTeam.SetText ("CONFIRM - Leave current team").SetColor (getColourCode ("Button|Red"));
				lblLeaveTeamWarning.SetText ("**immediately abandons your team, is irreversible, you leave all your cards & card pieces behind with remaining teammates").SetColor ("#FF0000");
			else
				SendUnteam (game, Close);
				btnLeaveTeam.SetText ("Abandoned Team").SetColor ("#AAAAAA").SetInteractable (false);
				lblLeaveTeamWarning.SetText ("");
			end
		end);
	lblLeaveTeamWarning = UI.CreateLabel (vertTeam);

	-- if (TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding) ~= NoTeam) then
	-- 	--display warning about the immediate effect of clicking 'Leave current team'
	-- 	UI.CreateLabel (vert).SetText ("**immediately abandons your team, is irreversible, you leave all your cards & card pieces behind with remaining teammates").SetColor ("#FF0000");
	-- end
	-- UI.CreateLabel (vert).SetText ("- - - - - - -").SetColor ("#FFFF00");
end

function showPeaceWarActions (game, vertWar)
	-- UI.CreateLabel (vertWar).SetText ("- - - - - - - PEACE/WAR ACTIONS - - - - - - -").SetColor ("#FFFF00");
	UI.CreateLabel (vertWar).SetText ("- - PEACE/WAR ACTIONS - -").SetColor ("#FFFF00");
	btnDeclareWar = UI.CreateButton (vertWar).SetText ("Declare War").SetOnClick (OpenDeclareWar);
	btnOfferPeace = UI.CreateButton (vertWar).SetText ("Offer Peace (NAP)").SetOnClick (OpenOfferPeace);

	local boolSimulationOptionsEnabled = false; --true; --false;
	if (boolSimulationOptionsEnabled == true) then
		btnSimulateOfferWar = UI.CreateButton (vertWar).SetText ("Simulate War Declaration").SetOnClick (
			function ()
				local payload = {};
				payload.Message = "Simulate War Declaration";
				payload.SendingPlayerID = 1;
				payload.TargetPlayerID = game.Us.ID; --1058239
				local orders = game.Orders or {};
				local event = WL.GameOrderCustom.Create (game.Us.ID, "Declared war on " .. tostring (payload.TargetPlayerID), "Diplo Teams|DeclareWar|" ..tostring (payload.SendingPlayerID).. "|" .. tostring (payload.TargetPlayerID));
				event.Icon = "Diplo Teams_order_40x40";
				table.insert (orders, event); --custom order indicating which player declared war on which player
				game.Orders = orders;

				-- Game.SendGameCustomMessage ("Sending request...", payload, function (returnvalue)
				-- 	showedreturnmessage = false;
				-- 	UI.Alert (returnvalue.Message);
				-- 	end);
			end
		);

		btnSimulateOfferTeam = UI.CreateButton (vertWar).SetText ("Simulate Team Proposal").SetOnClick (
			function ()
				local payload = {};
				payload.Message = "Simulate Team Proposal";
				payload.SendingPlayerID = 1;
				payload.PlayerIDs = {1, game.Us.ID};  --1058239
				-- game.SendGameCustomMessage ("Sending request...", payload, function (returnvalue) showedreturnmessage = false; UI.Alert (returnvalue.Message); end);
				-- game.SendGameCustomMessage ("Sending request...", payload, function (returnvalue) showedreturnmessage = false; UI.Alert("ID=" .. tostring(returnvalue.ID).. ", Complete=" .. tostring(returnvalue.Complete)); end);
				game.SendGameCustomMessage (
					"Sending request...",
					payload,
					function (returnvalue)

						showedreturnmessage = false;

					end
				);
			end
		);

		btnSimulateOfferPeace = UI.CreateButton (vertWar).SetText ("Simulate Peace Offer").SetOnClick (
			function ()
				-- print ("yololo "..tostring (Game.Us.ID));
				local payload = {};
				payload.Message = "Simulate Peace Offer";
				payload.SendingPlayerID = 1;
				payload.TargetPlayerID = game.Us.ID; --1058239
				game.SendGameCustomMessage ("Sending request...", payload, function (returnvalue)
					showedreturnmessage = false;
					-- UI.Alert (returnvalue.Message);
					end);
			end
		);

		UI.CreateButton (vertWar).SetText ("Alert test").SetOnClick (
			function ()
				-- AlertPlayer (Game.Us.ID, "Wonderful, it worked yohoho '" ..PlayerName (Game, Game.Us.ID).."' - isn't it fanjastik?");
				game.SendGameCustomMessage ("frak Sending request...", {Message="Alert Test"},
					function (returnvalue)
						-- showedreturnmessage = false;
						-- UI.Alert (returnvalue.Message);
					end);
			end
		);
	end
end

function showTeamPeaceWarStatus_AllPlayers (game, vert)
	-- UI.CreateLabel (vert).SetText ("- - - - - - -").SetColor ("#FFFF00");
	UI.CreateLabel (vert).SetText ("- - - - - - - ALL PLAYERS - PEACE/WAR STATUS - - - - - - -").SetColor ("#FFFF00");

	local boolAtWar = false; --at war with 1+ players
	local lblWarList = UI.CreateLabel (vert);
	if (Mod.PublicGameData.War ~= nil and Mod.PublicGameData.War [game.Us.ID] ~= nil) then
		for _,warringPlayerID in pairs (Mod.PublicGameData.War [game.Us.ID]) do
			if (game.Game.PlayingPlayers [warringPlayerID] ~= nil) then
				UI.CreateLabel (vert).SetText ("    ■ " .. toname (warringPlayerID, game));
				boolAtWar = true;
			end
		end
		if (boolAtWar == false) then lblWarList.SetText ("• At war with: No one").SetColor ("#FF0000");
		else lblWarList.SetText ("• At war with:").SetColor ("#FF0000");
		end
	end
	btnOfferPeace.SetInteractable (boolAtWar);

	local boolAtPeace = false;
	local lblPeaceList = UI.CreateLabel (vert);
	for _,player in pairs (game.Game.PlayingPlayers) do
		if (player.ID ~= game.Us.ID and (TeamOfPlayer (game, player.ID, game.LatestStanding) == -1 or TeamOfPlayer (game, player.ID, game.LatestStanding) ~= TeamOfPlayer (game, game.Us.ID, game.LatestStanding)) and atWarWithPlayer (game.Us.ID, player.ID) == false) then
			UI.CreateLabel (vert).SetText ("    ■ " .. toname (player.ID, game));
			boolAtPeace = true;
		end
	end
	if (boolAtPeace == false) then lblPeaceList.SetText ("• At peace with: No one"); btnDeclareWar.SetInteractable (false).SetColor ("#0000FF");
	else lblPeaceList.SetText ("• At peace with: ").SetColor ("#0000FF"); --use default colour, no reason to highlight this like Alliance/Teammate (GREEN) or War (RED)
	end

	-- print ("[FULL ONGOING WAR LIST]");
	-- for k,v in pairs (Mod.PublicGameData.War) do
	-- 	print ("  [WAR ITEM] " ..tostring (k).." vs " ..tostring (v) .. ", size " ..tablelength (v));
	-- 	for k2,v2 in pairs (v) do
	-- 		print ("    [WAR ITEM!] " ..tostring (k).." vs " ..tostring (v2));
	-- 	end
	-- end
end

function showTeamPeaceWarStatus (game, vert)
	-- UI.CreateLabel (vert).SetText ("- - - - - - -").SetColor ("#FFFF00");
	UI.CreateLabel (vert).SetText ("- - - - - - - TEAM/PEACE/WAR STATUS - - - - - - -").SetColor ("#FFFF00");
	local boolInAlliance = false;
	local lblAllianceList = UI.CreateLabel (vert);
	for _,player in pairs (game.Game.PlayingPlayers) do
		if (player.ID ~= game.Us.ID and (TeamOfPlayer (game, player.ID, game.LatestStanding) ~= NoTeam and TeamOfPlayer (game, player.ID, game.LatestStanding) == TeamOfPlayer (game, game.Us.ID, game.LatestStanding))) then
			UI.CreateLabel (vert).SetText ("    ■ " .. getWZRPplayerName (game, player.ID)); --toname (player.ID, game));
			boolInAlliance = true;
		end
	end
	if (boolInAlliance == false) then lblAllianceList.SetText ("• In a team/alliance with: No one");
	else lblAllianceList.SetText ("• In a team/alliance with: ").SetColor ("#00AA00");
	end

	local boolAtWar = false; --at war with 1+ players
	local lblWarList = UI.CreateLabel (vert);
	if (Mod.PublicGameData.War ~= nil and Mod.PublicGameData.War [game.Us.ID] ~= nil) then
		for _,warringPlayerID in pairs (Mod.PublicGameData.War [game.Us.ID]) do
			if (game.Game.PlayingPlayers [warringPlayerID] ~= nil) then
				UI.CreateLabel (vert).SetText ("    ■ " .. getWZRPplayerName (game, warringPlayerID)); --toname (warringPlayerID, game));
				boolAtWar = true;
			end
		end
		if (boolAtWar == false) then lblWarList.SetText ("• At war with: No one").SetColor ("#FF0000");
		else lblWarList.SetText ("• At war with:").SetColor ("#FF0000");
		end
	end
	btnOfferPeace.SetInteractable (boolAtWar);

	local boolAtPeace = false;
	local lblPeaceList = UI.CreateLabel (vert);
	for _,player in pairs (game.Game.PlayingPlayers) do
		if (player.ID ~= game.Us.ID and (TeamOfPlayer (game, player.ID, game.LatestStanding) == -1 or TeamOfPlayer (game, player.ID, game.LatestStanding) ~= TeamOfPlayer (game, game.Us.ID, game.LatestStanding)) and atWarWithPlayer (game.Us.ID, player.ID) == false) then
			UI.CreateLabel (vert).SetText ("    ■ " .. getWZRPplayerName (game, player.ID)); --toname (player.ID, game));
			boolAtPeace = true;
		end
	end
	if (boolAtPeace == false) then lblPeaceList.SetText ("• At peace with: No one"); btnDeclareWar.SetInteractable (false).SetColor ("#0000FF");
	else lblPeaceList.SetText ("• At peace with: ").SetColor ("#0000FF"); --use default colour, no reason to highlight this like Alliance/Teammate (GREEN) or War (RED)
	end

	-- print ("[FULL ONGOING WAR LIST]");
	-- for k,v in pairs (Mod.PublicGameData.War) do
	-- 	print ("  [WAR ITEM] " ..tostring (k).." vs " ..tostring (v) .. ", size " ..tablelength (v));
	-- 	for k2,v2 in pairs (v) do
	-- 		print ("    [WAR ITEM!] " ..tostring (k).." vs " ..tostring (v2));
	-- 	end
	-- end
end

function showPeaceOffers (game, vert)
	local intOfferCount = 0;
	if (tablelength (Mod.PlayerGameData.PeaceOffers) > 0) then
		lblPeaceOffers = UI.CreateLabel (vert).SetText ("Peace Offers:");

		for targetPlayerID,offer in pairs (Mod.PlayerGameData.PeaceOffers) do
			--this is a new Peace Offer
			intOfferCount = intOfferCount + 1;

			local horz = UI.CreateHorizontalLayoutGroup (vert);
			print ("[PEACE OFFER] to " ..tostring (targetPlayerID).. ", from " ..tostring (offer.OfferedBy).. ", own request==" ..tostring (offer.OfferedBy == game.Us.ID));
			if (offer.OfferedBy ~= game.Us.ID) then --only show "Accept" button if it an incoming Peace request, don't show if it's a request from local player to another player
				local buttonAccept = UI.CreateButton (horz).SetText ("Accept").SetColor (getColourCode ("Button|Green")).SetInteractable (offer.OfferedBy ~= game.Us.ID);
				local onclick2=function ()
					local payload = {};
					payload.Message = "Accept Peace";
					payload.OfferedBy = offer.OfferedBy;
					payload.TargetPlayerID = targetPlayerID;
					payload.SendDataDisplay = "Sending peace acceptance";
					acceptDeclinePeaceOffer (game, payload);
					end;
				buttonAccept.SetOnClick (onclick2);

				local buttonDeny = UI.CreateButton (horz).SetText ("Decline").SetColor (getColourCode ("Button|Red"));
				local onclick=function ()
					local payload = {};
					payload.Message = "Decline Peace";
					payload.OfferedBy = offer.OfferedBy;
					payload.TargetPlayerID = targetPlayerID;
					payload.SendDataDisplay = "Sending peace declination";
					acceptDeclinePeaceOffer (game, payload);
					end;
				buttonDeny.SetOnClick (onclick);
				UI.CreateLabel (horz).SetText ("  " ..PlayerName (game, offer.OfferedBy) .. " offers you peace");
			else
				local buttonCancelPeaceOffer = UI.CreateButton (horz).SetText ("Cancel").SetColor (getColourCode ("Button|Red"));
				local onclick=function ()
					local payload = {};
					payload.Message = "Cancel Peace Offer";
					payload.OfferedBy = offer.OfferedBy;
					payload.TargetPlayerID = targetPlayerID;
					payload.SendDataDisplay = "Canceling peace offer";
					acceptDeclinePeaceOffer (game, payload);
					end;
				buttonCancelPeaceOffer.SetOnClick (onclick);
				UI.CreateLabel (horz).SetText ("  " ..PlayerName (game, targetPlayerID) .. " received your peace offering");

			end
		end
	end
	return (intOfferCount);
end

function acceptDeclinePeaceOffer (game, data)
	-- local payload = {};
	-- payload.Message = data.Message;
	-- payload.TargetPlayerID = data.OfferedBy;
	Game.SendGameCustomMessage (data.SendDataDisplay or "Sending data", data, function(returnvalue)
		showedreturnmessage = false;
		-- UI.Alert (returnvalue.Message);
	end);
	print ("[ACCEPT/DECLINE PEACE OFFER] " ..tostring (data.Message).. ", " ..tostring (data.SendDataDisplay));
	ShowMenu (game);
end

function toname (playerid, game)
	return (game.Game.Players [tonumber (playerid)].DisplayName (game.LatestStanding, false));
end

function OpenDeclareWar ()
	DeleteUI ();
	local vert = UI.CreateVerticalLayoutGroup (mainUI);
	UI.CreateLabel (vert).SetText ("[DECLARE WAR]").SetColor (getColourCode ("main heading"));
	UI.CreateLabel (vert).SetText ("You must declare war on a player in order to attack them. If you are in a Team Alliance with a player, you must first leave the Team before you can declare war on them\n");
	local horz = UI.CreateHorizontalLayoutGroup (mainUI);
	textelem = UI.CreateLabel (horz).SetText ("Declare war on: ").SetColor ("#FF0000");
	TargetPlayerBtn = UI.CreateButton (horz).SetText ("Select player...").SetOnClick (TargetPlayerClickedDeclareWar);
	btnExecuteDeclare = UI.CreateButton (mainUI).SetText ("Declare").SetOnClick (declareWar).SetColor (getColourCode ("Button|Green"));
	TargetPlayerClickedDeclareWar ();
end

function TargetPlayerClickedDeclareWar ()
	local playerList = {};
	for k, player in pairs (Game.Game.PlayingPlayers) do
		-- print ("PLAYER " ..k..", "..player.DisplayName (nil, false).. ", Team " ..tostring (TeamOfPlayer (Game, player.ID, Game.LatestStanding)).. ", Diff team: " ..tostring (TeamOfPlayer (Game, player.ID, Game.LatestStanding) == -1 or TeamOfPlayer (Game, player.ID, Game.LatestStanding) ~= TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding)).. ", Existing war order: " ..tostring (ContainsDeclareWarOrder (player.ID)));
		-- print ("    condition " ..tostring ((player.ID ~= Game.Us.ID and (TeamOfPlayer (Game, player.ID, Game.LatestStanding) == -1 or TeamOfPlayer (Game, player.ID, Game.LatestStanding) ~= TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding)) and ContainsDeclareWarOrder (player.ID) == false)));
		if (player.ID ~= Game.Us.ID and (TeamOfPlayer (Game, player.ID, Game.LatestStanding) == -1 or TeamOfPlayer (Game, player.ID, Game.LatestStanding) ~= TeamOfPlayer (Game, Game.Us.ID, Game.LatestStanding)) and ContainsDeclareWarOrder (player.ID) == false and atWarWithPlayer (Game.Us.ID, player.ID) == false) then
			table.insert (playerList, player);
		end
	end

	table.sort (playerList, function(a, b) return a.DisplayName(nil, false) < b.DisplayName(nil, false); end);
	if (tablelength (playerList) > 0) then
		UI.PromptFromList ("Select a player to declare war on", map (playerList, PlayerButton_DeclareWar));
	else
		UI.Alert ("No players are available to declare on\n\nYou are either in a team/alliance or already at war with all active players");
	end
end

function atWarWithPlayer (player1ID, player2ID)
	for _, warringPlayerID in pairs (Mod.PublicGameData.War [player1ID]) do
		if (warringPlayerID == player2ID) then
			return true;
		end
	end
	return false;
end

function PlayerButton_DeclareWar (player)
	local name = player.DisplayName (nil, false);
	local ret = {};

	if (WL.IsVersionOrHigher("5.41.0")) then
		ret["player"] = player.ID;
	else
		ret["text"] = name;
	end

	ret["selected"] = function()
		SelectedData [1] = player.ID;
		TargetPlayerBtn.SetText (name);
	end
	return ret;
end

function PlayerButton_ProposeNewTeam (player)
	local name = player.DisplayName (nil, false);
	local ret = {};

	if (WL.IsVersionOrHigher ("5.41.0")) then
		ret ["player"] = player.ID;
	else
		ret ["text"] = name;
	end

	ret ["selected"] = function()
		table.insert (SelectedPlayerIDs, player.ID);
		BuildProposeNewTeamUI ();
	end
	return ret;
end

function PlayerButton_InvitePlayers (player)
	local name = player.DisplayName (nil, false);
	local ret = {};

	if (WL.IsVersionOrHigher ("5.41.0")) then
		ret ["player"] = player.ID;
	else
		ret ["text"] = name;
	end

	ret ["selected"] = function()
		table.insert (SelectedPlayerIDs, player.ID);
		BuildInvitePlayersToTeamUI ();
	end
	return ret;
end

function ContainsDeclareWarOrder (playerID)
	local gameorders = Game.Orders;
	for _,order in pairs (gameorders) do
		if (order.proxyType == "GameOrderCustom") then
			if (order.Payload == tostring (playerID)) then return true; end
		end
	end
	return false;
end

function declareWar ()
	local declareon = TargetPlayerBtn.GetText ();
	local orders = Game.Orders;
	local myID = Game.Us.ID;
	if (declareon == "Select player...") then
		UI.Alert ('You need to choose a player first');
		return;
	end
	if (Game.Us.HasCommittedOrders == true) then
		UI.Alert ("You need to uncommit first");
		return;
	end
	local event = WL.GameOrderCustom.Create (myID, "Declared war on " .. declareon, "Diplo Teams|DeclareWar|" ..tostring (myID).. "|" .. tostring (SelectedData[1]));
	event.Icon = "Diplo Teams_order_40x40";
	table.insert (orders, event); --custom order indicating which player declared war on which player
	Game.Orders = orders;
	TargetPlayerBtn.SetText ("Select player...");
end

function getplayerid (playername, game)
	for _,playerinfo in pairs (game.Game.Players) do
		local name = playerinfo.DisplayName (nil, false);
		if (name == playername) then
			return playerinfo.ID;
		end
	end
	return 0;
end

function DeleteUI ()
	if (not UI.IsDestroyed (mainUI)) then UI.Destroy (mainUI); end
	mainUI = UI.CreateVerticalLayoutGroup (root).SetFlexibleWidth (1);
	if (not UI.IsDestroyed (textelem)) then UI.Destroy (textelem); end
	if (not UI.IsDestroyed (TargetPlayerBtn)) then UI.Destroy (TargetPlayerBtn); end
	if (not UI.IsDestroyed (btnExecuteDeclare)) then UI.Destroy (btnExecuteDeclare); end
	if (not UI.IsDestroyed (btnDeclareWar)) then UI.Destroy (btnDeclareWar); end
	if (not UI.IsDestroyed (btnOfferPeace)) then UI.Destroy (btnOfferPeace); end
	textelem = nil;
	TargetPlayerBtn = nil;
	btnExecuteDeclare = nil;
	btnDeclareWar = nil;
	btnOfferPeace = nil;
end
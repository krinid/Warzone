local intNoTeamID = -1;

function Server_AdvanceTurn_End (game, addOrder)
end

function Server_AdvanceTurn_Start(game,addOrder)
end

--killed Commanders by players with Resurrection cards are detected & handled here (to set up to a player can play the Resurrection card & resurrect the Commander on the following turn)
function Server_AdvanceTurn_Order (game, order, result, skipThisOrder, addNewOrder)

	--process Team Elimination orders; these are submitted with separate orders to kick of the elimination instead of immediately when the attack happens so that the elim can be processed after the results of the attack are complete, notably so that
	--the ownership and contents of attacked territory can be resolved naturally by WZ w/o intervention/decision-making required by this mod in order to know which terrs to turn neutral
	--this is especially key to handle cases such as: multple Commanders being killed, territory is neutral or owned by a player whose Commander either isn't present or wasn't killed in the event, attackers Commander was killed but still captures the territory, etc
	if (order.proxyType == "GameOrderEvent") then
		local ModData = split (order.Message, "|");
		if (ModData [1] == "Team Commanders" and ModData [2] == "Elim team") then
			local intTeamToElim = tonumber (ModData [3]); --eliminate all members of this team
			local intPlayerID = tonumber (ModData [4]); --use this as the colour for the order to indicate the 'trigger' for the team death decree
			--elim team associated with owner of killed attacking Commander
			if (intTeamToElim ~= intNoTeamID) then
				skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage); --skip order, it will execute @ end of the turn in Server_AdvanceTurn_End
				eliminateTeam (game, addNewOrder, intTeamToElim, intPlayerID);
			end
		end
	end

	if (order.proxyType ~= "GameOrderAttackTransfer") then return; end --if not an Attack order, do nothing

	--don't do this 1st block -- it finds the 1st killed Commander on terr, then calls to elim the team of the player who owns the terr
	--this is bad/wrong b/c (A) there may be multiple Commanders on the terr and only the 1st one would be processed, (B) it's elim'ing the team that owns the terr not team associated with the Commander owner
	-- if (containsCommander (result.AttackingArmiesKilled.SpecialUnits) == true) then
	-- 	--attacker's Commander died in the attack, eliminate all players on same team as the attacker
	-- 	eliminateTeam (game, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, game.ServerGame.LatestTurnStanding), nil);
	-- end

	--loop through all killed SUs for both attackers and defenders, for each (there may be more than one), eliminate the team associated with the owners of each commander --> important: ignore owner of the terr, which may != owner of the Commander SU
	for _,SU in pairs (result.AttackingArmiesKilled.SpecialUnits) do
		if (SU.proxyType == "Commander") then
			--elim team associated with owner of the killed attacking Commander (in a new order so the territories reflect the result of this attack - this also permits the attack to be canceled by another mod and thus we shouldn't elim the team)
			addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Team Commanders|Elim team|" ..tostring (teamOfPlayer (game, SU.OwnerID, game.ServerGame.LatestTurnStanding)).. "|" ..tostring (SU.OwnerID)), true);
		end
	end
	for _,SU in pairs (result.DefendingArmiesKilled.SpecialUnits) do
		if (SU.proxyType == "Commander") then
			--elim team associated with owner of the killed attacking Commander (in a new order so the territories reflect the result of this attack - this also permits the attack to be canceled by another mod and thus we shouldn't elim the team)
			print ("KILLED COMM; FROM " ..order.From.."/" ..game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID.. ", TO " ..order.To.. "/" ..game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID);
			print ("  TEAM: " ..tostring (teamOfPlayer (game, SU.OwnerID, game.ServerGame.LatestTurnStanding)));
			print ("  PLAYER: " ..tostring (SU.OwnerID));
			addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Team Commanders|Elim team|" ..tostring (teamOfPlayer (game, SU.OwnerID, game.ServerGame.LatestTurnStanding)).. "|" ..tostring (SU.OwnerID)), true);
		end
	end

	-- if (containsCommander (result.DefendingArmiesKilled.SpecialUnits) == true) then
	-- 	--defender's Commander died in the attack, eliminate all players on same team as the defender
	-- 	-- print ("------");
	-- 	-- print (order.To);
	-- 	-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To]));
	-- 	-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID));
	-- 	-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID));
	-- 	-- print (tostring (teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, game.ServerGame.LatestTurnStanding)));
	-- 	eliminateTeam (game, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID, teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID, game.ServerGame.LatestTurnStanding), order.To);
	-- end
end

function split (strInputData, strSeparator)
	if (strInputData == nil) then return {}; end --if no input provided, do nothing & return
	if (strSeparator == nil) then strSeparator = "%s"; end --if no separate was specified, use %s which matches against any whitespace character (spaces, new lines, tabs, others)

	local arrSplitComponents = {};
	for strComponent in string.gmatch (strInputData, "([^"..strSeparator.."]+)") do
		table.insert (arrSplitComponents, strComponent);
	end
	return (arrSplitComponents);
end

--return the team a player is currently on; must use game.Game.PlayerTeam based on the current game standing to ensure it is the current team and not GamePlayer.Team which is the team the player was on @ start of game
function teamOfPlayer (game, playerID, standing)
	return (game.Game.PlayerTeam (playerID, standing));
end

function containsCommander (objArmies)
	for _,v in pairs (objArmies) do
		if v.proxyType == "Commander" then return true; end
	end
	return false;
end

--eliminate all players on team intTeamID by turning their terrs neutral; use colour of intPlayerID (the trigger for the team death decree) for the order
function eliminateTeam (game, addNewOrder, intTeamID, intPlayerID)
	--eliminate all players on team intTeamID; if the team ID is intNoTeamID (-1) then player isn't on a team, do nothing
	if (intTeamID == intNoTeamID) then
		--nothing to do, player is not on a team, just let the player die normally in the attack that is ongoing that triggered this function call
	else
		local playerList = {};
		local intPlayerCount = 0;
		for ID,player in pairs (game.ServerGame.Game.PlayingPlayers) do
			if (teamOfPlayer (game, ID, game.ServerGame.LatestTurnStanding) == intTeamID) then
				playerList [player.ID] = true;
				intPlayerCount = intPlayerCount + 1;
			end
		end
		local modifiedTerritories = {};
		local intTerrModCount = 0;

		for terrID,terr in pairs (game.ServerGame.LatestTurnStanding.Territories) do
			if (playerList [terr.OwnerPlayerID] == true) then
				local impactedTerritory = WL.TerritoryModification.Create (terrID);  --object used to manipulate state of the territory (make it neutral) & save back to addOrder
				impactedTerritory.SetOwnerOpt = WL.PlayerID.Neutral;
				intTerrModCount = intTerrModCount + 1;
				table.insert (modifiedTerritories, impactedTerritory);
			end
		end
		if (intPlayerCount > 0 and intTerrModCount > 0) then
			local strMsg = "Team Commanders - Commander of player '" ..game.ServerGame.Game.Players [intPlayerID].DisplayName (game.ServerGame.LatestTurnStanding, false).. "' has been killed, all players on team " ..tostring (numberToLetters (tonumber (intTeamID))).. " are eliminated";
			local event = WL.GameOrderEvent.Create (intPlayerID, strMsg, nil, modifiedTerritories); -- create Event object to send back to addOrder function parameter
			event.Icon = "Team Commanders - order icon";
			addNewOrder (event, false); --use false b/c this uses a trigger order (which is canceled so users don't see the trigger order in the order list) which was launched with 'true', so if the attack that resulted in a killed Commander was canceled, the trigger gets canceled, and thus this code never executes
		end
	end
end

--eliminate all players on team intTeamID by turning their terrs neutral
--exclude intExcludeTerrID which if specified is the target terr of an attack and should be excluded b/c the defender died, and thus the attacker now occupies that terr, so don't turn it neutral
function eliminateTeam_OLD (game, addNewOrder, playerID, intTeamID, intExcludeTerrID)
	--eliminate all players on team intTeamID; if the team ID is intNoTeamID (-1) then player isn't on a team, do nothing
	if (intTeamID == intNoTeamID) then
		--nothing to do, player is not on a team, just let the player die normally in the attack that is ongoing that triggered this function call
	else
		local playerList = {};
		local intPlayerCount = 0;
		for ID,player in pairs (game.ServerGame.Game.PlayingPlayers) do
			if (teamOfPlayer (game, ID, game.ServerGame.LatestTurnStanding) == intTeamID) then
				playerList [player.ID] = true;
				intPlayerCount = intPlayerCount + 1;
			end
		end
		local modifiedTerritories = {};
		local intTerrModCount = 0;

		for terrID,terr in pairs (game.ServerGame.LatestTurnStanding.Territories) do
			if (playerList [terr.OwnerPlayerID] == true and terrID ~= intExcludeTerrID) then
				local impactedTerritory = WL.TerritoryModification.Create (terrID);  --object used to manipulate state of the territory (make it neutral) & save back to addOrder
				impactedTerritory.SetOwnerOpt = WL.PlayerID.Neutral;
				intTerrModCount = intTerrModCount + 1;
				table.insert (modifiedTerritories, impactedTerritory);
			end
		end
		if (intPlayerCount > 0 and intTerrModCount > 0) then
			local strMsg = "Team Commanders - a Commander has been killed, all players on team " ..tostring (numberToLetters (tonumber (intTeamID))).. " are eliminated";
			local event = WL.GameOrderEvent.Create (playerID, strMsg, nil, modifiedTerritories); -- create Event object to send back to addOrder function parameter
			event.Icon = "Team Commanders - order icon";
			addNewOrder (event, true);
		end
	end
end

function numberToLetters (num)
    if (num == intNoTeamID) then return ("--"); end
	local strLetters = "";
    while (true) do
        local remainder = (num) % 26;
        strLetters = string.char (65 + remainder) .. strLetters;
        num = math.floor ((num) / 26) - 1;
        if (num < 0) then break; end
    end
    return (strLetters ~= "" and strLetters or nil);
end
local intNoTeamID = -1;

function Server_AdvanceTurn_End (game, addOrder)
end

function Server_AdvanceTurn_Start(game,addOrder)
end

--killed Commanders by players with Resurrection cards are detected & handled here (to set up to a player can play the Resurrection card & resurrect the Commander on the following turn)
function Server_AdvanceTurn_Order (game, order, result, skip, addNewOrder)
	if (order.proxyType ~= "GameOrderAttackTransfer") then return; end --if not an Attack order, do nothing

	if (containsCommander (result.AttackingArmiesKilled.SpecialUnits) == true) then
		--attacker's Commander died in the attack, eliminate all players on same team as the attacker
		eliminateTeam (game, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, game.ServerGame.LatestTurnStanding), nil);
	end
	if (containsCommander (result.DefendingArmiesKilled.SpecialUnits) == true) then
		--defender's Commander died in the attack, eliminate all players on same team as the defender
		-- print ("------");
		-- print (order.To);
		-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To]));
		-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID));
		-- print (tostring (game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID));
		-- print (tostring (teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.From].OwnerPlayerID, game.ServerGame.LatestTurnStanding)));
		eliminateTeam (game, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID, teamOfPlayer (game, game.ServerGame.LatestTurnStanding.Territories [order.To].OwnerPlayerID, game.ServerGame.LatestTurnStanding), order.To);
	end
end

--The team a player is on right now.  Note that GamePlayer.Team is only the team they started the game on, so we must ask the game with the latest standing since this mod changes teams mid-game.
function teamOfPlayer (game, playerID, standing)
	return game.Game.PlayerTeam (playerID, standing);
end

function containsCommander (objArmies)
	for _,v in pairs (objArmies) do
		if v.proxyType == "Commander" then return true; end
	end
	return false;
end

--eliminate all players on team intTeamID by turning their terrs neutral
--exclude intExcludeTerrID which if specified is the target terr of an attack and should be excluded b/c the defender died, and thus the attacker now occupies that terr, so don't turn it neutral
function eliminateTeam (game, addNewOrder, playerID, intTeamID, intExcludeTerrID)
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
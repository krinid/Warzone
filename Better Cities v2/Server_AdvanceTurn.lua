-- require ("Utilities")

function Server_AdvanceTurn_End (game, addNewOrder)
end

function Server_AdvanceTurn_Start (game, addNewOrder)
	--if Natural City Growth is enabled & this turn meets the frequency, execute a cycle of Natural City Growth
	if (Mod.Settings.CityGrowthActive == true and ((game.Game.NumberOfTurns + 1) % Mod.Settings.CityGrowthFrequency == 0)) then
		local standing = game.ServerGame.LatestTurnStanding;
		local NewOrders = {};
		local structure = {};
		local intCityID = WL.StructureType.City;

		--submit single order for all City Growth for all terrs on the map
		for terrID, territory in pairs (standing.Territories) do
			--structure[intCityID] will ==nil if no cities have been there yet; ==0 if there were cities but are gone now (bombed away, etc) -- both these cases should not trigger City Growth, Found New City must be played there first
			print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name, terrID, intCityID);
			print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name.. ": t.S~=nil " ..tostring (territory.Structures ~= nil)); --).. ", t.S[c]~=nil " ..tostring (territory.Structures [intCityID] ~= nil).. ", t.S[c]>0 " ..tostring (territory.Structures [intCityID] > 0));
			-- print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name.. ": t.S~=nil " ..tostring (territory.Structures ~= nil).. ", t.S[c]~=nil " ..tostring (territory.Structures [intCityID] ~= nil)); --.. ", t.S[c]>0 " ..tostring (territory.Structures [intCityID] > 0));
			-- print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name.. ": t.S~=nil " ..tostring (territory.Structures ~= nil).. ", t.S[c]~=nil " ..tostring (territory.Structures [intCityID] ~= nil).. ", t.S[c]>0 " ..tostring (territory.Structures [intCityID] > 0));
			if (territory.Structures ~= nil and territory.Structures [intCityID] ~= nil and territory.Structures [intCityID] > 0) then
				local terrMod = WL.TerritoryModification.Create (terrID);
				-- local intNumNewCities = math.min (Mod.Settings.CityGrowthQuantity, Mod.Settings.CityGrowthCap - Mod.Settings.CityGrowthQuantity - territory.Structures[intCityID]);
				local intNumNewCities = math.max (0, math.min (Mod.Settings.CityGrowthQuantity, Mod.Settings.CityGrowthCap - (territory.Structures[intCityID])));
				print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name.. ": Growth curr qty " ..territory.Structures[intCityID]..", new qty " ..intNumNewCities..", increment " ..Mod.Settings.CityGrowthQuantity.. ", max " ..Mod.Settings.CityGrowthCap);
				print ("[CITY GROWTH] " ..game.Map.Territories [terrID].Name.. ": max t.S~=nil " ..tostring (territory.Structures ~= nil)); --).. ", t.S[c]~=nil " ..tostring (territory.Structures [intCityID] ~= nil).. ", t.S[c]>0 " ..tostring (territory.Structures [intCityID] > 0));
				if (intNumNewCities > 0) then
					structure[intCityID] = intNumNewCities;
					terrMod.AddStructuresOpt = structure;
					table.insert (NewOrders, terrMod);
				end
			end
		end
		local event = WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Cities have grown naturally", nil, NewOrders);
		event.Icon = "Better Cities v2 order icon";
		addNewOrder (event);
		--Better Cities v2 Develop Existing City.png, Better Cities v2 Found New City.png, Better Cities v2 order icon.png
	end
end

function Server_AdvanceTurn_Order (game, order, result, skipThisOrder, addNewOrder)
	local intCityID = WL.StructureType.City;
	if (order.proxyType == "GameOrderDeploy") then
		local terrStructures = game.ServerGame.LatestTurnStanding.Territories[order.DeployOn].Structures;

		--if city is already destroyed (0) or is not present (nil), return or skip according to Mod.Settings
		if (terrStructures == nil or terrStructures [WL.StructureType.City] == 0 or terrStructures [WL.StructureType.City] == nil) then
			--if 'Can only deploy in cities' is enabled and this isn't deploying to a city, skip the order
			if (Mod.Settings.CityDeployOnly) then skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage); end
			--&&& add error message order here
			return
		-- else

		-- 	if (terrStructures [WL.StructureType.City] == 0 or terrStructures [WL.StructureType.City] == nil) then
		-- 		if (Mod.Settings.CityDeployOnly) then skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage); end
		-- 		return
		-- 	end
		end

		--handle case for restricting deployments to Cities, doubling the armies & reducing city quantity by 1
		if (Mod.Settings.CityDeploymentBonusActive == true) then
			local terrMod = WL.TerritoryModification.Create (order.DeployOn)

			--Apply bonus army multiplier and reduce structure/cities by amount specified by host (default is 1)
			local structure = {}
			local intBonusArmies = order.NumArmies * Mod.Settings.CityDeploymentBonusPercent/100; --Add the bonus armies for deploying on a city (host configurable value, default is multiple of 2.0)
			structure[intCityID] = -Mod.Settings.CityDeploymentBonusNumCitiesReduced; --reduce Cities by appropriate count
			terrMod.AddStructuresOpt = structure;
			terrMod.AddArmies = intBonusArmies; --add bonus armies

			local event = WL.GameOrderEvent.Create (order.PlayerID, "Deploy " ..intBonusArmies.. " bonus armies on " ..game.Map.Territories[order.DeployOn].Name.. " using city resources", {}, {terrMod});
			event.Icon = "Better Cities v2 order icon";
			addNewOrder(event);
		end

	--add defensive bonus if City Walls are enabled and the terr being attacked has Cities
	elseif (order.proxyType == "GameOrderAttackTransfer" and Mod.Settings.CityWallsActive == true) then
		if (result.IsAttack) then
			local terr = game.ServerGame.LatestTurnStanding.Territories[order.To];
			if (terr.Structures ~= nil and terr.Structures[WL.StructureType.City] ~= nil and terr.Structures[WL.StructureType.City] > 0) then
				local intCityWallsDefensiveBonus = terr.Structures[WL.StructureType.City] * (Mod.Settings.CityWallsPower/100);
				local intBonusAttackersKilled = math.floor (terr.NumArmies.DefensePower * game.Settings.DefenseKillRate * intCityWallsDefensiveBonus + 0.5);
				local intAttackersKilled = result.AttackingArmiesKilled.NumArmies + intBonusAttackersKilled;

				--&&& do a proper manual attack here for the new defense damage, include damage to SUs
				intAttackersKilled = math.ceil (math.min (math.max (0, intAttackersKilled), result.ActualArmies.NumArmies)); --min 0 (don't go to negative armies), max up to # armies attacking, round up
				-- print ("[CITY WALLS] bonus damage " ..intBonusAttackersKilled.. "[" ..game.Map.Territories [order.To].Name.. "]");

				--write to GameOrderResult to change # of attackers that died in the attack
				local NewAttackingArmiesKilled = WL.Armies.Create (intAttackersKilled, {});
				result.AttackingArmiesKilled = NewAttackingArmiesKilled;
				local msg = "City walls providing " .. tostring (intCityWallsDefensiveBonus*100) .. "% defense bonus (" ..intBonusAttackersKilled.. " extra armies killed)";
				local event = WL.GameOrderEvent.Create (game.ServerGame.LatestTurnStanding.Territories[order.To].OwnerPlayerID, msg, {order.PlayerID})
				event.Icon = "Better Cities v2 order icon";
				addNewOrder (event);
			end
		end

	--Bomb cards reduce cities by a defined quantity
	elseif (order.proxyType == "GameOrderPlayCardBomb" and Mod.Settings.BombCardReducesCitiesActive == true) then
		local terrStructures = game.ServerGame.LatestTurnStanding.Territories[order.TargetTerritoryID].Structures;
		if not (terrStructures == nil) then
			--if city is already destroyed, or there are no city structures: return
			if (terrStructures[WL.StructureType.City] == 0 or terrStructures[WL.StructureType.City] == nil) then return; end

			local structure = {};
			structure[intCityID] = game.ServerGame.LatestTurnStanding.Territories[order.TargetTerritoryID].Structures[WL.StructureType.City] - Mod.Settings.BombcardPower;
			local msg = "City was bombed on " ..game.Map.Territories [order.TargetTerritoryID].Name;

			if (structure[intCityID] < 1) then
				--We can't set to nil, so we set to zero
				structure[intCityID] = 0;
				msg = "City on " ..game.Map.Territories [order.TargetTerritoryID].Name.. " has been entirely destroyed";
			end

			local terrMod = WL.TerritoryModification.Create (order.TargetTerritoryID);
			terrMod.SetStructuresOpt = structure;
			local event = WL.GameOrderEvent.Create (order.PlayerID, msg, {}, {terrMod});
			event.TerritoryAnnotationsOpt = {[order.TargetTerritoryID] = WL.TerritoryAnnotation.Create ("City Bomb", 8, 0)}; --use Black for City Bombing
    		event.JumpToActionSpotOpt = createJumpToLocationObject (game, order.TargetTerritoryID);

			--add orders to reduce City count & negate the natural Bomb card effort of reducing armies b/c City Walls protect the terr
			addNewOrder (event); --add the order for reducing City count
			addNewOrder (WL.GameOrderDiscard.Create (order.PlayerID, order.CardInstanceID)) --discard the Bomb Card since we're skipping the Bomb Card play order (b/c City Walls protect the terr)
			skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage) --skip the Bomb Card order to avoid reducing 50% of the armies
		end

	--check for plays of Found New City card or Develop Existing City Card
	elseif (order.proxyType == 'GameOrderPlayCardCustom') then
		local modDataContent = split (order.ModData, "|");
		local strModName = modDataContent[1]; --1st component of ModData up to "|" is the card name
		local strCardTypeBeingPlayed = modDataContent[2]; --1st component of ModData up to "|" is the card name
		local cardOrderContentDetails = modDataContent[3]; --2nd component of ModData after "|" is the territory ID or player ID depending on the card type
		-- for ref: playCard (strFoundCityMessage, "Better Cities v2|Found City|" .. TargetTerritoryID, intTurnPhase, territoryAnnotation, jumpToActionSpotOpt);
		local intTerrID = tonumber (cardOrderContentDetails);
		print ("[BETTER CITIES] mod " ..strModName..", card " ..strCardTypeBeingPlayed..", data " ..tostring (cardOrderContentDetails));

		if (strModName == "Better Cities v2" and strCardTypeBeingPlayed == "Found City") then
			--Found New City card played
			print ("[BETTER CITIES] Found City on " ..tostring (game.Map.Territories [intTerrID].Name));

			--confirm terr is owned by the player playing the card still owns the terr
			if (game.ServerGame.LatestTurnStanding.Territories [intTerrID].OwnerPlayerID ~= order.PlayerID) then
				addNewOrder (WL.GameOrderEvent.Create (order.PlayerID, "Failed to found a city on " ..tostring (game.Map.Territories [intTerrID].Name).. " [no longer owns the territory]"));
				skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage);
			elseif (game.ServerGame.LatestTurnStanding.Territories [intTerrID].Structures ~= nil and game.ServerGame.LatestTurnStanding.Territories [intTerrID].Structures [WL.StructureType.City] > 0) then
				--confirm terr doesn't have any cities already; can only Found a City on a terr with no cities yet; use Develop City on terrs that already have cities
				addNewOrder (WL.GameOrderEvent.Create (order.PlayerID, "Failed to found a city on " ..tostring (game.Map.Territories [intTerrID].Name).. " [territory already has cities]"));
				skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage);
			else
				local structure = {}
				structure [intCityID] = Mod.Settings.FoundCityCardPower;
				local msg = "City has been founded on " ..tostring (game.Map.Territories [intTerrID].Name);
				local terrMod = WL.TerritoryModification.Create (intTerrID);
				terrMod.AddStructuresOpt = structure;
				local event = WL.GameOrderEvent.Create (order.PlayerID, msg, {}, {terrMod});
				event.Icon = "Better Cities v2 Found New City";
				addNewOrder (event);
				--Better Cities v2 Develop Existing City.png, Better Cities v2 Found New City.png, Better Cities v2 order icon.png
			end

		elseif (strModName == "Better Cities v2" and strCardTypeBeingPlayed == "Develop City") then
			--Develop Existing City card played
			print ("[BETTER CITIES] Develop City on " ..tostring (game.Map.Territories [intTerrID].Name).. " (" ..tostring (Mod.Settings.DevelopExistingCityPower).. " cities)");
			local terrStructures = game.ServerGame.LatestTurnStanding.Territories[intTerrID].Structures;

			--check if the target terr has any cities on it; if not, can't Develop a city there
			if (terrStructures == nil or terrStructures[intCityID] == nil or terrStructures[intCityID] == 0) then
				--terr has no cities; either no structures at all, structures defined but no cities, or structures and cities defined but city count of 0 -- can't Develop a city unless there is 1+ cities on it
				-- addNewOrder (WL.GameOrderEvent.Create (order.PlayerID, game.Game.Players [order.PlayerID].DisplayName (nil, false) .. " failed to develop a city on " ..tostring (game.Map.Territories [intTerrID].Name).. " [territory has no cities]"));
				addNewOrder (WL.GameOrderEvent.Create (order.PlayerID, "Failed to develop a city on " ..tostring (game.Map.Territories [intTerrID].Name).. " [territory has no cities]"));
				skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage);
			else
				--there are cities on the target terr, now check if the terr still belongs to the player that played the card
				if (game.ServerGame.LatestTurnStanding.Territories[intTerrID].OwnerPlayerID ~= order.PlayerID) then
					addNewOrder (WL.GameOrderEvent.Create (order.PlayerID, "Failed to develop a city on " ..tostring (game.Map.Territories [intTerrID].Name).. " [no longer owns the territory]"));
					skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage);
				else
					local structures = {};
					-- local intCityIncrease = math.min (Mod.Settings., terrStructures [intCityID] or 0 + Mod.Settings.DevelopExistingCityPower);
					structures [intCityID] = Mod.Settings.DevelopCityCardPower;
					local msg = "Develop Existing City on " ..tostring (game.Map.Territories [intTerrID].Name.. " (" ..tostring (Mod.Settings.DevelopExistingCityPower).. " cities)");
					local terrMod = WL.TerritoryModification.Create (intTerrID)
					terrMod.AddStructuresOpt = structures;
					local event = WL.GameOrderEvent.Create (order.PlayerID, msg, {}, {terrMod});
					event.Icon = "Better Cities v2 Develop Existing City";
					addNewOrder (event);
					--Better Cities v2 Develop Existing City.png, Better Cities v2 Found New City.png, Better Cities v2 order icon.png
				end
			end
		end
	end
end

function createJumpToLocationObject (game, targetTerritoryID)
	if (game.Map.Territories[targetTerritoryID] == nil) then return WL.RectangleVM.Create (1,1,1,1); end --territory ID does not exist for this game/template/map, so just use 1,1,1,1 (should be on every map)
	return (WL.RectangleVM.Create(
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY,
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY));
end

function split(str, pat)
	local t = {} -- NOTE: use {n = 0} in Lua-5.0
	local fpat = "(.-)" .. pat
	local last_end = 1
	local s,
		e,
		cap = str:find(fpat, 1)
	while s do
		if s ~= 1 or cap ~= "" then
			table.insert(t, cap)
		end
		last_end = e + 1
		s,
			e,
			cap = str:find(fpat, last_end)
	end
	if last_end <= #str then
		cap = str:sub(last_end)
		table.insert(t, cap)
	end
	return t
end
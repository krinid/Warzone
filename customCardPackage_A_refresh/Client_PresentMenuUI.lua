require ("utilities");
require ("DataConverter");

--used only for testing purposes, this menu has no in-game functional purpose at this point in time
function Client_PresentMenuUI (rootParent, setMaxSize, setScrollable, game, close)
	--be vigilant of referencing clientGame.Us when it ==nil for spectators, b/c they CAN initiate this function
	Game = game; --global variable to use in other functions in this code 

	if game == nil then print('ClientGame is nil'); end
	if game.LatestStanding == nil then print('ClientGame.LatestStanding is nil'); end
	if game.LatestStanding.Cards == nil then print('ClientGame.LatestStanding.Cards is nil'); end
	if game.Us == nil then print('ClientGame.Us is nil'); end
	if game.Settings == nil then print('ClientGame.Settings is nil'); end
	if game.Settings.Cards == nil then print('ClientGame.Settings.Cards is nil'); end

	create_UnitInspectorMenu ();

	local boolDebugMode_Override = false; --set to true if some criteria meets (eg: for a specific game ID, etc); particularly required when debug user isn't a player in the game he's trying to debug

	--UI.Alert (tostring (game.Game.ID));
	if (game.Game.ID == 41405064) then  --ModTourney stef vs Coug game
		--let this proceed, don't quit
		boolDebugMode_Override = true;
	elseif (game.Us == nil) then close (); return; 	--if not a valid local player, do nothing more, just exit
	end

	--cancel out of here if not a debug user; but this doesn't allow for a debug user who isn't a player in the game
	if (game.Us.ID ~= 1058239) then close (); return; end --if not a valid debug user, close debug window, do nothing more, just exit

	setMaxSize(600, 600);
	if (Mod.PublicGameData.Debug == nil) then game.SendGameCustomMessage ("[initializing debug info on server]", {action="initializedebug"}, function() end); end --last param is callback function which gets called by Server_GameCustomMessage and sends it a table of data; don't need any processing here, so it's an empty (throwaway) anonymous function
	--game.SendGameCustomMessage ("[initializing debug info on server]", {action="initializedebug"}, function() end); --last param is callback function which gets called by Server_GameCustomMessage and sends it a table of data; don't need any processing here, so it's an empty (throwaway) anonymous function	

	--displayDebugInfoFromServer (game); --display (in Mod Log output window) debug info stored by server hooks

	MenuWindow = rootParent;
	local debugPanel = UI.CreateVerticalLayoutGroup (MenuWindow);
	TopLabel = UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("[Testing/Debug information only]\n\n");

	--%% debug for Gnome here
	-- function purchaseCard (game, cardRecord, intActualCardPrice)
	-- 	print ("buy "..cardRecord.ID,cardRecord.Name,cardRecord.Price);
	-- 	local strMessage = "Buy "..cardRecord.Name.." Card";
	-- 	local strPayload = "Buy Cards|"..cardRecord.ID .."|"..intActualCardPrice; --include card price here to compare in AdvanceTurn_Order, and if price paid != card price, client side tampering has occurred (or price changed via mod update after client submitted an order [oopsie])
	-- 	print (strMessage);
	-- 	print (strPayload);
	-- 	print ("custom order==" ..game.Us.ID.. ", " ..strMessage.. ", "..strPayload.. ", resource==" ..WL.ResourceType.Gold.. ", base price==" ..cardRecord.Price.. ", actual price=="..intActualCardPrice);
	-- 	local order = WL.GameOrderCustom.Create (game.Us.ID, strMessage, strPayload, {[WL.ResourceType.Gold] = intActualCardPrice});

	-- 	local orders = game.Orders;
	-- 	if (game.Us.HasCommittedOrders == true) then
	-- 		UI.Alert ("You must uncommit first");
	-- 		return;
	-- 	else
	-- 		table.insert(orders, order);
	-- 		game.Orders = orders;
	-- 	end
	-- end
	
	if (Mod.PublicGameData.Debug ~= nil and (boolDebugMode_Override == true or game.Settings.SinglePlayer == true or game.Us.ID == Mod.PublicGameData.Debug.DebugUser or game.Us.ID == 1058239)) then
		--put debug panel here
		debugButton = UI.CreateButton (debugPanel).SetText ("Debug mode active: "..tostring (Mod.PublicGameData.Debug.DebugMode)).SetOnClick (debugModeButtonClick);
		debugButtonShowContent = UI.CreateButton (debugPanel).SetText ("Show debug content [counter @ " ..tostring(Mod.PublicGameData.Debug.OutputDataCounter).. "]").SetOnClick (function () create_DebugWindow (); displayDebugInfoFromServer (game); end); --display (in Mod Log output window) debug info stored by server hooks
		debugButtonTrimContent = UI.CreateButton (debugPanel).SetText ("Trim debug content [last trim @ " ..tostring(Mod.PublicGameData.Debug.OutputDataLastRead).. "]").SetOnClick (function () game.SendGameCustomMessage ("[getting debug info from server]", {action="trimdebugdata", lastReadKey=Mod.PublicGameData.Debug.OutputDataCounter}, function () end); end); --last param is callback function which gets called by Server_GameCustomMessage and sends it a table of data; don't need any processing here, so it's an empty (throwaway) anonymous function
		buttonNukeTesting = UI.CreateButton (debugPanel).SetText ("Add Nuke Invoke order").SetOnClick (Nuke_invoke_Test);
		-- UI.CreateButton (debugPanel).SetText ("Test RNG + NewGUID() fake");
		UI.CreateButton (debugPanel).SetText ("Test RNG + NewGUID()").SetOnClick (function () UI.Alert ("RNG test: "..tostring (math.random(1,1000000000)).."\nNewGUID() test: "..tostring (NewGuid()).."\nUUID() test: " ..tostring (uuid())); end);
		buttonMapFindOverlappingBonuses = UI.CreateButton (debugPanel).SetText ("Find map overlapping bonuses").SetOnClick (findMapOverlappingBonuses);
		buttonAnalyzePicks = UI.CreateButton (debugPanel).SetText ("Analyze Picks - find efficient picks").SetOnClick (analyzeEfficientBonuses);
	end

	local incompatibleMods_gameIDlist = {40891958, 40901887}; --list of game IDs using incopmatible mods
	local incompatibleMods_gameIDmap = {};
	for _, gameID in ipairs(incompatibleMods_gameIDlist) do incompatibleMods_gameIDmap[gameID] = true; end
	local boolForceManualMoveMode = (incompatibleMods_gameIDmap[game.Game.ID] == true); --force manual move mode if gameID is not in list
	--UI.CreateLabel (MenuWindow).SetText ("GameID '"..game.Game.ID.."' uses incompatible mods/force manual mode: "..tostring (boolForceManualMoveMode));
	--UI.CreateLabel (MenuWindow).SetText ("GameID '"..game.Game.ID.."' uses incompatible mods/force manual mode: "..tostring (boolForceManualMoveMode));
	TopLabel.SetText(TopLabel.GetText().."GameID '"..game.Game.ID.."' uses incompatible mods/force manual mode: "..tostring (boolForceManualMoveMode).."\n\n");
	--return;

	TopLabel.SetText (TopLabel.GetText() .. ("Active Modules: "));
	local moduleCount = 0;
	if (Mod.Settings.ActiveModules ~= nil) then
		for k,v in pairs (Mod.Settings.ActiveModules) do
			moduleCount = moduleCount + 1;
			if (moduleCount > 1) then TopLabel.SetText (TopLabel.GetText() ..", "); end
			TopLabel.SetText (TopLabel.GetText() ..k);
		end
	else
		TopLabel.SetText (TopLabel.GetText() .."[old template - ActiveModules not present]");
	end

	print ("LOCAL CLIENT ORDERS SO FAR:");
	for k,gameOrder in pairs (game.Orders) do
		print (k..", "..gameOrder.proxyType);
		if (gameOrder.proxyType == "GameOrderAttackTransfer") then
			print ("[ATTACK/TRANSFER] player "..gameOrder.PlayerID..", FROM "..gameOrder.From..", TO "..gameOrder.To..", AttackTransfer "..tostring (gameOrder.AttackTransfer)..", ByPercent "..tostring(gameOrder.ByPercent).. ", #armies"..gameOrder.NumArmies.NumArmies..", #SUs "..#gameOrder.NumArmies.SpecialUnits..", AttackTeammates "..tostring (gameOrder.AttackTeammates));
		end
	end

	--debugging test criteria; for games where Mod.Settings.ActiveModules is properly defined, this should print JUMBO, then PUCHI, then JUMBO, and none cause an error/halt execution
	-- if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Pestilence == true) then print ("jumbo"); else print ("puchi"); end --if Pestilence isn't active for this mod, do nothing, just return
	-- if (Mod.Settings.ERROROUT ~= nil and Mod.Settings.ERROROUT.ERROROUT2 == true) then print ("jumbo"); else print ("puchi"); end --if Pestilence isn't active for this mod, do nothing, just return
	-- if (Mod.Settings.ERROROUT == nil or Mod.Settings.ERROROUT.ERROROUT2 == true) then print ("jumbo"); else print ("puchi"); end --if Pestilence isn't active for this mod, do nothing, just return

	TopLabel.SetText (TopLabel.GetText() .. ("\n\nServer time: "..game.Game.ServerTime));
	if (game.Us~=nil) then --a player in the game
		TopLabel.SetText (TopLabel.GetText() .. "\n\nClient player "..game.Us.ID .."/"..toPlayerName (game.Us.ID, game)..", State: "..tostring(game.Game.Players[game.Us.ID].State).."/"..tostring(WLplayerStates ()[game.Game.Players[game.Us.ID].State]).. ", IsActive: "..tostring(game.Game.Players[game.Us.ID].State == WL.GamePlayerState.Playing).. ", IsHost: "..tostring(game.Us.ID == game.Settings.StartedBy));
	else
		--client local player is a Spectator, don't reference game.Us which ==nil
		TopLabel.SetText (TopLabel.GetText() .. "\n\nClient player is Spectator");
	end

	TopLabel.SetText (TopLabel.GetText() .. ("\n\nGame host: "..game.Settings.StartedBy.."/".. toPlayerName(game.Settings.StartedBy, game)));

	TopLabel.SetText (TopLabel.GetText() .. ("\n\nPlayers in the game:"));
	for k,v in pairs (game.Game.Players) do
		local strPlayerIsHost = "";
		if (k == game.Settings.StartedBy) then strPlayerIsHost = " [HOST]"; end
		TopLabel.SetText (TopLabel.GetText() .. "\nPlayer "..k .."/"..toPlayerName (k, game)..", State: "..tostring(v.State).."/"..tostring(WLplayerStates ()[v.State]).. ", IsActive: "..tostring(game.Game.Players[k].State == WL.GamePlayerState.Playing).. ", IsAI: " ..tostring (game.Game.Players[k].IsAI).. ", IsAIorHumanTurnedIntoAI: " ..tostring (game.Game.Players[k].IsAIOrHumanTurnedIntoAI).. strPlayerIsHost);
	end

	--this shows all Global Functions! wow
	--[[for i, v in pairs(_G) do
		print(i, v);
	end]]

	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Phantom == true) then
		local intFogModPriority = tonumber (Mod.Settings.PhantomFogModPriority or 8000);
		UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("Phantom Fog Level: " .. Mod.Settings.PhantomFogLevel .. "/" .. WL.StandingFogLevel.ToString (Mod.Settings.PhantomFogLevel));
		UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("Phantom FogMod Priority: " .. tostring (intFogModPriority));
		if (intFogModPriority >= 9000) then --this causes territory owner to become unable to see own units on the territory
			UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("  (territory owners cannot see own units; if game is not Commerce, impacted playes will be unable to submit turn and will boot)");
		elseif (intFogModPriority >= 6000) then
			UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("  (Phantom fog will override visibility provided by Special Units, or by Spy, Reconnaissance or Surveillance cards)");
		elseif (intFogModPriority >= 3000) then
			UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("  (Phantom fog will override visibility provided by Spy, Reconnaissance or Surveillance cards, but not visibility provided by Special Units)");
		else
			UI.CreateLabel (MenuWindow).SetFlexibleWidth(1).SetText ("  (Phantom fog will not override visibility provided by Spy, Reconnaissance or Surveillance cards, nor that provided by Special Units)");
		end

		showFogModData ();
	end

	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.CardBlock == true) then showCardBlockData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Isolation == true) then showIsolationData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Quicksand == true) then showQuicksandData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Tornado == true) then showTornadoData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Earthquake == true) then showEarthquakeData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Pestilence == true) then showPestilenceData (); end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.ForestFire == true) then showWildfireData (); end
	--showNeutralizeData (); --can't do this b/c NeutralizeData is in PrivateGameData --> can't view in Client hook

	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Shield == true) then
		Game.SendGameCustomMessage ("[getting shield data]", {action="shielddata"}, function (shieldData) UI.CreateLabel (MenuWindow).SetText ("\nShield data:\n"..shieldData[1]); end);
	end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Monolith == true) then
		Game.SendGameCustomMessage ("[getting monolith data]", {action="monolithdata"}, function (monolithData) UI.CreateLabel (MenuWindow).SetText ("\nMonolith data:\n"..monolithData[1]); end);
	end
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Monolith == true) then
		Game.SendGameCustomMessage ("[getting SU data]", {action="SUdata"}, function (SUData) UI.CreateLabel (MenuWindow).SetText ("\nSU data:\n"..SUData[1]); end);
	end

	showDefinedCards (game);

	-- print ("DIPLO k 1 " .. tostring (arePlayersInDiplo (game.LatestStanding.ActiveCards, 1058239, 1)));
	-- print ("DIPLO 1 k " .. tostring (arePlayersInDiplo (game.LatestStanding.ActiveCards, 1, 1058239)));
	-- print ("DIPLO 2 1 " .. tostring (arePlayersInDiplo (game.LatestStanding.ActiveCards, 2, 1)));
	-- print ("DIPLO 2 3 " .. tostring (arePlayersInDiplo (game.LatestStanding.ActiveCards, 2, 3)));
end

--------------------------------------------------
-- core entry point
--------------------------------------------------

function analyzeEfficientBonuses ()
	Game.CreateDialog (bonusEfficiencyPanel);
end


--------------------------------------------------
-- dialog panel
--------------------------------------------------

local bonusContentPanel;
local bonusActiveBonuses;
local bonusGame;
local bonusRootParent;
local bonusMaxResults = 100;

function bonusEfficiencyPanel (rootParent, setMaxSize, setScrollable, game, close)
    setMaxSize (800, 600);
    setScrollable (true);

    bonusGame = game;
    bonusRootParent = rootParent;

    local activeBonuses = getEffectiveBonuses (game);
    sortBonusesByEfficiency (activeBonuses);
    bonusActiveBonuses = activeBonuses;

    -- title
    UI.CreateLabel (rootParent).SetText ("Bonus Efficiency Ranking").SetColor (getColourCode ("main heading"));

    -- header row (label + NIF on same line)
    local headerRow = UI.CreateHorizontalLayoutGroup (rootParent);
    UI.CreateLabel (headerRow).SetText ("# results to display");
    UI.CreateNumberInputField (headerRow).SetSliderMinValue (1).SetSliderMaxValue (50).SetValue (bonusMaxResults).SetWholeNumbers (true).SetInteractable (true).SetOnValueChanged (bonusEfficiencySliderChanged);

    -- content panel (only this gets destroyed/rebuilt)
    bonusContentPanel = UI.CreateVerticalLayoutGroup (rootParent);

    -- initial population
    populateBonusEfficiencyContent (game, bonusContentPanel, activeBonuses, bonusMaxResults);
end

--------------------------------------------------
-- slider change handler
--------------------------------------------------

function bonusEfficiencySliderChanged (value)
	bonusMaxResults = value;

	if (bonusContentPanel ~= nil) then
		UI.Destroy (bonusContentPanel);
	end;

	bonusContentPanel = UI.CreateVerticalLayoutGroup (bonusRootParent);
	populateBonusEfficiencyContent (bonusGame, bonusContentPanel, bonusActiveBonuses, bonusMaxResults);
end


--------------------------------------------------
-- content population
--------------------------------------------------
function populateBonusEfficiencyContent (game, contentPanel, activeBonuses, maxResults)
    local bonuses = game.Map.Bonuses;
    local territories = game.Map.Territories;

    local count = 0;

    -- approximate max width of dialog content area
    local maxWidth = 90;    -- heuristic: ~90 chars fits well in 800px WZ dialog

    for _, b in ipairs (activeBonuses) do
        count = count + 1;
        if (count > maxResults) then
            break;
        end;

        -- bonus button (yellow)
        local bonusText = b.name .. "  |  Value=" .. b.income .. "  Terrs=" .. b.terrCount .. "  Eff=" .. string.format ("%.4f", b.efficiency);
        UI.CreateButton (contentPanel)
            .SetText (bonusText)
            .SetColor (getColourCode ("subheading"))
            .SetOnClick (function() highlightBonus (game, b); end);

        -- territory buttons arranged in wrapped rows
        local currentRow = UI.CreateHorizontalLayoutGroup (contentPanel);
        UI.CreateLabel (currentRow).SetText ("\t\t");   -- indent

        local currentWidth = 0;

        for _, terrID in ipairs (b.territories) do
            local terrName = territories[terrID].Name;

            -- estimate width of this button
            local estWidth = string.len (terrName) + 4; -- padding heuristic

            -- wrap to next row if needed
            if (currentWidth + estWidth > maxWidth) then
                currentRow = UI.CreateHorizontalLayoutGroup (contentPanel);
                UI.CreateLabel (currentRow).SetText ("\t\t");
                currentWidth = 0;
            end;

            -- cyan territory button
            UI.CreateButton (currentRow)
                .SetText (terrName)
                .SetColor (getColourCode ("minor heading"))
                .SetOnClick (function()
                    local terrList = {};
                    table.insert (terrList, terrID);

                    local terr = territories[terrID];
                    game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);

                    game.HighlightTerritories (terrList);
                end);

            currentWidth = currentWidth + estWidth;
        end;

        UI.CreateLabel (contentPanel).SetText ("");
    end;
end

function populateBonusEfficiencyContent_OLD (game, contentPanel, activeBonuses, maxResults)
	local bonuses = game.Map.Bonuses;
	local territories = game.Map.Territories;

	local count = 0;

	for _, b in ipairs (activeBonuses) do
		count = count + 1;
		if (count > maxResults) then
			break;
		end;

		local bonusText = "Bonus " .. b.id .. " (" .. b.name .. ")  |  Value=" .. b.income .. "  Terrs=" .. b.terrCount .. "  Eff=" .. string.format ("%.4f", b.efficiency);
		UI.CreateButton (contentPanel)
			.SetText (bonusText)
			.SetOnClick (function() highlightBonus (game, b); end);

		for _, terrID in ipairs (b.territories) do
			local terrName = territories[terrID].Name;
			UI.CreateButton (contentPanel)
				.SetText ("Terr " .. terrID .. " (" .. terrName .. ")")
				.SetOnClick (function() highlightSingleTerritory (game, terrID); end);
		end;

		UI.CreateLabel (contentPanel).SetText ("");
	end;
end


--------------------------------------------------
-- efficiency calculation
--------------------------------------------------

function getEffectiveBonuses (game)
	local bonuses = game.Map.Bonuses;
	local overridden = game.Settings.OverriddenBonuses;

	local active = {};

	for bonusID, bonus in pairs (bonuses) do
		local income = bonus.Amount;
		if (overridden[bonusID] ~= nil) then
			income = overridden[bonusID];
		end;

		if (income ~= 0) then
			local terrCount = #bonus.Territories;
			local efficiency = income / terrCount;

			active[#active + 1] = {
				id = bonusID;
				name = bonus.Name;
				income = income;
				terrCount = terrCount;
				efficiency = efficiency;
				territories = bonus.Territories;
			};
		end;
	end;

	return active;
end


function sortBonusesByEfficiency (activeBonuses)
	table.sort (activeBonuses, function (a, b)
		return a.efficiency > b.efficiency;
	end);
end


--------------------------------------------------
-- text output
--------------------------------------------------

function printBonusEfficiency (game, activeBonuses)
	local territories = game.Map.Territories;

	print ("=== Bonus Efficiency Ranking ===");

	for _, b in ipairs (activeBonuses) do
		print ("Bonus " .. b.id .. " (" .. b.name .. ")");
		print ("  Value: " .. b.income);
		print ("  Territories: " .. b.terrCount);
		print ("  Efficiency: " .. string.format ("%.4f", b.efficiency));
		print ("  Territory List:");

		for _, terrID in ipairs (b.territories) do
			local terrName = territories[terrID].Name;
			print ("    Terr " .. terrID .. " (" .. terrName .. ")");
		end;

		print ("");
	end;
end


--------------------------------------------------
-- highlighting helpers
--------------------------------------------------

function highlightBonus (game, bonus)
	local territories = game.Map.Territories;
	local terrList = {};

	for _, terrID in ipairs (bonus.territories) do
		table.insert (terrList, terrID);

		local terr = territories[terrID];
		game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);
	end;

	game.HighlightTerritories (terrList);
end


function highlightSingleTerritory (game, terrID)
	local territories = game.Map.Territories;
	local terrList = {};

	table.insert (terrList, terrID);

	local terr = territories[terrID];
	game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);

	game.HighlightTerritories (terrList);
end


function highlightTopTerritories (game, activeBonuses)
	local territories = game.Map.Territories;
	local terrList = {};
	local highlighted = 0;
	local maxHighlight = 100;

	for _, b in ipairs (activeBonuses) do
		for _, terrID in ipairs (b.territories) do
			if (terrList[terrID] == nil) then
				table.insert (terrList, terrID);

				local terr = territories[terrID];
				game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);

				highlighted = highlighted + 1;
				if (highlighted >= maxHighlight) then
					game.HighlightTerritories (terrList);
					return;
				end;
			end;
		end;
	end;

	game.HighlightTerritories (terrList);
end

-- function analyzeEfficientBonuses ()
--     local activeBonuses = getEffectiveBonuses (Game)
--     sortBonusesByEfficiency (activeBonuses)
--     printBonusEfficiency (Game, activeBonuses)
--     highlightTopTerritories (Game, activeBonuses)
-- end

-- function highlightTopTerritories (game, activeBonuses)
--     local territories = game.Map.Territories
--     local terrList = {}
--     local highlighted = 0
--     local maxHighlight = 100

--     for _, b in ipairs (activeBonuses) do
--         for _, terrID in ipairs (b.territories) do

--             -- Add to hash table
--             -- terrList[terrID] = true
-- 			table.insert (terrList, terrID);

--             -- Create locator circle
--             local terr = territories[terrID]
--             game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY)

--             highlighted = highlighted + 1
--             if highlighted >= maxHighlight then
--                 game.HighlightTerritories (terrList)
--                 return
--             end
--         end
--     end

--     -- Highlight whatever was collected if <100
--     game.HighlightTerritories (terrList);
-- end

-- function getEffectiveBonuses (game)
--     local bonuses    = game.Map.Bonuses
--     local overridden = game.Settings.OverriddenBonuses

--     local active = {}

--     for bonusID, bonus in pairs (bonuses) do
--         local income = bonus.Amount
--         if overridden[bonusID] ~= nil then
--             income = overridden[bonusID]
--         end

--         if income ~= 0 then
--             local terrCount = #bonus.Territories
--             local efficiency = income / terrCount

--             active[#active + 1] = {
--                 id = bonusID,
--                 name = bonus.Name,
--                 income = income,
--                 terrCount = terrCount,
--                 efficiency = efficiency,
--                 territories = bonus.Territories
--             }
--         end
--     end

--     return active
-- end


-- function sortBonusesByEfficiency (activeBonuses)
-- 	table.sort(activeBonuses, function(a, b)
--         return a.efficiency > b.efficiency
--     end)
-- end

-- function printBonusEfficiency (game, activeBonuses)
--     local territories = game.Map.Territories

--     print ("=== Bonus Efficiency Ranking ===")

--     for _, b in ipairs(activeBonuses) do
--         print ("Bonus " .. b.id .. " (" .. b.name .. ")")
--         print ("  Value: " .. b.income)
--         print ("  Territories: " .. b.terrCount)
--         print ("  Efficiency: " .. string.format("%.4f", b.efficiency))
--         print ("  Territory List:")

--         for _, terrID in ipairs(b.territories) do
--             print ("    Terr " .. terrID .. " (" .. territories[terrID].Name .. ")")
--         end

--         print ("")
--     end
-- end

function findMapOverlappingBonuses ()
	local overlaps = findActiveBonusOverlaps (Game)
	printOverlapSummary(overlaps)
	PrintFriendlyOverlaps (Game, overlaps)
end

function printOverlapSummary(overlaps)
	local totalPairs = 0
	local totalTerrs = 0

	for _, others in pairs(overlaps) do
		for _, terrs in pairs(others) do
			totalPairs = totalPairs + 1
			totalTerrs = totalTerrs + #terrs
		end
	end

	print("Active bonus overlap pairs: " .. totalPairs)
	print("Territories causing overlaps: " .. totalTerrs)
end

function PrintFriendlyOverlaps(game, overlaps)
	local bonuses     = game.Map.Bonuses
	local territories = game.Map.Territories

	local printed = 0
	local limit = 200   -- safety limit

	print("=== Active Bonus Overlaps ===")

	for b1, others in pairs(overlaps) do
		for b2, terrList in pairs(others) do

			printed = printed + 1
			if printed > limit then
				print("... output truncated to avoid client crash ...")
				return
			end

			print("Bonus " .. b1 .. " (" .. bonuses[b1].Name .. ") overlaps Bonus " ..
				b2 .. " (" .. bonuses[b2].Name .. ") at territories:")

			for _, terrID in ipairs(terrList) do
				print("   Terr " .. terrID .. " (" .. territories[terrID].Name .. ")")
			end
		end
	end
end

function findActiveBonusOverlaps(game)
	local activeBonuses = getActiveBonuses(game)
	local terrToBonus   = buildTerrToBonusMap(activeBonuses)

	local overlaps = {}

	for terrID, bonusList in pairs(terrToBonus) do
		if #bonusList > 1 then
			for i = 1, #bonusList do
				for j = i+1, #bonusList do
					local b1 = bonusList[i]
					local b2 = bonusList[j]

					overlaps[b1] = overlaps[b1] or {}
					overlaps[b1][b2] = overlaps[b1][b2] or {}
					table.insert(overlaps[b1][b2], terrID)

					overlaps[b2] = overlaps[b2] or {}
					overlaps[b2][b1] = overlaps[b2][b1] or {}
					table.insert(overlaps[b2][b1], terrID)
				end
			end
		end
	end

	return overlaps
end

function buildTerrToBonusMap(bonuses)
	local terrToBonus = {}

	for bonusID, bonus in pairs(bonuses) do
		for _, terrID in ipairs(bonus.Territories) do
			terrToBonus[terrID] = terrToBonus[terrID] or {}
			table.insert(terrToBonus[terrID], bonusID)
		end
	end

	return terrToBonus
end

function getActiveBonuses(game)
	local bonuses    = game.Map.Bonuses
	local overridden = game.Settings.OverriddenBonuses

	local activeBonuses = {}

	for bonusID, bonus in pairs(bonuses) do
		-- (A) base value
		local income = bonus.Amount

		-- (B) overridden value (if present)
		local overrideValue = overridden[bonusID]
		if overrideValue ~= nil then
			income = overrideValue
		end

		-- (C) ignore bonuses with effective income == 0
		if income ~= 0 then
			activeBonuses[bonusID] = bonus
		end
	end

	return activeBonuses
end

function old ()
	local baseMapBonusValuesOverlaps = findBonusOverlaps (Game)
	-- local overriddenValuesOverlaps = findZeroValueBonusOverlaps (Game)
	local overriddenValuesOverlaps = findRemainingBonusOverlaps (Game)

	-- printOverlaps(normalOverlaps, "Normal Bonuses")
	printOverlaps (overriddenValuesOverlaps, "Overridden non-Zero-Value Bonuses")

	-- -- buttonMapFindOverlappingBonuses = UI.CreateButton (debugPanel).SetText ("Find map overlapping bonuses").SetOnClick (findMapOverlappingBonuses);
	-- for k,v in pairs (Game.Map.Bonuses) do
	-- 	local bonusTerrs = v.Territories;
	-- end
end

function findRemainingBonusOverlapsOLD(game)
	local bonuses = game.Map.Bonuses
	local overridden = game.Settings.OverriddenBonuses

	-- Only bonuses that are overridden AND still have non-zero income
	local remainingBonuses = {}

	for bonusID, overrideValue in pairs(overridden) do
		if overrideValue ~= 0 then
			local bonus = bonuses[bonusID]
			if bonus ~= nil then
				remainingBonuses[bonusID] = bonus
			end
		end
	end

	print ("# bonuses with non-zero values: " .. tostring (#remainingBonuses));
	local terrToBonus = buildTerrToBonusMap(remainingBonuses)
	local overlaps = {}

	for terrID, bonusList in pairs(terrToBonus) do
		if #bonusList > 1 then
			for i = 1, #bonusList do
				for j = i+1, #bonusList do
					local b1 = bonusList[i]
					local b2 = bonusList[j]

					overlaps[b1] = overlaps[b1] or {}
					overlaps[b1][b2] = overlaps[b1][b2] or {}
					table.insert(overlaps[b1][b2], terrID)

					overlaps[b2] = overlaps[b2] or {}
					overlaps[b2][b1] = overlaps[b2][b1] or {}
					table.insert(overlaps[b2][b1], terrID)
				end
			end
		end
	end

	return overlaps
end

function buildTerrToBonusMapOLD (bonuses)
	local terrToBonus = {}

	for bonusID, bonus in pairs(bonuses) do
		for _, terrID in ipairs(bonus.Territories) do
			terrToBonus[terrID] = terrToBonus[terrID] or {}
			table.insert(terrToBonus[terrID], bonusID)
		end
	end

	return terrToBonus
end

function findBonusOverlapsOLD(game)
	local bonuses = game.Map.Bonuses
	local terrToBonus = buildTerrToBonusMap(bonuses)

	local overlaps = {}

	for terrID, bonusList in pairs(terrToBonus) do
		if #bonusList > 1 then
			for i = 1, #bonusList do
				for j = i+1, #bonusList do
					local b1 = bonusList[i]
					local b2 = bonusList[j]

					overlaps[b1] = overlaps[b1] or {}
					overlaps[b1][b2] = overlaps[b1][b2] or {}
					table.insert(overlaps[b1][b2], terrID)

					overlaps[b2] = overlaps[b2] or {}
					overlaps[b2][b1] = overlaps[b2][b1] or {}
					table.insert(overlaps[b2][b1], terrID)
				end
			end
		end
	end

	return overlaps
end

function findZeroValueBonusOverlapsOLD(game)
	local bonuses = game.Map.Bonuses
	local overridden = game.Settings.OverriddenBonuses

	-- Filter bonuses whose override value is exactly 0
	local zeroBonuses = {}

	for bonusID, bonus in pairs(bonuses) do
		local overrideValue = overridden[bonusID]

		if overrideValue ~= nil and overrideValue == 0 then
			zeroBonuses[bonusID] = bonus
		end
	end

	local terrToBonus = buildTerrToBonusMap(zeroBonuses)
	local overlaps = {}

	for terrID, bonusList in pairs(terrToBonus) do
		if #bonusList > 1 then
			for i = 1, #bonusList do
				for j = i+1, #bonusList do
					local b1 = bonusList[i]
					local b2 = bonusList[j]

					overlaps[b1] = overlaps[b1] or {}
					overlaps[b1][b2] = overlaps[b1][b2] or {}
					table.insert(overlaps[b1][b2], terrID)

					overlaps[b2] = overlaps[b2] or {}
					overlaps[b2][b1] = overlaps[b2][b1] or {}
					table.insert(overlaps[b2][b1], terrID)
				end
			end
		end
	end

	return overlaps
end

function printOverlapsOLD (overlaps, label)
	print("=== Overlaps: " .. label .. " ===")

	local count = 0
	local limit = 200   -- prevent client crash

	for b1, others in pairs(overlaps) do
		for b2, terrs in pairs(others) do
			print("Bonus " .. b1 .. " overlaps Bonus " .. b2 ..
				" at territories: " .. table.concat(terrs, ", "))

			count = count + 1
			if count >= limit then
				print("... truncated output to avoid client crash ...")
				return
			end
		end
	end
end

function printOverlaps_orig (overlaps, label)
	print("=== Overlaps: " .. label .. " ===")

	for b1, others in pairs(overlaps) do
		for b2, terrs in pairs(others) do
			print("Bonus " .. b1 .. " overlaps Bonus " .. b2 ..
				" at territories: " .. table.concat(terrs, ", "))
		end
	end
end

function Nuke_invoke_Test ()
	local order = WL.GameOrderCustom.Create (Game.Us.ID, "Nuke invoke test", "Nuke|Invoke|ignored|" ..Game.Us.ID.. "|".. Game.Map.Territories[1].ID);
	local Orders = Game.Orders;
	table.insert (Orders, order);
	Game.Orders = Orders;

	-- elseif (order.proxyType == "GameOrderCustom" and startsWith (order.Payload, "Nuke|Invoke|")) then
	-- 	local modDataContent = split (order.Payload, "|"); --"Nuke|Invoke|targetTerrOwnerPlayerID|invokingPlayerID|targetTerrID"
	-- 	print ("[NUKE] invoked by other mod"); --=="..order.ModData.."::");
	-- 	local intTargetPlayerOwnerID = tonumber (modDataContent[3]); --the player getting nuked
	-- 	local intInvokingPlayerID = tonumber (modDataContent[4]); --the player invoking the nuke
	-- 	local intTargetTerritoryID = tonumber (modDataContent[5]); --the territory being nuked
	-- 	execute_Nuke_operation (game, order, addNewOrder, intTargetTerritoryID, intInvokingPlayerID);
end

--send message to Server hook to toggle debug mode and save result in Mod.PublicGameData
function debugModeButtonClick ()
	--if debug mode is enabled, output the message about disabling it before disabling it (else it won't output)
	if (Mod.PublicGameData.Debug.DebugMode == true) then Game.SendGameCustomMessage ("[send debug message]", {action="clientmessage", message="Debug mode changed to " ..tostring (not Mod.PublicGameData.Debug.DebugMode).. " on T".. tostring (Game.Game.TurnNumber).. " @ " ..tostring (Game.Game.ServerTime)}, function () end); end

	Game.SendGameCustomMessage ("[toggling debug mode]", {action="debugmodetoggle"}, debugModeButtonClick_callback); --last param is callback function which gets called by Server_GameCustomMessage and sends it a table of data
end

--return value is a 1 element table of value true/false indicating whether debugMode is active
function debugModeButtonClick_callback (tableData)
	debugButton.SetText ("Debug mode active: "..tostring (tableData[1]));

	--only output if debug mode was just enabled; if it was just disabled, doing this won't output anyhow -- and this case is handled in debugModeButtonClick before disabling debug mode
	if (Mod.PublicGameData.Debug.DebugMode == true) then Game.SendGameCustomMessage ("[send debug message]", {action="clientmessage", message="Debug mode changed to " ..tostring (tableData[1]).. " on T".. tostring (Game.Game.TurnNumber).. " @ " ..tostring (Game.Game.ServerTime)}, function () end); end
	Game.SendGameCustomMessage ("[send debug message]", {action="clientmessage", message="Debug mode changed to " ..tostring (tableData[1]).. " on T".. tostring (Game.Game.TurnNumber).. " @ " ..tostring (Game.Game.ServerTime)}, function () end);
end

--not actually used; but keep it around as an example of how to use/return data using clientGame.SendGameCustomMessage
function PresentMenuUI_callBack (table)
	for k,v in pairs (table) do
		print ("[C_PMUI] "..k,v);
		UI.CreateLabel (MenuWindow).SetText ("[C_PMUI] "..k.."/"..v);
	end
end

function showFogModData ()
	UI.CreateLabel (MenuWindow).SetText ("\nFogMod data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Game.LatestStanding.FogModsOpt));
	if (Game.LatestStanding.FogModsOpt == nil) then print ("FogModsOpt == nil");
	else
		local intFogModCount = 0;
		for k,v in pairs (Game.LatestStanding.FogModsOpt) do
			intFogModCount = intFogModCount + 1;
			UI.CreateLabel (MenuWindow).SetText ("(" ..tostring (intFogModCount).. ") " ..tostring (k).. "/" .. tostring (v.Message).. ", Fog level "..tostring (v.FogLevel)..", Priority " ..v.Priority);
			for _,terr in pairs (v.Territories) do
				UI.CreateLabel (MenuWindow).SetText ("   terr " ..tostring (terr) .."/".. tostring (getTerritoryName (terr, Game)));
			end
			if (v.PlayersAffectedOpt == nil) then UI.CreateLabel (MenuWindow).SetText ("   PlayersAffectedOpt == nil");
			else
				for k3,player in pairs (v.PlayersAffectedOpt) do
					UI.CreateLabel (MenuWindow).SetText ("   player " ..tostring (k3) .."/".. tostring (toPlayerName (player, Game)));
				end
			end
		end
	end
end

function showNeutralizeData ()
	UI.CreateLabel (MenuWindow).SetText ("\nNeutralize data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PrivateGameData.NeutralizeData));
	for k,v in pairs (Mod.PrivateGameData.NeutralizeData) do
		printObjectDetails (v,"record", "NeutralizeData");
		UI.CreateLabel (MenuWindow).SetText (tostring(k)..", " ..tostring(v.territory)..", " ..tostring(v.castingPlayer)..", "..tostring(v.impactedTerritoryOwnerID)..", " .. tostring(v.turnNumber_NeutralizationExpires).. ", ".. tostring(v.specialUnitID));
	end
	--for reference: local neutralizeDataRecord = {territory=targetTerritoryID, castingPlayer=castingPlayerID, territoryOwner=impactedTerritoryOwnerID, turnNumberToRevert=turnNumber_NeutralizationExpires, specialUnitID=specialUnit_Neutralize.ID};
end

function showTornadoData ()
	UI.CreateLabel (MenuWindow).SetText ("\nTornado data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.TornadoData));
	for k,v in pairs (Mod.PublicGameData.TornadoData) do
		printObjectDetails (v,"record", "TornadoData");
		UI.CreateLabel (MenuWindow).SetText (tostring(k)..", " ..tostring(v.territory)..", " ..tostring(v.castingPlayer)..", "..tostring(v.turnNumberTornadoEnds));
	end

	--for reference: publicGameData.TornadoData[targetTerritoryID] = {territory = targetTerritoryID, castingPlayer = gameOrder.PlayerID, turnNumberTornadoEnds = turnNumber_TornadoExpires};
end

function showEarthquakeData ()
	UI.CreateLabel (MenuWindow).SetText ("\nEarthquake data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.EarthquakeData));
	for k,v in pairs (Mod.PublicGameData.EarthquakeData) do
		printObjectDetails (v,"record", "EarthquakeData");
		UI.CreateLabel (MenuWindow).SetText (tostring(k)..", " ..tostring(v.targetBonus)..", " ..tostring(v.castingPlayer)..", "..tostring(v.turnNumberEarthquakeEnds));
	end
	--for reference: publicGameData.EarthquakeData[targetBonusID] = {targetBonus = targetBonusID, castingPlayer = gameOrder.PlayerID, turnNumberEarthquakeEnds = turnNumber_EarthquakeExpires};
end

function showCardBlockData ()
	UI.CreateLabel (MenuWindow).SetText ("\nCard Block data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.CardBlockData));
	for k,v in pairs (Mod.PublicGameData.CardBlockData) do
		printObjectDetails (v,"record", "CardBlockData");
		UI.CreateLabel (MenuWindow).SetText (k..", " ..v.castingPlayer..", "..v.turnNumberBlockEnds);
		--for reference: local record = {targetPlayer = targetPlayerID, castingPlayer = gameOrder.PlayerID, turnNumberBlockEnds = turnNumber_CardBlockExpires}; --create record to save data on impacted player, casting player & end turn of Card Block impact
	end
end

function showQuicksandData ()
	UI.CreateLabel (MenuWindow).SetText ("\nQuicksand data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.QuicksandData));
	UI.CreateLabel (MenuWindow).SetText ("AttackerDamageTakenModifier: "..Mod.Settings.QuicksandAttackerDamageTakenModifier);
	UI.CreateLabel (MenuWindow).SetText ("DefenderDamageTakenModifier: "..Mod.Settings.QuicksandDefenderDamageTakenModifier);

	if (tablelength (Mod.PublicGameData.QuicksandData)) == 0 then UI.CreateLabel (MenuWindow).SetText ("QuicksandData is empty"); return; end

	for k,v in pairs (Mod.PublicGameData.QuicksandData) do
		printObjectDetails (v,"record", "QuicksandData");
		UI.CreateLabel (MenuWindow).SetText (k..", " ..tostring (v.territory).."/"..getTerritoryName (v.territory, Game) ..", "..tostring (v.castingPlayer).. ", "..tostring (v.territoryOwner).. ", ".. tostring (v.turnNumberQuicksandEnds) .. ", "..tostring (v.specialUnitID));
		--UI.CreateLabel (MenuWindow).SetText (k..", " ..v.territory.."/"..getTerritoryName (v.territory, game)..", "..v.castingPlayer.. ", "..v.territoryOwner.. ", ".. v.turnNumberQuicksandEnds);
		--for reference: local QuicksandDataRecord = {territory=targetTerritoryID, castingPlayer=castingPlayerID, territoryOwner=impactedTerritoryOwnerID, turnNumberQuicksandEnds=turnNumber_QuicksandExpires, specialUnitID=specialUnit_Quicksand.ID};---&&&
	end
end

function showPestilenceData ()
	UI.CreateLabel (MenuWindow).SetText ("\nPestilence data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.PestilenceData));

	if (tablelength (Mod.PublicGameData.PestilenceData)) == 0 then UI.CreateLabel (MenuWindow).SetText ("PestilenceData is empty"); return; end

	for k,v in pairs (Mod.PublicGameData.PestilenceData) do
		--printObjectDetails (v,"record", "PestilenceData");
		UI.CreateLabel (MenuWindow).SetText ("[" ..tostring (k).. "] target " ..tostring (v.territory).. "/" ..tostring (toPlayerName (v.targetPlayer, Game)).. ", caster " ..tostring (v.castingPlayer).. "/" .. tostring  (toPlayerName (v.castingPlayer, Game)).. ", warning T" ..tostring (v.PestilenceWarningTurn).. ", Start T" ..tostring (v.PestilenceStartTurn).. ", End T".. tostring  (v.PestilenceEndTurn));
		--for reference: publicGameData.PestilenceData [pestilenceTarget_playerID] = {targetPlayer=pestilenceTarget_playerID, castingPlayer=gameOrder.PlayerID, PestilenceWarningTurn=PestilenceWarningTurn, PestilenceStartTurn=PestilenceStartTurn, PestilenceEndTurn=PestilenceEndTurn};
	end
end

function showWildfireData ()
	UI.CreateLabel (MenuWindow).SetText ("\nWildfire data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.WildfireData));

	if (tablelength (Mod.PublicGameData.WildfireData)) == 0 then UI.CreateLabel (MenuWindow).SetText ("WildfireData is empty"); return; end

	for k,v in pairs (Mod.PublicGameData.WildfireData) do
		--printObjectDetails (v,"record", "PestilenceData");
		UI.CreateLabel (MenuWindow).SetText ("["..k.."] terr " ..v.territory.. "/" ..getTerritoryName (v.territory, Game).. ", caster "..v.castingPlayer.."/"..toPlayerName (v.castingPlayer, Game)..", start T"..v.turnNumberWildfireStarts.. ", cycle# "..v.cycleNumber..", #terrs impacted " ..tablelength(v.territoryState));
		-- ref: Wildfire record is: territory, castingPlayer, turnNumberWildfireStarts, cycleNumber, territoryState (array of impacted territories)
	end
end

function showIsolationData ()
	UI.CreateLabel (MenuWindow).SetText ("\nIsolation data:");
	UI.CreateLabel (MenuWindow).SetText ("# records==".. tablelength (Mod.PublicGameData.IsolationData));

	UI.CreateLabel (MenuWindow).SetText ("Isolated territories:");
	if (tablelength (Mod.PublicGameData.IsolationData)) == 0 then UI.CreateLabel (MenuWindow).SetText ("IsolationData is empty"); return; end

	for k,v in pairs (Mod.PublicGameData.IsolationData) do
		printObjectDetails (v,"record", "IsolationData");
		--UI.CreateLabel (MenuWindow).SetText (k..", " ..v.territory.."/".."?"..", "..v.castingPlayer.. ", "..v.territoryOwner.. ", ".. v.turnNumberIsolationEnds);
		UI.CreateLabel (MenuWindow).SetText (k..", " ..v.territory.."/"..getTerritoryName (v.territory, Game)..", "..v.castingPlayer.. ", "..v.territoryOwner.. ", ".. v.turnNumberIsolationEnds);
		--for reference: local IsolationDataRecord = {territory=targetTerritoryID, castingPlayer=castingPlayerID, territoryOwner=impactedTerritoryOwnerID, turnNumberIsolationEnds=turnNumber_IsolationExpires, specialUnitID=specialUnit_Isolation.ID};---&&&
	end
end

function showDefinedCards (game)
	--print ("[PresentMenuUI] CARD OVERVIEW");
	--game.SendGameCustomMessage ("[waiting for server response]", {action="initialize_CardData"}, PresentMenuUI_callBack);

	local cards = getDefinedCardList (game);
	local CardPiecesCardID = Mod.PublicGameData.CardData.CardPiecesCardID;

	local strText = "";
	for k,v in pairs (cards) do
		strText = strText .. "\n"..v.." / ["..k.."]";
	end

	strText = TopLabel.GetText() .. "\n\nDEFINED CARDS:"..strText;
	if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.CardPieces == true) then strText = strText .. "\n\nCardPieceCardID=="..CardPiecesCardID; end
	TopLabel.SetText (strText.."\n");
end

function create_DebugWindow ()
	Game.CreateDialog (showDebugWindow); --show Debug Window to output debug data to
end

function showDebugWindow (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize(600, 600);
	--setScrollable(true);
	UIdebugWindow = rootParent;
end

function create_UnitInspectorMenu ()
	Game.CreateDialog (showTerritoryInspectorMenu); --user friendly Unit Inspector, 1 selected territory at a time
	--Game.CreateDialog (wholeMapInspectorPanel);    --comprehensive Unit Inspector, all SUs on all territories in 1 pane
end

function createDialogWindow ()
	return (Game.CreateDialog (createDialogWindow_interface));
end

function createDialogWindow_interface (rootParent, setMaxSize, setScrollable, game, close)
	return (rootParent);
end

function tableIsEmpty(t)
	for _, _ in pairs(t) do
		return false;
	end
	return true;
end

function wholeMapInspectorPanel (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize (800, 600);
	--setScrollable(true);

	local UIdisplay = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth(1).SetCenter(false);

	local line = UI.CreateHorizontalLayoutGroup (UIdisplay);
	UI.CreateLabel (line).SetText("[TERRITORY INSPECTOR]   ").SetColor(getColourCode("main heading"));
	UI.CreateLabel (line).SetText("Showing data for all visible Special Units and territories they reside on").SetColor("#FFFFFF");
	local vertSUsummaryByPlayer = UI.CreateVerticalLayoutGroup (UIdisplay).SetFlexibleWidth(1);
	UI.CreateLabel (vertSUsummaryByPlayer).SetText("[Player Summaries]").SetColor(getColourCode("main heading"))

	local strDisplayType = "plain";
	local boolVerboseMode = false;
	local unitSummary = {}; --summarize for each player the # and types of SUs they have
	local strTerritoryCountIdentifier = "!!Terr/---"; --identifier for territory count in summary table
	local strTerritoryWithArmiesCountIdentifier = "!!Terr+armies/---"; --identifier for territory count that have armies on them in summary table
	local strTerritoryWithSUsCountIdentifier = "!!Terr+SUs/---"; --identifier for territory count that have SUs on them in summary table
	local strArmiesCountIdentifier = "!!Armies/---"; --identifier for army count in summary table
	local strSUcountIdentifier = "!!SUs/---"; --identifier for SU count in summary table
	local strAllTerrsIdentifier = "!!AllTerritories/---"; --identifier for table containing all territories (used for highlights/circling)
	local strTerrsWithSUsIdentifier = "!!TerrsWithSUs/---"; --identifier for table containing all territories (used for highlights/circling)

	UI.CreateEmpty (UIdisplay);
	UI.CreateEmpty (UIdisplay);
	UI.CreateLabel (UIdisplay).SetText("\n[Territory Summaries]").SetColor(getColourCode("main heading"));

	for _,terr in pairs (game.LatestStanding.Territories) do
		--print ("terr.ID=="..terr.ID..", #specials==".. (#terr.NumArmies.SpecialUnits));
		local boolCurrentTerritoryHeaderDisplayed = false;
		local numSpecialsOnTerritory = 0;
		if (unitSummary [terr.OwnerPlayerID]) == nil then
			unitSummary [terr.OwnerPlayerID] = {};
			unitSummary [terr.OwnerPlayerID][strAllTerrsIdentifier] = {};
			unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier] = {};
			unitSummary [terr.OwnerPlayerID][strTerritoryCountIdentifier] = 0;
			unitSummary [terr.OwnerPlayerID][strTerritoryWithArmiesCountIdentifier] = 0;
			unitSummary [terr.OwnerPlayerID][strTerritoryWithSUsCountIdentifier] = 0;
			unitSummary [terr.OwnerPlayerID][strArmiesCountIdentifier] = 0;
			unitSummary [terr.OwnerPlayerID][strSUcountIdentifier] = 0;
		end
		unitSummary [terr.OwnerPlayerID][strAllTerrsIdentifier] [count (unitSummary [terr.OwnerPlayerID][strAllTerrsIdentifier]) + 1] = terr.ID;
		unitSummary [terr.OwnerPlayerID][strTerritoryCountIdentifier] = unitSummary [terr.OwnerPlayerID][strTerritoryCountIdentifier] + 1; --increment territory count for this player in summary table
		unitSummary [terr.OwnerPlayerID][strArmiesCountIdentifier] = unitSummary [terr.OwnerPlayerID][strTerritoryCountIdentifier] + terr.NumArmies.NumArmies; --increase army count for this player in summary table
		unitSummary [terr.OwnerPlayerID][strSUcountIdentifier] = unitSummary [terr.OwnerPlayerID][strSUcountIdentifier] + #terr.NumArmies.SpecialUnits; --increase SU count for this player in summary table
		if (terr.NumArmies.NumArmies > 0) then unitSummary [terr.OwnerPlayerID][strTerritoryWithArmiesCountIdentifier] = unitSummary [terr.OwnerPlayerID][strTerritoryWithArmiesCountIdentifier] + 1; end --increment Territory with Armies counter for this player in summary table

		if (#terr.NumArmies.SpecialUnits >= 1) then
			unitSummary [terr.OwnerPlayerID][strTerritoryWithSUsCountIdentifier] = unitSummary [terr.OwnerPlayerID][strTerritoryWithSUsCountIdentifier] + 1; --increment Territory with SUs counter for this player in summary table
			for _,specialUnit in pairs (terr.NumArmies.SpecialUnits) do
				numSpecialsOnTerritory = numSpecialsOnTerritory + 1;
				if (boolCurrentTerritoryHeaderDisplayed == false) then
					local line = UI.CreateHorizontalLayoutGroup (UIdisplay).SetFlexibleWidth (1);
					local whereButton = UI.CreateButton (line).SetText ("📍").SetColor (colors.Yellow).SetOnClick (function() Game.HighlightTerritories ({terr.ID}); Game.CreateLocatorCircle (Game.Map.Territories [terr.ID].MiddlePointX, Game.Map.Territories [terr.ID].MiddlePointY); end);
					local intFROMnumArmiesPresent = (game.LatestStanding.Territories[terr.ID].NumArmies.NumArmies + getArmiesDeployedThisTurnSoFar (game, terr.ID)); --includes armies deployed this turn
					local FROMfullAttackingForce = WL.Armies.Create (intFROMnumArmiesPresent, game.LatestStanding.Territories[terr.ID].NumArmies.SpecialUnits);
					-- UI.CreateLabel (line).SetText ("\n["..terr.ID.. "/".. game.Map.Territories[terr.ID].Name..
					UI.CreateLabel (line).SetText ("\n[" ..game.Map.Territories[terr.ID].Name..
					"] Attack Power "..FROMfullAttackingForce.AttackPower.. " [kills ".. math.floor (FROMfullAttackingForce.AttackPower * game.Settings.OffenseKillRate + 0.5).."]"..
					", Defense Power "..FROMfullAttackingForce.DefensePower.. " [kills ".. math.floor (FROMfullAttackingForce.DefensePower * game.Settings.DefenseKillRate + 0.5).."]"..
					", #Armies ".. intFROMnumArmiesPresent..", #Special Units ".. #game.LatestStanding.Territories[terr.ID].NumArmies.SpecialUnits).SetColor(getColourCode("subheading"));
					boolCurrentTerritoryHeaderDisplayed = true;
				end
				if (numSpecialsOnTerritory>1) then UI.CreateLabel (UIdisplay).SetText ("_").SetColor ("#000000"); end --spacer between SUs, but don't leave space between territory heading and 1st SU
				local strSUownerName = getPlayerName (game, specialUnit.OwnerID);
				local strSUname = specialUnit.proxyType;
				if (specialUnit.proxyType == "CustomSpecialUnit" and specialUnit.Name ~= nil) then strSUname = specialUnit.Name; end

				-- local line = UI.CreateHorizontalLayoutGroup (UIdisplay).SetFlexibleWidth(1);
				local strSUdetailsLineHeader = "<"..numSpecialsOnTerritory.."> "..strSUname;
				local strSUdetailsLineFooter = " ["..specialUnit.proxyType.."], owner '"..strSUownerName.."'";
				-- local strSUdetailsLineFooter = " ["..specialUnit.proxyType.."], owner "..specialUnit.OwnerID.."/"..strSUownerName..", ID="..specialUnit.ID;
				local strSUdetailsLineFull = strSUdetailsLineHeader..strSUdetailsLineFooter;
				-- UI.CreateLabel (line).SetText (strSUdetailsLineHeader).SetColor ("#FFFFFF");
				-- UI.CreateLabel (line).SetText (strSUdetailsLineFooter).SetColor (getColourCode("minor heading"));
				UI.CreateLabel (UIdisplay).SetText (strSUdetailsLineFull).SetColor (getColourCode("minor heading"));

				print (strSUdetailsLineFull);

				local strSUtype = "Other"; --indicates mod type to use for indexing in unitSummary table
				local strModSource = "---"; --for non-Custom SUs use "---" as the mod source so they can never match anything with the same name
				local strSUname = "tbd"; --indicates user-friendly name of SU to display to players

				if (specialUnit.proxyType == "Commander") then
					--reference: displaySpecialUnitProperties (UIcontrol, strDisplayType, owner, name, attackPower, attackPowerPercentage, defensePower, defensePowerPercentage, damageToKill, damageAbsorbedWhenAttacked, health, combatOrder, canBeGifted, canBeTransferredToTeammate, canBeAirliftedToTeammate, isVisibleToAllPlayers, modID, modData)
					displaySpecialUnitProperties (UIdisplay, strDisplayType, boolVerboseMode, strSUownerName, "Commander", 7, nil, 7, nil, 7, 0, nil, 10000, false, false, false, true, false, nil, nil);
					strSUtype = "Commander";
					strModSource = "---";
					strSUname = "Commander";
				elseif (specialUnit.proxyType == "Boss3") then
					displaySpecialUnitProperties (UIdisplay, strDisplayType, boolVerboseMode, strSUownerName, "Boss3", specialUnit.Power, nil, specialUnit.Power, nil, specialUnit.Power, 0, nil, 10000, false, false, false, true, false, nil, "Stage "..specialUnit.Stage.." of 3");
					strSUtype = "Boss";
					strModSource = "---";
					strSUname = "Boss";
				elseif (specialUnit.proxyType == "CustomSpecialUnit") then
					displaySpecialUnitProperties (UIdisplay, strDisplayType, boolVerboseMode, strSUownerName, specialUnit.Name, specialUnit.AttackPower, specialUnit.AttackPowerPercentage, specialUnit.DefensePower, specialUnit.DefensePowerPercentage, specialUnit.DamageToKill, specialUnit.DamageAbsorbedWhenAttacked, specialUnit.Health, specialUnit.CombatOrder, specialUnit.CanBeGiftedWithGiftCard, specialUnit.CanBeTransferredToTeammate, specialUnit.CanBeAirliftedToTeammate, specialUnit.CanBeAirliftedToSelf, specialUnit.IsVisibleToAllPlayers, specialUnit.ModID, getUnitDescription (specialUnit));
					strSUtype = specialUnit.Name;
					strSUname = specialUnit.Name;
					strModSource = tostring (specialUnit.ModID);
					-- if (specialUnit.TextOverHeadOpt ~= nil) then strSUtype = strSUtype .. " [" .. specialUnit.TextOverHeadOpt .. "]"; end;
					-- if (string.sub(strSUtype, 1, 8) == "Behemoth") then strSUtype = "Behemoth [" .. strSUtype .. "]"; end
					if (string.sub(strSUtype, 1, 8) == "Behemoth") then strSUname = "Behemoth"; end
				else
					UI.CreateLabel (UIdisplay).SetText("Unit type '" ..specialUnit.proxyType.."' not implemented yet").SetColor(colors["Orange Red"]);
					strSUtype = "Other";
					strModSource = "---";
					strSUname = "Other";
				end
				if (unitSummary [terr.OwnerPlayerID][strSUname] == nil) then unitSummary [terr.OwnerPlayerID][strSUname] = 0; end
				unitSummary [terr.OwnerPlayerID][strSUname] = unitSummary [terr.OwnerPlayerID][strSUname] + 1; --increment SU type count for this player in summary table
				if (unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname] == nil) then unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname] = {}; end
				-- unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname] [count (unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname]) + 1] = terr.ID;
				--only add the territory ID to the list if it isn't already in the list (else will cause a hard WZ error)
				if (valueInTable (unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname], terr.ID) == false) then unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname] [count (unitSummary [terr.OwnerPlayerID][strTerrsWithSUsIdentifier][strSUname]) + 1] = terr.ID; end
			end
		end
	end

	--display summary of SUs by player
	for k,v in pairs (unitSummary) do
		-- print ("****" .. k,v);
		local row = UI.CreateHorizontalLayoutGroup (vertSUsummaryByPlayer).SetFlexibleWidth (1);

		--add button to highlight & circle the terrs on the map which have the specific SUs showing on the line
		UI.CreateButton (row).SetText ("📍").SetColor (getColourCode("subheading")).SetOnClick (
			function ()
				Game.HighlightTerritories (unitSummary [k][strAllTerrsIdentifier]);
				for _, terrID in pairs (unitSummary [k][strAllTerrsIdentifier]) do
					local terr = Game.Map.Territories [terrID];
					Game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);
				end
			end
		);
		-- UI.CreateLabel (row).SetText ("Player " ..k.. "/".. toPlayerName (k, game).. ", #Terrs "..unitSummary [k][strTerritoryCountIdentifier]..", #Terrs with Armies "..unitSummary [k][strTerritoryWithArmiesCountIdentifier]..", #Terrs with SUs "..unitSummary [k][strTerritoryWithSUsCountIdentifier].. ", #Armies ".. unitSummary [k][strArmiesCountIdentifier].. ", #SUs ".. unitSummary [k][strSUcountIdentifier]).SetColor(getColourCode("subheading"));
		UI.CreateLabel (row).SetText ("Player '" ..toPlayerName (k, game).. "', #Terrs "..unitSummary [k][strTerritoryCountIdentifier]..", #Terrs with Armies "..unitSummary [k][strTerritoryWithArmiesCountIdentifier]..", #Terrs with SUs "..unitSummary [k][strTerritoryWithSUsCountIdentifier].. ", #Armies ".. unitSummary [k][strArmiesCountIdentifier].. ", #SUs ".. unitSummary [k][strSUcountIdentifier]).SetColor(getColourCode("subheading"));
		for k2, v2 in pairs (v) do
			--only process the content for elements that aren't the AllTerritories element
			print (k,v,k2,v2);
			if (v ~= strAllTerrsIdentifier and v ~= strTerrsWithSUsIdentifier) then
				if (string.sub (k2, 1, 2) ~= "!!") then
					local rowItem = UI.CreateHorizontalLayoutGroup (vertSUsummaryByPlayer).SetFlexibleWidth (1);
					UI.CreateLabel (rowItem).SetText ("___").SetColor ("#000000");
					UI.CreateButton (rowItem).SetText ("📍")--[[ .SetColor (getColourCode("subheading")) ]].SetOnClick (
						function ()
							Game.HighlightTerritories (unitSummary [k][strTerrsWithSUsIdentifier][k2]);
							for _, terrID in pairs (unitSummary [k][strTerrsWithSUsIdentifier][k2]) do
								local terr = Game.Map.Territories [terrID];
								Game.CreateLocatorCircle (terr.MiddlePointX, terr.MiddlePointY);
							end
						end
					);
					UI.CreateLabel (rowItem).SetText (k2.. ": " ..v2  .." unit".. plural (v2));
				end --ignore the items that start with "!!" (these are aggregate summaries already displayed on the line with the player name)
			end
		end
		if (unitSummary [k][strSUcountIdentifier] == 0) then UI.CreateLabel (vertSUsummaryByPlayer).SetText ("   No SUs"); end
	end
	-- UI.CreateLabel (vertSUsummaryByPlayer).SetText ("   ");
	UI.CreateEmpty (vertSUsummaryByPlayer);
end

--[[ function displaySpecialUnitProperties_plain (UIcontrol, owner, name, attackPower, attackPowerPercentage, defensePower, defensePowerPercentage, damageToKill, damageAbsorbedWhenAttacked, health, combatOrder, canBeGifted, canBeTransferredToTeammate, canBeAirliftedToTeammate, canBeAirliftedToSelf, isVisibleToAllPlayers, modData)
	UI.CreateLabel (UIcontrol).SetText ("    Name: "..tostring(name)..", Owner: "..owner).SetColor ("#FFFFFF");
	UI.CreateLabel (UIcontrol).SetText ("    Attack -- Power: "..tostring(attackPower)..", modifier factor: "..tostring(attackPowerPercentage));
	UI.CreateLabel (UIcontrol).SetText ("    Defense -- Power: "..tostring(defensePower)..", modifier factor: "..tostring(defensePowerPercentage));
	UI.CreateLabel (UIcontrol).SetText ("    Damage to kill: "..tostring(damageToKill)..", Health: "..tostring(health));
	UI.CreateLabel (UIcontrol).SetText ("    Damage absorbed when attacked: "..tostring (damageAbsorbedWhenAttacked)..", Combat order: "..tostring(combatOrder));
	UI.CreateLabel (UIcontrol).SetText ("    Can be gifted: "..tostring(canBeGifted)..", can be airlifted to self: "..tostring(canBeAirliftedToSelf));
	UI.CreateLabel (UIcontrol).SetText ("    Teammate actions -- can be transferred: "..tostring(canBeTransferredToTeammate)..", can be airlifted: "..tostring(canBeAirliftedToTeammate));
	UI.CreateLabel (UIcontrol).SetText ("    Visible to all players: "..tostring(isVisibleToAllPlayers));
	UI.CreateLabel (UIcontrol).SetText ("    Mod data: "..tostring(modData));
end ]]

--displayType is a string, either "plain" or "colourful"; if neither then default to plain
--boolVerbose indicates whether to add additional comments/descriptions or just minimize what's displayed
function displaySpecialUnitProperties (UIcontrol, displayType, boolVerbose, owner, name, attackPower, attackPowerPercentage, defensePower, defensePowerPercentage, damageToKill, damageAbsorbedWhenAttacked, health, combatOrder, canBeGifted, canBeTransferredToTeammate, canBeAirliftedToTeammate, canBeAirliftedToSelf, isVisibleToAllPlayers, modID, modData)
	attackPower = attackPower or 0; --default to 0 if not set
	defensePower = defensePower or 0; --default to 0 if not set
	attackPowerPercentage = attackPowerPercentage or 0; --default to 0 if not set
	defensePowerPercentage = defensePowerPercentage or 0; --default to 0 if not set
	local strModName = getModName (modID); --look up mod name for Mod# matching the ModID

	if (boolVerbose == nil) then boolVerbose = false; end --default to false if not set
	if (displayType == nil or displayType ~= "colourful") then --if "plain" or anything else other than "colourful" (including nil) was entered, default to "plain"
		--plain style is always non-verbose, nothing to change here
		--UI.CreateLabel (UIcontrol).SetText ("    Name: "..tostring(name)..", Owner: "..owner).SetColor ("#FFFFFF");
		UI.CreateLabel (UIcontrol).SetText ("    Attack -- Power: "..tostring(attackPower)..", modifier factor: "..tostring(attackPowerPercentage));
		UI.CreateLabel (UIcontrol).SetText ("    Defense -- Power: "..tostring(defensePower)..", modifier factor: "..tostring(defensePowerPercentage));
		UI.CreateLabel (UIcontrol).SetText ("    Damage to kill: "..tostring(damageToKill)..", Health: "..tostring(health));
		UI.CreateLabel (UIcontrol).SetText ("    Damage absorbed when attacked: "..tostring (damageAbsorbedWhenAttacked)..", Combat order: "..tostring(combatOrder));
		UI.CreateLabel (UIcontrol).SetText ("    Can be gifted: "..tostring(canBeGifted)..", can be airlifted to self: "..tostring(canBeAirliftedToSelf));
		UI.CreateLabel (UIcontrol).SetText ("    Teammate actions -- can be transferred: "..tostring(canBeTransferredToTeammate)..", can be airlifted: "..tostring(canBeAirliftedToTeammate));
		UI.CreateLabel (UIcontrol).SetText ("    Permanently visible to all players: "..tostring(isVisibleToAllPlayers).. ", Mod ID: "..tostring(modID).. " ["..strModName.."]");
		UI.CreateLabel (UIcontrol).SetText ("    Mod data: "..tostring(modData));
	else
		if (boolVerbose == true) then
			local line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
			UI.CreateLabel (line).SetText("Attack -- Power: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (attackPower)).SetColor(colors.Cyan);
			UI.CreateLabel (line).SetText(", modifier factor: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (attackPowerPercentage)).SetColor(colors.Cyan);
			if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText("(modifier affects damage of all armies participating in an attack with this unit; other Special Units are not impacted)").SetColor(colors["Dark Gray"]); end

			if (boolVerbose == true) then line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
			else UI.CreateLabel (line).SetText(";     ").SetColor(colors.TextColor);end

			UI.CreateLabel (line).SetText("Defense -- Power: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (defensePower)).SetColor(colors.Cyan);
			UI.CreateLabel (line).SetText(", modifier factor: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (defensePowerPercentage)).SetColor(colors.Cyan);
			if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText("(defense modifier affects damage of all armies present on same territory with this Special Unit when defending against an incoming attack; other Special Units are not impacted)").SetColor(colors["Dark Gray"]); end
		else
			local line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
			UI.CreateLabel (line).SetText("Attack Power: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (attackPower)).SetColor(colors.Cyan);
			UI.CreateLabel (line).SetText(", modifier: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (math.floor (attackPowerPercentage*100)/100)).SetColor(colors.Cyan);
			UI.CreateLabel (line).SetText("; Defense Power: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (math.floor (defensePower*100)/100)).SetColor(colors.Cyan);
			UI.CreateLabel (line).SetText(", modifier: ").SetColor(colors.TextColor);
			UI.CreateLabel (line).SetText(tostring (math.floor (defensePowerPercentage*100)/100)).SetColor(colors.Cyan);
		end

		if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText ("_").SetColor("#000000"); end
		line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
		UI.CreateLabel (line).SetText("Combat order: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring (combatOrder)).SetColor(colors.Cyan);
		if (boolVerbose == true) then
			if (combatOrder <0) then UI.CreateLabel (line).SetText(" [before armies]").SetColor(colors.TextColor);
			elseif (combatOrder ==0) then UI.CreateLabel (line).SetText(" [ambiguous, same time as armies]").SetColor(colors.TextColor);
			elseif (combatOrder >0 and combatOrder <10000)  then UI.CreateLabel (line).SetText(" [after armies, before Commander]").SetColor(colors.TextColor);
			elseif (combatOrder ==10000 and name=='Commander') then UI.CreateLabel (line).SetText(" [reserved for Commander]").SetColor(colors.TextColor);
			elseif (combatOrder ==10000) then UI.CreateLabel (line).SetText(" [ambiguous - same time as Commander]").SetColor(colors.TextColor);
			elseif (combatOrder >10000) then UI.CreateLabel (line).SetText(" [after Commander]").SetColor(colors.TextColor); end
		end

		if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText ("_").SetColor("#000000"); end
		line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
		UI.CreateLabel (line).SetText("Health: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring(health)).SetColor(health and colors.Green or colors["Dark Gray"]);
		UI.CreateLabel (line).SetText(", Damage to kill: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring(damageToKill)).SetColor(damageToKill and colors.Green or colors["Dark Gray"]);
		UI.CreateLabel (line).SetText(", Absorbs damage: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring(damageAbsorbedWhenAttacked)).SetColor(damageAbsorbedWhenAttacked and colors.Green or colors["Dark Gray"]);
		if (boolVerbose == true) then
			if (health ~= nil) then
				UI.CreateLabel (UIcontrol).SetText("- Unit has health, taking damage reduces its health, unit dies when health reaches 0").SetColor(colors.TextColor);
			else
				if (damageAbsorbedWhenAttacked ~= nil and damageAbsorbedWhenAttacked>0) then UI.CreateLabel (UIcontrol).SetText("- Unit absorbs and nullifies a specific amount of damage when involved in an attack").SetColor(colors.TextColor); end
				if (damageToKill ~= nil and damageToKill>0) then UI.CreateLabel(UIcontrol).SetText("- Unit does not take damage and must be killed in a single attack").SetColor(colors.TextColor); end
			end
		end

		if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText ("_").SetColor("#000000"); end
		line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
		UI.CreateLabel (line).SetText("Can be gifted: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring(canBeGifted)).SetColor(canBeGifted and colors.Green or colors.Red);
		UI.CreateLabel (line).SetText (", can be airlifted to self: ");
		UI.CreateLabel (line).SetText (tostring(canBeAirliftedToSelf)).SetColor(canBeAirliftedToSelf and colors.Green or colors.Red);

		if (boolVerbose == true) then UI.CreateLabel (UIcontrol).SetText ("_").SetColor("#000000"); end
		line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
		UI.CreateLabel (line).SetText ("Teammate actions -- can be transferred: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText (tostring(canBeTransferredToTeammate)).SetColor(canBeTransferredToTeammate and colors.Green or colors.Red);
		UI.CreateLabel (line).SetText (", can be airlifted: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText (tostring(canBeAirliftedToTeammate)).SetColor(canBeAirliftedToTeammate and colors.Green or colors.Red);

		line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
		UI.CreateLabel (line).SetText("Permanently visible to all players: ").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText(tostring(isVisibleToAllPlayers)).SetColor(isVisibleToAllPlayers and colors.Green or colors.Red);

		UI.CreateLabel (UIcontrol).SetText("Created by Mod: #".. tostring (modID).. " ["..strModName.."]").SetColor(colors.TextColor);

		if (boolVerbose == true) then
			--put on different lines b/c it wraps both lines and "Description" wraps over ~3+ lines for long descriptions
			-- line = UI.CreateHorizontalLayoutGroup (UIcontrol).SetFlexibleWidth(1);
			UI.CreateLabel (UIcontrol).SetText("Description: ").SetColor(colors.TextColor);
			UI.CreateLabel (UIcontrol).SetText(tostring(modData)).SetColor(colors["Mahogany"]);
		end
	end
end

function showTerritoryInspectorMenu (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize(500, 500);
	--setScrollable(true);
	TerritoryInspectorMenuRoot = rootParent;
	TerritoryInspectorRoot = rootParent; --delme at some point when window separation is finished
	-- inspectToolInUse = true;
	Inspector_territory = nil; --initialize global variable to nil

	--initialize gameStanding related variabels to nil; if values are assigned when territoryInspectorWindowInstance() is called, it will load the values for that game standing into the window
	gameStandingToDisplay = nil;
	gameStandingToDisplay_TurnNumber = nil;
	gameStandingToDisplay_OrderNumber = nil;

	--UnitInspector_selectorRoot = nil;
	vertTerritoryInfoAndUnitInspectorList = nil;
	UnitInspector_UnitInfoRoot = nil;
	UnitInspector_CombatOrderRoot = nil;
	-- CurrentDisplayRoot = TerritoryInspectorRoot;
	CurrentDisplayRoot = TerritoryInspectorMenuRoot;
	colors = GetColors();

	local vert = UI.CreateVerticalLayoutGroup(TerritoryInspectorMenuRoot).SetFlexibleWidth(1).SetCenter(false);
	UI.CreateLabel (vert).SetText("[TERRITORY INSPECTOR]").SetColor(getColourCode("card play heading"));
	UI.CreateLabel (vert).SetText("_").SetColor ("#000000"); --vertical spacer
	--UI.CreateLabel (vert).SetText("\n\nClick a territory to inspect it").SetColor(colors.TextColor);

	-- inspectToolInUse = true;
	--if (UI.IsDestroyed (UnitInspector_TerritorySelectButton)==true) then strButtonText = "Select another Territory"; end
	--UnitInspector_TerritorySelectButton = UI.CreateButton (vert).SetText("Select another Territory").SetColor(colors.Cyan).SetFlexibleWidth(1).SetOnClick(function () Game.CreateDialog (showTerritoryInspectorMenu); end);
	-- UI.CreateLabel (lineInspectTerrOrOpenNewWindow).SetText("Click a territory to inspect it\n\n").SetColor(colors.Yellow).SetFlexibleWidth(1);
	-- UnitInspector_TerritorySelectButton = UI.CreateButton (lineInspectTerrOrOpenNewWindow).SetText("Open a new window instance").SetColor(colors.Cyan).SetFlexibleWidth(1).SetOnClick(function () Game.CreateDialog (showTerritoryInspectorMenu); end);
	-- local lineInspectTerrOrOpenNewWindow = UI.CreateHorizontalLayoutGroup (vert).SetFlexibleWidth(1);
	-- UnitInspector_TerritorySelectButton = UI.CreateButton (lineInspectTerrOrOpenNewWindow).SetText("Open a new window instance").SetColor(colors.Cyan).SetFlexibleWidth(1).SetOnClick(function () Game.CreateDialog (territoryInspectorWindowInstance); end);
	UI.CreateButton (vert).SetText("Show combat order of visible Special Units").SetColor(colors.Orange).SetFlexibleWidth(1).SetOnClick(function() showCombatOrder(nil, nil, nil); end);
	UI.CreateButton (vert).SetText("Show information for all visible Special Units").SetColor(colors["Saddle Brown"]).SetFlexibleWidth(1).SetOnClick(function() Game.CreateDialog (wholeMapInspectorPanel); end); --on button press, initiate comprehensive Unit Inspector, all SUs on all territories in 1 pane

	UI.CreateLabel (vert).SetText("\nTo view territory state on prior turns, select 'Prior Turn'");
	if (Mod.PublicGameData.Debug ~= nil and (boolDebugMode_Override == true or game.Settings.SinglePlayer == true or (game.Us ~= nil and (game.Us.ID == Mod.PublicGameData.Debug.DebugUser or game.Us.ID == 1058239)) --[[ or game.Us.ID == 114191 ]])) then
		local lineCurrentOrPriorTurn = UI.CreateHorizontalLayoutGroup (vert);
		local groupCurrentOrPriorTurn = UI.CreateRadioButtonGroup (lineCurrentOrPriorTurn);
		local linePriorTurnAndOrderNumber = UI.CreateHorizontalLayoutGroup (vert);
		-- local vertPriorTurnAndOrderNumber = UI.CreateVerticalLayoutGroup (vert);
		if (UI.IsDestroyed (NIFturnNumber) == false) then UI.Destroy (lineTurnNumber--[[ NIFturnNumber ]]); end
		if (UI.IsDestroyed (NIForderNumber) == false) then UI.Destroy (lineOrderNumber--[[ NIForderNumber ]]); end
		Standing_CurrentState = UI.CreateRadioButton(lineCurrentOrPriorTurn).SetGroup(groupCurrentOrPriorTurn).SetText('Current State').SetIsChecked (true).SetOnValueChanged (
			function ()
				if (UI.IsDestroyed (NIFturnNumber) == false) then UI.Destroy (lineTurnNumber--[[ NIFturnNumber ]]); end
				if (UI.IsDestroyed (NIForderNumber) == false) then UI.Destroy (lineOrderNumber--[[ NIForderNumber ]]); end
			end
		);
		Standing_PriorTurn = UI.CreateRadioButton(lineCurrentOrPriorTurn).SetGroup(groupCurrentOrPriorTurn).SetText('Prior Turn').SetIsChecked (false).SetOnValueChanged (
			function ()
				if (UI.IsDestroyed (NIFturnNumber) == true) then
					-- lineTurnNumber = UI.CreateHorizontalLayoutGroup (vertPriorTurnAndOrderNumber).SetFlexibleWidth(1);
					-- lineOrderNumber = UI.CreateHorizontalLayoutGroup (vertPriorTurnAndOrderNumber).SetFlexibleWidth(1);
					lineTurnNumber = UI.CreateHorizontalLayoutGroup (linePriorTurnAndOrderNumber).SetFlexibleWidth(1);
					lineOrderNumber = UI.CreateHorizontalLayoutGroup (linePriorTurnAndOrderNumber).SetFlexibleWidth(1);
					UI.CreateLabel (lineTurnNumber).SetText("Turn #").SetFlexibleWidth(1);--.SetPreferredWidth (100);
					NIFturnNumber = UI.CreateNumberInputField (lineTurnNumber).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(1).SetWholeNumbers(true).SetInteractable(true);--.SetPreferredWidth (25);
					UI.CreateLabel (lineOrderNumber).SetText("Order #").SetFlexibleWidth(1);--.SetPreferredWidth (100);
					NIForderNumber = UI.CreateNumberInputField (lineOrderNumber).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(1).SetWholeNumbers(true).SetInteractable(true);--.SetPreferredWidth (25);
				end
			end
		);
	end

	intInspector_territory = nil;
	UI.InterceptNextTerritoryClick(TerritoryInspector_clickedTerr);

	vertInstructions = UI.CreateVerticalLayoutGroup(vert).SetFlexibleWidth(1).SetCenter(false);
	-- local lineInspectTerrOrOpenNewWindow = UI.CreateHorizontalLayoutGroup (vert).SetFlexibleWidth(1);
	UnitInspector_TerritorySelectButton = UI.CreateButton (vertInstructions).SetText("Click a territory to inspect it").SetInteractable(false).SetColor(colors.Cyan).SetFlexibleWidth(1).SetOnClick(
		function ()
			UI.InterceptNextTerritoryClick(TerritoryInspector_clickedTerr);
			-- UnitInspector_TerritorySelectButton.SetText ("Click here to inspect a new territory");
			lblInstructions.SetText ("");
			UnitInspector_TerritorySelectButton.SetInteractable(false);
			lblInstructions.SetText("\nClick a territory to inspect it\nClick a territory to inspect it\nClick a territory to inspect it\nClick a territory to inspect it\n\n").SetColor(colors.Yellow).SetFlexibleWidth(1);
		end
	);
	lblInstructions = UI.CreateLabel (vert).SetText("\nClick a territory to inspect it\nClick a territory to inspect it\nClick a territory to inspect it\nClick a territory to inspect it\n\n").SetColor(colors.Yellow).SetFlexibleWidth(1);
end

function territoryInspectorWindowInstance (rootParent, setMaxSize, setScrollable, game, close)
	setMaxSize(600, 600);
	-- TerritoryInspectorWindowInstanceRoot = rootParent;
	local vert = UI.CreateVerticalLayoutGroup(rootParent).SetFlexibleWidth(1).SetCenter(false);
	CurrentDisplayRoot = vert;
	TerritoryInspectorWindowInstanceRoot = vert;

	local line = UI.CreateHorizontalLayoutGroup (vert).SetFlexibleWidth(1);
	UI.CreateLabel (line).SetText("[TERRITORY INSPECTOR]").SetColor(getColourCode("card play heading")).SetPreferredWidth(300);
	UI.CreateLabel (line).SetText (" ").SetPreferredWidth(0.6);
	cboxVerbose = UI.CreateCheckBox (line).SetText ("Verbose").SetIsChecked (false).SetOnValueChanged (
		function ()
			if (not UI.IsDestroyed(vertTerritoryInfoAndUnitInspectorList)) then UI.Destroy (vertTerritoryInfoAndUnitInspectorList); end
			populateTerritoryInspectorContents(gameStandingToDisplay);
		end); --.SetPreferredWidth(150);
	cboxColourful = UI.CreateCheckBox (line).SetText ("Colourful").SetIsChecked (false).SetOnValueChanged (
		function ()
			if (not UI.IsDestroyed(vertTerritoryInfoAndUnitInspectorList)) then UI.Destroy (vertTerritoryInfoAndUnitInspectorList); end
			populateTerritoryInspectorContents(gameStandingToDisplay);
		end); --.SetPreferredWidth(150);
	UI.CreateLabel (vert).SetText("_").SetColor ("#000000"); --vertical spacer

	--if gameStandingToDisplay is defined, load the data for that game standing into this window
	--if it's not defined for some reason (it should always be defined), use the Latest Standing and null out Turn# & Order# variables which are used to examine Standings in prior turns
	-- UI.Alert ("Game standing for T" ..tostring (gameStandingToDisplay_TurnNumber) ..", O" ..tostring (gameStandingToDisplay_OrderNumber));
	if (gameStandingToDisplay == nil) then gameStandingToDisplay = game.LatestStanding; gameStandingToDisplay_TurnNumber = nil; gameStandingToDisplay_OrderNumber = nil; end

	populateTerritoryInspectorContents (gameStandingToDisplay);
end

function TerritoryInspector_clickedTerr(terrDetails)
	-- if terrDetails == nil or --[[not inspectToolInUse or]] UI.IsDestroyed(TerritoryInspectorRoot) then return WL.CancelClickIntercept; end
	if (terrDetails == nil or UI.IsDestroyed(TerritoryInspectorRoot)) then return (WL.CancelClickIntercept); end
	Inspector_territory = terrDetails; --set global variable to value of selected territory

	--determine whether to use game standing from current state or from a prior turn based on player response on UI
	if (Standing_PriorTurn ~= nil and Standing_PriorTurn.GetIsChecked () == true) then
		local intTurnNumber = tonumber (NIFturnNumber.GetValue ()) - 1;
		local intOrderNumber = tonumber (NIForderNumber.GetValue ()) - 1;
		gameStandingToDisplay_TurnNumber = intTurnNumber;
		gameStandingToDisplay_OrderNumber = intOrderNumber;
		-- print  ("[POPULATE TERR INSPECTOR CONTENTS] Game standing for T" ..tostring (gameStandingToDisplay_TurnNumber) ..", O" ..tostring (gameStandingToDisplay_OrderNumber));
		--check for man/auto dist; -1 is for manual?
		--check values, must be ...
		-- if (intTurnNumber < 0 or intOrderNumber < 0) then UI.Alert ("Invalid turn or order #"); return; end
		UnitInspector_TerritorySelectButton.SetText ("Click here to inspect a new territory").SetInteractable(true);
		lblInstructions.SetText ("");
		Game.GetStanding (intTurnNumber, intOrderNumber, getStandingCallBack);
		--NOTE: Game.GetStanding doesn't return a value, and if it fails to return a proper game standing, it just fully halts code execution, so there's no ability to troubleshoot or catch errors after attempting to get the game standing
		--so just need to leave the UI in a state where the player can continue clicking/adjusting things to alter input and try again
	else
		--use latest turn standing
		-- populateTerritoryInspectorContents (Game.LatestStanding);
		-- populateTerritoryInspectorContents (customGameStanding or Game.LatestStanding);
		lblInstructions.SetText ("");

		gameStandingToDisplay = customGameStanding or Game.LatestStanding;
		gameStandingToDisplay_TurnNumber = nil;
		gameStandingToDisplay_OrderNumber = nil;
		Game.CreateDialog (territoryInspectorWindowInstance);
		-- populateTerritoryInspectorContents (customGameStanding or Game.LatestStanding);
		customGameStanding = nil;
	end
	UnitInspector_TerritorySelectButton.SetText ("Click here to inspect a new territory").SetInteractable(true);
end

--receive a specific game standing; 'standing' is the actual standing based on calling game.GetStanding
-- function getStandingCallBack_orig (standing)
-- 	if (standing == nil) then UI.Alert ("Game Standing retrieval failure"); return; end --do nothing when a game standing retrieval fails (depending on failure type, might actually cause a backend WZ error)
-- 	customGameStanding = standing;
-- end

--receive a specific game standing; 'standing' is the actual standing based on calling game.GetStanding
function getStandingCallBack (standing)
	if (standing == nil) then UI.Alert ("Game Standing retrieval failure"); return; end --do nothing when a game standing retrieval fails (depending on failure type, might actually cause a backend WZ error)
	gameStandingToDisplay = standing; --set the global variable to display when the new instance window comes up
	-- print  ("[CLICK TERR, CREATE & POPULATE WINDOW] Game standing for T" ..tostring (gameStandingToDisplay_TurnNumber) ..", O" ..tostring (gameStandingToDisplay_OrderNumber));
	Game.CreateDialog (territoryInspectorWindowInstance);
	-- populateTerritoryInspectorContents (standing);
end

--standing coiuld be game.LatestStanding for the latest standing, or a specific past standing such as game.GetStanding (turn#, order#, callback_function)
function populateTerritoryInspectorContents (standing)
	-- print  ("[POPULATE TERR INSPECTOR CONTENTS] Inspector_territory == nil --> " ..tostring (Inspector_territory == nil));
	-- print  ("[POPULATE TERR INSPECTOR CONTENTS] Game standing for T" ..tostring (gameStandingToDisplay_TurnNumber) ..", O" ..tostring (gameStandingToDisplay_OrderNumber));
	if (Inspector_territory == nil) then return; end --if territory hasn't been selected yet, do nothing
	-- if (not UI.IsDestroyed(vertTerritoryInfoAndUnitInspectorList)) then UI.Destroy (vertTerritoryInfoAndUnitInspectorList); end
	vertTerritoryInfoAndUnitInspectorList = UI.CreateVerticalLayoutGroup(TerritoryInspectorWindowInstanceRoot).SetFlexibleWidth(1);
	CurrentDisplayRoot = vertTerritoryInfoAndUnitInspectorList;
	UI.CreateLabel (vertTerritoryInfoAndUnitInspectorList).SetText(" "); --vertical spacer
	local line = UI.CreateHorizontalLayoutGroup (vertTerritoryInfoAndUnitInspectorList);
	UI.CreateLabel (line).SetText("INSPECTING Territory: ");
	UI.CreateLabel (line).SetText(Inspector_territory.ID .. "/" .. Inspector_territory.Name).SetColor ("#00FF00");
	-- print  ("   Game standing for T" ..tostring (gameStandingToDisplay_TurnNumber) ..", O" ..tostring (gameStandingToDisplay_OrderNumber));
	if (gameStandingToDisplay_TurnNumber ~= nil) then UI.CreateLabel (line).SetText("  [Turn " ..tostring (gameStandingToDisplay_TurnNumber+1) ..", Order " ..tostring (gameStandingToDisplay_OrderNumber+1).. "]").SetColor ("#FFFFFF");
	else UI.CreateLabel (line).SetText("  [Current State]"); --.SetColor ("#FFFFFF"));
	end

	local targetTerritory = standing.Territories[Inspector_territory.ID];
	local UIdisplay = vertTerritoryInfoAndUnitInspectorList;
	local line = UI.CreateHorizontalLayoutGroup (UIdisplay);
	UI.CreateLabel (line).SetText("    Owner: ").SetColor (colors.TextColor);
	-- UI.CreateLabel (line).SetText(getPlayerName (Game, Game.LatesttargetTerritory.OwnerPlayerID)).SetColor ("#FFFF00");
	UI.CreateLabel (line).SetText(getPlayerName (Game, targetTerritory.OwnerPlayerID)).SetColor ("#FFFF00");

	--4 levels of fog: You: [ 1 ] (what you own), Visible: [ 2 ] (what you can see you don't own. Ownership and armies), OwnerOnly: [ 3 ] (what you can see you don't own. Ownership only), Fogged: [ 4 ] (cannot see ownership or armies)
	--only WL.StandingFogLevel.You & WL.StandingFogLevel.Visible show armies & SUs, so if the fog level for the target terr for the local client player isn't one of these 2 levels, stop here b/c we can't see the armies or SUs, there's nothing to inspect except potentially the terr owner if it's Light Fog
	if (targetTerritory.FogLevel ~= WL.StandingFogLevel.You and targetTerritory.FogLevel ~= WL.StandingFogLevel.Visible) then
		UI.CreateLabel (UIdisplay).SetText ("Territory is fogged, can't see armies or Special Units")
		return;
	end

	local intFROMnumArmiesPresent = (targetTerritory.NumArmies.NumArmies + getArmiesDeployedThisTurnSoFar (Game, Inspector_territory.ID)); --includes armies deployed this turn
	local FROMfullAttackingForce = WL.Armies.Create (intFROMnumArmiesPresent, targetTerritory.NumArmies.SpecialUnits);

	local attackPower = FROMfullAttackingForce.AttackPower;
	local defensePower = FROMfullAttackingForce.DefensePower;
	local intAttackKillQuantity = math.floor (attackPower * Game.Settings.OffenseKillRate + 0.5);
	local intDefenseKillQuantity = math.floor (defensePower * Game.Settings.DefenseKillRate + 0.5);

	UI.CreateLabel (UIdisplay).SetText("    Attack Power: ".. attackPower .. " [kills ".. intAttackKillQuantity .."], Defense Power: " .. defensePower .. " [kills "..intDefenseKillQuantity.."]"..
		"\n    Units present -- Armies: ".. intFROMnumArmiesPresent ..", Special Units: "..#targetTerritory.NumArmies.SpecialUnits).SetColor(colors.TextColor);
	UnitInspector_TerritorySelectButton.SetText ("Inspect a different territory");
	intInspector_territory = Inspector_territory.ID; --set global variable to value of selected territory

	--list structures present on territory
	local intNumStructures = 0;
	if (standing.Territories[intInspector_territory].Structures ~= nil) then
		UI.CreateLabel (UIdisplay).SetText ("\n    Structures:").SetColor (getColourCode("subheading"));
		for k,v in pairs (standing.Territories[intInspector_territory].Structures) do
			--k will be of format: (1) Built-in structure: a number; eg: 1 = city
			--                     (2) Custom structure: a string of format "C|#|name" where "C" is a text delimiter for custom structure, '#' is the mod #, 'name' is the custom structure name
			intNumStructures = intNumStructures + 1;
			local intBuiltInStructureType = tonumber (k) or 0; --if this >0 then it's a built-in structure type
			local intCustomStructureModNum, strCustomStructureName = k:match("^[Cc]|(%d+)|(.+)$"); --if intCustomStructureModNum>0 and strCustomStructureName~="" then the structure is a custom structure
			intCustomStructureModNum = tonumber (intCustomStructureModNum) or 0;

			-- UI.Alert (intBuiltInStructureType ..", " .. intCustomStructureModNum.. ", " .. k);
			if (intBuiltInStructureType > 0) then UI.CreateLabel (UIdisplay).SetText("    <"..intNumStructures.."> Standard Structure - " ..WL.StructureType.ToString (k)..", Count "..tostring (v));
			elseif (intCustomStructureModNum > 0) then UI.CreateLabel (UIdisplay).SetText("    <"..intNumStructures.."> Custom structure [Mod "..tostring (intCustomStructureModNum) .. "] - " ..strCustomStructureName.. ", Count " ..tostring (v));
			end
		end
	end

	if (#targetTerritory.NumArmies.SpecialUnits == 0) then
		UI.CreateLabel (UIdisplay).SetText("\n[There are no Special Units on this territory]").SetColor(colors.TextColor);
	else
		UI.CreateLabel (UIdisplay).SetText ("\n    Special Units:").SetColor (getColourCode("subheading"));
		for k,specialUnit in pairs (targetTerritory.NumArmies.SpecialUnits) do
			local strSUownerName = getPlayerName (Game, specialUnit.OwnerID);
			local strSUname = specialUnit.proxyType;
			local strCR = ""; --append CR to front of SU details string except for 1st item
			if (specialUnit.proxyType == "CustomSpecialUnit" and specialUnit.Name ~= nil) then strSUname = specialUnit.Name; end
			local strSUdetails = strSUname ..", Owner: "..strSUownerName;
			if (cboxVerbose.GetIsChecked() == true) then strSUdetails = " ["..specialUnit.proxyType.."], "..strSUname ..", owner "..specialUnit.OwnerID.."/"..strSUownerName..", ID="..specialUnit.ID; end
				--" ".. specialUnit.proxyType..", owner "..specialUnit.OwnerID.."/"..strSUownerName..", ID="..specialUnit.ID;
			if (k==1) then UI.CreateLabel (UIdisplay).SetText ("    <"..k.."> "..strSUdetails).SetColor (getColourCode("minor heading"));
			else UI.CreateLabel (UIdisplay).SetText ("\n    <"..k.."> "..strSUdetails).SetColor (getColourCode("minor heading"));
			end
			print ("<"..k.."> "..strSUdetails);

			strDisplayType = cboxColourful.GetIsChecked() and "colourful" or "plain";
			if (specialUnit.proxyType == "Commander") then
				--reference: displaySpecialUnitProperties (UIcontrol, displayType, owner, name, attackPower, attackPowerPercentage, defensePower, defensePowerPercentage, damageToKill, damageAbsorbedWhenAttacked, health, combatOrder, canBeGifted, canBeTransferredToTeammate, canBeAirliftedToTeammate, isVisibleToAllPlayers, modData)
				displaySpecialUnitProperties (UIdisplay, strDisplayType, cboxVerbose.GetIsChecked(), strSUownerName, strSUname, 7, nil, 7, nil, 7, 0, nil, 10000, false, false, false, true, false, nil, nil);
			elseif (specialUnit.proxyType == "Boss3") then
				displaySpecialUnitProperties (UIdisplay, strDisplayType, cboxVerbose.GetIsChecked(), strSUownerName, strSUname, specialUnit.Power, nil, specialUnit.Power, nil, specialUnit.Power, 0, nil, 10000, false, false, false, true, false, nil, "Stage "..specialUnit.Stage.." of 3");
			elseif (specialUnit.proxyType == "CustomSpecialUnit") then
				displaySpecialUnitProperties (UIdisplay, strDisplayType, cboxVerbose.GetIsChecked(), strSUownerName, strSUname, specialUnit.AttackPower, specialUnit.AttackPowerPercentage, specialUnit.DefensePower, specialUnit.DefensePowerPercentage, specialUnit.DamageToKill, specialUnit.DamageAbsorbedWhenAttacked, specialUnit.Health, specialUnit.CombatOrder, specialUnit.CanBeGiftedWithGiftCard, specialUnit.CanBeTransferredToTeammate, specialUnit.CanBeAirliftedToTeammate, specialUnit.CanBeAirliftedToSelf, specialUnit.IsVisibleToAllPlayers, specialUnit.ModID, getUnitDescription (specialUnit));
			else
				UI.CreateLabel (UIdisplay).SetText("undefined unit type").SetColor(colors["Orange Red"]);
			end
		end
	end
end

--given 'result' (true/false) create label on container 'line' with text Yes in green or No in red respectively
function createLabel_TrueFalse_YesNo_GreenRed (line, result)
	if (result) then UI.CreateLabel (line).SetText("Yes").SetColor(colors.Green);
	else UI.CreateLabel (line).SetText("No").SetColor(colors.Red); end
end

function showCombatOrder_Window (rootParent, setMaxSize, setScrollable, game, close)
	UnitInspector_CombatOrderRoot = rootParent;
	setMaxSize (600, 600);
	CurrentDisplayRoot = UI.CreateVerticalLayoutGroup (UnitInspector_CombatOrderRoot);
end

function showCombatOrder()
	Game.CreateDialog (showCombatOrder_Window);
	intPlayerFilter = nil; --filter results for a specific player; nil = show all players

	local row = UI.CreateHorizontalLayoutGroup (CurrentDisplayRoot).SetFlexibleWidth (1);
	UI.CreateEmpty (row).SetFlexibleWidth (1); --pushes next element (button) to be right-aligned
	buttonPlayerFilter = UI.CreateButton (row).SetText ("Show results for all players").SetColor (colors.Cyan).SetOnClick (
		function ()
			local players = {}; --need to build a table of contiguous player objects; Game.Game.PlayingPlayers is non-contigous as the keys are the playerIDs
			for _,v in pairs (Game.Game.PlayingPlayers) do table.insert (players, v); end;
			table.sort (players, function (a, b) return a.DisplayName (nil, false) < b.DisplayName (nil, false); end);
			UI.PromptFromList ("Select the player to show results for", map (players, PlayerFilterButton_PlayerSelected));
		end
	);
	UI.CreateLabel (CurrentDisplayRoot).SetText ("Shows the order in which units take damage. Only includes units visible to you; other units might be hidden in fog").SetColor (colors.TextColor);
	populate_ShowCombatOrderDialog ();
end

function populate_ShowCombatOrderDialog ()
	if (UI.IsDestroyed (vertShowCombatOrderContent) == false) then UI.Destroy (vertShowCombatOrderContent); end
	vertShowCombatOrderContent = UI.CreateVerticalLayoutGroup (CurrentDisplayRoot).SetFlexibleWidth(1);
	local order = {[0] = {Units = {"Armies"}, Positions = {}}};
	for _, terr in pairs (Game.LatestStanding.Territories) do
		if (not tableIsEmpty (terr.NumArmies.SpecialUnits)) then
			for _, unit in pairs (terr.NumArmies.SpecialUnits) do
				if order[unit.CombatOrder] == nil then order[unit.CombatOrder] = {Units = {}, Positions = {}}; end

				-- if player filter was selected, only provide results for that player
				if (intPlayerFilter == nil or unit.OwnerID == intPlayerFilter) then
					table.insert (order[unit.CombatOrder].Units, unit);

					if (not valueInTable (order[unit.CombatOrder].Positions, terr.ID)) then
						table.insert (order[unit.CombatOrder].Positions, terr.ID);
					end
				end
			end
		end
	end

	local cos = {};
	local t = {};
	for co, arr in pairs (order) do
		local i = 1;
		for i2, v in pairs (cos) do
			if v > co then
				break;
			end
			i = i + 1;
		end
		table.insert (cos, i, co);
		arr.CombatOrder = co;
		table.insert (t, i, arr);
	end
	order = t;

	UI.CreateEmpty (vertShowCombatOrderContent).SetPreferredHeight(10);

	local c = 1;
	for k, arr in pairs (order) do
		local line = UI.CreateHorizontalLayoutGroup (vertShowCombatOrderContent).SetFlexibleWidth(1);
		--UI.CreateLabel (line).SetText(c .. ". [".. arr.CombatOrder .."]").SetColor(colors.TextColor);
		UI.CreateLabel (line).SetText (c .. ". ").SetColor (colors.TextColor);

		local t = {};
		for _, unit in pairs (arr.Units) do
			if not valueInTable (t, getUnitName (unit)) then
				table.insert (t, getUnitName (unit));
			end
		end
		local label = UI.CreateLabel (line).SetText (table.concat (t, ", "));
		if sp ~= nil and arr.CombatOrder == sp.CombatOrder then
			label.SetColor (colors.Green);
		else
			label.SetColor ("#EEEEEE");
		end
		UI.CreateEmpty (line).SetFlexibleWidth (1);
		UI.CreateLabel (line).SetText ("[".. arr.CombatOrder .."]").SetColor (colors.TextColor);
		local whereButton = UI.CreateButton (line).SetText ("Where?").SetColor (colors.Blue).SetOnClick (function() Game.HighlightTerritories (weedDupes (arr.Positions)); for _, terrID in pairs (arr.Positions) do Game.CreateLocatorCircle (Game.Map.Territories[terrID].MiddlePointX, Game.Map.Territories[terrID].MiddlePointY); end; end);
		if (arr.CombatOrder == 0 and #arr.Units == 1) then whereButton.SetInteractable (false); end;

		c = c + 1;
	end
end

function PlayerFilterButton_PlayerSelected (player)
	local name = player.DisplayName (nil, false);
	local ret = {};

	ret ["player"] = player.ID;
	ret ["selected"] = function ()
		intPlayerFilter = player.ID;
		buttonPlayerFilter.SetText ("Show results for player: " .. player.DisplayName (nil, false));
		populate_ShowCombatOrderDialog (); --repopulate the dialog filtered for the selected player
	end
	return ret;
end

function weedDupes (arrSource)
	local arr = {};
	for _, v in pairs(arrSource) do
		if not valueInTable(arr, v) then
			table.insert(arr, v);
		end
	end
	return arr;
end

function getUnitName(sp)
	if type(sp) == type("") then return sp; end
	if sp.proxyType == "CustomSpecialUnit" then
		if (sp.Health==nil) then return sp.Name or "[No name]";
		else return (sp.Name .. " [health "..sp.Health.."]" or "[No name]"); end
	else
		return getReadableString(sp.proxyType);
	end
end

function getReadableString(s)
	local ret = string.upper(string.sub(s, 1, 1));
	for i = 2, #s do
		local c = string.sub(s, i, i);
		if c ~= string.lower(c) or tonumber(c) ~= nil then
			ret = ret .. " " .. string.lower(c);
		else
			ret = ret .. c;
		end
	end
	return ret;
end

function getOwnerColor(sp)
	if sp.OwnerID ~= WL.PlayerID.Neutral then
		return Game.Game.Players[sp.OwnerID].Color.HtmlColor;
	else
		return colors.TextColor;
	end
end

---Returns a table with all available colors for buttons
---@return table<string, string>
---```
--- --Stores the table in a global variable to allow access to it everywhere
--- colors = GetColors();
--- print(colors.Blue);     -- Prints "#0000FF"
---```
function GetColors()
	local colors = {};					-- Stores all the built-in colors (player colors only)
	colors.Blue = "#0000FF"; colors.Purple = "#59009D"; colors.Orange = "#FF7D00"; colors["Dark Gray"] = "#606060"; colors["Hot Pink"] = "#FF697A"; colors["Sea Green"] = "#00FF8C"; colors.Teal = "#009B9D"; colors["Dark Magenta"] = "#AC0059"; colors.Yellow = "#FFFF00"; colors.Ivory = "#FEFF9B"; colors["Electric Purple"] = "#B70AFF"; colors["Deep Pink"] = "#FF00B1"; colors.Aqua = "#4EFFFF"; colors["Dark Green"] = "#008000"; colors.Red = "#FF0000"; colors.Green = "#00FF05"; colors["Saddle Brown"] = "#94652E"; colors["Orange Red"] = "#FF4700"; colors["Light Blue"] = "#23A0FF"; colors.Orchid = "#FF87FF"; colors.Brown = "#943E3E"; colors["Copper Rose"] = "#AD7E7E"; colors.Tan = "#FFAF56"; colors.Lime = "#8EBE57"; colors["Tyrian Purple"] = "#990024"; colors["Mardi Gras"] = "#880085"; colors["Royal Blue"] = "#4169E1"; colors["Wild Strawberry"] = "#FF43A4"; colors["Smoky Black"] = "#100C08"; colors.Goldenrod = "#DAA520"; colors.Cyan = "#00FFFF"; colors.Artichoke = "#8F9779"; colors["Rain Forest"] = "#00755E"; colors.Peach = "#FFE5B4"; colors["Apple Green"] = "#8DB600"; colors.Viridian = "#40826D"; colors.Mahogany = "#C04000"; colors["Pink Lace"] = "#FFDDF4"; colors.Bronze = "#CD7F32"; colors["Wood Brown"] = "#C19A6B"; colors.Tuscany = "#C09999"; colors["Acid Green"] = "#B0BF1A"; colors.Amazon = "#3B7A57"; colors["Army Green"] = "#4B5320"; colors["Donkey Brown"] = "#664C28"; colors.Cordovan = "#893F45"; colors.Cinnamon = "#D2691E"; colors.Charcoal = "#36454F"; colors.Fuchsia = "#FF00FF"; colors["Screamin' Green"] = "#76FF7A"; colors.TextColor = "#DDDDDD";
	return colors;
end

function getPlayerName_Dutch_useUtilitiesVersionInstead(playerID)
	if playerID ~= WL.PlayerID.Neutral then
		return Game.Game.Players[playerID].DisplayName(nil, true);
	else
		return "Neutral";
	end
end

function DELME_getUnitDescription_causesCrashWithDragons (sp) --(why? happens even with native Essentials mod itself)
	if sp.ModData ~= nil then
		-- print("Has mod data");
		-- print (sp.ModData);
		local data = DataConverter.StringToData(sp.ModData);
		if data.Essentials ~= nil and data.Essentials.UnitDescription ~= nil then
			return subtitudeData(sp, data, tostring(data.Essentials.UnitDescription));
		elseif data.UnitDescription ~= nil then		-- Old version (V0)
			return subtitudeData(sp, data, tostring(data.UnitDescription));
		else
			return "This unit does not have a unit description.";
		end
		print("Has no unit description");
	end
	return "This unit does not have a description. Please read the mod description of the mod that created this unit to get to know more about it";
end

function getUnitDescription(sp)
	if (sp.ModData ~= nil) then
		--print("Has mod data");
		-- local data = DataConverter.StringToData(sp.ModData);
		-- if data.Essentials ~= nil and data.Essentials.UnitDescription ~= nil then
		-- 	return subtitudeData(sp, data, tostring(data.Essentials.UnitDescription));
		-- elseif data.UnitDescription ~= nil then		-- Old version (V0)
		-- 	return subtitudeData(sp, data, tostring(data.UnitDescription));
		-- else
		-- 	return sp.ModData;
		-- 	--return "This unit does not have a unit description.";
		-- end
		-- print("Has no unit description");
		return sp.ModData;
	end
	-- return "This unit does not have a description. Please read the mod description of the mod that created this unit to get to know more about it";
	return ("[empty]");
end

function DELME_subtitudeData(sp, data, text)
	local commandMap = {
		Health = function(n) return tostring(sp.Health); end,
		Player = function(n) 
						if sp.OwnerID == WL.PlayerID.Neutral then return "Neutral"; end
						for pID, p in pairs(Game.Game.Players) do
							if pID == sp.OwnerID then
								return p.DisplayName(nil, false);
							end
						end
						return "Player"
					end,
		DefensePower = function(n) return tostring(sp.DefensePower); end,
		AttackPower = function(n) return tostring(sp.AttackPower); end,
		DamageToKill = function(n) return tostring(sp.DamageToKill); end,
		DamageAbsorbedWhenAttacked = function(n) return tostring(sp.DamageAbsorbedWhenAttacked); end,
		DefensePowerPercentage = function(n) return tostring(round(sp.DefensePowerPercentage, 2)); end,
		AttackPowerPercentage = function(n) return tostring(round(sp.AttackPowerPercentage, 2)); end,
		CombatOrder = function(n) return tostring(sp.CombatOrder); end,
		Name = function(n) return tostring(sp.Name); end,
		TextOverHeadOpt = function(n) return tostring(sp.TextOverHeadOpt); end
	};

	for name, f in pairs(commandMap) do
		-- print("{{" .. name .. "}}");
		text = string.gsub(text, "{{" .. name .. "}}", f);
	end

	local limit = 100;
	while string.find(text, "{{[%w/]+}}") do
		local start, ending = string.find(text, "{{[%w/]+}}");
		if start ~= nil or ending ~= nil then 
			local path = string.sub(text, start + 2, ending - 2);
			if path ~= nil then 
				local pathComponents = split(path, "/");
				if pathComponents ~= nil then 
					local v = data;
					for _, component in ipairs(pathComponents) do
						if v[component] == nil then break; end
						v = v[component];
					end
					if v ~= nil and v ~= data then 
						text = string.gsub(text, "{{" .. path .."}}", tostring(v));
					end
				end
			end
		end
		if string.find(text, "{{[%w/]+}}") == start then
			text = string.gsub(text, "{{[%w/]+}}", "[nil]", 1);
		end
		limit = limit - 1;
		if limit == 0 then break; end
	end

	return text;
end

--[[
card data:
846: 18 cards total
846: [PresentMenuUI] CARD OVERVIEW
846: [PresentMenuUI] CARD OVERVIEW
846: 1
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDA9
846:   [readablekeys_value] key#==1:: key==FriendlyDescription:: value==Play this card to gain an extra 5 armies
846:   [readablekeys_value] key#==2:: key==CardID:: value==1
846:   [readablekeys_value] key#==3:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==4:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==5:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==6:: key==Description:: value==In 3 pieces for 5 armies (minimum 1 piece per turn, starts with 8 pieces)
846:   [readablekeys_value] key#==7:: key==Mode:: value==0
846:   [readablekeys_value] key#==8:: key==FixedArmies:: value==5
846:   [readablekeys_value] key#==9:: key==ProgressivePercentage:: value==0
846:   [readablekeys_value] key#==10:: key==ID:: value==1
846:   [readablekeys_value] key#==11:: key==NumPieces:: value==3
846:   [readablekeys_value] key#==12:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==13:: key==InitialPieces:: value==8
846:   [readablekeys_value] key#==14:: key==Weight:: value==1
846:   [readablekeys_value] key#==15:: key==proxyType:: value==CardGameReinforcement
846:   [readablekeys_value] key#==16:: key==readonly:: value==true
846:   [readablekeys_table] key#==17:: key==readableKeys:: value=={  1 = FriendlyDescription,  2 = CardID,  3 = IsStoredInActiveOrders,  4 = ActiveOrderDuration,  5 = ActiveCardExpireBehavior,  6 = Description,  7 = Mode,  8 = FixedArmies,  9 = ProgressivePercentage,  10 = ID,  11 = NumPieces,  12 = MinimumPiecesPerTurn,  13 = InitialPieces,  14 = Weight,  15 = proxyType,  16 = readonly,  17 = readableKeys,  18 = writableKeys,}
846:   [readablekeys_table] key#==18:: key==writableKeys:: value=={  1 = Mode,  2 = FixedArmies,  3 = ProgressivePercentage,  4 = NumPieces,  5 = MinimumPiecesPerTurn,  6 = InitialPieces,  7 = Weight,}
846:   [writablekeys_value] key#==1:: key==Mode:: value==0
846:   [writablekeys_value] key#==2:: key==FixedArmies:: value==5
846:   [writablekeys_value] key#==3:: key==ProgressivePercentage:: value==0
846:   [writablekeys_value] key#==4:: key==NumPieces:: value==3
846:   [writablekeys_value] key#==5:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==6:: key==InitialPieces:: value==8
846:   [writablekeys_value] key#==7:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221749
846: 1000013	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDB9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Start a forest fire that spreads each turn
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==10
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000013
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 20 pieces Start a forest fire that spreads each turn (minimum 1 piece per turn, starts with 111 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Forest Fire
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Start a forest fire that spreads each turn
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==forest fire_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==10
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000013
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==20
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==111
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Forest Fire
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Start a forest fire that spreads each turn
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==forest fire_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==10
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==20
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==111
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221750
846: 1000012	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDC9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Launch an attack on a territory that you don't need to border
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000012
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 19 pieces Launch an attack on a territory that you don't need to border (minimum 1 piece per turn, starts with 110 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Airstrike
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Launch an attack on a territory that you don't need to border
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==airstrike_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==-1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000012
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==19
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==110
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Airstrike
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Launch an attack on a territory that you don't need to border
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==airstrike_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==-1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==19
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==110
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221751
846: 1000011	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDD9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Take ownership of a neutral territory. This can be done on either natural neutral territories, or territories that were Neutralized (used a Neutralize card).
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000011
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 14 pieces Take ownership of a neutral territory. This can be done on either natural neutral territories, or territories that were Neutralized (used a Neutralize card). (minimum 1 piece per turn, starts with 105 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Deneutralize
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Take ownership of a neutral territory. This can be done on either natural neutral territories, or territories that were Neutralized (used a Neutralize card).
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==deneutralize_greenback2_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==-1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000011
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==14
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==105
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Deneutralize
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Take ownership of a neutral territory. This can be done on either natural neutral territories, or territories that were Neutralized (used a Neutralize card).
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==deneutralize_greenback2_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==-1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==14
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==105
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221752
846: 1000010	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDE9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Turn a territory owned by a player to neutral for 3 turns. If it is still neutral at that time, it will revert ownership to the prior owner.

Territories with commanders or other special units can be targeted.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==3
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000010
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 13 pieces Turn a territory owned by a player to neutral for 3 turns. If it is still neutral at that time, it will revert ownership to the prior owner.

Territories with commanders or other special units can be targeted. (minimum 1 piece per turn, starts with 114 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Neutralize
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Turn a territory owned by a player to neutral for 3 turns. If it is still neutral at that time, it will revert ownership to the prior owner.

Territories with commanders or other special units can be targeted.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==neutralize_greyback2_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==3
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000010
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==13
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==114
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Neutralize
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Turn a territory owned by a player to neutral for 3 turns. If it is still neutral at that time, it will revert ownership to the prior owner.

Territories with commanders or other special units can be targeted.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==neutralize_greyback2_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==3
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==13
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==114
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221753
846: 6
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFDF9
846:   [readablekeys_value] key#==1:: key==FriendlyDescription:: value==Play this card to do a one-time transfer between any two of your territories.
846:   [readablekeys_value] key#==2:: key==CardID:: value==6
846:   [readablekeys_value] key#==3:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==4:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==5:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==6:: key==Description:: value==In 5 pieces (minimum 1 piece per turn, starts with 8 pieces)
846:   [readablekeys_value] key#==7:: key==ID:: value==6
846:   [readablekeys_value] key#==8:: key==NumPieces:: value==5
846:   [readablekeys_value] key#==9:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==10:: key==InitialPieces:: value==8
846:   [readablekeys_value] key#==11:: key==Weight:: value==1
846:   [readablekeys_value] key#==12:: key==proxyType:: value==CardGameAirlift
846:   [readablekeys_value] key#==13:: key==readonly:: value==true
846:   [readablekeys_table] key#==14:: key==readableKeys:: value=={  1 = FriendlyDescription,  2 = CardID,  3 = IsStoredInActiveOrders,  4 = ActiveOrderDuration,  5 = ActiveCardExpireBehavior,  6 = Description,  7 = ID,  8 = NumPieces,  9 = MinimumPiecesPerTurn,  10 = InitialPieces,  11 = Weight,  12 = proxyType,  13 = readonly,  14 = readableKeys,  15 = writableKeys,}
846:   [readablekeys_table] key#==15:: key==writableKeys:: value=={  1 = NumPieces,  2 = MinimumPiecesPerTurn,  3 = InitialPieces,  4 = Weight,}
846:   [writablekeys_value] key#==1:: key==NumPieces:: value==5
846:   [writablekeys_value] key#==2:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==3:: key==InitialPieces:: value==8
846:   [writablekeys_value] key#==4:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221754
846: 1000009	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE09
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Receive whole cards and/or card pieces of a card of your choice.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000009
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Receive whole cards and/or card pieces of a card of your choice. (minimum 1 piece per turn, starts with 202 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Card Piece
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Receive whole cards and/or card pieces of a card of your choice.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==Card Pieces_greenback_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==-1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000009
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==202
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Card Piece
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Receive whole cards and/or card pieces of a card of your choice.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==Card Pieces_greenback_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==-1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==202
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221755
846: 7
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE19
846:   [readablekeys_value] key#==1:: key==FriendlyDescription:: value==Play this card to give one of your territories and all armies on it to another player.  Most useful with teams.
846:   [readablekeys_value] key#==2:: key==CardID:: value==7
846:   [readablekeys_value] key#==3:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==4:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==5:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==6:: key==Description:: value==In 9 pieces (minimum 1 piece per turn, starts with 90 pieces)
846:   [readablekeys_value] key#==7:: key==ID:: value==7
846:   [readablekeys_value] key#==8:: key==NumPieces:: value==9
846:   [readablekeys_value] key#==9:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==10:: key==InitialPieces:: value==90
846:   [readablekeys_value] key#==11:: key==Weight:: value==1
846:   [readablekeys_value] key#==12:: key==proxyType:: value==CardGameGift
846:   [readablekeys_value] key#==13:: key==readonly:: value==true
846:   [readablekeys_table] key#==14:: key==readableKeys:: value=={  1 = FriendlyDescription,  2 = CardID,  3 = IsStoredInActiveOrders,  4 = ActiveOrderDuration,  5 = ActiveCardExpireBehavior,  6 = Description,  7 = ID,  8 = NumPieces,  9 = MinimumPiecesPerTurn,  10 = InitialPieces,  11 = Weight,  12 = proxyType,  13 = readonly,  14 = readableKeys,  15 = writableKeys,}
846:   [readablekeys_table] key#==15:: key==writableKeys:: value=={  1 = NumPieces,  2 = MinimumPiecesPerTurn,  3 = InitialPieces,  4 = Weight,}
846:   [writablekeys_value] key#==1:: key==NumPieces:: value==9
846:   [writablekeys_value] key#==2:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==3:: key==InitialPieces:: value==90
846:   [writablekeys_value] key#==4:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221756
846: 1000008	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE29
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Create a special unit that does no damage but cannot be killed. Monoliths last 3 turns before expiring.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==3
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000008
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Create a special unit that does no damage but cannot be killed. Monoliths last 3 turns before expiring. (minimum 1 piece per turn, weight is 12, starts with 135 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Monolith
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Create a special unit that does no damage but cannot be killed. Monoliths last 3 turns before expiring.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==monolith v2 130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==3
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000008
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==135
846:   [readablekeys_value] key#==17:: key==Weight:: value==12
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Monolith
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Create a special unit that does no damage but cannot be killed. Monoliths last 3 turns before expiring.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==monolith v2 130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==3
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==135
846:   [writablekeys_value] key#==9:: key==Weight:: value==12
846: [base_value] key==__proxyID:: value==221757
846: 1000007	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE39
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Transform a territory into quicksand for 9 turns.

Attacks and transfers into the territory can still occur, but none can be executed from the territory while quicksand remains active. Units caught in quicksand also do 0.100000001490116% less damage to attackers, and sustain 0.100000001490116% more damage when attacked.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==9
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000007
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 18 pieces Transform a territory into quicksand for 9 turns.

Attacks and transfers into the territory can still occur, but none can be executed from the territory while quicksand remains active. Units caught in quicksand also do 0.100000001490116% less damage to attackers, and sustain 0.100000001490116% more damage when attacked. (minimum 1 piece per turn, starts with 109 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Quicksand
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Transform a territory into quicksand for 9 turns.

Attacks and transfers into the territory can still occur, but none can be executed from the territory while quicksand remains active. Units caught in quicksand also do 0.100000001490116% less damage to attackers, and sustain 0.100000001490116% more damage when attacked.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==quicksand_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==9
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000007
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==18
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==109
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Quicksand
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Transform a territory into quicksand for 9 turns.

Attacks and transfers into the territory can still occur, but none can be executed from the territory while quicksand remains active. Units caught in quicksand also do 0.100000001490116% less damage to attackers, and sustain 0.100000001490116% more damage when attacked.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==quicksand_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==9
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==18
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==109
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221758
846: 1000006	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE49
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Cause a tornado to develop on a territory, causing 10 damage for 3 turns.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==3
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000006
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Cause a tornado to develop on a territory, causing 10 damage for 3 turns. (minimum 1 piece per turn, starts with 203 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Tornado
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Cause a tornado to develop on a territory, causing 10 damage for 3 turns.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==tornado_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==3
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000006
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==203
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Tornado
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Cause a tornado to develop on a territory, causing 10 damage for 3 turns.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==tornado_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==3
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==203
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221759
846: 1000005	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE59
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Cause an earthquake that ravages all territories owned by a target player for 3 turns. 
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==3
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000005
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Cause an earthquake that ravages all territories owned by a target player for 3 turns.  (minimum 1 piece per turn, starts with 201 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Earthquake
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Cause an earthquake that ravages all territories owned by a target player for 3 turns. 
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==earthquake_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==3
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000005
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==201
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Earthquake
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Cause an earthquake that ravages all territories owned by a target player for 3 turns. 
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==earthquake_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==3
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==201
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221760
846: 1000004	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE69
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Block an opponent from playing cards for 5 turns.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==5
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000004
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 15 pieces Block an opponent from playing cards for 5 turns. (minimum 1 piece per turn, starts with 106 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Card Block
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Block an opponent from playing cards for 5 turns.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==Card Block_blueback_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==5
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000004
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==15
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==106
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Card Block
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Block an opponent from playing cards for 5 turns.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==Card Block_blueback_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==5
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==15
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==106
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221761
846: 12
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE79
846:   [readablekeys_value] key#==1:: key==MultiplyPercentage:: value==400%
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Play this card to change one of your territories to a neutral and multiply its armies by 400% at the end of your turn.
846:   [readablekeys_value] key#==3:: key==CardID:: value==12
846:   [readablekeys_value] key#==4:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==5:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 8 pieces to multiply armies by 400% (minimum 1 piece per turn, starts with 80 pieces)
846:   [readablekeys_value] key#==8:: key==MultiplyAmount:: value==4
846:   [readablekeys_value] key#==9:: key==ID:: value==12
846:   [readablekeys_value] key#==10:: key==NumPieces:: value==8
846:   [readablekeys_value] key#==11:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==12:: key==InitialPieces:: value==80
846:   [readablekeys_value] key#==13:: key==Weight:: value==1
846:   [readablekeys_value] key#==14:: key==proxyType:: value==CardGameBlockade
846:   [readablekeys_value] key#==15:: key==readonly:: value==true
846:   [readablekeys_table] key#==16:: key==readableKeys:: value=={  1 = MultiplyPercentage,  2 = FriendlyDescription,  3 = CardID,  4 = IsStoredInActiveOrders,  5 = ActiveOrderDuration,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = MultiplyAmount,  9 = ID,  10 = NumPieces,  11 = MinimumPiecesPerTurn,  12 = InitialPieces,  13 = Weight,  14 = proxyType,  15 = readonly,  16 = readableKeys,  17 = writableKeys,}
846:   [readablekeys_table] key#==17:: key==writableKeys:: value=={  1 = MultiplyAmount,  2 = NumPieces,  3 = MinimumPiecesPerTurn,  4 = InitialPieces,  5 = Weight,}
846:   [writablekeys_value] key#==1:: key==MultiplyAmount:: value==4
846:   [writablekeys_value] key#==2:: key==NumPieces:: value==8
846:   [writablekeys_value] key#==3:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==4:: key==InitialPieces:: value==80
846:   [writablekeys_value] key#==5:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221762
846: 1000003	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE89
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Create a special unit that does no damage but has low combat order, preventing capture temporarily. Shields last 1 turn before expiring.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000003
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Create a special unit that does no damage but has low combat order, preventing capture temporarily. Shields last 1 turn before expiring. (minimum 1 piece per turn, starts with 137 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Shield
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Create a special unit that does no damage but has low combat order, preventing capture temporarily. Shields last 1 turn before expiring.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==shield_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000003
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==137
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Shield
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Create a special unit that does no damage but has low combat order, preventing capture temporarily. Shields last 1 turn before expiring.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==shield_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==137
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221763
846: 1000002	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFE99
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Isolate a territory for 7 turns.

No units can attack or transfer to or from the territory during this duration.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==7
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000002
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 12 pieces Isolate a territory for 7 turns.

No units can attack or transfer to or from the territory during this duration. (minimum 1 piece per turn, starts with 103 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Isolation
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Isolate a territory for 7 turns.

No units can attack or transfer to or from the territory during this duration.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==isolation_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==7
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000002
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==12
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==103
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Isolation
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Isolate a territory for 7 turns.

No units can attack or transfer to or from the territory during this duration.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==isolation_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==7
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==12
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==103
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221764
846: 1000001	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFEA9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Invoke pestilence on another player, reducing each of their territories by 5 units for 1 turn.

If a territory is reduced to 0 armies, it will turn neutral.

Special units are not affected by Pestilence, and will prevent a territory from turning to neutral.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000001
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==true
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 11 pieces Invoke pestilence on another player, reducing each of their territories by 5 units for 1 turn.

If a territory is reduced to 0 armies, it will turn neutral.

Special units are not affected by Pestilence, and will prevent a territory from turning to neutral. (minimum 1 piece per turn, starts with 102 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Pestilence
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Invoke pestilence on another player, reducing each of their territories by 5 units for 1 turn.

If a territory is reduced to 0 armies, it will turn neutral.

Special units are not affected by Pestilence, and will prevent a territory from turning to neutral.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==pestilence_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000001
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==11
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==102
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Pestilence
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Invoke pestilence on another player, reducing each of their territories by 5 units for 1 turn.

If a territory is reduced to 0 armies, it will turn neutral.

Special units are not affected by Pestilence, and will prevent a territory from turning to neutral.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==pestilence_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==11
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==102
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221765
846: 1000000	custom card
846: [cards] object=card def, tablelength==1::
846: [proactive display attempt] value==table: 001AFEB9
846:   [readablekeys_value] key#==1:: key==ModID:: value==846
846:   [readablekeys_value] key#==2:: key==FriendlyDescription:: value==Launch a nuke on any territory on the map. You do not need to border the territory, nor do you need visibility to the territory.

The epicenter (targeted territory) will sustain 100% + 3 fixed damage.

Directly bordering territories will sustain 50% + 3 fixed damage, and the effect will continue outward for an additional 2 territories, reducing in amount by 25% each time.

Friendly Fire is enabled, so you will damage yourself if you own one of the impacted territories.

Damage from a nuke occurs during the BombCards phase of a turn.
846:   [readablekeys_value] key#==3:: key==ActiveOrderDuration:: value==-1
846:   [readablekeys_value] key#==4:: key==CardID:: value==1000000
846:   [readablekeys_value] key#==5:: key==IsStoredInActiveOrders:: value==false
846:   [readablekeys_value] key#==6:: key==ActiveCardExpireBehavior:: value==0
846:   [readablekeys_value] key#==7:: key==Description:: value==In 10 pieces Launch a nuke on any territory on the map. You do not need to border the territory, nor do you need visibility to the territory.

The epicenter (targeted territory) will sustain 100% + 3 fixed damage.

Directly bordering territories will sustain 50% + 3 fixed damage, and the effect will continue outward for an additional 2 territories, reducing in amount by 25% each time.

Friendly Fire is enabled, so you will damage yourself if you own one of the impacted territories.

Damage from a nuke occurs during the BombCards phase of a turn. (minimum 1 piece per turn, starts with 101 pieces)
846:   [readablekeys_value] key#==8:: key==Name:: value==Nuke
846:   [readablekeys_value] key#==9:: key==CustomCardDescription:: value==Launch a nuke on any territory on the map. You do not need to border the territory, nor do you need visibility to the territory.

The epicenter (targeted territory) will sustain 100% + 3 fixed damage.

Directly bordering territories will sustain 50% + 3 fixed damage, and the effect will continue outward for an additional 2 territories, reducing in amount by 25% each time.

Friendly Fire is enabled, so you will damage yourself if you own one of the impacted territories.

Damage from a nuke occurs during the BombCards phase of a turn.
846:   [readablekeys_value] key#==10:: key==ImageFilename:: value==nuke_card_image_130x180.png
846:   [readablekeys_value] key#==11:: key==ActiveDuration:: value==-1
846:   [readablekeys_value] key#==12:: key==ExpireBehavior:: value==1
846:   [readablekeys_value] key#==13:: key==ID:: value==1000000
846:   [readablekeys_value] key#==14:: key==NumPieces:: value==10
846:   [readablekeys_value] key#==15:: key==MinimumPiecesPerTurn:: value==1
846:   [readablekeys_value] key#==16:: key==InitialPieces:: value==101
846:   [readablekeys_value] key#==17:: key==Weight:: value==1
846:   [readablekeys_value] key#==18:: key==proxyType:: value==CardGameCustom
846:   [readablekeys_value] key#==19:: key==readonly:: value==true
846:   [readablekeys_table] key#==20:: key==readableKeys:: value=={  1 = ModID,  2 = FriendlyDescription,  3 = ActiveOrderDuration,  4 = CardID,  5 = IsStoredInActiveOrders,  6 = ActiveCardExpireBehavior,  7 = Description,  8 = Name,  9 = CustomCardDescription,  10 = ImageFilename,  11 = ActiveDuration,  12 = ExpireBehavior,  13 = ID,  14 = NumPieces,  15 = MinimumPiecesPerTurn,  16 = InitialPieces,  17 = Weight,  18 = proxyType,  19 = readonly,  20 = readableKeys,  21 = writableKeys,}
846:   [readablekeys_table] key#==21:: key==writableKeys:: value=={  1 = Name,  2 = CustomCardDescription,  3 = ImageFilename,  4 = ActiveDuration,  5 = ExpireBehavior,  6 = NumPieces,  7 = MinimumPiecesPerTurn,  8 = InitialPieces,  9 = Weight,}
846:   [writablekeys_value] key#==1:: key==Name:: value==Nuke
846:   [writablekeys_value] key#==2:: key==CustomCardDescription:: value==Launch a nuke on any territory on the map. You do not need to border the territory, nor do you need visibility to the territory.

The epicenter (targeted territory) will sustain 100% + 3 fixed damage.

Directly bordering territories will sustain 50% + 3 fixed damage, and the effect will continue outward for an additional 2 territories, reducing in amount by 25% each time.

Friendly Fire is enabled, so you will damage yourself if you own one of the impacted territories.

Damage from a nuke occurs during the BombCards phase of a turn.
846:   [writablekeys_value] key#==3:: key==ImageFilename:: value==nuke_card_image_130x180.png
846:   [writablekeys_value] key#==4:: key==ActiveDuration:: value==-1
846:   [writablekeys_value] key#==5:: key==ExpireBehavior:: value==1
846:   [writablekeys_value] key#==6:: key==NumPieces:: value==10
846:   [writablekeys_value] key#==7:: key==MinimumPiecesPerTurn:: value==1
846:   [writablekeys_value] key#==8:: key==InitialPieces:: value==101
846:   [writablekeys_value] key#==9:: key==Weight:: value==1
846: [base_value] key==__proxyID:: value==221766
846: 18 cards total
846: [all cards] object=game.Settings.Cards, tablelength==18::
846: [proactive display attempt] value==table: 001AFECE
846: [invalid/empty object] object=={}  [empty table]
]]
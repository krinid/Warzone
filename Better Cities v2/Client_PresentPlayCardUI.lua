--Called when the player attempts to play your card.  You can call playCard directly if no UI is needed, or you can call game.CreateDialog to present the player with options.
function Client_PresentPlayCardUI(game, cardInstance, playCard)
	--when dealing with multiple cards in a single mod, observe game.Settings.Cards[cardInstance.CardID].Name to identify which one was played

	if (game.Us == nil) then return; end --technically not required b/c spectators could never initiative this function (requires playing a Card, which they can't do b/c they're not in the game)

	WZcolours = getColours (); --set global variable for WZ usable colours for buttons;

	strPlayerName_cardPlayer = game.Us.DisplayName (nil, false);
	intPlayerID_cardPlayer = game.Us.PlayerID;

	strCardBeingPlayed = game.Settings.Cards[cardInstance.CardID].Name;
	print ("PLAY CARD="..strCardBeingPlayed.."::");

	if (strCardBeingPlayed == "Found City Card") then play_FoundCity_card (game, cardInstance, playCard);
	elseif (strCardBeingPlayed == "Develop City Card") then play_DevelopCity_card (game, cardInstance, playCard);
	end
end

function play_FoundCity_card (game, cardInstance, playCard)
	print("[FOUND CITY] card play clicked, played by=" .. strPlayerName_cardPlayer .. "::");

	game.CreateDialog(function(rootParent, setMaxSize, setScrollable, game, close)
		setMaxSize(400, 600);
		local vert = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth(1);
		UI.CreateLabel (vert).SetText ("[FOUND CITY]\n\n").SetColor (getColourCode("card play heading"));
		-- local strFoundCityCardDesc = "Play this card to create a new city on a territory that doesn't have any cities yet. " ..tostring (sliderEMBCard.GetValue ()).. " new cities will be created.";
		-- UI.CreateLabel (vert).SetText ("Create a new city on a territory that has no cities yet. X cities will be created.\n");
		UI.CreateLabel (vert).SetText ("\n" ..game.Settings.Cards [cardInstance.CardID].FriendlyDescription.."\n \n");

		TargetTerritoryBtn = UI.CreateButton (vert).SetText ("Select Territory").SetOnClick (TargetTerritoryClicked).SetColor (getColourCode ("minor heading"));
		TargetTerritoryInstructionLabel = UI.CreateLabel(vert).SetText ("");
		TargetTerritoryClicked ("Select the territory you wish to found a new city on");

		UI.CreateButton (vert).SetText ("Play Card").SetColor (WZcolours ["Dark Green"]).SetOnClick (function()
			if (TargetTerritoryID == nil) then
				UI.Alert  ("No territory selected. Please select a territory.");
				return;
			end

			local boolTargetIsSelf = game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID == game.Us.ID;
			local boolTargetIsNeutral = game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID == WL.PlayerID.Neutral;
			local boolTaretIsTeammate = game.Us.Team ~= -1 and game.Game.Players [game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID].Team == game.Us.Team;
			-- local intDistanceToTarget = getDistanceToPlayersNearestTerritory (game, TargetTerritoryID, game.Us.ID);

			if (boolTargetIsSelf == false) then
				UI.Alert ("You can only found a city on a territory you own already.");
				return;
			end

			local strFoundCityMessage = strPlayerName_cardPlayer .. " plays a Found City card on " .. TargetTerritoryName;
			local jumpToActionSpotOpt = createJumpToLocationObject (game, TargetTerritoryID);
			local intTurnPhase = WL.TurnPhase.CardsWearOff; --EmergencyBlockadeCards; --(WL.TurnPhase.BombCards originally)
			-- UI.Alert (intTurnPhase.. ", " ..WL.TurnPhase.ToString (intTurnPhase));

			local territoryAnnotation = {[TargetTerritoryID] = WL.TerritoryAnnotation.Create ("Found City", 8, getColourInteger(0, 255, 0))}; --use Green for Found City
			playCard (strFoundCityMessage, "Better Cities v2|Found City|" .. TargetTerritoryID, intTurnPhase, territoryAnnotation, jumpToActionSpotOpt);
			close ();
		end);
	end);
end

function play_DevelopCity_card (game, cardInstance, playCard)
	print("[DEVELOP CITY] card play clicked, played by=" .. strPlayerName_cardPlayer .. "::");

	game.CreateDialog(function(rootParent, setMaxSize, setScrollable, game, close)
		setMaxSize(400, 600);
		local vert = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth(1);
		UI.CreateLabel (vert).SetText ("[DEVELOP CITY]\n\n").SetColor (getColourCode("card play heading"));
		-- local strFoundCityCardDesc = "Play this card to create a new city on a territory that doesn't have any cities yet. " ..tostring (sliderEMBCard.GetValue ()).. " new cities will be created.";
		-- UI.CreateLabel (vert).SetText ("Create a new city on a territory that has no cities yet. X cities will be created.\n");
		UI.CreateLabel (vert).SetText ("\n" ..game.Settings.Cards [cardInstance.CardID].FriendlyDescription.."\n \n");

		TargetTerritoryBtn = UI.CreateButton (vert).SetText ("Select Territory").SetOnClick (TargetTerritoryClicked).SetColor (getColourCode ("minor heading"));
		TargetTerritoryInstructionLabel = UI.CreateLabel(vert).SetText ("");
		TargetTerritoryClicked ("Select the territory you wish to develop an existing city on");

		UI.CreateButton (vert).SetText ("Play Card").SetColor (WZcolours ["Dark Green"]).SetOnClick (function()
			if (TargetTerritoryID == nil) then
				UI.Alert  ("No territory selected. Please select a territory.");
				return;
			end

			local boolTargetIsSelf = game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID == game.Us.ID;
			local boolTargetIsNeutral = game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID == WL.PlayerID.Neutral;
			local boolTaretIsTeammate = game.Us.Team ~= -1 and game.Game.Players [game.LatestStanding.Territories [TargetTerritoryID].OwnerPlayerID].Team == game.Us.Team;
			-- local intDistanceToTarget = getDistanceToPlayersNearestTerritory (game, TargetTerritoryID, game.Us.ID);

			if (boolTargetIsSelf == false) then
				UI.Alert ("You can only develop a city on a territory you own already that has at least 1 city on it.");
				return;
			end

			local strFoundCityMessage = strPlayerName_cardPlayer .. " plays a Develop City card on " .. TargetTerritoryName;
			local jumpToActionSpotOpt = createJumpToLocationObject (game, TargetTerritoryID);
			local intTurnPhase = WL.TurnPhase.CardsWearOff; --local intTurnPhase = WL.TurnPhase.EmergencyBlockadeCards; --(WL.TurnPhase.BombCards originally)
			-- UI.Alert (intTurnPhase.. ", " ..WL.TurnPhase.ToString (intTurnPhase));

			local territoryAnnotation = {[TargetTerritoryID] = WL.TerritoryAnnotation.Create ("Develop City", 8, getColourInteger(0, 255, 50))}; --use Green for Found City
			playCard (strFoundCityMessage, "Better Cities v2|Develop City|" .. TargetTerritoryID, intTurnPhase, territoryAnnotation, jumpToActionSpotOpt);
			close ();
		end);
	end);
end

--return true if player borders the territory; false otherwise
function doesPlayerBorderTerritory (game, intTerritoryID, intPlayerID)
	for _, conn in pairs (game.Map.Territories[intTerritoryID].ConnectedTo) do
		if (game.LatestStanding.Territories[conn.ID].OwnerPlayerID == intPlayerID) then return true; end
	end
	return false;
end

function TargetTerritoryClicked(strLabelText) --TargetTerritoryInstructionLabel, TargetTerritoryBtn)
	UI.InterceptNextTerritoryClick(TerritoryClicked);
	if strLabelText ~= nil then TargetTerritoryInstructionLabel.SetText(strLabelText); end --strLabelText==nil indicates that the label wasn't specified, reason is b/c was already applied in a previous operation, that this is a re-select of a territory, so no need to reapply the label as it's already there
	TargetTerritoryBtn.SetInteractable(false);
end

function TerritoryClicked(terrDetails)
	if (UI.IsDestroyed (TargetTerritoryBtn)) then return; end --if the button was destroyed, don't try to set it interactable
	TargetTerritoryBtn.SetInteractable(true);

	if (terrDetails == nil) then
		--The click request was cancelled.   Return to our default state.
		TargetTerritoryInstructionLabel.SetText("");
		TargetTerritoryID = nil;
		TargetTerritoryName = nil;
	else
		--Territory was clicked, remember its ID
		TargetTerritoryInstructionLabel.SetText("Selected territory: " .. terrDetails.Name);
		TargetTerritoryID = terrDetails.ID;
		TargetTerritoryName = terrDetails.Name;
	end
end

function TargetPlayerClicked(strTextLabel)
	local players = filter(Game.Game.Players, function (p) return p.ID ~= Game.Us.ID end);
	local options = map(players, PlayerButton);
	UI.PromptFromList(strTextLabel, options);
end

function PlayerButton(player)
	local name = player.DisplayName(nil, false);
	local ret = {};
	ret["text"] = name;
	ret["selected"] = function()
		TargetPlayerBtn.SetText(name);
		TargetPlayerID = player.ID;
	end
	return ret;
end

function getColours()
	local colors = {};					-- Stores all the built-in colors (player colors only)
	colors.Blue = "#0000FF"; colors.Purple = "#59009D"; colors.Orange = "#FF7D00"; colors["Dark Gray"] = "#606060"; colors["Hot Pink"] = "#FF697A"; colors["Sea Green"] = "#00FF8C"; colors.Teal = "#009B9D"; colors["Dark Magenta"] = "#AC0059"; colors.Yellow = "#FFFF00"; colors.Ivory = "#FEFF9B"; colors["Electric Purple"] = "#B70AFF"; colors["Deep Pink"] = "#FF00B1"; colors.Aqua = "#4EFFFF"; colors["Dark Green"] = "#008000"; colors.Red = "#FF0000"; colors.Green = "#00FF05"; colors["Saddle Brown"] = "#94652E"; colors["Orange Red"] = "#FF4700"; colors["Light Blue"] = "#23A0FF"; colors.Orchid = "#FF87FF"; colors.Brown = "#943E3E"; colors["Copper Rose"] = "#AD7E7E"; colors.Tan = "#FFAF56"; colors.Lime = "#8EBE57"; colors["Tyrian Purple"] = "#990024"; colors["Mardi Gras"] = "#880085"; colors["Royal Blue"] = "#4169E1"; colors["Wild Strawberry"] = "#FF43A4"; colors["Smoky Black"] = "#100C08"; colors.Goldenrod = "#DAA520"; colors.Cyan = "#00FFFF"; colors.Artichoke = "#8F9779"; colors["Rain Forest"] = "#00755E"; colors.Peach = "#FFE5B4"; colors["Apple Green"] = "#8DB600"; colors.Viridian = "#40826D"; colors.Mahogany = "#C04000"; colors["Pink Lace"] = "#FFDDF4"; colors.Bronze = "#CD7F32"; colors["Wood Brown"] = "#C19A6B"; colors.Tuscany = "#C09999"; colors["Acid Green"] = "#B0BF1A"; colors.Amazon = "#3B7A57"; colors["Army Green"] = "#4B5320"; colors["Donkey Brown"] = "#664C28"; colors.Cordovan = "#893F45"; colors.Cinnamon = "#D2691E"; colors.Charcoal = "#36454F"; colors.Fuchsia = "#FF00FF"; colors["Screamin' Green"] = "#76FF7A"; colors.TextColor = "#DDDDDD";
	return colors;
end

function getColourCode (itemName)
	if (itemName=="card play heading" or itemName=="main heading") then return "#0099FF"; --medium blue
	elseif (itemName=="error")  then return "#FF0000"; --red
	elseif (itemName=="subheading") then return "#FFFF00"; --yellow
	elseif (itemName=="minor heading") then return "#00FFFF"; --cyan
	elseif (itemName=="Card|Reinforcement") then return getColours()["Dark Green"]; --green
	elseif (itemName=="Card|Spy") then return getColours()["Red"]; --
	elseif (itemName=="Card|Emergency Blockade card") then return getColours()["Royal Blue"]; --
	elseif (itemName=="Card|OrderPriority") then return getColours()["Yellow"]; --
	elseif (itemName=="Card|OrderDelay") then return getColours()["Brown"]; --
	elseif (itemName=="Card|Airlift") then return "#777777"; --
	elseif (itemName=="Card|Gift") then return getColours()["Aqua"]; --
	elseif (itemName=="Card|Diplomacy") then return getColours()["Light Blue"]; --
	-- elseif (itemName=="Card|") then return getColours()["Medium Blue"]; --
	elseif (itemName=="Card|Sanctions") then return getColours()["Purple"]; --
	elseif (itemName=="Card|Reconnaissance") then return getColours()["Red"]; --
	elseif (itemName=="Card|Surveillance") then return getColours()["Red"]; --
	elseif (itemName=="Card|Blockade") then return getColours()["Blue"]; --
	elseif (itemName=="Card|Bomb") then return getColours()["Dark Magenta"]; --
	elseif (itemName=="Card|Nuke") then return getColours()["Tyrian Purple"]; --
	elseif (itemName=="Card|Airstrike") then return getColours()["Ivory"]; --
	elseif (itemName=="Card|Pestilence") then return getColours()["Lime"]; --
	elseif (itemName=="Card|Isolation") then return getColours()["Red"]; --
	elseif (itemName=="Card|Shield") then return getColours()["Aqua"]; --
	elseif (itemName=="Card|Monolith") then return getColours()["Hot Pink"]; --
	elseif (itemName=="Card|Card Block") then return getColours()["Light Blue"]; --
	elseif (itemName=="Card|Card Pieces") then return getColours()["Sea Green"]; --
	elseif (itemName=="Card|Card Hold") then return getColours()["Dark Gray"]; --
	elseif (itemName=="Card|Phantom") then return getColours()["Smoky Black"]; --
	elseif (itemName=="Card|Neutralize") then return getColours()["Dark Gray"]; --
	elseif (itemName=="Card|Deneutralize") then return getColours()["Green"]; --
	elseif (itemName=="Card|Earthquake") then return getColours()["Brown"]; --
	elseif (itemName=="Card|Tornado") then return getColours()["Charcoal"]; --
	elseif (itemName=="Card|Quicksand") then return getColours()["Saddle Brown"]; --
	elseif (itemName=="Card|Forest Fire") then return getColours()["Orange Red"]; --
	elseif (itemName=="Card|Resurrection") then return getColours()["Goldenrod"]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	-- elseif (itemName=="Card|") then return getColours()[""]; --
	else return "#AAAAAA"; --return light grey for everything else
	end
end

--given 0-255 RGB integers, return a single 24-bit integer
function getColourInteger (red, green, blue)
	return red*256^2 + green*256 + blue;
end

function createJumpToLocationObject (game, targetTerritoryID)
	if (game.Map.Territories[targetTerritoryID] == nil) then return WL.RectangleVM.Create(1,1,1,1); end --territory ID does not exist for this game/template/map, so just use 1,1,1,1 (should be on every map)
	return (WL.RectangleVM.Create(
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY,
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY));
end

-- return distance from specific territory to the nearest territory owned by specified player
-- returns:
--   intDistance, intClosestTerritoryID
--   -1, nil  --> if no territory found (player has no territories / unreachable)
function getDistanceToPlayersNearestTerritory (game, sourceTerritoryID, targetPlayerID)
	local arrTerrProcessed = {};        -- terrs already processed
	local arrTerrListToProcess = {};    -- terrs remaining to be processed (current depth layer)
	local intDepth = 0;

	arrTerrProcessed [sourceTerritoryID] = true;
	table.insert (arrTerrListToProcess, sourceTerritoryID);

	-- check depth 0 case (source itself)
	if (game.LatestStanding.Territories [sourceTerritoryID].OwnerPlayerID == targetPlayerID) then return 0, sourceTerritoryID; end

	while (#arrTerrListToProcess > 0) do
		local arrNextTerrList = {};
		intDepth = intDepth + 1;
		for _, terrID in ipairs (arrTerrListToProcess) do
			for neighbourTerrID, _ in pairs (game.Map.Territories [terrID].ConnectedTo) do
				if not arrTerrProcessed [neighbourTerrID] then
					arrTerrProcessed [neighbourTerrID] = true;
					-- ownership check
					if (game.LatestStanding.Territories [neighbourTerrID].OwnerPlayerID == targetPlayerID) then
						return intDepth, neighbourTerrID; -- nearest match (guaranteed shortest)
					end
					table.insert (arrNextTerrList, neighbourTerrID);
				end
			end
		end
		arrTerrListToProcess = arrNextTerrList;
	end

	return -1, nil; -- player has no reachable territories
end
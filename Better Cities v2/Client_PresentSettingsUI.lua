function Client_PresentSettingsUI (rootParent)
	local mainUI = rootParent;

	if (Mod.Settings.PlayerTerrs_StartingCitiesActive) then
		UI.CreateLabel(mainUI).SetText("• # cities in player distributed territories: " .. Mod.Settings.PlayerTerrs_StartingCityQuantity);
		-- UI.CreateLabel(mainUI).SetText ("   • Each player's starting territories will receive this many cities at start of game");
	end

	if (Mod.Settings.CityWallsActive) then
		UI.CreateLabel(mainUI).SetText("• City Walls - % bonus defensive power for each city on a territory:  " .. Mod.Settings.CityWallsPower .. "%");
		-- UI.CreateLabel(mainUI).SetText ("   • City Walls provides a defensive bonus to a territory");
		-- UI.CreateLabel(mainUI).SetText ("   • eg: 1 city configured for 50% extra defence, 2 cities is 100%, 3 cities is 150%");
	end

	if (Mod.Settings.CityGrowthActive) then
		UI.CreateLabel(mainUI).SetText("• Natural City growth - Quantity: " ..Mod.Settings.CityGrowthQuantity.. ", Frequency: " ..Mod.Settings.CityGrowthFrequency.. ", Max: " ..Mod.Settings.CityGrowthCap);
		-- UI.CreateLabel(mainUI).SetText ("   • Causes cities to automatically increase by 1 at a selected frequency up to a max size");
	end
		-- UI.CreateLabel(mainUI).SetText("City growth cap is: " .. Mod.Settings.CityGrowthCap)
		-- UI.CreateLabel(mainUI).SetText("City growth frequency is: " .. Mod.Settings.CityGrowthFrequency)
		-- UI.CreateLabel(mainUI).SetText("City growth power is: " .. Mod.Settings.CityGrowthPower)

	if (Mod.Settings.CapitalsIdentifyingArmyQuantity > 0) then
		UI.CreateLabel(mainUI).SetText("• Territories with this many armies became Capitals: " .. Mod.Settings.CapitalsIdentifyingArmyQuantity);
		UI.CreateLabel(mainUI).SetText("• Capitals started with " .. Mod.Settings.CapitalsExtraStartingCities .. " cities and " ..Mod.Settings.CapitalsExtraStartingArmies.. " armies");
		-- UI.CreateLabel (mainUI).SetText ("   • Capitals get extra cities and armies at start of game");
	end

	if (Mod.Settings.BombCardReducesCitiesActive) then
		UI.CreateLabel(mainUI).SetText("• Bomb card reduces cities on territory by: " .. Mod.Settings.BombcardPower);
		-- UI.CreateLabel(mainUI).SetText ("   • Causes Bomb cards to destroy cities");
		-- UI.CreateLabel(mainUI).SetText ("   • Armies cannot be harmed by a Bomb card while cities remain on a territory");
	end

	if (Mod.Settings.WastelandCities) then UI.CreateLabel(mainUI).SetText("Wastelands starts with a city"); end
	if (Mod.Settings.CityDeploymentBonusActive) then
		UI.CreateLabel(mainUI).SetText ("• City Deployment Bonus - Multiplier: " ..tostring (Mod.Settings.CityDeploymentBonusPercent));
		UI.CreateLabel(mainUI).SetText ("• City Deployment Bonus - City Reduction: " ..tostring (Mod.Settings.CityDeploymentBonusNumCitiesReduced));
		-- UI.CreateLabel (mainUI).SetText ("   • Deploying onto a City generates bonus armies according to specified 'multiplier', and reduces the city quantity on that territory");
	end

	if (Mod.Settings.CityDeployOnly) then
		UI.CreateLabel(mainUI).SetText ("• You can only deploy in cities");
		-- UI.CreateLabel (mainUI).SetText ("   • Deployments made on territories without cities are canceled");
	else
		UI.CreateLabel(mainUI).SetText ("• You can deploy on any territories you own");
	end

	UI.CreateLabel(mainUI).SetText ("- - Found New City card - -").SetColor ("#FFFF00");
	local horzExpandCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzExpandCityCardNewCityQuantity).SetText ("# cities created when card played: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzExpandCityCardNewCityQuantity).SetText (tostring (Mod.Settings.FoundCityCardPower) or 1);

	local horzFoundCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesNeeded).SetText ("Number of pieces to divide the card into: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzFoundCityCardPiecesNeeded).SetText (tostring (Mod.Settings.FoundCityCardPiecesNeeded or 10));

	local horzFoundCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel(horzFoundCityCardStartPieces).SetText("Pieces given to each player at the start: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzFoundCityCardStartPieces).SetText (tostring (Mod.Settings.FoundCityCardStartPieces or 1));

	local horzFoundCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzFoundCityCardPiecesPerTurn).SetText (tostring (Mod.Settings.FoundCityCardPiecesPerTurn or 1));

	local horzFoundCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardWeight).SetText("Card weight: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel(horzFoundCityCardWeight).SetText (tostring (Mod.Settings.FoundCityCardWeight or 1));

	UI.CreateLabel (mainUI).SetText ("- - Develop Existing City card - -").SetColor ("#FFFF00");
	local horzDevelopCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardNewCityQuantity).SetText ("# of cities added when card played").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzDevelopCityCardNewCityQuantity).SetText (tostring (Mod.Settings.DevelopCityCardPower or 1));

	local horzDevelopCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesNeeded).SetText("Number of pieces to divide the card into: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzDevelopCityCardPiecesNeeded).SetText (tostring (Mod.Settings.DevelopCityCardPiecesNeeded or 10));

	local horzDevelopCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel(horzDevelopCityCardStartPieces).SetText("Pieces given to each player at the start: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzDevelopCityCardStartPieces).SetText (tostring (Mod.Settings.DevelopCityCardStartPieces or 1));

	local horzDevelopCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (horzDevelopCityCardPiecesPerTurn).SetText (tostring (Mod.Settings.DevelopCityCardPiecesPerTurn or 1));

	local horzDevelopCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardWeight).SetText("Card weight: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel(horzDevelopCityCardWeight).SetText (tostring (Mod.Settings.DevelopCityCardWeight or 1));
end
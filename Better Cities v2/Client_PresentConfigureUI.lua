function Client_PresentConfigureUI (rootParent)
	ModBetterCitiesEnabled = true;
	rootWindow = rootParent;
	mainUI = UI.CreateVerticalLayoutGroup (rootParent);

	-- UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	UI.CreateLabel (mainUI).SetText ("• Recommendation: disable ability to build Cities when using this mod, let Cities be managed through the mechanics this mod offers");

	--City Walls
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	horzCityWalls = UI.CreateHorizontalLayoutGroup (mainUI);
	cityWallsToggle = UI.CreateCheckBox (horzCityWalls).SetText ("City Walls: ").SetIsChecked (Mod.Settings.CityWallsActive == nil and true or Mod.Settings.CityWallsActive);
	textDefBonus = UI.CreateLabel (horzCityWalls).SetText ("% bonus per city");
	sliderDefBonus = UI.CreateNumberInputField (horzCityWalls).SetSliderMinValue (0).SetSliderMaxValue (100).SetValue (Mod.Settings.CityWallsPower or 10);
	UI.CreateLabel (mainUI).SetText ("• City Walls provides a defensive bonus to a territory");
	UI.CreateLabel (mainUI).SetText ("• eg: 1 city configured for 10% extra defence, 2 cities provides 20%, 3 cities provides 30%");

	--Natural city growth
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	cityGrowthToggle = UI.CreateCheckBox (mainUI).SetText ("Natural City Growth").SetIsChecked (Mod.Settings.CityGrowthActive == nil and true or Mod.Settings.CityGrowthActive);
	horzCityGrowth = UI.CreateHorizontalLayoutGroup (mainUI);
	vertCityGrowthQuantity = UI.CreateVerticalLayoutGroup (horzCityGrowth);
	vertCityGrowthFrequency = UI.CreateVerticalLayoutGroup (horzCityGrowth);
	vertCityGrowthMaxSize = UI.CreateVerticalLayoutGroup (horzCityGrowth);
	UI.CreateLabel (vertCityGrowthQuantity).SetText ("Quantity");
	sliderCityGrowthQuantity = UI.CreateNumberInputField (vertCityGrowthQuantity).SetSliderMinValue (1).SetSliderMaxValue (20).SetValue (Mod.Settings.CityGrowthQuantity or 1);
	UI.CreateLabel (vertCityGrowthFrequency).SetText ("Frequency");
	sliderCityGrowthFrequency = UI.CreateNumberInputField (vertCityGrowthFrequency).SetSliderMinValue (1).SetSliderMaxValue (20).SetValue (Mod.Settings.CityGrowthFrequency or 1);
	UI.CreateLabel (vertCityGrowthMaxSize).SetText ("Max size");
	sliderCityGrowthCap = UI.CreateNumberInputField (vertCityGrowthMaxSize).SetSliderMinValue (1).SetSliderMaxValue (20).SetValue (Mod.Settings.CityGrowthCap or 1);
	UI.CreateLabel (mainUI).SetText ("• Causes cities to automatically increase by " ..tonumber (Mod.Settings.CityGrowthQuantity or 1).. " at a selected frequency up to a max size");

	--Bomb card reduces cities
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	horzBombCard = UI.CreateHorizontalLayoutGroup (mainUI);
	bombCardToggle = UI.CreateCheckBox (horzBombCard).SetText ("Bomb card reduces city quantity by").SetIsChecked (Mod.Settings.BombCardReducesCitiesActive == nil and true or Mod.Settings.BombCardReducesCitiesActive);
	sliderBombCard = UI.CreateNumberInputField (horzBombCard).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.BombcardPower or 1);
	UI.CreateLabel (mainUI).SetText ("• Causes Bomb cards to destroy cities");
	UI.CreateLabel (mainUI).SetText ("• Armies cannot be harmed by a Bomb card while cities remain on a territory");

	---Capitals - identify an army count that signifies a Capital, and all terrs with this count get assigned a specified # of cities and army @ game start
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	capitalsToggle = UI.CreateCheckBox (mainUI).SetText ("Capitals").SetIsChecked (Mod.Settings.CapitalsActive == nil and true or Mod.Settings.CapitalsActive);
	UI.CreateLabel (mainUI).SetText ("• Capitals are starting territories that have a set number of armies at the begining of a game");
	horzCapitalsIdentifyingArmyQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzCapitalsIdentifyingArmyQuantity).SetText ("# armies to signify a Capital")
	sliderCapitalsIdentifyingArmyQuantity = UI.CreateNumberInputField (horzCapitalsIdentifyingArmyQuantity).SetSliderMinValue (0).SetSliderMaxValue (15).SetValue (Mod.Settings.CapitalsIdentifyingArmyQuantity or -1);
	UI.CreateLabel (mainUI).SetText ("• Specify the # of armies that shall indicate a Capital; use Distribution settings and/or a Custom Scenario to set territories to that amount to generate Capitals when the game starts");
	-- UI.CreateLabel (mainUI).SetText ("• Default is -1 to prevent accidental use, as this will not match any territory's army counts; you must specify a positive # to enable this functionality");
	horzCapitalsExtraStartingCities = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzCapitalsExtraStartingCities).SetText ("Capitals starts with this many cities");
	sliderCapitalsExtraStartingCities = UI.CreateNumberInputField (horzCapitalsExtraStartingCities).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.CapitalsExtraStartingCities or 10);
	UI.CreateLabel (mainUI).SetText ("• Capitals will start the game with the # of cities specified here");
	horzCapitalsExtraStartingArmies = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzCapitalsExtraStartingArmies).SetText ("Capitals starts with this many armies");
	sliderCapitalsExtraStartingArmies = UI.CreateNumberInputField (horzCapitalsExtraStartingArmies).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.CapitalsExtraStartingArmies or 25);
	UI.CreateLabel (mainUI).SetText ("• Capitals will start the game with the # of cities specified here");

	--City Deployment Bonus
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	commerceFreeDeployCityToggle = UI.CreateCheckBox (mainUI).SetText ("City Deployment bonus").SetIsChecked (Mod.Settings.CityDeploymentBonusActive == nil and true or Mod.Settings.CityDeploymentBonusActive);
	local horzCityDeploymentBonus = UI.CreateHorizontalLayoutGroup (mainUI);
	local vertCityDeploymentBonusRatio = UI.CreateVerticalLayoutGroup (horzCityDeploymentBonus);
	local vertCityDeploymentBonusCityReduction = UI.CreateVerticalLayoutGroup (horzCityDeploymentBonus);
	UI.CreateLabel (vertCityDeploymentBonusRatio).SetText ("Army bonus (%)");
	sliderCityDeploymentBonusPercent = UI.CreateNumberInputField (vertCityDeploymentBonusRatio).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.CityDeploymentBonusPercent or 2.0).SetWholeNumbers (false);
	UI.CreateLabel (vertCityDeploymentBonusCityReduction).SetText ("City reduction quantity");
	sliderCityDeploymentBonusNumCitiesReduced = UI.CreateNumberInputField (vertCityDeploymentBonusCityReduction).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.CityDeploymentBonusNumCitiesReduced or 1).SetWholeNumbers (true);
	UI.CreateLabel (mainUI).SetText ("• Deploying onto a City generates bonus armies, and reduces the city quantity on that territory");

	--Deployments restricted to cities
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	CityDeployOnlyToggle = UI.CreateCheckBox (mainUI).SetText ("Deployments can only be made on cities").SetIsChecked (Mod.Settings.CityDeployOnly == nil and true or Mod.Settings.CityDeployOnly);
	UI.CreateLabel (mainUI).SetText ("• Deployments made on territories without cities are canceled");

	--Wastelands start with cities
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	local horzWastelandsGetCities = UI.CreateHorizontalLayoutGroup (mainUI);
	wastelandsToggle = UI.CreateCheckBox (horzWastelandsGetCities).SetText ("Wastelands start with cities").SetIsChecked (Mod.Settings.WastelandCitiesActive);
	sliderWastelandsStartingCities = UI.CreateNumberInputField (horzWastelandsGetCities).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.WastelandCitiesQuantity or 1);
	UI.CreateLabel (mainUI).SetText ("• Each player's starting territories will receive this many cities at start of game");

	--Player start terrs get cities
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	local horzPlayerStartTerrsGetCities = UI.CreateHorizontalLayoutGroup (mainUI);
	startingCitiesToggle = UI.CreateCheckBox (horzPlayerStartTerrsGetCities).SetText ("Distributed player territories start with cities").SetIsChecked (Mod.Settings.PlayerTerrs_StartingCitiesActive ~= nil and true or Mod.Settings.PlayerTerrs_StartingCitiesActive);
	sliderStartingCities = UI.CreateNumberInputField (horzPlayerStartTerrsGetCities).SetSliderMinValue (0).SetSliderMaxValue (10).SetValue (Mod.Settings.PlayerTerrs_StartingCityQuantity or 1);
	UI.CreateLabel (mainUI).SetText ("• Each player's starting territories will receive this many cities at start of game");

	--Found New City card
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	UI.CreateLabel (mainUI).SetText ("- - Found New City card - -").SetColor ("#FFFF00");
	UI.CreateLabel(mainUI).SetText ("• Creates new cities on territories you own that don't have cities yet");
	local horzExpandCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzExpandCityCardNewCityQuantity).SetText ("# cities created when card played").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	sliderFoundNewCityCardCityQuantity = UI.CreateNumberInputField (horzExpandCityCardNewCityQuantity).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardPower or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesNeeded).SetText ("Number of pieces to divide the card into").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardPiecesNeeded = UI.CreateNumberInputField (horzFoundCityCardPiecesNeeded).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardPiecesNeeded or 10).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardStartPieces).SetText ("Pieces given to each player at the start").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardStartPieces = UI.CreateNumberInputField (horzFoundCityCardStartPieces).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardStartPieces or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardPiecesPerTurn = UI.CreateNumberInputField (horzFoundCityCardPiecesPerTurn).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardPiecesPerTurn or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardWeight).SetText ("Card weight").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardWeight = UI.CreateNumberInputField (horzFoundCityCardWeight).SetSliderMinValue (0).SetSliderMaxValue (10).SetWholeNumbers (false).SetValue (Mod.Settings.FoundCityCardWeight or 1).SetInteractable (true);

	--Develop Existing City card
	UI.CreateHorizontalLayoutGroup (mainUI); --blank line
	UI.CreateLabel (mainUI).SetText ("- - Develop Existing City card - -").SetColor ("#FFFF00");
	UI.CreateLabel (mainUI).SetText ("• Increases the # of cities on a territory you own that already has cities on it");
	local horzDevelopCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardNewCityQuantity).SetText ("# of cities added when card played").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	sliderDevelopCityCardNewCityQuantity = UI.CreateNumberInputField (horzDevelopCityCardNewCityQuantity).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityCardPower or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesNeeded).SetText ("Number of pieces to divide the card into").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardPiecesNeeded = UI.CreateNumberInputField (horzDevelopCityCardPiecesNeeded).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityPiecesNeeded or 10).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardStartPieces).SetText ("Pieces given to each player at the start").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardStartPieces = UI.CreateNumberInputField (horzDevelopCityCardStartPieces).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityCardStartPieces or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardPiecesPerTurn = UI.CreateNumberInputField (horzDevelopCityCardPiecesPerTurn).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityCardPiecesPerTurn or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardWeight).SetText ("Card weight").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardWeight = UI.CreateNumberInputField (horzDevelopCityCardWeight).SetSliderMinValue (0).SetSliderMaxValue (10).SetWholeNumbers (false).SetValue (Mod.Settings.DevelopCityCardWeight or 1).SetInteractable (true);
end
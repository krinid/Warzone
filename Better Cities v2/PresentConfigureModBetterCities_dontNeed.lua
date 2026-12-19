function PresentModBetterCitiesSettings ()
	--City def%
	initialCityWalls = Mod.Settings.CityWallsActive
	if (Mod.Settings.DefPower ~= nil) then
		initialDefPower = Mod.Settings.DefPower * 100 --This number is stored as a decimal. So *100 to show a %
	else
		initialDefPower = 25
	end
	--City growth
	initialCityGrowth = Mod.Settings.CityGrowth
	initialCityGrowthCap = Mod.Settings.CityGrowthCap
	initialCityGrowthPower = Mod.Settings.CityGrowthPower
	initialCityGrowthFrequency = Mod.Settings.CityGrowthFrequency

	--Bomb card
	initialBombcardActive = Mod.Settings.BombcardActive
	initialBombcardPower = Mod.Settings.BombcardPower
	--Capitals
	initialCustomSenarioCapitals = Mod.Settings.CustomSenarioCapitals
	initialCapitalsToggle = false
	if (initialCustomSenarioCapitals ~= nil) then
		if (initialCustomSenarioCapitals == -1) then
			initialCapitalsToggle = false
		end
	end
	initialCapitalExtraCities = Mod.Settings.CapitalExtraStartingCities
	--Distributed starting cities
	initialCitiesActive = Mod.Settings.StartingCitiesActive
	initialNumberOfStartingCities = Mod.Settings.NumberOfStartingCities
	initialWastelandCities = Mod.Settings.WastelandCities
	--Commerce city deployment
	initialCommerceFree = Mod.Settings.CommerceFreeCityDeploy
	initialArmyDeployment = Mod.Settings.CityDeployOnly
	--Block and EMB (emergency blocade) card
	initialBuildCityActive = Mod.Settings.CapitalsActive
	initialBlockCityActive = Mod.Settings.BlockadeBuildCityActive
	initialBlockadePower = Mod.Settings.BlockadePower
	initialEMBActive = Mod.Settings.EMBActive
	initialEMBPower = Mod.Settings.EMBPower

	--Wastelands and capitals are checked always

	if initialCityWalls == nil then
		initialCityWalls = true
	end
	if initialDefPower == nil then
		initialDefPower = 30
	end

	if initialCityGrowth == nil then
		initialCityGrowth = true
	end
	if initialCityGrowthCap == nil then
		initialCityGrowthCap = 10
	end
	if initialCityGrowthPower == nil then
		initialCityGrowthPower = 1
	end
	if initialCityGrowthFrequency == nil then
		initialCityGrowthFrequency = 5
	end

	if initialBombcardActive == nil then
		initialBombcardActive = true
	end
	if initialBombcardPower == nil then
		initialBombcardPower = 1
	end

	if initialCustomSenarioCapitals == nil then
		initialCustomSenarioCapitals = 10
	end
	if initialCapitalExtraCities == nil then
		initialCapitalExtraCities = 5
	end

	if initialCitiesActive == nil then
		initialCitiesActive = true
	end
	if initialNumberOfStartingCities == nil then
		initialNumberOfStartingCities = 1
	end
	if initialWastelandCities == nil then
		initialWastelandCities = true
	end

	if initialCommerceFree == nil then
		initialCommerceFree = true
	end
	if initialArmyDeployment == nil then
		initialArmyDeployment = false
	end

	if initialBuildCityActive == nil then
		initialBuildCityActive = true
	end
	if initialBlockCityActive == nil then
		initialBlockCityActive = true
	end
	if initialBlockadePower == nil then
		initialBlockadePower = 1
	end
	if initialEMBActive == nil then
		initialEMBActive = true
	end
	if initialEMBPower == nil then
		initialEMBPower = 1
	end

	--Instructions text
	text1 =
		UI.CreateLabel(vertlistBetterCities[1]).SetText(
		"IMPORTANT: When using this mod it's strongely recomended that you make the price to build cities extremely exspensiv, to the point where players can't build cities using gold. Or just turn of the option under army settings"
	)
	text2 =
		UI.CreateLabel(vertlistBetterCities[2]).SetText(
		"City Walls gives a defensive bonus to a territory with a city on it. The bonus stacks, for example if 1 city gives 50% extra defence. Then 2 cities gives 100%. Bomb card can reduce the number of cities on a territory. You can customize the strength. A city of any size will protect the armies in that city from the bomb card! If enabled you can use blockade and EMB (Emergency blockade) cards to build on an exsisting city. EMB can also be used to create a new city! Also a city of size 0, is still a city and can be rebuilt using either card."
	)
	text3 =
		UI.CreateLabel(vertlistBetterCities[3]).SetText(
		"If a starting territory has a set number of armies at the begining of a game, they will start with a large city. This is intended to be used in combination with Custom Senario, so that a game creator can make some key territories start with cities."
	)
	cityWallsToggle = UI.CreateCheckBox(vertlistBetterCities[4]).SetText("City Walls").SetIsChecked(initialCityWalls)
	textDefBonus = UI.CreateLabel(vertlistBetterCities[5]).SetText("Percantage bonus for each city:")
	sliderDefBonus =
		UI.CreateNumberInputField(vertlistBetterCities[6]).SetSliderMinValue(10).SetSliderMaxValue(50).SetValue(
		initialDefPower
	)

	cityGrowthToggle =
		UI.CreateCheckBox(vertlistBetterCities[7]).SetText("Natural City Growth").SetIsChecked(initialCityGrowth)
	textGrowth = UI.CreateLabel(vertlistBetterCities[8]).SetText("The max size a city can grow:")
	sliderCityGrowthCap =
		UI.CreateNumberInputField(vertlistBetterCities[8]).SetSliderMinValue(1).SetSliderMaxValue(20).SetValue(
		initialCityGrowthCap
	)
	textGrowth = UI.CreateLabel(vertlistBetterCities[9]).SetText("How often cities grows (Turns+1 % [modulos] frequency )")
	sliderCityGrowthFrequency =
		UI.CreateNumberInputField(vertlistBetterCities[9]).SetSliderMinValue(1).SetSliderMaxValue(20).SetValue(
		initialCityGrowthFrequency
	)

	bombCardToggle =
		UI.CreateCheckBox(vertlistBetterCities[10]).SetText("Bomb card damages cities").SetIsChecked(initialBombcardActive)
	textBombCard = UI.CreateLabel(vertlistBetterCities[11]).SetText("Bomb card reduces a city by:")
	sliderBombCard =
		UI.CreateNumberInputField(vertlistBetterCities[11]).SetSliderMinValue(1).SetSliderMaxValue(3).SetValue(
		initialBombcardPower
	)

	--TODO why -1 as deafault?
	capitalsToggle = UI.CreateCheckBox(vertlistBetterCities[12]).SetText("Capitals").SetIsChecked(initialCapitalsToggle)
	textCapitals = UI.CreateLabel(vertlistBetterCities[13]).SetText("Capitals starts with this many arimes:")
	sliderCapitals =
		UI.CreateNumberInputField(vertlistBetterCities[13]).SetSliderMinValue(0).SetSliderMaxValue(15).SetValue(
		initialCustomSenarioCapitals
	)
	textExtraCities = UI.CreateLabel(vertlistBetterCities[14]).SetText("Capitals starts with this many cities:")
	sliderExtraCityCapitals =
		UI.CreateNumberInputField(vertlistBetterCities[14]).SetSliderMinValue(0).SetSliderMaxValue(10).SetValue(
		initialCapitalExtraCities
	)

	-- foundNewCitiesToggle =
	-- 	UI.CreateCheckBox(vertlistBetterCities[17]).SetText("Use EMB to found a new city").SetIsChecked(initialEMBActive)
	textEMBCard = UI.CreateLabel(mainUI).SetText ("- - Found New City card - -").SetColor ("#FFFF00");
	local horzExpandCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	textEMBCard = UI.CreateLabel (horzExpandCityCardNewCityQuantity).SetText ("# cities created when card played:").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	-- textEMBCard = UI.CreateLabel(mainUI).SetText("Emergency Blockade Card can create a new city:")
	sliderEMBCard = UI.CreateNumberInputField (horzExpandCityCardNewCityQuantity).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (initialEMBPower).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesNeeded).SetText ("Number of pieces to divide the card into: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardPiecesNeeded = UI.CreateNumberInputField (horzFoundCityCardPiecesNeeded).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityPiecesNeeded or 10).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel(horzFoundCityCardStartPieces).SetText("Pieces given to each player at the start: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardStartPieces = UI.CreateNumberInputField (horzFoundCityCardStartPieces).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardStartPieces or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardPiecesPerTurn = UI.CreateNumberInputField (horzFoundCityCardPiecesPerTurn).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.FoundCityCardPiecesPerTurn or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzFoundCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzFoundCityCardWeight).SetText("Card weight: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	FoundCityCardWeight = UI.CreateNumberInputField(horzFoundCityCardWeight).SetSliderMinValue (0).SetSliderMaxValue (10).SetWholeNumbers (false).SetValue (Mod.Settings.FoundCityCardWeight or 1).SetInteractable (true);

	-- buildCitiesToggle =
	-- 	UI.CreateCheckBox(vertlistBetterCities[15]).SetText("Use Block and EMB cards to expand a city").SetIsChecked(
	-- 	initialBlockCityActive
	-- )
	-- local mainUI = vertlistBetterCities[16];
	textBlockCard = UI.CreateLabel (mainUI).SetText ("- - Develop Existing City card - -").SetColor ("#FFFF00");
	local horzDevelopCityCardNewCityQuantity = UI.CreateHorizontalLayoutGroup (mainUI);
	textBlockCard = UI.CreateLabel (horzDevelopCityCardNewCityQuantity).SetText ("# of cities added when card played").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	-- textBlockCard = UI.CreateLabel(vertlistBetterCities[16]).SetText("Blockade and EMB card expands a city by:")
	sliderBlockCard = UI.CreateNumberInputField (horzDevelopCityCardNewCityQuantity).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (initialBlockadePower or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesNeeded).SetText("Number of pieces to divide the card into: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardPiecesNeeded = UI.CreateNumberInputField (horzDevelopCityCardPiecesNeeded).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityPiecesNeeded or 10).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardStartPieces = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel(horzDevelopCityCardStartPieces).SetText("Pieces given to each player at the start: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardStartPieces = UI.CreateNumberInputField (horzDevelopCityCardStartPieces).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityCardStartPieces or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardPiecesPerTurn = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardPiecesPerTurn).SetText ("Minimum pieces awarded per turn: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardPiecesPerTurn = UI.CreateNumberInputField (horzDevelopCityCardPiecesPerTurn).SetSliderMinValue (1).SetSliderMaxValue (10).SetValue (Mod.Settings.DevelopCityCardPiecesPerTurn or 1).SetWholeNumbers (true).SetInteractable (true);

	local horzDevelopCityCardWeight = UI.CreateHorizontalLayoutGroup (mainUI);
	UI.CreateLabel (horzDevelopCityCardWeight).SetText("Card weight: ").SetPreferredWidth (290).SetAlignment (WL.TextAlignmentOptions.Left);
	DevelopCityCardWeight = UI.CreateNumberInputField(horzDevelopCityCardWeight).SetSliderMinValue (0).SetSliderMaxValue (10).SetWholeNumbers (false).SetValue (Mod.Settings.DevelopCityCardWeight or 1).SetInteractable (true);

	wastelandsToggle = UI.CreateCheckBox(vertlistBetterCities[19]).SetText("Wastelands starts with a neutral city").SetIsChecked(initialWastelandCities)
	startingCitiesToggle = UI.CreateCheckBox(vertlistBetterCities[20]).SetText("Distributed player territories starts with a city").SetIsChecked(initialCitiesActive)
	textStartingCities = UI.CreateLabel(vertlistBetterCities[21]).SetText("Size of the starting cities:")
	sliderStartingCities = UI.CreateNumberInputField(vertlistBetterCities[21]).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(initialNumberOfStartingCities)
	commerceFreeDeployCityToggle = UI.CreateCheckBox(vertlistBetterCities[22]).SetText("Deploying in a city will give you twice as many armies. But the city level is reduced by 1").SetIsChecked(initialCommerceFree)
	CityDeployOnlyToggle = UI.CreateCheckBox(vertlistBetterCities[23]).SetText("All army deployments NOT made in a city of 1 or greater are skipped. Make sure to avoid creating games that can get stuck!").SetIsChecked(initialArmyDeployment)
end

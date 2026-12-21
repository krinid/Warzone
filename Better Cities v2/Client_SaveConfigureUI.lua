function Client_SaveConfigureUI (alert, addCard)
	Mod.Settings.CityWallsActive = cityWallsToggle.GetIsChecked();
	Mod.Settings.CityWallsPower = math.max (0, sliderDefBonus.GetValue()); -- Convert to decimals from percentage

	Mod.Settings.CityGrowthActive = cityGrowthToggle.GetIsChecked ();
	Mod.Settings.CityGrowthQuantity = math.max (0, sliderCityGrowthQuantity.GetValue ());
	Mod.Settings.CityGrowthFrequency = math.max (1, sliderCityGrowthFrequency.GetValue());
	Mod.Settings.CityGrowthCap = math.max (0, sliderCityGrowthCap.GetValue());

	Mod.Settings.BombCardReducesCitiesActive = bombCardToggle.GetIsChecked();
	Mod.Settings.BombcardPower = math.max (0, sliderBombCard.GetValue());

	Mod.Settings.PlayerTerrs_StartingCitiesActive = startingCitiesToggle.GetIsChecked();
	Mod.Settings.PlayerTerrs_StartingCityQuantity = math.max (0, sliderStartingCities.GetValue());

	Mod.Settings.CapitalsActive = capitalsToggle.GetIsChecked();
	Mod.Settings.CapitalsIdentifyingArmyQuantity = math.max (-1, sliderCapitalsIdentifyingArmyQuantity.GetValue() or -1); --get # that identifies Capitals (terrs with this many armies will become Capitals); permit -1 which indicates to not match against any terrs
	Mod.Settings.CapitalsExtraStartingCities = math.max (0, sliderCapitalsExtraStartingCities.GetValue() or 10); --assign specified city quantity to Capitals, default 10
	Mod.Settings.CapitalsExtraStartingArmies = math.max (0, sliderCapitalsExtraStartingArmies.GetValue() or 25); --assign specified army quantity to Capitals, default 25

	Mod.Settings.DevelopCityCardPower = math.max (0, sliderDevelopCityCardNewCityQuantity.GetValue());
	Mod.Settings.FoundCityCardPower = math.max (0, sliderFoundNewCityCardCityQuantity.GetValue());

	Mod.Settings.WastelandCitiesActive = wastelandsToggle.GetIsChecked();
	Mod.Settings.WastelandCitiesQuantity = math.max (0, sliderWastelandsStartingCities.GetValue ());
	Mod.Settings.CityDeploymentBonusActive = commerceFreeDeployCityToggle.GetIsChecked();
	Mod.Settings.CityDeployOnly = true;

	Mod.Settings.CityDeploymentBonusPercent = sliderCityDeploymentBonusPercent.GetValue ();
	Mod.Settings.CityDeploymentBonusNumCitiesReduced = sliderCityDeploymentBonusNumCitiesReduced.GetValue ();

	Mod.Settings.FoundCityCardPiecesNeeded = FoundCityCardPiecesNeeded.GetValue ();
	Mod.Settings.FoundCityCardStartPieces = FoundCityCardStartPieces.GetValue ();
	Mod.Settings.FoundCityCardPiecesPerTurn = FoundCityCardPiecesPerTurn.GetValue ();
	Mod.Settings.FoundCityCardWeight = FoundCityCardWeight.GetValue ();
	local strFoundCityCardDesc = "Play this card to create a new city on a territory that doesn't have any cities yet. " ..tostring (Mod.Settings.FoundCityCardPower).. " new cities will be created.";
	Mod.Settings.FoundCityCardID = addCard ("Found City Card", strFoundCityCardDesc, "Better Cities v2 Found New City.png", Mod.Settings.FoundCityCardPiecesNeeded, Mod.Settings.FoundCityCardPiecesPerTurn, Mod.Settings.FoundCityCardStartPieces, Mod.Settings.FoundCityCardWeight);

	Mod.Settings.DevelopCityCardPiecesNeeded = DevelopCityCardPiecesNeeded.GetValue ();
	Mod.Settings.DevelopCityCardStartPieces = DevelopCityCardStartPieces.GetValue ();
	Mod.Settings.DevelopCityCardPiecesPerTurn = DevelopCityCardPiecesPerTurn.GetValue ();
	Mod.Settings.DevelopCityCardWeight = DevelopCityCardWeight.GetValue ();
	local strDevelopCityCardDesc = "Play this card to develop an existing city. " ..tostring (Mod.Settings.DevelopCityCardPower).. " cities will be added.";
	Mod.Settings.DevelopCityCardID = addCard ("Develop City Card", strDevelopCityCardDesc, "Better Cities v2 Develop Existing City.png", Mod.Settings.DevelopCityCardPiecesNeeded, Mod.Settings.DevelopCityCardPiecesPerTurn, Mod.Settings.DevelopCityCardStartPieces, Mod.Settings.DevelopCityCardWeight);
end
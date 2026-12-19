function Server_StartGame (game, standing)
	--if no features that change starting city counts are enabled, do nothing
	if (Mod.Settings.PlayerTerrs_StartingCitiesActive == false and Mod.Settings.WastelandCitiesActive == false and Mod.Settings.CapitalsActive == false) then return; end

	for _, territory in pairs (standing.Territories) do
		--Make a city on all starting territories
		local structure = territory.Structures or {};
		local intCityID = WL.StructureType.City;

		if (territory.IsNeutral == false and Mod.Settings.StartingCitiesActive == true) then
			--Players starting terrs get cities
			structure[intCityID] = structure[intCityID] or 0 + Mod.Settings.PlayerTerrs_StartingCityQuantity;
			territory.Structures = structure;
		elseif (territory.IsNeutral == true and territory.NumArmies.NumArmies == game.Settings.WastelandSize and Mod.Settings.WastelandCitiesActive == true) then
			--Wastelands get cities
			structure[intCityID] = structure[intCityID] or 0 + Mod.Settings.WastelandCitiesQuantity;
			territory.Structures = structure;
		end

		--Capitals results in bigger city (depending on distro settings, a terr can be both a Capital and either a Player start terr or a Neutral)
		if (territory.NumArmies.NumArmies == Mod.Settings.CapitalsIdentifyingArmyQuantity--[[  and territory.IsNeutral == false ]]) then
			structure[intCityID] = structure[intCityID] or 0 + Mod.Settings.CapitalsExtraStartingCities;
			territory.NumArmies = WL.Armies.Create (territory.NumArmies.NumArmies + Mod.Settings.CapitalsExtraStartingArmies, territory.NumArmies.SpecialUnits);
			territory.Structures = structure;
		end
	end
end
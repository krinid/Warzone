--TODO:
-- - add effects for Commander & Bosses
-- - copy Dragons and kill the check for modID==594 ? yea do it
-- - import into PunRew (just Server_TurnAdvance.lua content for the the poison application part, don't need the client side stuff) to apply to terrs with 10+ Punishment
-- 		- actually just have PunRew check for presence of the Poison/Affects Other Mods card and if present, enter a custom order to apply Poison with specific properties and duration 1 to the Punished territory
-- 		- or just have PunRew remove 1 SU each turn for 11+ turns of Punishment?
--		- add to Encirclement/Weaken Blockades too?
-- - add a "Strong Poison" card? Which is just a 2nd poison card for host to modify the properties (1 could affect armies more, the other SUs more; or just 1 is stronger version of the other)
-- - add a "Poison Affects Other Mods" card that other mods can check for in order to apply poison damage to their own mod effects (eg: Pestilence, Nuke, Bomb+, etc); this is needed in order to have the Poison damage apply to the Special Units added by these other mods; this card would just be a placeholder card that isn't actually played but just exists so that other mods can check for its existence

require ("SU_replacer common");
local strPoisonNameText = "Poison"; --use this to display "Poison" in annotations, etc

---Server_AdvanceTurn_Start hook
---@param game GameServerHook
---@param addNewOrder fun(order: GameOrder) # Adds a game order, will be processed before any of the rest of the orders
function Server_AdvanceTurn_Start (game, addNewOrder)
	decide_SU_replacer_MasterMod (addNewOrder);
	addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Poison|ApplyRecurringPoisonDamage|TurnStart"));
	-- execute_Recurring_Poison_Damage (game, addNewOrder);
end

---Server_AdvanceTurn_End hook
---@param game GameServerHook
---@param addOrder fun(order: GameOrder) # Adds a game order, will be processed before any of the rest of the orders
function Server_AdvanceTurn_End(game, addNewOrder)
	addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Poison|ApplyRecurringPoisonDamage|TurnEnd"));
	-- execute_Recurring_Poison_Damage (game, addNewOrder);
	addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "Poison|ExpirePoison|TurnEnd"));
	-- expire_Poison (game, addNewOrder);
end

--Server_AdvanceTurn_Order
---@param game GameServerHook
---@param order GameOrder
---@param orderResult GameOrderResult
---@param skipThisOrder fun(modOrderControl: EnumModOrderControl) # Allows you to skip the current order
---@param addNewOrder fun(order: GameOrder) # Adds a game order, will be processed before any of the rest of the orders
function Server_AdvanceTurn_Order (game, order, orderResult, skipThisOrder, addNewOrder)
	--ModData doesn't exist for all order types so only check if GameOrderPlayCardCustom
	if (order.proxyType == 'GameOrderPlayCardCustom') then
		local modDataContent = split (order.ModData, "|");
		local strCardTypeBeingPlayed = modDataContent[1]; --1st component of ModData up to "|" is the card name
		local cardOrderContentDetails = modDataContent[2]; --2nd component of ModData after "|" is the territory ID or player ID depending on the card type

		if (strCardTypeBeingPlayed == strPoisonNameText) then
			execute_Poison_operation (game, order, addNewOrder, skipThisOrder, tonumber (cardOrderContentDetails));
		elseif (strCardTypeBeingPlayed == "Strong Poison") then
			execute_Poison_operation (game, order, addNewOrder, skipThisOrder, tonumber (cardOrderContentDetails));
		end
	--check if order is a transfer or an attack of at least 1 army from a territory that has Poison on it, and if so, spread Poison to the target territory
	-- elseif (order.proxyType == 'GameOrderAttackTransfer' and (((orderResult.IsAttack == true and orderResult.DefendingArmiesKilled.IsEmpty == false) or orderResult.IsSuccessful == true) and countStructures (game.ServerGame.LatestTurnStanding.Territories [order.From], strPoisonNameText) > 0)) then
	elseif (order.proxyType == 'GameOrderAttackTransfer' --[[ and orderResult.IsAttack == true ]] and orderResult.IsSuccessful == true and orderResult.ActualArmies.IsEmpty == false and countStructures (game.ServerGame.LatestTurnStanding.Territories [order.From], strPoisonNameText) > 0) then
		local poisonData = Mod.PublicGameData.PoisonData or {};
		print ("[POISON] spread to " ..order.To.. ", poison present on target terr: " ..tostring (poisonData [order.From] ~= nil));

		--only apply poison to target terr if there is no poison on it already
		if (poisonData [order.To] == nil) then
			local poisonRecord = poisonData [order.From];
			local floatPoisonStrength = 0.5; --default to 50% strength if not found in the poisonData table
			local intExpiresOnTurn = tonumber (game.Game.TurnNumber) + 1; --default to expire 1 turn from now; this value is only used if there is no Poison data record for the territory the poison is spreading from, which means it has a Poison structure but no associated Poison data

			--if there is an existing poison dat record on the FROM territory (there should be -- this is where poison is spreading from; if not, there is an error, the data record was deleted but the structure wasn't), use the data from that record
			if (poisonRecord ~= nil) then
				floatPoisonStrength = poisonRecord.strength * 0.5; --assign actual 50% of poison strength value from source terr
				intExpiresOnTurn = tonumber (poisonRecord.expiresOnTurn) - tonumber (game.Game.TurnNumber) + 1; --set poison to expire on the turn after the poison it is spreading from is set to expire
			end

			local targetTerritory = game.ServerGame.LatestTurnStanding.Territories [order.To];
			local impactedTerritory = WL.TerritoryModification.Create (order.To);
			local intNewDuration = 	math.max (1, intExpiresOnTurn);
			impactedTerritory = apply_Poison_to_Territory (game, order, addNewOrder, skipThisOrder, targetTerritory, impactedTerritory, floatPoisonStrength, intNewDuration);
			local event = WL.GameOrderEvent.Create (order.PlayerID, strPoisonNameText.. " carried to " ..getTerritoryName (order.To, game), {}, {impactedTerritory});
			event.JumpToActionSpotOpt = createJumpToLocationObject (game, order.To);
			print ("[POISON] carried to " ..order.To.. "/" ..getTerritoryName (order.To, game).. ", strength " ..tostring (floatPoisonStrength));
			event.TerritoryAnnotationsOpt = {[order.To] = WL.TerritoryAnnotation.Create (strPoisonNameText.. " carried", 4, getColourInteger (50, 175, 0))}; --use Sickly Green for Poison
			event.Icon = 'Poison_40x40';
			addNewOrder (event, true);
		end
	elseif (order.proxyType == 'GameOrderEvent') then
		--check for Poison Expiry or Poison recurring damage event orders

		--check if this is a Poison recurring damage event order, and if so, apply the damage accordingly, 50% @ start of turn, 50% @ end of turn (in addition to the 100% when the poison hits)
		local modDataContent = split (order.Message, "|");
		if (modDataContent [1] == strPoisonNameText and modDataContent [2] == "ApplyRecurringPoisonDamage") then
			execute_Recurring_Poison_Damage (game, addNewOrder);
			skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage); --don't display this trigger custom order to players
			-- if (Mod.Settings.PoisonDuration ~= -1) then expire_Poison (game, addNewOrder); end --if duration is set to -1, then it's permanent and doesn't expire, so skip everything, just return
		--check for poison expiry order
		elseif (modDataContent [1] == strPoisonNameText and modDataContent [2] == "ExpirePoison") then
			expire_Poison (game, addNewOrder);
			skipThisOrder (WL.ModOrderControl.SkipAndSupressSkippedMessage); --don't display this trigger custom order to players
			-- if (Mod.Settings.PoisonDuration ~= -1) then expire_Poison (game, addNewOrder); end --if duration is set to -1, then it's permanent and doesn't expire, so skip everything, just return
		end

	--testing for GameOrderReceiveCard, GameOrderStateTransition, and ActiveCardWoreOff
	elseif (order.proxyType == 'GameOrderStateTransition') then
		print ("[NEW ORDER TYPE] [GameOrderStateTransition] player " ..order.PlayerID.. ", New state: " ..order.NewState.. "/" ..tostring (WL.GamePlayerState.ToString (order.NewState)).. ", TakingOverForAI " ..tostring (order.TakingOverForAI).. ", TurningIntoAI: " ..tostring (order.TurningIntoAI));
		if (order.NewState == WL.GamePlayerState.Eliminated) then
			print ("[PLAYER ELIMINATED] " .."player " ..order.PlayerID);
			-- addNewOrder (WL.GameOrderEvent.Create (WL.PlayerID.Neutral, "TEST Player eliminated"), false);
			-- for k,v in pairs (game.ServerGame.LatestTurnStanding.Territories) do
			-- end
		elseif (order.TakingOverForAI == true) then print ("[PLAYER RECLAIMING CONTROL FROM AI] " .."player " ..order.PlayerID);
		elseif (order.TurningIntoAI == true) then print ("[AI TAKING OVER FOR PLAYER] " .."player " ..order.PlayerID);
		end
	elseif (order.proxyType == 'ActiveCardWoreOff') then
		-- print ("[NEW ORDER TYPE] [ActiveCardWoreOff] player " ..order.PlayerID.. " ... test");
		print ("[NEW ORDER TYPE] [ActiveCardWoreOff] player " ..order.PlayerID.. ", Card ID: " ..order.Card.CardID.. ", Card Instance ID: " ..order.Card.CardInstanceID);
	elseif (order.proxyType == 'GameOrderReceiveCard') then
		print ("[NEW ORDER TYPE] [GameOrderReceiveCard] player " ..order.PlayerID);
		for k,v in pairs (order.CardIDs) do print ("    Card ID " ..k.. ": pieces " ..v); end
		for k,v in pairs (order.InstancesCreated) do for k2,v2 in pairs (v) do print ("    Card Instance ID " ..tostring (v2)); end end
			--k is the incremental element #; all instances of k2 are the text "__proxyID"; v2 is the actual card instance ID; this is always an array, 1 element for each received whole card, even if only 1 whole card was received
	end
	process_SU_replacer_MasterMod_orders (game, order, skipThisOrder, addNewOrder);
end

--return count of structure of type strStructureName on targetTerritory
function countStructures (targetTerritory, strStructureName)
	local structures = targetTerritory.Structures or {};
	if (structures [WL.StructureType.Custom (strStructureName)] == nil) then return 0; end
	return structures [WL.StructureType.Custom (strStructureName)];
end

--expire poison if appropriate duration has passed
function expire_Poison (game, addNewOrder)
	--read Poison data, expire poison if duration has passed
	local publicGameData = Mod.PublicGameData or {};
	local poisonData = publicGameData.PoisonData or {};
	local poisonDataNew = {};

	print ("[POISON] Expire check; table length " ..tonumber (tablelength (poisonData)));

	for k,poisonRecord in pairs (poisonData) do
		-- ref: poisonRecord = {targetTerritoryID = targetTerritory.ID, turnApplied = game.Game.TurnNumber, expiresOnTurn = game.Game.TurnNumber + Mod.Settings.Duration, cardPlayerID = order.PlayerID, strength = floatPoisonStrength};
		if (tonumber (poisonRecord.expiresOnTurn) <= game.Game.TurnNumber) then
			print ("[POISON] expire!")
			local impactedTerritory_RemoveStructure = WL.TerritoryModification.Create (poisonRecord.targetTerritoryID);
			local structures = game.ServerGame.LatestTurnStanding.Territories [poisonRecord.targetTerritoryID].Structures or {};
			local strStructureName = strPoisonNameText;
			structures [WL.StructureType.Custom (strStructureName)] = -1; --remove 1 Poison structure
			-- impactedTerritory_RemoveStructure.SetStructuresOpt = structures;
			impactedTerritory_RemoveStructure.AddStructuresOpt = structures;
			local event = WL.GameOrderEvent.Create (poisonRecord.cardPlayerID, strPoisonNameText.. " expires on " ..getTerritoryName (poisonRecord.targetTerritoryID, game), {}, {impactedTerritory_RemoveStructure});
			event.JumpToActionSpotOpt = createJumpToLocationObject (game, poisonRecord.targetTerritoryID);
			-- event.TerritoryAnnotationsOpt = {[targetTerritoryID] = WL.TerritoryAnnotation.Create (strPoisonNameText, 4, getColourInteger(50, 175, 0))}; --use Sickly Green for Poison
			event.Icon = 'Poison_40x40';
			addNewOrder (event, false);
		else
			poisonDataNew [k] = poisonRecord;
		end

	end
	publicGameData.PoisonData = poisonDataNew;
	Mod.PublicGameData = publicGameData;
end

--apply Poison to all territories that are currently impacted by Poison
function execute_Recurring_Poison_Damage (game, addNewOrder)
	--read Poison data, apply poison damage
	local publicGameData = Mod.PublicGameData or {};
	local poisonData = publicGameData.PoisonData or {};

	print ("[POISON] Recurring damage; table length " ..tonumber (tablelength (poisonData)));

	for _,poisonRecord in pairs (poisonData) do
		local impactedTerritory = WL.TerritoryModification.Create (poisonRecord.targetTerritoryID);
		print ("0, Poison impact,terr " ..poisonRecord.targetTerritoryID.. ", 0.5, expires T" ..poisonRecord.expiresOnTurn.. ", currTurn T".. game.Game.TurnNumber);
		apply_Poison_Damage_to_Territory (game, 0, strPoisonNameText.. " impact", addNewOrder, game.ServerGame.LatestTurnStanding.Territories [poisonRecord.targetTerritoryID], impactedTerritory, poisonRecord.strength * 0.5); --apply 50% damage at start of turn, 50% at end of turn (in addition to the 100% when the poison hits)
	end
end

--apply Poison to targetTerritory (get structures from here), add apply the effects to impactedTerritory (used to create the custom event order)
--floatPoisonStrength is a multiplier for poison damage; original target gets 1.0, poison spread gets 0.5, each successive spread further multiplies by 0.5
function apply_Poison_to_Territory (game, order, addNewOrder, skipThisOrder, targetTerritory, impactedTerritory, floatPoisonStrength, intDuration)
	local structures = targetTerritory.Structures or {};
	local strStructureName = strPoisonNameText;
	if (intDuration == nil or intDuration <= 0) then intDuration = Mod.Settings.PoisonDuration; end
	local intExpiresOnTurn = math.max (1, tonumber (game.Game.TurnNumber) + tonumber (intDuration));

	if (structures [WL.StructureType.Custom (strStructureName)] == nil) then structures [WL.StructureType.Custom (strStructureName)] = 1; end; --don't add a 2nd structure, there is no recurring "double poison" effect but each poison play will do poison damage at time of play, just extend the Duration
	impactedTerritory.SetStructuresOpt = structures;

	--add Poison record to PoisonData to track to apply Poison appropriately at Start/End of turns and expire the Poison effect when duration comes to fruition
	local publicGameData = Mod.PublicGameData or {};
	local poisonData = publicGameData.PoisonData or {};
	local poisonRecord = poisonData [targetTerritory.ID];
	if (poisonRecord == nil) then
		--territory is not currently impacted by poison, create a new record
		poisonRecord = {targetTerritoryID = targetTerritory.ID, turnApplied = game.Game.TurnNumber, expiresOnTurn = intExpiresOnTurn, cardPlayerID = order.PlayerID, strength = floatPoisonStrength};
	else
		--NEW: territory is already impacted by poison, do nothing, old poison takes precedence, doesn't get overwritten by new poison
		--OLD: territory is already impacted by poison, overwrite existing record, extend duration of poison,
		-- poisonRecord = {targetTerritoryID = targetTerritory.ID, turnApplied = poisonData [targetTerritory.ID].turnAplied, expiresOnTurn = poisonData [targetTerritory.ID].expiresOnTurn + tonumber (Mod.Settings.PoisonDuration), cardPlayerID = order.PlayerID, strength = math.max (floatPoisonStrength, poisonData [targetTerritory.ID].strength)};
	end

	poisonData [targetTerritory.ID] = poisonRecord;
	publicGameData.PoisonData = poisonData;
	Mod.PublicGameData = publicGameData;
	return (impactedTerritory);
end

--apply Poison damage to targetTerritory (get armies/SUs from here), add apply the effects to impactedTerritory (used to create the custom event order)
function apply_Poison_Damage_to_Territory (game, intPoisonPlayerID, strOrderDescription, addNewOrder, targetTerritory, impactedTerritory, floatPoisonStrength, intDuration)
	local targetTerritoryID = targetTerritory.ID;
	local intPoisonArmyDamage = math.ceil (-1 * (Mod.Settings.PoisonDamagePercentArmies/100) * floatPoisonStrength * targetTerritory.NumArmies.NumArmies - Mod.Settings.PoisonDamageFixedArmies * floatPoisonStrength - 0.5); --apply damage %'s -- gets weaker for poison spread away from actual hit location (ground zero/epicenter)
	if (intPoisonArmyDamage ~= 0) then impactedTerritory.AddArmies = intPoisonArmyDamage; end
	if (intDuration == nil or intDuration <= 0) then intDuration = Mod.Settings.PoisonDuration; end
	print ("[POISON impact - Army damage] terr " ..targetTerritoryID.. "/" ..getTerritoryName (targetTerritoryID, game).. ", damage " ..tostring (intPoisonArmyDamage) ..", ".. Mod.Settings.PoisonDamagePercentArmies*floatPoisonStrength.. "% damage, fixed damage " ..Mod.Settings.PoisonDamageFixedArmies*floatPoisonStrength);
	local poisonData = Mod.PublicGameData.PoisonData or {};
	local poisonRecord = poisonData [targetTerritory.ID];

	-- SU damage defined by: Mod.Settings.PoisonDamageFixedSpecialUnits & Mod.Settings.PoisonDamagePercentSpecialUnits
	-- Spread to bordering territories quantity Mod.Settings.PoisonDamageRange
	local SUsNewList = {}; --new list of SUs after applying Poison damage
	local SUsToRemove = {}; --list of SUs to remove after applying Poison damage (b/c they are replaced by the ones in SUsNewList)
	for _,SU in pairs (targetTerritory.NumArmies.SpecialUnits) do
		--if SU is Commander or Boss, handle it separately  (must create a Custom SU to mimic these built-in SUs) --> actually just ignore these for now, need to figure out how to handle these special SUs
		--if SU has Health, reduce the Health by the appropriate amount (must clone the SU and remove the current one)
		--if SU is DamageToKill type, reduce the DamageToKill value by the appropriate amount (must clone the SU and remove the current one)
		if (SU.proxyType == "Commander" or SU.proxyType == "Boss" or SU.proxyType == "Boss1" or SU.proxyType == "Boss2" or SU.proxyType == "Boss3" or SU.proxyType == "Boss4") then
			--handle Commander/Boss SUs here
			--but don't do anything for now; how should these special Built-In units be handled? They have fixed properties and can't be "weakened"; would have to recreate as a Custom SU which make break other aspects of the game related to those units
			--so just do nothing until I can come up with a good idea for this case
		elseif (SU.proxyType == "CustomSpecialUnit") then
			local builder = WL.CustomSpecialUnitBuilder.CreateCopy (SU);
			-- print ("[PRE]  Health " ..tostring (builder.Health).. ", DamageToKill " ..tostring (builder.DamageToKill).. ", Name " ..tostring (builder.Name));
			local intDamageToSU = 0;
			if (builder.Health ~= nil) then
				intDamageToSU = math.max (0, SU.Health * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100) - Mod.Settings.PoisonDamageFixedSpecialUnits*floatPoisonStrength); builder.Health = intDamageToSU;
				print ("[POISON impact - Health SU damage] terr " ..targetTerritoryID.. "/" ..getTerritoryName (targetTerritoryID, game).. ", Health " ..tostring (SU.Health) ..", damage " ..tostring (intDamageToSU) ..", ".. Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength.. "% damage, fixed damage " ..Mod.Settings.PoisonDamageFixedSpecialUnits*floatPoisonStrength);
			elseif (builder.DamageToKill ~= nil) then
				intDamageToSU = math.max (0, SU.DamageToKill * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100) - Mod.Settings.PoisonDamageFixedSpecialUnits*floatPoisonStrength); builder.DamageToKill = intDamageToSU;
				print ("[POISON impact - DamageToKill SU damage] terr " ..targetTerritoryID.. "/" ..getTerritoryName (targetTerritoryID, game).. ", DamageToKill " ..tostring (SU.DamageToKill) ..", damage " ..tostring (intDamageToSU) ..", ".. Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength.. "% damage, fixed damage " ..Mod.Settings.PoisonDamageFixedSpecialUnits*floatPoisonStrength);
			end

			--if setting to apply to all abilities is true, modify AttackPower, DefensePower, AttackPowerPercent, DefensePowerPercent, DamageAbsorption; ignores the SU Fixed Damage amount, reduce using only SU Percent Damage modifier
			if (Mod.Settings.PoisonDamageAffectsAllAbilities == true) then
				if (builder.AttackPower ~= nil) then builder.AttackPower = math.max (0, SU.AttackPower * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100)); end
				if (builder.DefensePower ~= nil) then builder.DefensePower = math.max (0, SU.DefensePower * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100)); end
				-- if (builder.AttackPowerPercentage ~= nil) then builder.AttackPowerPercentage = math.max (0, SU.AttackPowerPercentage * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100)); end
				-- if (builder.DefensePowerPercentage ~= nil) then builder.DefensePowerPercentage = math.max (0, SU.DefensePowerPercentage * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100)); end
				if (builder.DamageAbsorbedWhenAttacked ~= nil) then builder.DamageAbsorbedWhenAttacked = math.max (0, SU.DamageAbsorbedWhenAttacked * (1-Mod.Settings.PoisonDamagePercentSpecialUnits*floatPoisonStrength/100)); end
				--DamageAbsorbedWhenAttacked is also ignored for Health based SUs, but not really relevant here
			end
			-- print ("[POST] Health " ..tostring (builder.Health).. ", DamageToKill " ..tostring (builder.DamageToKill).. ", Name " ..tostring (builder.Name));

			local newSU = nil;
			--if SU.Health is defined, SU.DamageToKill is ignored even if defined
			-- if (builder.Health == nil and builder.DamageToKill ~= nil and builder.DamageToKill >= 0 or builder.Health ~= nil and builder.Health >= 0) then --this version of the IF creates SUs with 0 Health or 0 DTK when they have been reduced to 0 instead of killing them
			if (builder.Health == nil and builder.DamageToKill ~= nil and builder.DamageToKill > 0 or builder.Health ~= nil and builder.Health > 0) then --this version of the IF kills SUs that have been reduced to 0 Health or 0 DTK
				--SU is still alive, either DTK>0 or Health>0, so remove existing SU + add cloned/reduced SU to territory
				newSU = builder.Build (); --create newSU
				table.insert (SUsNewList, newSU);
				submit_SU_replacer_GUID_mapping (addNewOrder, SU.ID, newSU.ID); --if this mod is a Secondary mod, send the mapping to the MasterMod
				print ("[ATTACK PROCESSING - SU replacement] Old GUID " ..SU.ID.."/" ..SU.Name.. ", replace with New SU " ..newSU.ID.."/"..newSU.Name);
				-- print ("[SU survives - reduce & replace it]")
			else
				--SU died b/c either DTK==0 or Health==0, so just remove existing SU from territory and don't add a new SU
				-- print ("[SU dies - just remove it]")
			end
			table.insert (SUsToRemove, SU.ID);
		end
	end

	--if poison is configured to (A) destroy cities and (B) destroy cities each turn, or (C) this is the 1st turn impact of poison, apply damage to cities
	if (Mod.Settings.NumCitiesDestroyedByPoison ~= nil and Mod.Settings.NumCitiesDestroyedByPoison > 0 and (Mod.Settings.CitiesAreDestroyedEachTurn == true or poisonRecord.turnApplied == game.Game.TurnNumber)) then
		local intCurrentCityCount = (targetTerritory.Structures and targetTerritory.Structures [WL.StructureType.City]) or 0;
		local intNumCitiesToDestroy = math.floor (Mod.Settings.NumCitiesDestroyedByPoison * floatPoisonStrength + 0.5); --destroy # of cities relative to poison strength, round up to nearest whole number
		print ("[POISON - city damage calc] terr " ..targetTerritoryID.. "/" ..getTerritoryName (targetTerritoryID, game).. ", current cities " ..tostring (intCurrentCityCount) ..", num cities to destroy " ..tostring (intNumCitiesToDestroy) ..", strength " ..floatPoisonStrength.. ", resultant strength ".. Mod.Settings.NumCitiesDestroyedByPoison*floatPoisonStrength);

		if (intCurrentCityCount > 0 and intNumCitiesToDestroy > 0) then
			local intNewCityCount = math.max (0, intCurrentCityCount - intNumCitiesToDestroy);
			local structures = impactedTerritory.SetStructuresOpt or {}; --targetTerritory.Structures or {};
			structures [WL.StructureType.City] = intNewCityCount;
			impactedTerritory.SetStructuresOpt = structures;
		end
	end

	--if SUs were modified by Poison, add the SU Removals/Additions to the event order
	--if no SUs were modified and no army damage was done, don't add an event order
	if (#SUsNewList == 0 and #SUsToRemove == 0 and intPoisonArmyDamage ~= 0) then
		--no SUs to add or remove, just apply army damage
		local event = WL.GameOrderEvent.Create (intPoisonPlayerID, strOrderDescription, {}, {impactedTerritory});
		event.JumpToActionSpotOpt = createJumpToLocationObject (game, targetTerritoryID);
		event.TerritoryAnnotationsOpt = {[targetTerritoryID] = WL.TerritoryAnnotation.Create (strPoisonNameText, 4, getColourInteger (50, 175, 0))}; --use Sickly Green for Poison
		event.Icon = 'Poison_40x40';
		addNewOrder (event, false); --needs 'false' b/c this is triggered by a GameOrderEvent that is skipped
	elseif (#SUsNewList == 0 and #SUsToRemove > 0) then --no SUs to add, only SUs to remove (killed by poison), potentially army reductions as well
		local strPoisonMsg = strOrderDescription;
		impactedTerritory.RemoveSpecialUnitsOpt = SUsToRemove; --remove the cloned/converted SUs
		local event = WL.GameOrderEvent.Create (intPoisonPlayerID, strPoisonMsg, {}, {impactedTerritory});
		event.JumpToActionSpotOpt = createJumpToLocationObject (game, targetTerritoryID);
		event.TerritoryAnnotationsOpt = {[targetTerritoryID] = WL.TerritoryAnnotation.Create (strPoisonNameText, 4, getColourInteger(50, 175, 0))}; --use Sickly Green for Poison
		event.Icon = 'Poison_40x40';
		addNewOrder (event, false); --needs 'false' b/c this is triggered by a GameOrderEvent that is skipped
	else
		--SUs to add/remove and potentially army reductions as well
		--add SUs to TO territory in blocks of max 4 SUs at a time per WZ order (WZ limitation)
		local specialsToAdd = split_table_into_blocks (SUsNewList, 4); --split the Specials into blocks of 4, so that they can be added to the target territory in multiple orders

		--iterate through the SU tables (up to 4 SUs per element due to WZ limitation) to add them to the target territory 4 SUs per order at a time
		for k,SUlistBlock in pairs (specialsToAdd) do
			-- if (impactedTerritory == nil) then 
			impactedTerritory.AddSpecialUnits = SUlistBlock; --add Specials to target territory
			local event = nil;
			local strPoisonMsg = strOrderDescription;

			if (k == 1) then
				impactedTerritory.RemoveSpecialUnitsOpt = SUsToRemove; --remove the cloned/converted SUs
				-- event = WL.GameOrderEvent.Create (order.PlayerID, order.Description, {}, {impactedTerritory});
			else
				strPoisonMsg = "[Special Unit poison damage]";
			end
			event = WL.GameOrderEvent.Create (intPoisonPlayerID, strPoisonMsg, {}, {impactedTerritory});
			event.JumpToActionSpotOpt = createJumpToLocationObject (game, targetTerritoryID);
			event.TerritoryAnnotationsOpt = {[targetTerritoryID] = WL.TerritoryAnnotation.Create (strPoisonNameText, 4, getColourInteger(50, 175, 0))}; --use Sickly Green for Poison
			event.Icon = 'Poison_40x40';
			addNewOrder (event, false); --needs 'false' b/c this is triggered by a GameOrderEvent that is skipped
		end
	end
end

--throw Poison on terr intTargetTerritoryID
function execute_Poison_operation (game, order, addNewOrder, skipThisOrder, targetTerritoryID)
	local impactedTerritory = WL.TerritoryModification.Create (targetTerritoryID);

	--Poison only causes impact iff not protected by Shield
	local boolBlockedByShield = territoryHasActiveShield (game.ServerGame.LatestTurnStanding.Territories [targetTerritoryID]);
	if (boolBlockedByShield == false) then
		-- impactedTerritory = apply_Poison_to_Territory (game, order, addNewOrder, skipThisOrder, game.ServerGame.LatestTurnStanding.Territories [targetTerritoryID], impactedTerritory, 1.0); --add Poison custom structure to target terr
		-- apply_Poison_Damage_to_Territory (game, order.PlayerID, order.Description, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [targetTerritoryID], impactedTerritory, 1.0); --apply damage to armies & SUs on the target terr, with strength 1.0 (full strength)

		--Mod.Settings.PoisonCastRange, Mod.Settings.PoisonImpactRange
		--apply Poison to all bordering territories within the range specified by Mod.Settings.PoisonImpactRange, ensure not to double apply by backtracking through connections leading to already processed neighbours
		local intNeighbourLevel = 0; --1st level '0' is processing of the target territory itself
		local terrsToProcess = {}; --store terr IDs to process the neighbour connections of here; remove it from the list once processed; use table.insert/table.remove to add/remove from the list
		local terrsAlreadyProcessed = {}; --store terr IDs that have already had poison applied here to check against to avoid dupe applications; use indeces with terrID as index
		local terrsToProcessNext = {};
		table.insert (terrsToProcess, targetTerritoryID); --add the targetTerritoryID to the list of terrs to process
		local boolFinishedProcessing = false;
		local intPoisonImpactRange = Mod.Settings.PoisonImpactRange or 0; --default to 0 if not set in the mod settings (impact only target, no spread to neighbours)

		--troubleshooting spot in code
		while (#terrsToProcess > 0 and intNeighbourLevel <= intPoisonImpactRange) do
			for _, terrID in pairs (terrsToProcess) do
				local terr = game.Map.Territories [terrID];
				if (terr ~= nil) then
					local impactedTerritory = WL.TerritoryModification.Create (terrID);
					impactedTerritory = apply_Poison_to_Territory (game, order, addNewOrder, skipThisOrder, game.ServerGame.LatestTurnStanding.Territories [terrID], impactedTerritory, 1.0, Mod.Settings.PoisonDuration); --add Poison custom structure to target terr
					apply_Poison_Damage_to_Territory (game, order.PlayerID, order.Description, addNewOrder, game.ServerGame.LatestTurnStanding.Territories [terrID], impactedTerritory, 1.0); --apply damage to armies & SUs on the target terr, with strength 1.0 (full strength)
					terrsAlreadyProcessed [terrID] = true;

					for connID, _ in pairs (terr.ConnectedTo) do
					--connID is a neighbour of terrID and has not yet been processed, so apply Poison to it and add it to the list of terrs to process next
						if (terrsAlreadyProcessed [connID] == nil) then
							terrsAlreadyProcessed [connID] = true;
							table.insert (terrsToProcessNext, connID); --add this neighbour to the list of terrs to process next
						end
					end
				end
			end

			terrsToProcess = terrsToProcessNext;
			terrsToProcessNext = {};
			intNeighbourLevel = intNeighbourLevel + 1;
		end
	else
		--Poison was blocked by Shield, so no damage is done; enter an order indicating what happened
		local event = WL.GameOrderEvent.Create (order.PlayerID, order.Description .. " (blocked by Shield)", {}, {impactedTerritory});
		event.JumpToActionSpotOpt = createJumpToLocationObject (game, targetTerritoryID);
		event.TerritoryAnnotationsOpt = {[targetTerritoryID] = WL.TerritoryAnnotation.Create (strPoisonNameText .. " spew (blocked by Shield)", 4, getColourInteger(50, 175, 0))}; --use Sickly Green for Poison
		event.Icon = 'Poison_40x40';
		addNewOrder (event, true);
	end
end

function split (inputstr, sep)
	if inputstr == nil then return {}; end
	if sep == nil then
			sep = "%s"
	end
	local t={} ; i=1
	for str in string.gmatch (inputstr, "([^"..sep.."]+)") do
			t[i] = str
			i = i + 1
	end
	return t
end

function territoryHasActiveShield (territory)
	if not territory then return false; end

	for _, specialUnit in pairs (territory.NumArmies.SpecialUnits) do
		if (specialUnit.proxyType == 'CustomSpecialUnit' and specialUnit.Name == 'Shield') then return (true); end
	end

	return (false);
end

function createJumpToLocationObject (game, targetTerritoryID)
	if (game.Map.Territories[targetTerritoryID] == nil) then return WL.RectangleVM.Create (1,1,1,1); end --territory ID does not exist for this game/template/map, so just use 1,1,1,1 (should be on every map)
	return (WL.RectangleVM.Create(
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY,
		game.Map.Territories[targetTerritoryID].MiddlePointX,
		game.Map.Territories[targetTerritoryID].MiddlePointY));
end

--given 0-255 RGB integers, return a single 24-bit integer
function getColourInteger (red, green, blue)
	return red*256^2 + green*256 + blue;
end

--create a new special unit and provide the created SU as the return value
function build_specialUnit (OwnerPlayerID, Name, ImageFilename, AttackPower, DefensePower, AttackPowerPercentage, DefensePowerPercentage, DamageAbsorbedWhenAttacked, DamageToKill, Health, CombatOrder, CanBeGiftedWithGiftCard, CanBeTransferredToTeammate, CanBeAirliftedToSelf, CanBeAirliftedToTeammate, IsVisibleToAllPlayers, ModData)
    local builder = WL.CustomSpecialUnitBuilder.Create (OwnerPlayerID);
	builder.Name = Name;
	builder.IncludeABeforeName = false;
	builder.ImageFilename = ImageFilename;
	if (AttackPower ~= nil) then builder.AttackPower = AttackPower; else builder.AttackPower = 0; end
	if (AttackPowerPercentage ~= nil) then builder.AttackPowerPercentage = AttackPowerPercentage; end
	if (DefensePower ~= nil) then builder.DefensePower = DefensePower; else builder.DefensePower = 0; end
	if (DefensePowerPercentage ~= nil) then builder.DefensePowerPercentage = DefensePowerPercentage; end
	if (DamageToKill ~= nil) then builder.DamageToKill = DamageToKill; else builder.DamageToKill = 0; end
	if (DamageAbsorbedWhenAttacked ~= nil) then builder.DamageAbsorbedWhenAttacked = DamageAbsorbedWhenAttacked; end
	if (Health ~= nil) then builder.Health = Health; else builder.Health = nil; end
	if (CombatOrder ~= nil) then builder.CombatOrder = CombatOrder; else builder.CombatOrder = 0; end
	if (CanBeGiftedWithGiftCard ~= nil) then builder.CanBeGiftedWithGiftCard = CanBeGiftedWithGiftCard; else builder.CanBeGiftedWithGiftCard = false; end
	if (CanBeTransferredToTeammate ~= nil) then builder.CanBeTransferredToTeammate = CanBeTransferredToTeammate; else builder.CanBeTransferredToTeammate = false; end
	if (CanBeAirliftedToSelf ~= nil) then builder.CanBeAirliftedToSelf = CanBeAirliftedToSelf; else builder.CanBeAirliftedToSelf = false; end
	if (CanBeAirliftedToTeammate ~= nil) then builder.CanBeAirliftedToTeammate = CanBeAirliftedToTeammate; else builder.CanBeAirliftedToTeammate = false; end
	if (IsVisibleToAllPlayers ~= nil) then builder.IsVisibleToAllPlayers = IsVisibleToAllPlayers; else builder.IsVisibleToAllPlayers = false; end
	if (ModData ~= nil) then builder.ModData = ModData; else builder.ModData = ""; end

	local specialUnit = builder.Build ();
	return (specialUnit);
end

function split_table_into_blocks (data, blockSize)
	local blocks = {};
	for i = 1, #data, blockSize do
		local block = {};
		for j = i, math.min(i + blockSize - 1, #data) do
			table.insert(block, data[j]);
		end
		table.insert(blocks, block);
	end
	return blocks;
end

function getTerritoryName (intTerrID, game)
	if (intTerrID) == nil then return nil; end
	if (game.Map.Territories[intTerrID] == nil) then return nil; end --territory ID does not exist for this game/template/map
	return (game.Map.Territories[intTerrID].Name);
end

function tablelength (T)
	local count = 0;
	if (T==nil) then return 0; end
	if (type (T) ~= "table") then return 0; end
	for _ in pairs (T) do count = count + 1 end
	return count
end
--[[
Client_PresentConfigureUI (Client_PresentConfigureUI.lua) - player checks mod on Create Game page
Client_SaveConfigureUI (Client_SaveConfigureUI.lua) - player click Submit on Mod page with this mod
Client_PresentSettingsUI (Client_PresentSettingsUI.lua) - player opens Game Settings panel of a game
Client_PresentMenuUI (Client_PresentMenuUI.lua) - player clicks on the mod button in the Game menu
Client_GameOrderCreated (Client_GameOrderCreated.lua) - player creates an order in the client
Client_GameCommit (Client_GameCommit.lua) - player clicks the Commit button in the client
Client_GameRefresh (Client_GameRefresh.lua) - whenever the client gets data about this game from the server
Client_PresentCommercePurchaseUI (Client_PresentCommercePurchaseUI.lua) - player clicks the "Build" button (Commerce game)

TODOs:
- Airstrike - add support for SUs eat Neutrals / Behemoths for the invulnerable to neutrals & increased damage to neutrals; need to embed this in ModData somehow to convey the traits -- which is fine for Behemoth but not for SUs eat Neutrals b/c this must work for all SUs w/o
-             being able to specify their ModData contents; T1 custom game order message conveyance?
- add backwards compatibility for Custom Card Package v1 to work on already started games, then get dabo to replace the old code
- Phantoms - add support for AIRLIFT/AIRSTRIKE, and also MA! (oh my!)

- TEST GAME: https://www.warzone.com/MultiPlayer?GameID=40398835
	- Tested and working:
		- Nuke - working fine, including showing that Nuke doesn't affect Specials
		- Card Block, Card Pieces
		- Pestilence
		- Neutralize - works properly, confirmed that stuff reverts back to normal state after X turns
		- Deneutralize - tested Deneutralize on natural neutrals & neutralized neutrals, have taken over specials including a Commander
		- Isolation - confirmed it's blocking movements/airlifts & appropriate messages, expires properly, removes the special unit visual
		- Quicksand - confirmed it's blocking movements/airlifts & appropriate messages, expires properly, removes the special unit visual
		- Tornados - Idle power structure shows up; confirm it disappears; damage is OK, confirmed it ends at proper time
		- Earthquake - no visual; damage is OK, confirmed is ends at proper time
		- Shields - properly block all incoming damage & do no damage; cannot move
		- Monolith - properly prevent a territory from capture while protecting no units on that territory
- Implement NOW:
	- Tornado not expiring?
	- expand Module checks into:
		- code for Quicksand/Isolation in process_game_orders_AttackTransfers
		- GOC, GameCommit, Game Refresh files, Game custom message, ?start game?, 
		- game refresh file
	- Card Block expired notification order is assigned to CASTING PLAYER, so casting player sees the order note not the player it was cast on
	- Quicksand routine running for non-quicksand impacted territories? is it actually doing anything?
	- for every 'intercept click' use, ensure that the dialog hasn't been closed before trying to access the object it tried to 
	- add checks for bad values (negative #'s, etc) for card settings; eg: # of pieces to divide card into as 0 = WZ divide by 0 error! but negative #'s don't make sense either
	- remove 'mod skipped' order from Card Block blocked card plays (use Suppress) b/c we're adding a customized/better skip order message
	- create own Unit Inspector; add to my mods
	- dupe card plays when multiple mods in use -- the both process redeems/blocks/earthquakes/etc -- oops!
	- Monolith
		- -1 duration value seems to sometimes not always cause it to expire right away? 1st one seems to fine, others after that not so much? (doesn't make sense)
		- likely related to -1 duration, spends a lot of time (?) searching for the unit - maybe it's trying to expire it? output appears from the fsu function (find special unit)
	- Airstrike
		- apply checks to ensure only selecting source as own territory
		- include some kind of code to handle Commanders dying - eliminate the player? what about if Resurrection is in play? (hmmm) -- could potentially write an attack (a transfer?) that forcibly kills Commander, to trigger Resurrection?
		- include code for other built-in Specials (Boss, etc) - it handles Custom SUs & Commanders ok but bosses aren't included
			- swipe the code from Essentials / Unit Inspector, it's all there (manual coding + pulling some fields)
		- implement the check to allow/deny for Airlifts to fogged territories/neutrals/played owned territories/target Commanders/Specials
		- Airstrike Play Card dialog - clicking Select Source Territory again doesn't work; need to close & reopen the dialog
	
- account for attacks by %! in this case, numArmies is the %, and you need to calc yourself actual numarmies = % * armies left on the territory!
	- add "on <location name>" for messages like "Shield expired", change to "Shield expired on North Brazil"; the camera focus isn't always clear enough
	- captured Quicksand territories lose the Special Unit indicator; recreate it; do it as part of Server_TurnAdvance_Order, not @ _End, so it comes back right away and looks accurate for the remainder of the turn
	- attacking OUT OF SHIELDS seems to result (in Server_AdvanceTurn_Order) in WZ "order could not be executed"; can't figure out why this happens with Shields but not Monoliths (etc) ... BUT ... was able to block the order and replace w/o the specials in Client_GameOrderCreated and then it processes fine in Server_TurnAdvance_Order
	- Quicksand -- need to apply excess damage to specials

- issues to resolve before publishing:
	- make cards activate @ end of turns, not at beginning; less cheese
	- Pestilence - structures prevent going neutral?
	- new Cards/SUs - "Fortune" new Special that gives +x% attack bonus for some # of turns; make it a special that absorbs 0, takes 1 damage, does 0 damage, high combat order but before Monolith
	- new Cards/SUs - "Favour" new Special that gives +x% defense bonus for some # of turns; make it a special that absorbs 0, takes 1 damage, does 0 damage, high combat order but before Monolith
	- new mod - "Fortune favours the bold" grants +x% attack power & +y% defense power in all battles that a Commander takes part in (permanent)
	- when moving 
	- Forest Fire + Airstrike UI not updating Mod.Settings values (hmmmm, naze da!!)
	- is UI_factions.lua actually required? isn't it just essentially calling a function to call the UI.functions of the same type? just a 1-step unnecessary addition each time?
	- fix function IsPlayerActive - always seems to return false
	- change Pestilence alert from UI.Alert to a regular popup with "I understand/I'm ready (will popup a notification on Turn Commit but otherwise will leave you alone and not nag-warn you again)" button & "Remind me again in 10 mins" button
	- erase the pending Pestilence order from eliminated players (but not from players that went AI - don't let them get out of it that easily)
	--*** rename these (after TEST GAME w/MP/Rex is done) to QuicksandDefenderDamageTakenModifier & QuicksandAttackerDamageGivenModifier so it's clear how it applies to the 'result' of an order
		--Mod.Settings.QuicksandDefenderDamageTakenModifier = 1.5; --increase damage taken by defender 50% while in quicksand
		--Mod.Settings.QuicksandAttackerDamageTakenModifier = 0.5; --reduce damage given by defender 50% while in quicksand
	- desc for Earthquake - add damage to message
	- Isolation move skip - use jumplocation to show the territory isolation area
	- Pestilence - actually just delay the PlayCard operation until the ACTUAL HIT turn; do the warning in advance, play the card on the appropriate turn to align with Active Cards
	- Isolation - after playing, dialog stays open - close it down!
	- Quicksand - for the combat, instead of doing a full manual attack, perhaps can just subtract x% damage from the attacking units & add y% damage to the defending units on the combat record
	- tornados - multiple tornados on same territory create multiple 'power' structures, but (A) don't do multiple damage hits, (B) only 1 structure is removed @ end; this is b/c it's put into a table by element of that territory, so each overwrites each other to make just 1 entry, hmmmm
	- add Card Hold - restrict # of cards that can be held for X turns
	- add Conceal - cast fog (light?) on a territory (bonus?) to everyone but self
	- add Portal/Nydus Canal - create a structure (which building?) for X turns  (or permanent? or make it so territory owner can demolish it [takes 1 turn to do so]) that enables units to travel from 1 portal to another
	- create table/routines to auto-remove special units after X turns; not specific to any card, any card can use it
		- also ensures that if the special is removed @ end of turn, it is replaced
	- Isolation move skip - suppress 1st skip order; no value in it
	- Pestilence - in player selection list, remove players that have been casted on BY YOU already this turn; can't control by others (even if they put it in, they may cancel it)
	- @ end of turn, check if the territories for Isolation/Quicksand are missing special unit visual aids and if so, recreate them
	- ask Fizz to allow negative #'s for specials' power?
	- separate cards into a few different mods; already have the max 5 special unit images per mod for Isolation, Neutralize, Shield, Monolith, Quicksand, so no room to make special unit images for Tornado, Earthquake, Forest Fire
		- mod 1: Nuke, Pestilence, Isolation
		- mod 2: Shield, Monolith, Neutralize, Deneutralize, Phantom
		- mod 3: Card Block, Card Piece, Card Hold (future)
		- mod 4: Quicksand, Tornado, Earthquake, Forest Fire, Airstrike
		- mod 5: Resurrection
		- mod 6: Portal - enable options to play it as a card and also as a purchase
		- mod 7: Fortune & Favour
		- mod 8: Fortune Favours the Bold! (for Commanders - no cards, no additional specials) - works well w/Resurrection
	- Tornado - add damage reduction % config item, so can make it a permanent tornado that slowly fades away over time
	- Earthquake - add damage reduction % config item, so can make it a permanent tornado that slowly fades away over time
	- Forest Fire - add damage reduction % config item, so it can reduce in damage (or increase) as it spreads
		- change FF "Duration" to "Spread range"
	- add a table for "special unit placements"; for visual cue items such as Isolation, Quicksand, Neutralize, etc - where it's just an indicator of the effect, not a controlable unit
		- this table tracks the units, their IDs and locations, and checks @ end of turn if they are where they should be, and if missing (if destroyed), recreate them; they can't move so no concerns with them being on another territory (exception if something like Swap Territories moves them, etc)
	- Isolation Special - can be blockaded; then there's no visual indicator; write code to detect this, recreate it & update the appropriate IsolationData record with it
	- see if can catch "Shield wore off" order; same for Monolith, Isolation, etc; Pestilence has funny count b/c of Warning turn
	- Pestilence - submit duration+1 as WZ card duration? it'll show up 1 turn early but end on time; or as now, show up early but then end 1 turn early
		OR store Pesti order in table & put in customOrder, but don't call playCard until the warning turn is over and the actual HIT turn is here
	- ISOLATION expirations BROKEN ???
	check for SHIELD, MONOLITH
	- on mod config screen, add blurb beside or beneath checkbox to indicate what each card does; keep mod description short b/c it appends that to top of the mod config screen
	- Pestilence - don't notify Eliminated users that they're being pestilenced; and don't bother implementing it on eliminated users either, just pop the record off
	- any other items to notify in Game_Refresh? there are other duration items but none as comprehensive as Pesti; maybe Earthquake? It won't turn stuff neutral so not as catastrophic
	- disable Neutralize on Commanders, maybe all specials? test with AIs gifted specials - unless Fizz fixes -> going to fix in next update, yay! So don't bother disabling them
	- implement Quicksand - it's essentially a 1-way Isolation (block attack/transfers FROM targetTerritory but not TO) with a different special that causes increased damage, test with the damage field @ -50% instead of +ve
	- implement Tornado - it's essentially a 1-territory Pestilence
	- Nuke - document that negative values = Nuclear healing bombs
	- Monolith - add a Monolith special unit for X turns; does 0 damage with infinite defense BUT combat order is LAST; so it protects nothing but never dies itself thus perfectly protects a territory, can be airlifted? can't be gifted
		- other units can move, live, die on the territory, but the Monolith never dies, so the territory can never be captured by an enemy
	- Shield - add a Shield special unit; the opposite of the Monolith; a unit that does no damage, can't die but is FIRST in combat order; so blocks all normal damage from attacks/bombs/anything that does attacks against armies (.AddArmies)
	- for reference: krinid userID=1058239
	- trying to bring up Menu (wth?) in MP (why is it even there?) generates error trying to reference Game.Us -> which is blank for players not in the game (JK_3 tried it and he's not in the game)
	- Shield description not clear - most users don't understand combat order
	- Monolith - description not complete; can't be killed is clear but not clear that it doesn't protect units
	
- issues to deal with in later version:
	- idea - some way of being "safe" from Forest Fire? use Shield on the territory? or naw?
	- idea - Shield protects from Nuke? Regular Bombs?
	- Neutralize - if territory is captured but goes Neutral again, it reverts back to original owner; not sure if this is ok or not; hmmm
	- need to stop anything else from moving? other specials? tornado? etc
	- ensure that the "checks" (Pesti/Isolation/CardBlock/etc) aren't running all the time; only do them if there is appropriate data for them (publicGameData) and the card is enabled, else just skip it, certainly don't search for data for every user every turn when it's clear there is none
	- ensure GLOBAL variables aren't going wild; SP behaves differently than MP, recall
	- do some value checking to ensure that things like Isolation Duration is not negative, etc; in SaveConfig
	- check all MOD files for other code, confirm if updates/removals/etc are required
	- check out Fizzer Utitilies function in TankCardMod
	- CAN'T do yet - get rid of 1 of the 2 card order entries; ideally have official Card play order @ top where it belongs, skip the attack order
	- add WEIGHT to the card piece configs
	- add Implementation Phase to more cards
	- most cards missing "# of pieces per turn" UI / setDefault / cardCallBack implementation (oopsie)
	- write code to check for presence of Special Units in moves, namely attack/transfer/airlift moves, and cancel order and replace with order w/o the special - is this necessary? Can't move at all, so just cancel whole move (current state for Isolate) & can't move at all for Neutrals
	- Neutralize
		- add Client side checks for Specials/Commander; similar to Diplo, let player play it if they want; depending on TurnPhase of Neutralize vs other operatoins, maybe player will get the specials off the territory by the time the Neutralize implements
		- finish code to SKIP Neutralizes with specials/commanders in play; code detects it, just needs to actually skip it now
		- AIs cause errors by trying to move units/specials that went neutral - add check to Server_TurnAdvance_Order, cancel order if AI tries to move units from a territory it doesn't own (doh!)
			- ^^^didn't work, game errored out before order was received in Server_TurnAdvance_Order; try looking in Server_TurnAdvance_Start
		- do checks in Server hooks for Neutralize/Deneutralize to ensure that the orders make sense, ie: are casting Neutralize on an owned territory and Deneutralize on a neutral; in case something changed since client check/block hacking
		- add Rex request for "blockade" functionality - to increase armies on the neutral before reverting back to the original amount when it reverts or deneutralizes
		- add a turnPhase implementation - early/later in move
		- Skip orders which can't be executed and would waste resources, eg: airlift on a neutralized territory, don't consume the card, not fair
		- Revert after X turns; is there a FUNC for this? Or is it just manual?
		- Duration -- not accurate; assumption is that it starts from END OF TURN, and thus duration=1 that starts at BEGINNING OF TURN actually ends up being duration 2, eg: T1 start w/duration 1 assumes T1 end of turn thus expires T2 end of turn = 2 turns impacted
		   ^^ feature request to change this?
		   ^^ additional feature request - add event (function) to catch the "card effect wears off" orders; they appear in Advance Turn order list but are never sent to Server_Advance_Turn so can't act on them
		- Add config setting to add Blockade functionality, ie: multiple units by a factor
		- Add config setting that when duration ends and it reverts to units that it goes back to orig armies or multiplied by some factor, recommended <=1.0 but allows >1.0 for crazy junk
		- Add config to set whether it happens at beginning of turn (like EB) or at end of turn (like regular B)
		- Add config whether it works if there are (A) Specials, (B) Structures on the territory
		- ensure Duration is a whole number (>=0), no negatives; same for all cards with Duration
	- Deneutralize
		- add config to specify % loss of units when turning to active territory
			--> ensure correctly implements the reduction from Neutralized territory if the "blockade" functionality is enabled
			--> then additionally apply the % configurable reduction is that config option is enable
		- what happens to Specials on the target territory if Deneutralized to a different player? Notably commander!
		- add a turnPhase implementation - early/later in move
	- Isolation - add checkbox to indicate whether isolation happens @ start of current turn (and affects that turn) or @ end of current turn (and affect starts next turn)
	- use Client side code to checks Orders entered in order to popup note when attacking/transferring to/from Isolated territory or out of Quicksand territory
- improvements to make before publishing:
	- miscellaneous settings - enable Sanction plays on self, enable Sanction plays on others
	- for all cards, add the current missing "num piece to earn per turn" option/setting; currently it defaults to 1 for all (oopsie)
	- change PhaseOrder play point for each card in PlayCard invocation to whatever makes sense for that card
	- add "Jump to Event" aspect to each order (eg: territory being Nuked/Isolated/etc)
	- add some headlines to the popup card play dialogs; they just say "Mod: Custom Card Package v2" (change the name!) --> add a blurb so it's clear that it's Nuke/Iso/Pesti/etc
	- update text on orders derived from PlayCard; can't change position in order list (yet) so just make it a generic "plays discard" type of message
	- Isolation
		- add Client order check when inputs an order to/from an Isolated territory
		- add configuration to block IN moves, OUT moves, airlifts, gifts, deployments
		- hmmm, add configurable attack/damage buff change aspect and this has same function as Quicksand (hmmmm)
	- Pestilence
		- configure to permit X turns in advance of time of card of play; default is 1, 0 is current turn card is played
		- configure for 0->turns to neutral, Yes/No/only if no Specials/Even if there are specials/only if there is a structure/etc
		- config to allow for multiple turns; configurable for crescendo/decrescendo effect
		- change Pesti player selection dialog o Fizz-style full-width style
		- allow negative damage to deliver on the healing bomb requests?
]]

-- require("UI_Events");
require("utilities");

function Client_PresentConfigureUI(rootParent)
	loadActiveModules(); --load the code to identify which cards are active for this mod
	setDefaultValues(); --set defaults for Mod.Settings values if they don't have values already from previous invocation/saved template/etc
	create_card_checkbox_UI_controls (rootParent); --create checkboxes, 1 for each Card to enable/disable appropriately
	update_all_card_UI_display();
	updateModSettingsFromUI(); -- update Mod.Settings values with UI values if the UIs are enabled/populated
end

function loadActiveModules ()
	require ("activeModules"); --load the code to identify which cards are active for this mod
	if activeModules==nil then activeModules = {["Nuke"]=true, ["Pestilence"]=true, ["Shield"]=true, ["Monolith"]=true}; end --if not specified from activeModules.lua, just default to a small subset of cards
end

function create_card_checkbox_UI_controls (rootParent)
	-- GlobalRoot=nil;
    -- GlobalRoot = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth(1);
    -- Init();
    -- DestroyWindow();

	local MainModUI = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth(1);
	UI.CreateLabel (MainModUI).SetText("Select which cards to enable:").SetColor(getColourCode ("subheading"));

	if (activeModules["Nuke"] == true) then
		vertNukeSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		NukeCardCheckbox = UI.CreateCheckBox (vertNukeSettingsHeading).SetText("Nuke").SetIsChecked(Mod.Settings.NukeEnabled).SetOnValueChanged(function() nukeCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Pestilence"] == true) then
		vertPestiSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		PestilenceCheckbox = UI.CreateCheckBox (vertPestiSettingsHeading).SetText("Pestilence").SetIsChecked(Mod.Settings.PestilenceEnabled).SetOnValueChanged(function() pestilenceCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Isolation"] == true) then
		vertIsolationSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		IsolationCardCheckbox = UI.CreateCheckBox (vertIsolationSettingsHeading).SetText("Isolation").SetIsChecked(Mod.Settings.IsolationEnabled).SetOnValueChanged(function() isolationCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Shield"] == true) then
		vertShieldSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		ShieldCardCheckbox = UI.CreateCheckBox (vertShieldSettingsHeading).SetText("Shield").SetIsChecked(Mod.Settings.ShieldEnabled).SetOnValueChanged(function() shieldCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Monolith"] == true) then
		vertMonolithSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		MonolithCardCheckbox = UI.CreateCheckBox (vertMonolithSettingsHeading).SetText("Monolith").SetIsChecked(Mod.Settings.MonolithEnabled).SetOnValueChanged(function() monolithCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Phantom"] == true) then
		vertPhantomSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		PhantomCardCheckbox = UI.CreateCheckBox (vertPhantomSettingsHeading).SetText("Phantom").SetIsChecked(Mod.Settings.PhantomEnabled).SetOnValueChanged(function() phantomCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Neutralize"] == true) then
		vertNeutralizeSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		NeutralizeCardCheckbox = UI.CreateCheckBox (vertNeutralizeSettingsHeading).SetText("Neutralize").SetIsChecked(Mod.Settings.NeutralizeEnabled).SetOnValueChanged(function() neutralizeCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Deneutralize"] == true) then
		vertDeneutralizeSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		DeneutralizeCardCheckbox = UI.CreateCheckBox (vertDeneutralizeSettingsHeading).SetText("Deneutralize").SetIsChecked(Mod.Settings.DeneutralizeEnabled).SetOnValueChanged(function() deneutralizeCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Card Block"] == true) then
		vertCardBlockSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		CardBlockCardCheckbox = UI.CreateCheckBox (vertCardBlockSettingsHeading).SetText("Card Block").SetIsChecked(Mod.Settings.CardBlockEnabled).SetOnValueChanged(function() cardBlockCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Card Hold"] == true) then
		vertCardHoldSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		CardHoldCardCheckbox = UI.CreateCheckBox (vertCardHoldSettingsHeading).SetText("Card Hold").SetIsChecked(Mod.Settings.CardHoldEnabled).SetOnValueChanged(function() cardHoldCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Card Pieces"] == true) then
		vertCardPiecesSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		CardPiecesCardCheckbox = UI.CreateCheckBox (vertCardPiecesSettingsHeading).SetText("Card Pieces").SetIsChecked(Mod.Settings.CardPiecesEnabled).SetOnValueChanged(function() cardPiecesCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Tornado"] == true) then
		vertTornadoSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		TornadoCardCheckbox = UI.CreateCheckBox (vertTornadoSettingsHeading).SetText("Tornado").SetIsChecked(Mod.Settings.TornadoEnabled).SetOnValueChanged(function() tornadoCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Quicksand"] == true) then
		vertQuicksandSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		QuicksandCardCheckbox = UI.CreateCheckBox (vertQuicksandSettingsHeading).SetText("Quicksand").SetIsChecked(Mod.Settings.QuicksandEnabled).SetOnValueChanged(function() quicksandCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Earthquake"] == true) then
		vertEarthquakeSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		EarthquakeCardCheckbox = UI.CreateCheckBox (vertEarthquakeSettingsHeading).SetText("Earthquake").SetIsChecked(Mod.Settings.EarthquakeEnabled).SetOnValueChanged(function() earthquakeCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Airstrike"] == true) then
		vertAirstrikeSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		--UI.CreateLabel (vertAirstrikeSettingsHeading).SetText ("- - - - - Coming soon - - - - -");
		AirstrikeCardCheckbox = UI.CreateCheckBox (vertAirstrikeSettingsHeading).SetText("Airstrike").SetIsChecked(Mod.Settings.AirstrikeEnabled).SetOnValueChanged(function() airstrikeCheckboxClicked() end).SetInteractable(true);
	end

	if (activeModules["Forest Fire"] == true) then
		vertForestFireSettingsHeading = UI.CreateVerticalLayoutGroup (MainModUI);
		-- UI.CreateLabel (vertForestFireSettingsHeading).SetText ("- - - - - Coming soon - - - - -");
		ForestFireCardCheckbox = UI.CreateCheckBox (vertForestFireSettingsHeading).SetText("Wildfire").SetIsChecked(Mod.Settings.ForestFireEnabled).SetOnValueChanged(function() forestFireCheckboxClicked() end).SetInteractable(true);
	end
end

function update_all_card_UI_display()
	--call the functions for each Card type to update the UI; this is necessary for when the cards are enabled already and the Mod Settings menu is opened; eg: from a saved template or just going back into Mods after Submitting
	--only call these functions if the cards are included in this mod
	if (activeModules["Nuke"] == true) then nukeCheckboxClicked(); end
	if (activeModules["Pestilence"] == true) then pestilenceCheckboxClicked(); end
	if (activeModules["Isolation"] == true) then isolationCheckboxClicked(); end
	if (activeModules["Shield"] == true) then shieldCheckboxClicked(); end
	if (activeModules["Monolith"] == true) then monolithCheckboxClicked(); end
	if (activeModules["Phantom"] == true) then phantomCheckboxClicked(); end;
	if (activeModules["Neutralize"] == true) then neutralizeCheckboxClicked(); end
	if (activeModules["Deneutralize"] == true) then deneutralizeCheckboxClicked(); end
	if (activeModules["Card Block"] == true) then cardBlockCheckboxClicked(); end;
	if (activeModules["Card Pieces"] == true) then cardPiecesCheckboxClicked(); end
	if (activeModules["Card Hold"] == true) then cardHoldCheckboxClicked(); end;
	if (activeModules["Tornado"] == true) then tornadoCheckboxClicked(); end
	if (activeModules["Quicksand"] == true) then quicksandCheckboxClicked(); end
	if (activeModules["Airstrike"] == true) then airstrikeCheckboxClicked(); end
	if (activeModules["Forest Fire"] == true) then forestFireCheckboxClicked(); end
	if (activeModules["Earthquake"] == true) then earthquakeCheckboxClicked(); end
end

function cardHoldCheckboxClicked()
	if (CardHoldCardCheckbox==nil) then return; end --Card Hold card isn't activated for this mod, don't process anything

	Mod.Settings.CardHoldEnabled = CardHoldCardCheckbox.GetIsChecked();
	if (CardHoldCardCheckbox.GetIsChecked() == false) then
		if (vertCardHoldSettingsDetails ~= nil) then
			updateModSettingsFromUI();
			UI.Destroy(vertCardHoldSettingsDetails);
		end
	else
		vertCardHoldSettingsDetails = UI.CreateVerticalLayoutGroup (vertCardHoldSettingsHeading);
		local UIcontainer = vertCardHoldSettingsDetails;
		local horzCardHoldDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldDuration).SetText("Duration: ");
		CardHoldDuration = UI.CreateNumberInputField (horzCardHoldDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.CardHoldDuration).SetWholeNumbers(true).SetInteractable(true);

		local horzCardHoldNewCardHoldLimit = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldNewCardHoldLimit).SetText("New card hold limit: ");
		CardHoldNewCardHoldLimit = UI.CreateNumberInputField (horzCardHoldNewCardHoldLimit).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardHoldNewCardHoldLimit).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("(temporary new limit for # of cards that can be held before a player is forced to play or discard)");

		local horzCardHoldPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		CardHoldPiecesNeeded = UI.CreateNumberInputField (horzCardHoldPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardHoldPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzCardHoldStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldStartPieces).SetText("Pieces given to each player at the start: ");
		CardHoldStartPieces = UI.CreateNumberInputField (horzCardHoldStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardHoldStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzCardHoldPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		CardHoldPiecesPerTurn = UI.CreateNumberInputField (horzCardHoldPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardHoldPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzCardHoldCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardHoldCardWeight).SetText("Card weight: ");
		CardHoldCardWeight = UI.CreateNumberInputField (horzCardHoldCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.CardHoldCardWeight).SetInteractable(true);
	end
end

function cardBlockCheckboxClicked()
	if (CardBlockCardCheckbox==nil) then return; end --Card Block card isn't activated for this mod, don't process anything

    Mod.Settings.CardBlockEnabled = CardBlockCardCheckbox.GetIsChecked();
    if (CardBlockCardCheckbox.GetIsChecked() == false) then
        if (vertCardBlockSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertCardBlockSettingsDetails);
        end
    else
        vertCardBlockSettingsDetails = UI.CreateVerticalLayoutGroup (vertCardBlockSettingsHeading);
        local UIcontainer = vertCardBlockSettingsDetails;
        local horzCardBlockDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzCardBlockDuration).SetText("Duration: ");
        CardBlockDuration = UI.CreateNumberInputField (horzCardBlockDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.CardBlockDuration).SetWholeNumbers(true).SetInteractable(true);

		local horzCardBlockPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzCardBlockPiecesNeeded).SetText("Number of pieces to divide the card into: ");
        CardBlockPiecesNeeded = UI.CreateNumberInputField (horzCardBlockPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardBlockPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzCardBlockStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzCardBlockStartPieces).SetText("Pieces given to each player at the start: ");
        CardBlockStartPieces = UI.CreateNumberInputField (horzCardBlockStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardBlockStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzCardBlockPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzCardBlockPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        CardBlockPiecesPerTurn = UI.CreateNumberInputField (horzCardBlockPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardBlockPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzCardBlockCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardBlockCardWeight).SetText("Card weight: ");
		CardBlockCardWeight = UI.CreateNumberInputField (horzCardBlockCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.CardBlockCardWeight).SetInteractable(true);		
	end
end

function earthquakeCheckboxClicked()
	if (EarthquakeCardCheckbox==nil) then return; end --Earthquake card isn't activated for this mod, don't process anything

    Mod.Settings.EarthquakeEnabled = EarthquakeCardCheckbox.GetIsChecked();
    if (EarthquakeCardCheckbox.GetIsChecked() == false) then
        if (vertEarthquakeSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertEarthquakeSettingsDetails);
        end
    else
        vertEarthquakeSettingsDetails = UI.CreateVerticalLayoutGroup (vertEarthquakeSettingsHeading);
        local UIcontainer = vertEarthquakeSettingsDetails;
        local horzEarthquakeDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzEarthquakeDuration).SetText("Duration: ");
        EarthquakeDuration = UI.CreateNumberInputField (horzEarthquakeDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.EarthquakeDuration).SetWholeNumbers(true).SetInteractable(true);

		local horzEarthquakeStrength = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzEarthquakeStrength).SetText("Strength: ");
        EarthquakeStrength = UI.CreateNumberInputField (horzEarthquakeStrength).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(Mod.Settings.EarthquakeStrength).SetWholeNumbers(true).SetInteractable(true);
        UI.CreateLabel (UIcontainer).SetText("(how much damage the Earthquake will do to each territory in the bonus each turn)");

		local horzEarthquakePiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzEarthquakePiecesNeeded).SetText("Number of pieces to divide the card into: ");
        EarthquakePiecesNeeded = UI.CreateNumberInputField (horzEarthquakePiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.EarthquakePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzEarthquakeStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzEarthquakeStartPieces).SetText("Pieces given to each player at the start: ");
        EarthquakeStartPieces = UI.CreateNumberInputField (horzEarthquakeStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.EarthquakeStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzEarthquakePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzEarthquakePiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        EarthquakePiecesPerTurn = UI.CreateNumberInputField (horzEarthquakePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.EarthquakePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzEarthquakeCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzEarthquakeCardWeight).SetText("Card weight: ");
		EarthquakeCardWeight = UI.CreateNumberInputField (horzEarthquakeCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.EarthquakeCardWeight).SetInteractable(true);
	end
end

function tornadoCheckboxClicked()
	if (TornadoCardCheckbox==nil) then return; end --Tornado card isn't activated for this mod, don't process anything

    Mod.Settings.TornadoEnabled = TornadoCardCheckbox.GetIsChecked();
    if (TornadoCardCheckbox.GetIsChecked() == false) then
        if (vertTornadoSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertTornadoSettingsDetails);
        end
    else
        vertTornadoSettingsDetails = UI.CreateVerticalLayoutGroup (vertTornadoSettingsHeading);
        local UIcontainer = vertTornadoSettingsDetails;
        local horzTornadoDuration = UI.CreateHorizontalLayoutGroup (UIcontainer).SetFlexibleWidth (1.0);
        UI.CreateLabel (horzTornadoDuration).SetText("Duration: ").SetFlexibleWidth (0.5);
        TornadoDuration = UI.CreateNumberInputField (horzTornadoDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.TornadoDuration).SetWholeNumbers(true).SetInteractable(true).SetFlexibleWidth (0.5);
        UI.CreateLabel (UIcontainer).SetText("(use -1 to make Tornados permanent)");

		local horzTornadoStrength = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzTornadoStrength).SetText("Strength: ");
        TornadoStrength = UI.CreateNumberInputField (horzTornadoStrength).SetSliderMinValue(1).SetSliderMaxValue(25).SetValue(Mod.Settings.TornadoStrength).SetWholeNumbers(true).SetInteractable(true);
        UI.CreateLabel (UIcontainer).SetText("(how much damage the Tornado will do each turn; Tornado does double damage on the 1st turn)");

		local horzTornadoPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzTornadoPiecesNeeded).SetText("Number of pieces to divide the card into: ");
        TornadoPiecesNeeded = UI.CreateNumberInputField (horzTornadoPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.TornadoPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzTornadoStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzTornadoStartPieces).SetText("Pieces given to each player at the start: ");
        TornadoStartPieces = UI.CreateNumberInputField (horzTornadoStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.TornadoStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzTornadoPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzTornadoPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        TornadoPiecesPerTurn = UI.CreateNumberInputField (horzTornadoPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.TornadoPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzTornadoCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzTornadoCardWeight).SetText("Card weight: ");
		TornadoCardWeight = UI.CreateNumberInputField (horzTornadoCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.TornadoCardWeight).SetInteractable(true);		
	end
end

function quicksandCheckboxClicked()
	if (QuicksandCardCheckbox==nil) then return; end --Quicksand card isn't activated for this mod, don't process anything

    Mod.Settings.QuicksandEnabled = QuicksandCardCheckbox.GetIsChecked();
    if (QuicksandCardCheckbox.GetIsChecked() == false) then
        if (vertQuicksandSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertQuicksandSettingsDetails);
        end
    else
		vertQuicksandSettingsDetails = UI.CreateVerticalLayoutGroup (vertQuicksandSettingsHeading);
        local UIcontainer = vertQuicksandSettingsDetails;
        local horzQuicksandDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandDuration).SetText("Duration: ");
        QuicksandDuration = UI.CreateNumberInputField (horzQuicksandDuration).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.QuicksandDuration).SetWholeNumbers(true).SetInteractable(true);

		local horzQuicksandBlockEntry = UI.CreateHorizontalLayoutGroup (UIcontainer);
        QuicksandBlockEntryIntoTerritory = UI.CreateCheckBox (horzQuicksandBlockEntry).SetText("Block entry into territory").SetIsChecked(Mod.Settings.QuicksandBlockEntryIntoTerritory).SetInteractable(true);
        UI.CreateLabel (UIcontainer).SetText("(Recommendation: do not block entry or airlift into a territory; this reduces the value of quicksand b/c you will not be able to attack the units in quicksand to benefit from the increased damage they would take)");

		local horzQuicksandBlockAirliftIn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        QuicksandBlockAirliftsIntoTerritory = UI.CreateCheckBox (horzQuicksandBlockAirliftIn).SetText("Block airlifts into territory").SetIsChecked(Mod.Settings.QuicksandBlockAirliftsIntoTerritory).SetInteractable(true);

		local horzQuicksandBlockAirliftOut = UI.CreateHorizontalLayoutGroup (UIcontainer);
        QuicksandBlockAirliftsFromTerritory = UI.CreateCheckBox (horzQuicksandBlockAirliftOut).SetText("Block airlifts from territory").SetIsChecked(Mod.Settings.QuicksandBlockAirliftsFromTerritory).SetInteractable(true);

		local horzQuicksandBlockExit = UI.CreateHorizontalLayoutGroup (UIcontainer);
        QuicksandBlockExitFromTerritory = UI.CreateCheckBox (horzQuicksandBlockExit).SetText("Block exit from territory").SetIsChecked(Mod.Settings.QuicksandBlockExitFromTerritory).SetInteractable(true);

		local horzQuicksandDefendMod = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandDefendMod).SetText("Defender damage modifier: ");
        QuicksandDefenderDamageTakenModifier = UI.CreateNumberInputField (horzQuicksandDefendMod).SetWholeNumbers(false).SetSliderMinValue(0.1).SetSliderMaxValue(2.0).SetValue(Mod.Settings.QuicksandDefenderDamageTakenModifier).SetInteractable(true);
        UI.CreateLabel (UIcontainer).SetText("(Multiplier for the damage to be sustained by defending armies when in quicksand; use 1.0 for no change; default is 1.5 for a 50% increase in damage to defenders)");
        --Mod.Settings.QuicksandDefenderDamageTakenModifier = QuicksandDefenderDamageTakenModifier.GetValue();

		local horzQuicksandAttackMod = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandAttackMod).SetText("Attack damage modifier: ");
        QuicksandAttackerDamageTakenModifier = UI.CreateNumberInputField (horzQuicksandAttackMod).SetWholeNumbers(false).SetSliderMinValue(0.1).SetSliderMaxValue(2.0).SetValue(Mod.Settings.QuicksandAttackerDamageTakenModifier).SetInteractable(true);
        UI.CreateLabel (UIcontainer).SetText("(Multiplier for the damage to be sustained by attacking armies when in quicksand; use 1.0 for no change; default is 0.5 for a 50% decrease in damage to attackers)");

		local horzQuicksandPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandPiecesNeeded).SetText("Number of pieces to divide the card into: ");
        QuicksandPiecesNeeded = UI.CreateNumberInputField (horzQuicksandPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.QuicksandPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzQuicksandStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandStartPieces).SetText("Pieces given to each player at the start: ");
        QuicksandStartPieces = UI.CreateNumberInputField (horzQuicksandStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.QuicksandStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzQuicksandPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzQuicksandPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        QuicksandPiecesPerTurn = UI.CreateNumberInputField (horzQuicksandPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.QuicksandPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzQuicksandCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzQuicksandCardWeight).SetText("Card weight: ");
		QuicksandCardWeight = UI.CreateNumberInputField (horzQuicksandCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.QuicksandCardWeight).SetInteractable(true);		
	end
end

function phantomCheckboxClicked()
	if (PhantomCardCheckbox==nil) then return; end --Phantom card isn't activated for this mod, don't process anything

	Mod.Settings.PhantomEnabled = PhantomCardCheckbox.GetIsChecked();

	if (PhantomCardCheckbox.GetIsChecked() == false) then
        if (vertPhantomSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertPhantomSettingsDetails);
        else
        end
    else
        vertPhantomSettingsDetails = UI.CreateVerticalLayoutGroup (vertPhantomSettingsHeading);
        local UIcontainer = vertPhantomSettingsDetails;
        UI.CreateLabel (UIcontainer).SetText("A unit that absorbs light to obscure enemy visibility. Enemies see fog on any territories where a Phantom is present, and also on territories targeted by an attack or transfer that originates from a territory where a Phantom is present.");

		horzPhantomDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomDuration).SetText("Duration: ");
        UI.CreateLabel (UIcontainer).SetText("(use -1 to make permanent)");
        PhantomDuration = UI.CreateNumberInputField (horzPhantomDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.PhantomDuration).SetWholeNumbers(true).SetInteractable(true);

		horzPhantomFogLevel = UI.CreateHorizontalLayoutGroup (UIcontainer);
		groupPhantomFogLevel = UI.CreateRadioButtonGroup(horzPhantomFogLevel);
        UI.CreateLabel (horzPhantomFogLevel).SetText("Fog level: ");
		PhantomFog_Normal = UI.CreateRadioButton(horzPhantomFogLevel).SetGroup(groupPhantomFogLevel).SetText('Normal Fog').SetIsChecked (Mod.Settings.PhantomFogLevel == WL.StandingFogLevel.Fogged);
		PhantomFog_Light = UI.CreateRadioButton(horzPhantomFogLevel).SetGroup(groupPhantomFogLevel).SetText('Light Fog').SetIsChecked (Mod.Settings.PhantomFogLevel == WL.StandingFogLevel.OwnerOnly);
        UI.CreateLabel (UIcontainer).SetText("• Normal Fog - can't see units or owner of Phantom fogged territories\n• Light Fog - can see owner but not units");

		horzPhantomFogModPriority = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomFogModPriority).SetText("Fog priority: ");
        PhantomFogModPriority = UI.CreateNumberInputField (horzPhantomFogModPriority).SetSliderMinValue(1).SetSliderMaxValue(8999).SetValue(Mod.Settings.PhantomFogModPriority).SetWholeNumbers(true).SetInteractable(true);
        -- UI.CreateLabel (UIcontainer).SetText("• 8000 is default recommended setting\n• >= 9000 - breaks typical games, do not use this setting unless you've tested it in a test game and are using Commerce mode\n• >= 6000 - will override visibilty provided by Special Units\n• >= 3000 - will override visibility provided by Spy, Reconnaissance & Surveillance cards");
        UI.CreateLabel (UIcontainer).SetText("• 8000 is default recommended setting\n• max value 8999\n• >= 6000 - will override visibility provided by Special Units\n• >= 3000 - will override visibility provided by Spy, Reconnaissance & Surveillance cards");

		horzPhantomPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomPiecesNeeded).SetText("Number of pieces to divide the card into: ");
        PhantomPiecesNeeded = UI.CreateNumberInputField (horzPhantomPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PhantomPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzPhantomStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomStartPieces).SetText("Pieces given to each player at the start: ");
        PhantomStartPieces = UI.CreateNumberInputField (horzPhantomStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PhantomStartPieces).SetWholeNumbers(true).SetInteractable(true);

		horzPhantomPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        PhantomPiecesPerTurn = UI.CreateNumberInputField (horzPhantomPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PhantomPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horzPhantomCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzPhantomCardWeight).SetText("Card weight (how common the card is): ");
        PhantomCardWeight = UI.CreateNumberInputField (horzPhantomCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.PhantomCardWeight).SetInteractable(true);
    end
end

function shieldCheckboxClicked()
	if (ShieldCardCheckbox==nil) then return; end --Shield card isn't activated for this mod, don't process anything

	Mod.Settings.ShieldEnabled = ShieldCardCheckbox.GetIsChecked();

	if (ShieldCardCheckbox.GetIsChecked() == false) then
        if (vertShieldSettingsDetails ~= nil) then
            updateModSettingsFromUI();
            UI.Destroy(vertShieldSettingsDetails);
        else
        end
    else
        vertShieldSettingsDetails = UI.CreateVerticalLayoutGroup (vertShieldSettingsHeading);
        local UIcontainer = vertShieldSettingsDetails;

		horzShieldDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzShieldDuration).SetText("Duration: ");
        UI.CreateLabel (UIcontainer).SetText("(use -1 to make permanent; caution: may prevent games from ending b/c you can't capture a territory where a Shield is present)");
        ShieldDuration = UI.CreateNumberInputField (horzShieldDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.ShieldDuration).SetWholeNumbers(true).SetInteractable(true);

		horzShieldPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzShieldPiecesNeeded).SetText("Number of pieces to divide the card into: ");
        ShieldPiecesNeeded = UI.CreateNumberInputField (horzShieldPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ShieldPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzShieldStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzShieldStartPieces).SetText("Pieces given to each player at the start: ");
        ShieldStartPieces = UI.CreateNumberInputField (horzShieldStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ShieldStartPieces).SetWholeNumbers(true).SetInteractable(true);

		horzShieldPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzShieldPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
        ShieldPiecesPerTurn = UI.CreateNumberInputField (horzShieldPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ShieldPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horzShieldCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
        UI.CreateLabel (horzShieldCardWeight).SetText("Card weight (how common the card is): ");
        ShieldCardWeight = UI.CreateNumberInputField (horzShieldCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.ShieldCardWeight).SetInteractable(true);
    end
end

function monolithCheckboxClicked()
	if (MonolithCardCheckbox==nil) then return; end --Monolith card isn't activated for this mod, don't process anything

	Mod.Settings.MonolithEnabled = MonolithCardCheckbox.GetIsChecked();

	if (MonolithCardCheckbox.GetIsChecked() == false) then
		if (vertMonolithSettingsDetails ~= nil) then
			updateModSettingsFromUI();
			UI.Destroy(vertMonolithSettingsDetails);
		else
		end
	else
		vertMonolithSettingsDetails = UI.CreateVerticalLayoutGroup (vertMonolithSettingsHeading);
		UIcontainer = vertMonolithSettingsDetails;

		horzMonolithDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);

		UI.CreateLabel (horzMonolithDuration).SetText("Duration: ");
		UI.CreateLabel (UIcontainer).SetText("(use -1 to make permanent; caution: may prevent games from ending, because you can't capture a territory where a Monolith is present)");
		MonolithDuration = UI.CreateNumberInputField (horzMonolithDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.MonolithDuration).SetWholeNumbers(true).SetInteractable(true);

		horzMonolithPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzMonolithPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		MonolithPiecesNeeded = UI.CreateNumberInputField (horzMonolithPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.MonolithPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzMonolithStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzMonolithStartPieces).SetText("Pieces given to each player at the start: ");
		MonolithStartPieces = UI.CreateNumberInputField (horzMonolithStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.MonolithStartPieces).SetWholeNumbers(true).SetInteractable(true);

		horzMonolithPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzMonolithPiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		MonolithPiecesPerTurn = UI.CreateNumberInputField (horzMonolithPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.MonolithPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horzMonolithCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzMonolithCardWeight).SetText("Card weight (how common the card is): ");
		MonolithCardWeight = UI.CreateNumberInputField (horzMonolithCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.MonolithCardWeight).SetInteractable(true);
	end
end

function neutralizeCheckboxClicked()
	if (NeutralizeCardCheckbox==nil) then return; end --Neutralize card isn't activated for this mod, don't process anything

	Mod.Settings.NeutralizeEnabled = NeutralizeCardCheckbox.GetIsChecked();

	if (NeutralizeCardCheckbox.GetIsChecked() == false) then
		if (vertNeutralizeSettingsDetails ~= nil) then
			updateModSettingsFromUI();
			UI.Destroy(vertNeutralizeSettingsDetails);
		else
		end
	else
		vertNeutralizeSettingsDetails = UI.CreateVerticalLayoutGroup (vertNeutralizeSettingsHeading);
		UIcontainer = vertNeutralizeSettingsDetails;

		print("NeutralizeCanUseOnCommander="..tostring(Mod.Settings.NeutralizeCanUseOnCommander));
        print("NeutralizeCanUseOnSpecials="..tostring(Mod.Settings.NeutralizeCanUseOnSpecials));
        print("NeutralizeCanUseOnCommander="..tostring(Mod.Settings.NeutralizeCanUseOnCommander));
        print("NeutralizeCanUseOnSpecials="..tostring(Mod.Settings.NeutralizeCanUseOnSpecials));

		horzNeutralizeDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizeDuration).SetText("Duration: ");
		NeutralizeCardDuration = UI.CreateNumberInputField (horzNeutralizeDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.NeutralizeDuration).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("(Use -1 to make Neutralize permanent)"); --"; be careful with this setting as it can make a game impossible to finish depending on the other game settings)");
		--is permanent Neutralize capable of creating a situation where a game can't conclude? Commander game, 2 players each have 1 territory only with Commander on it, they Neutralize each other; they are either both eliminated or both play on but can't move b/c Commanders are on Neutral territories
		--don't think so b/c once they lose their last territories, it's gg; whichever goes to 0 territories first loses

		horzNeutralizeRange = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizeRange).SetText("\nRange: ");
		NeutralizeRange = UI.CreateNumberInputField (horzNeutralizeRange).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NeutralizeRange or 1).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("  (Distance [# territories] from any territory you own already where Neutralize can be used)"); --.SetColor (getColourCode ("subheading"));

		horzNeutralizeCanUseOnCommander = UI.CreateHorizontalLayoutGroup (UIcontainer);
		NeutralizeCanUseOnCommander = UI.CreateCheckBox (horzNeutralizeCanUseOnCommander).SetIsChecked(Mod.Settings.NeutralizeCanUseOnCommander).SetInteractable(true).SetText("Can use on Commander");
		horzNeutralizeCanUseOnSpecials = UI.CreateHorizontalLayoutGroup (UIcontainer);
		NeutralizeCanUseOnSpecials = UI.CreateCheckBox (horzNeutralizeCanUseOnSpecials).SetIsChecked(Mod.Settings.NeutralizeCanUseOnSpecials).SetInteractable(true).SetText("Can use on Special Units");

		horzNeutralizePiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizePiecesNeeded).SetText("Number of pieces to divide the card into: ");
		NeutralizePiecesNeeded = UI.CreateNumberInputField (horzNeutralizePiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NeutralizePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzNeutralizeStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizeStartPieces).SetText("Pieces given to each player at the start: ");
		NeutralizeStartPieces = UI.CreateNumberInputField (horzNeutralizeStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NeutralizeStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzNeutralizePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizePiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		NeutralizePiecesPerTurn = UI.CreateNumberInputField (horzNeutralizePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NeutralizePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzNeutralizeCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNeutralizeCardWeight).SetText("Card weight: ");
		NeutralizeCardWeight = UI.CreateNumberInputField (horzNeutralizeCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.NeutralizeCardWeight).SetInteractable(true);		
	end
end

function deneutralizeCheckboxClicked()
	if (DeneutralizeCardCheckbox==nil) then return; end --Deneutralize card isn't activated for this mod, don't process anything

	Mod.Settings.DeneutralizeEnabled = DeneutralizeCardCheckbox.GetIsChecked();
	if (DeneutralizeCardCheckbox.GetIsChecked() == false) then

		if (vertDeneutralizeSettingsDetails ~= nil) then
			updateModSettingsFromUI();
			UI.Destroy(vertDeneutralizeSettingsDetails);
		else
		end
	else
		vertDeneutralizeSettingsDetails = UI.CreateVerticalLayoutGroup (vertDeneutralizeSettingsHeading);
		UIcontainer = vertDeneutralizeSettingsDetails;

		DeneutralizeDetailslineCardDesc = UI.CreateVerticalLayoutGroup (UIcontainer);
		UI.CreateLabel (DeneutralizeDetailslineCardDesc).SetText("Assign ownership of a neutral territory to a player. Any Special Units on the territory will be assigned to the new owner. Exception: Commanders will remain owned by the original owner. When a territory owned by a player contains a Commander owned by another player, neither player will be able to control the Commander, but death of the Commander still eliminates the player that owns the Commander.\n");

		horzDeneutralizeRange = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzDeneutralizeRange).SetText("\nRange: ");
		DeneutralizeRange = UI.CreateNumberInputField (horzDeneutralizeRange).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.DeneutralizeRange or 2).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("  (Distance [# territories] from any territory you own already where Deneutralize can be used)"); --.SetColor (getColourCode ("subheading"));

		local horzDeneutralizeImplementationPhase = UI.CreateHorizontalLayoutGroup(UIcontainer);
		UI.CreateEmpty (UIcontainer);
		UI.CreateLabel(horzDeneutralizeImplementationPhase).SetText('Turn phase where Deneutralize is executed: ');
		DeneutralizeImplementationPhase = Mod.Settings.DeneutralizeImplementationPhase or 47;
		DeneutralizeImplementationPhaseButton = UI.CreateButton (horzDeneutralizeImplementationPhase).SetInteractable (true).SetText (tostring (WL.TurnPhase.ToString (DeneutralizeImplementationPhase))).SetOnClick (Deneutralize_turnPhaseButton_clicked);

		horzDeneutralizeCanUseOnNaturalNeutrals = UI.CreateHorizontalLayoutGroup (UIcontainer);
		DeneutralizeCanUseOnNaturalNeutrals = UI.CreateCheckBox (horzDeneutralizeCanUseOnNaturalNeutrals).SetIsChecked(Mod.Settings.DeneutralizeCanUseOnNaturalNeutrals).SetInteractable(true).SetText("Can use on natural neutrals (not caused by Neutralize)");

		horzDeneutralizeCanUseOnNeutralizedTerritories = UI.CreateHorizontalLayoutGroup (UIcontainer);
		DeneutralizeCanUseOnNeutralizedTerritories = UI.CreateCheckBox (horzDeneutralizeCanUseOnNeutralizedTerritories).SetIsChecked(Mod.Settings.DeneutralizeCanUseOnNeutralizedTerritories).SetInteractable(true).SetText("Can use on Neutralized territories");

		--set UI controls for Assign to self & Assign to another player to be non-interactive (greyed out) and default values to True & False respectively
		--not implementing these options at this time, so default to assign Deneutralize action to self only
		horzDeneutralizeCanAssignToSelf = UI.CreateHorizontalLayoutGroup (UIcontainer);
		DeneutralizeCanAssignToSelf = UI.CreateCheckBox (horzDeneutralizeCanAssignToSelf).SetIsChecked(Mod.Settings.DeneutralizeCanAssignToSelf).SetInteractable(false).SetText("Can assign to self");
		--DeneutralizeCanAssignToSelf = UI.CreateCheckBox (horzDeneutralizeCanAssignToSelf).SetIsChecked(Mod.Settings.DeneutralizeCanAssignToSelf).SetInteractable(false).SetText("Can assign to self");

		horzDeneutralizeCanAssignToAnotherPlayer = UI.CreateHorizontalLayoutGroup (UIcontainer);
		DeneutralizeCanAssignToAnotherPlayer = UI.CreateCheckBox (horzDeneutralizeCanAssignToAnotherPlayer).SetIsChecked(Mod.Settings.DeneutralizeCanAssignToAnotherPlayer).SetInteractable(true).SetText("Can assign to another player");
		--DeneutralizeCanAssignToAnotherPlayer = UI.CreateCheckBox (horzDeneutralizeCanAssignToAnotherPlayer).SetIsChecked(Mod.Settings.DeneutralizeCanAssignToAnotherPlayer).SetInteractable(true).SetText("Can assign to another player");

		horzDeneutralizeCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzDeneutralizeCardPiecesNeeded).SetText("Number of pieces to divide the card into: ")
		DeneutralizeCardPiecesNeeded = UI.CreateNumberInputField (horzDeneutralizeCardPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.DeneutralizePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzDeneutralizeCardStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzDeneutralizeCardStartPieces).SetText("Pieces given to each player at the start: ")
		DeneutralizeCardStartPieces = UI.CreateNumberInputField (horzDeneutralizeCardStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.DeneutralizeStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzDeneutralizePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzDeneutralizePiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		DeneutralizePiecesPerTurn = UI.CreateNumberInputField (horzDeneutralizePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.DeneutralizePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzDeneutralizeCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzDeneutralizeCardWeight).SetText("Card weight: ");
		DeneutralizeCardWeight = UI.CreateNumberInputField (horzDeneutralizeCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.DeneutralizeCardWeight).SetInteractable(true);		
	end
end

function Deneutralize_turnPhaseButton_clicked ()
	print ("turnPhase button clicked");

	WLturnPhases_PromptFromList = {}
	-- for k,v in pairs(WLturnPhases()) do
	for k,v in pairs(WL.TurnPhase) do
		print ("newObj item=="..tostring(k),tostring(v));
		if (tostring (k)) ~= "ToString" then table.insert (WLturnPhases_PromptFromList, {text=k, selected=function () Deneutralize_turnPhase_selected({name=k,value=v}); end}); end
	end

	UI.PromptFromList ("Select turn phase where Bomb cards will occur.\n\nThe default is BombCards, where bombs usually occur in core Warzone, which is after deployments, but before emergency blockade cards.\n\nIf you're not sure, the recommendation is to leave it at BombCards.", WLturnPhases_PromptFromList);
end

function Deneutralize_turnPhase_selected (turnPhase)
	print ("turnPhase selected=="..tostring(turnPhase));
	print ("turnPhase selected:: name=="..turnPhase.name.."::value=="..turnPhase.value.."::value from WLturnPhases=="..WLturnPhases()[turnPhase.name].."::");
	-- printObjectDetails (turnPhase, "turnPhase stuff", "[Nuke turnPhase config]");
	Mod.Settings.DeneutralizeImplementationPhase = turnPhase.value;
	DeneutralizeImplementationPhase = turnPhase.value;
	DeneutralizeImplementationPhaseButton.SetText (turnPhase.name);
end

function cardPiecesCheckboxClicked()
	if (CardPiecesCardCheckbox==nil) then return; end --Card Pieces card isn't activated for this mod, don't process anything
	Mod.Settings.CardPiecesEnabled = CardPiecesCardCheckbox.GetIsChecked();

	if (CardPiecesCardCheckbox.GetIsChecked() == false) then
		if (CardPiecesDetailsline1 ~= nil) then
			print("destroy Card Pieces UI items");
			updateModSettingsFromUI();
			UI.Destroy(vertCardPiecesSettingsDetails);
		else
		end
	else
		vertCardPiecesSettingsDetails = UI.CreateVerticalLayoutGroup (vertCardPiecesSettingsHeading);
		UIcontainer = vertCardPiecesSettingsDetails;
		CardPiecesDetailslineCardDesc = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline1 = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline2 = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline3 = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline4 = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline5 = UI.CreateHorizontalLayoutGroup (UIcontainer);
		CardPiecesDetailsline6 = UI.CreateHorizontalLayoutGroup (UIcontainer);

		UI.CreateLabel (CardPiecesDetailslineCardDesc).SetText("This card will grant you cards or pieces of other cards used in the game. It cannot be played to receive cards or pieces of the Card Piece card itself.\n");
		UI.CreateLabel (CardPiecesDetailsline1).SetText("[FOR THE CARDS RECEIVED WHEN PLAYING a Card Piece card]").SetColor(getColourCode ("subheading"));

		UI.CreateLabel (CardPiecesDetailsline2).SetText("   Number of whole cards to grant: ");
		CardPiecesNumWholeCardsToGrant = UI.CreateNumberInputField (CardPiecesDetailsline2).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardPiecesNumWholeCardsToGrant).SetWholeNumbers(true).SetInteractable(true);

		UI.CreateLabel (CardPiecesDetailsline3).SetText("   Number of card pieces to grant:  ");
		CardPiecesNumCardPiecesToGrant = UI.CreateNumberInputField (CardPiecesDetailsline3).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardPiecesNumCardPiecesToGrant).SetWholeNumbers(true).SetInteractable(true);

		UI.CreateLabel (CardPiecesDetailsline4).SetText("[FOR COLLECTING the Card Piece card itself]").SetColor(getColourCode ("subheading"));

		UI.CreateLabel (CardPiecesDetailsline5).SetText("   Pieces needed to form a whole card: ");
		CardPiecesPiecesNeeded = UI.CreateNumberInputField (CardPiecesDetailsline5).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardPiecesPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		UI.CreateLabel (CardPiecesDetailsline6).SetText("   Pieces given to each player at the start: ");
		CardPiecesStartPieces = UI.CreateNumberInputField (CardPiecesDetailsline6).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardPiecesStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzCardPiecesPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardPiecesPiecesPerTurn).SetText("  Minimum pieces awarded per turn: ");
		CardPiecesPiecesPerTurn = UI.CreateNumberInputField (horzCardPiecesPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.CardPiecesPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzCardPiecesCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzCardPiecesCardWeight).SetText("  Card weight: ");
		CardPiecesCardWeight = UI.CreateNumberInputField (horzCardPiecesCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.CardPiecesCardWeight).SetInteractable(true);
	end
end

function airstrikeCheckboxClicked()
	if (AirstrikeCardCheckbox==nil) then return; end --Airstrike card isn't activated for this mod, don't process anything

	Mod.Settings.AirstrikeEnabled = AirstrikeCardCheckbox.GetIsChecked();

	if (AirstrikeCardCheckbox.GetIsChecked() == false) then
		if (vertAirstrikeSettingsDetails ~= nil) then
			print("destroy Airstrike UI items");
			updateModSettingsFromUI();
			UI.Destroy(vertAirstrikeSettingsDetails);
		else
		end
	else
		vertAirstrikeSettingsDetails = UI.CreateVerticalLayoutGroup (vertAirstrikeSettingsHeading);
		local UIcontainer = vertAirstrikeSettingsDetails;

		--set default values if not configured already (could be for games that were added to templates before some of these settings were added)
		if (Mod.Settings.AirstrikeCanTargetNeutrals == nil) then Mod.Settings.AirstrikeCanTargetNeutrals = true; end
		if (Mod.Settings.AirstrikeCanTargetPlayers == nil) then Mod.Settings.AirstrikeCanTargetPlayers = true; end
		if (Mod.Settings.AirstrikeCanTargetFoggedTerritories == nil) then Mod.Settings.AirstrikeCanTargetFoggedTerritories = true; end
		if (Mod.Settings.AirstrikeCanTargetCommanders == nil) then Mod.Settings.AirstrikeCanTargetCommanders = true; end
		if (Mod.Settings.AirstrikeCanTargetSpecialUnits == nil) then Mod.Settings.AirstrikeCanTargetSpecialUnits = true; end
		if (Mod.Settings.AirstrikeCanTargetStructures == nil) then Mod.Settings.AirstrikeCanTargetStructures = true; end
		if (Mod.Settings.AirstrikeCanSendRegularArmies == nil) then Mod.Settings.AirstrikeCanSendRegularArmies = true; end
		if (Mod.Settings.AirstrikeCanSendSpecialUnits == nil) then Mod.Settings.AirstrikeCanSendSpecialUnits = true; end
		if (Mod.Settings.AirstrikeMoveUnitsWithAirliftCard == nil) then Mod.Settings.AirstrikeMoveUnitsWithAirliftCard = true; end
		if (Mod.Settings.AirstrikeCardPiecesNeeded == nil) then Mod.Settings.AirstrikeCardPiecesNeeded = 10; end
		if (Mod.Settings.AirstrikeCardStartPieces == nil) then Mod.Settings.AirstrikeCardStartPieces = 1; end
		if (Mod.Settings.AirstrikeCardWeight == nil) then Mod.Settings.AirstrikeCardWeight = 1; end


		horz = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horz).SetText("Deployment yield (%): ").SetColor (getColourCode ("subheading"));
		if (Mod.Settings.AirstrikeDeploymentYield == nil) then Mod.Settings.AirstrikeDeploymentYield = 75; end
		AirstrikeDeploymentYield = UI.CreateNumberInputField (horz).SetSliderMinValue(50).SetSliderMaxValue(100).SetValue(Mod.Settings.AirstrikeDeploymentYield).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("• % of units that survive Airstrike execution\n     - they participate in the attack but die afterward\n     - they are considered to be shot out of the air on the way down");
		UI.CreateLabel (UIcontainer).SetText("• 100%: all units deploy effectively\n     - no units die due to Deployment Yield");
		UI.CreateLabel (UIcontainer).SetText("• 75%: only 75% of units deploy effectively\n     - 25% die during deployment after contributing to the attack");
		UI.CreateLabel (UIcontainer).SetText("• Special Units aren't impacted by this setting\n     - Special Units never die during deployment\n     - but they can still be killed during the attack");
		UI.CreateLabel (UIcontainer).SetText(" ");

		AirstrikeMoveUnitsWithAirliftCard = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeMoveUnitsWithAirliftCard).SetInteractable(true).SetText("Move units with airlift cards");
		UI.CreateLabel (UIcontainer).SetText("• UNCHECK this if using Transport Only Airlifts mods").SetColor (getColourCode ("error"));
		UI.CreateLabel (UIcontainer).SetText("• checked - uses airlift cards to move units, creates the standard airlift travel arrow -- DOES NOT WORK with Tranport Only Airlifts mod; works properly with Late Airlifts v2 mod (but not Late Airlifts v1)");
		UI.CreateLabel (UIcontainer).SetText("• unchecked - moves units using mod code; does not create airlift travel arrows -- works with mods Transport Only Airlifts");

		--local horz = UI.CreateHorizontalLayoutGroup (UIcontainer);
		--use a Horz to give them a bit of indented space on the left to distinguish these checkboxes from the ones for the cards themselves
		AirstrikeCanSendRegularArmies = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeCanSendRegularArmies).SetInteractable(true).SetText("Can send regular armies");
		AirstrikeCanSendSpecialUnits = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeCanSendSpecialUnits).SetInteractable(false).SetText("Can send Special Units");
		AirstrikeCanTargetFoggedTerritories = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked(Mod.Settings.AirstrikeCanTargetFoggedTerritories).SetInteractable(false).SetText("Can target fogged territories");
		AirstrikeCanTargetNeutrals = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked(Mod.Settings.AirstrikeCanTargetNeutrals).SetInteractable(false).SetText("Can target neutrals");
		AirstrikeCanTargetPlayers = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked(Mod.Settings.AirstrikeCanTargetPlayers).SetInteractable(false).SetText("Can target players");
		AirstrikeCanTargetCommanders = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeCanTargetCommanders).SetInteractable(false).SetText("Can target Commanders");
		AirstrikeCanTargetSpecialUnits = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeCanTargetSpecialUnits).SetInteractable(false).SetText("Can target Special Units");
		AirstrikeCanTargetStructures = UI.CreateCheckBox (UI.CreateHorizontalLayoutGroup(UIcontainer)).SetIsChecked (Mod.Settings.AirstrikeCanTargetStructures).SetInteractable(false).SetText("Can target structures");
		UI.CreateLabel (UIcontainer).SetText("(caution recommended; Structures would be ignored by Airstrike b/c different mods have no way to interact with one another)");

		UI.CreateLabel (UIcontainer).SetText(" ");

		horz = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horz).SetText("Number of pieces to divide the card into: ");
		AirstrikeCardPiecesNeeded = UI.CreateNumberInputField (horz).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.AirstrikePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horz = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horz).SetText("Pieces given to each player at the start: ");
		AirstrikeCardStartPieces = UI.CreateNumberInputField (horz).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.AirstrikeStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzAirstrikePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzAirstrikePiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		AirstrikeCardPiecesPerTurn = UI.CreateNumberInputField (horzAirstrikePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.AirstrikePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horz = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horz).SetText("Card weight: ");
		AirstrikeCardWeight = UI.CreateNumberInputField (horz).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.AirstrikeCardWeight).SetInteractable(true);
	end
end

function forestFireCheckboxClicked()
	if (ForestFireCardCheckbox==nil) then return; end --Forest Fire card isn't activated for this mod, don't process anything

	Mod.Settings.ForestFireEnabled = ForestFireCardCheckbox.GetIsChecked();

	if (ForestFireCardCheckbox.GetIsChecked() == false) then
		if (ForestFireDetailsline1 ~= nil) then
			print("destroy Forest Fire UI items");
			updateModSettingsFromUI();
			UI.Destroy(vertForestFireSettingsDetails);
		else
		end
	else
		vertForestFireSettingsDetails = UI.CreateVerticalLayoutGroup (vertForestFireSettingsHeading);
		UIcontainer = vertForestFireSettingsDetails;
		ForestFireDetailsline1 = UI.CreateHorizontalLayoutGroup (UIcontainer);

		--set default values if not configured already
		Mod.Settings.ForestFireDuration = Mod.Settings.ForestFireDuration or 3; --get Duration amount from Mod.Settings, default to 3
		Mod.Settings.ForestFireSpreadRange = Mod.Settings.ForestFireSpreadRange or 5; --get Spread Range from Mod.Settings, default to 5
		Mod.Settings.ForestFireDamage = Mod.Settings.ForestFireDamage or 15; --get Fixed Damage amount from Mod.Settings, default to 25
		Mod.Settings.ForestFireDamagePercent = Mod.Settings.ForestFireDamagePercent or 0; --get % Damage amount from Mod.Settings, default to 0
		Mod.Settings.ForestFireDamageDeltaWithSpread = Mod.Settings.ForestFireDamageDeltaWithSpread or 25; --get damage reduction amount (%), default to 25

		-- safe boolean defaults (false must remain false)
		Mod.Settings.ForestFireAffectNeutrals = (Mod.Settings.ForestFireAffectNeutrals == nil) and true or Mod.Settings.ForestFireAffectNeutrals;
		Mod.Settings.ForestFireAllowFriendlyFire = (Mod.Settings.ForestFireAllowFriendlyFire == nil) and true or Mod.Settings.ForestFireAllowFriendlyFire;

		UI.CreateLabel (ForestFireDetailsline1).SetText("Duration: ");
		ForestFireCardDuration = UI.CreateNumberInputField (ForestFireDetailsline1).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.ForestFireDuration).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireSpreadRange = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireSpreadRange).SetText ("Spread range (# territories): ");
		ForestFireSpreadRange = UI.CreateNumberInputField (horzForestFireSpreadRange).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(Mod.Settings.ForestFireSpreadRange).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireDamageDeltaWithSpread = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireDamageDeltaWithSpread).SetText ("Damage reduction as it spreads (%): ");
		ForestFireDamageDeltaWithSpread = UI.CreateNumberInputField (horzForestFireDamageDeltaWithSpread).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(Mod.Settings.ForestFireDamageDeltaWithSpread).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireDamage = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireDamage).SetText ("Damage (%): ");
		ForestFireDamagePercent = UI.CreateNumberInputField (horzForestFireDamage).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(Mod.Settings.ForestFireDamagePercent).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireDamage = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireDamage).SetText ("Damage (fixed): ");
		ForestFireDamage = UI.CreateNumberInputField (horzForestFireDamage).SetSliderMinValue(1).SetSliderMaxValue(25).SetValue(Mod.Settings.ForestFireDamage).SetWholeNumbers(true).SetInteractable(true);

		ForestFireFriendlyFire = UI.CreateCheckBox (UIcontainer).SetIsChecked(Mod.Settings.ForestFireAllowFriendlyFire).SetInteractable(true).SetText("Friendly fire (can harm yourself)");
		ForestFireAffectNeutrals = UI.CreateCheckBox (UIcontainer).SetIsChecked(Mod.Settings.ForestFireAffectNeutrals).SetInteractable(true).SetText("Affects neutrals");

		local horzForestFireCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireCardPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		ForestFireCardPiecesNeeded = UI.CreateNumberInputField (horzForestFireCardPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ForestFirePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireCardStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel(horzForestFireCardStartPieces).SetText("Pieces given to each player at the start: ");
		ForestFireCardStartPieces = UI.CreateNumberInputField (horzForestFireCardStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ForestFireStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFirePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFirePiecesPerTurn).SetText ("Minimum pieces awarded per turn: ");
		ForestFirePiecesPerTurn = UI.CreateNumberInputField (horzForestFirePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.ForestFirePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzForestFireCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzForestFireCardWeight).SetText("Card weight: ");
		ForestFireCardWeight = UI.CreateNumberInputField (horzForestFireCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.ForestFireCardWeight).SetInteractable(true);

    local intSpreadRange    = Mod.Settings.ForestFireSpreadRange or 5; --get Spread Range from Mod.Settings, default to 5
    local intDamageDelta    = Mod.Settings.ForestFireDamageDeltaWithSpread or 25; --get damage reduction amount (%), default to 25

    -- safe boolean defaults (false must remain false)
    local boolAffectNeutrals   = (Mod.Settings.ForestFireAffectNeutrals == nil) and true or Mod.Settings.ForestFireAffectNeutrals;
    local boolAllowFriendlyFire = (Mod.Settings.ForestFireAllowFriendlyFire == nil) and true or Mod.Settings.ForestFireAllowFriendlyFire;

	end
end

function nukeCheckboxClicked ()
	Mod.Settings.NukeEnabled = NukeCardCheckbox.GetIsChecked();

	if (Mod.Settings.NukeEnabled==false) then
		--clear Nuke settings from UI

		if (vertNukeSettingsDetails ~= nil) then
			updateModSettingsFromUI(); -- before destroying UI, update Mod.Settings with latest UI values
			--DestroyWindow ("vertNukeSettingsDetails");
			UI.Destroy (vertNukeSettingsDetails); --destroy the UI container that contains all Nuke settings
		else
		end
	else
		vertNukeSettingsDetails = UI.CreateVerticalLayoutGroup (vertNukeSettingsHeading);
		UIcontainer = UI.CreateVerticalLayoutGroup (vertNukeSettingsDetails);

		UI.CreateLabel (UIcontainer).SetText ("Launch a nuke at any territory on the map. Requires neither proximity nor visibility to the territory. Configure damage for the epicenter and the blast range to extend outward from the epicenter.")
		horzNukeCardMainTerritoryDamage = UI.CreateHorizontalLayoutGroup(UIcontainer).SetFlexibleWidth(1.0);
		UI.CreateLabel (horzNukeCardMainTerritoryDamage).SetText("[Epicenter]").SetFlexibleWidth(0.34);
		vertA = UI.CreateVerticalLayoutGroup (horzNukeCardMainTerritoryDamage).SetFlexibleWidth(0.33);
		UI.CreateLabel (vertA).SetText("Damage (%):").SetFlexibleWidth(0.25);
		NukeCardMainTerritoryDamage = UI.CreateNumberInputField (vertA).SetSliderMinValue(0).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardMainTerritoryDamage).SetWholeNumbers(true).SetInteractable(true).SetFlexibleWidth(0.25);
		vertB = UI.CreateVerticalLayoutGroup (horzNukeCardMainTerritoryDamage).SetFlexibleWidth(0.33);
		UI.CreateLabel (vertB).SetText("Fixed damage:").SetFlexibleWidth(0.25);
		NukeCardMainTerritoryFixedDamage = UI.CreateNumberInputField (vertB).SetSliderMinValue(0).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardMainTerritoryFixedDamage).SetWholeNumbers(true).SetInteractable(true).SetFlexibleWidth(0.25);

		horzNukeCardConnectedTerritoryDamage = UI.CreateHorizontalLayoutGroup (UIcontainer).SetFlexibleWidth(1.0);
		UI.CreateLabel (horzNukeCardConnectedTerritoryDamage).SetText("[Bordering\nterritories]").SetFlexibleWidth(0.34);
		vertC = UI.CreateVerticalLayoutGroup (horzNukeCardConnectedTerritoryDamage).SetFlexibleWidth(0.33);
		UI.CreateLabel (vertC).SetText("Damage (%): ").SetFlexibleWidth(0.33);
		NukeCardConnectedTerritoryDamage = UI.CreateNumberInputField (vertC).SetSliderMinValue(0).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardConnectedTerritoryDamage).SetWholeNumbers(true).SetInteractable(true).SetFlexibleWidth(0.25);
		vertD = UI.CreateVerticalLayoutGroup (horzNukeCardConnectedTerritoryDamage).SetFlexibleWidth(0.33);
		UI.CreateLabel (vertD).SetText("Fixed damage: ").SetFlexibleWidth(0.25);
		NukeCardConnectedTerritoryFixedDamage = UI.CreateNumberInputField (vertD).SetSliderMinValue(0).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardConnectedTerritoryFixedDamage).SetWholeNumbers(true).SetInteractable(true).SetFlexibleWidth(0.25);

		UI.CreateLabel (UIcontainer).SetText("Specify the % damage & fixed damage each of the epicenter and bordering territories will sustain. If both are specified, fixed damage will apply after % damage has been applied.");
		UI.CreateHorizontalLayoutGroup (UIcontainer); --use as a vertical spacer between this and next item so it's clear which element the description text belongs to
		horzNukeCardNumLevelsConnectedTerritoriesToSpreadTo = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeCardNumLevelsConnectedTerritoriesToSpreadTo).SetText("Blast range:"); --" \n(how many territories damage spreads to; 0=only impacts epicenter territory)");
		NukeCardNumLevelsConnectedTerritoriesToSpreadTo = UI.CreateNumberInputField (horzNukeCardNumLevelsConnectedTerritoriesToSpreadTo).SetSliderMinValue(0).SetSliderMaxValue(5).SetValue(Mod.Settings.NukeCardNumLevelsConnectedTerritoriesToSpreadTo).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("(how many territories damage spreads to; 0=only impacts epicenter territory)");
		UI.CreateHorizontalLayoutGroup (UIcontainer); --use as a vertical spacer between this and next item so it's clear which element the description text belongs to

		horzNukeCardConnectedTerritoriesSpreadDamageDelta = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeCardConnectedTerritoriesSpreadDamageDelta).SetText("Damage reduction with spread (%):"); --" \n(damage is reduced with each step from epicenter)");
		NukeCardConnectedTerritoriesSpreadDamageDelta = UI.CreateNumberInputField (horzNukeCardConnectedTerritoriesSpreadDamageDelta).SetSliderMinValue(0).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardConnectedTerritoriesSpreadDamageDelta).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText("(damage is reduced with each step from epicenter)");
		UI.CreateHorizontalLayoutGroup (UIcontainer); --use as a vertical spacer between this and next item so it's clear which element the description text belongs to

		horzNukeFriendlyfire = UI.CreateHorizontalLayoutGroup (UIcontainer);
		NukeFriendlyfire = UI.CreateCheckBox (horzNukeFriendlyfire).SetIsChecked(Mod.Settings.NukeFriendlyfire).SetInteractable(true).SetText("Friendly fire (can harm yourself)");

		horzNukeImplementationPhase = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeImplementationPhase).SetText("Turn phase where nukes are executed:");
		NukeImplementationPhase = UI.CreateButton (horzNukeImplementationPhase).SetInteractable(true).SetText(Mod.Settings.NukeImplementationPhase).SetOnClick(Nuke_turnPhaseButton_clicked);
		--[[ Following are the actual WZ in-game turn phase sequence order as per https://www.warzone.com/wiki/Turn_phases; reference in code via WL.TurnPhase. prefix, eg: WL.TurnPhase.BombCards, etc
		---| 'CardsWearOff' # Cards wearing off turn phase  <--- is this true? seems to happen late in turn, between receiving card pieces & receiving gold (tested for Sanctions wearing off)
		---| 'Purchase' # Purchase turn phase
		---| 'Discards' # Discard cards turn phase
		---| 'OrderPriorityCards' # Priority card turn phase
		---| 'SpyingCards' # Spy card turn phase
		---| 'ReinforcementCards' # Reinforcement card turn phase
		---| 'Deploys' # Deploy turn phase
		---| 'BombCards' # Bomb card turn phase
		---| 'EmergencyBlockadeCards' # Emergency blockade card turn phase
		---| 'Airlift' # Airlift turn phase
		---| 'Gift' # Gift card turn phase
		---| 'Attacks' # Attack / transfer turn phase
		---| 'BlockadeCards' # Blockade card turn phase
		---| 'DiplomacyCards' # Diplomacy card turn phase  <--- identified myself (krinid) via experimentation; not documented on https://www.warzone.com/wiki/Turn_phases
		---| 'SanctionCards' # Sanction card turn phase
		---| 'ReceiveCards' # Receive cards turn phase
		---| 'ReceiveGold' # Receive gold turn phase <--- not sure if this is an official phase, but in Commerce games, it occurs after receiving card pieces; not documented on https://www.warzone.com/wiki/Turn_phases]]

		horzNukeCardPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeCardPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		NukeCardPiecesNeeded = UI.CreateNumberInputField (horzNukeCardPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NukeCardPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzNukeCardStartPieces = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeCardStartPieces).SetText("Pieces given to each player at the start: ");
		NukeCardStartPieces = UI.CreateNumberInputField (horzNukeCardStartPieces).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NukeCardStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzNukePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukePiecesPerTurn).SetText ("  Minimum pieces awarded per turn: ");
		Mod.Settings.NukePiecesPerTurn = Mod.Settings.NukePiecesPerTurn or 1; --default to 1 if not configured
		NukePiecesPerTurn = UI.CreateNumberInputField (horzNukePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.NukePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horzNukeCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzNukeCardWeight).SetText("Card weight (how common the card is): ");
		NukeCardWeight = UI.CreateNumberInputField (horzNukeCardWeight).SetSliderMinValue(1).SetSliderMaxValue(100).SetValue(Mod.Settings.NukeCardWeight).SetWholeNumbers(true).SetInteractable(true);
	end
end

function Nuke_turnPhaseButton_clicked ()
	print ("turnPhase button clicked");

	WLturnPhases_PromptFromList = {}
	for k,v in pairs(WLturnPhases()) do
		print ("newObj item=="..k,v.."::");
		table.insert (WLturnPhases_PromptFromList, {text=k, selected=function () Nuke_turnPhase_selected({name=k,value=v}); end});
	end

	UI.PromptFromList ("Select turn phase where Nukes will occur.\n\nThe default is BombCards, which means that Nukes will impact their targets during the same phase as Bombs, which is after deployments, but before emergency blockade cards.\n\nIf you're not sure, the recommendation is to leave it at BombCards.", WLturnPhases_PromptFromList);
end

function Nuke_turnPhase_selected (turnPhase)
	print ("turnPhase selected=="..tostring(turnPhase));
	print ("turnPhase selected:: name=="..turnPhase.name.."::value=="..turnPhase.value.."::value from WLturnPhases=="..WLturnPhases()[turnPhase.name].."::");
	printObjectDetails (turnPhase, "turnPhase stuff", "[Nuke turnPhase config]");
	NukeImplementationPhase.SetText (turnPhase.name);
end

function isolationCheckboxClicked()
	updateModSettingsFromUI();
	Mod.Settings.IsolationEnabled = IsolationCardCheckbox.GetIsChecked();

	if (IsolationCardCheckbox.GetIsChecked() == false) then
		--clear Isolation settings from UI
		if (vertIsolationSettingsDetails ~= nil) then
			updateModSettingsFromUI(); -- before destroying UI, update Mod.Settings with latest UI values
			UI.Destroy(vertIsolationSettingsDetails); -- destroy UI container containing all Isolation settings
		else
		end
	else
		--show Isolation settings in UI
		vertIsolationSettingsDetails = UI.CreateVerticalLayoutGroup (vertIsolationSettingsHeading);
		UIcontainer = vertIsolationSettingsDetails;

		horzIsolationDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzIsolationDuration).SetText("Duration: ");
		IsolationDuration = UI.CreateNumberInputField (horzIsolationDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.IsolationDuration).SetWholeNumbers(true).SetInteractable(true);
		UI.CreateLabel (UIcontainer).SetText ("(Use -1 to make Isolation permanent; be careful with this setting as it can make a game impossible to finish depending on the other game settings)");

		horzIsolationNumPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzIsolationNumPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		IsolationNumPiecesNeeded = UI.CreateNumberInputField (horzIsolationNumPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.IsolationPiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzIsolationStartingCardPieceQty = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzIsolationStartingCardPieceQty).SetText("Pieces given to each player at the start: ");
		IsolationStartingCardPieceQty = UI.CreateNumberInputField (horzIsolationStartingCardPieceQty).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.IsolationStartPieces).SetWholeNumbers(true).SetInteractable(true);

		local horzIsolationPiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzIsolationPiecesPerTurn).SetText ("  Minimum pieces awarded per turn: ");
		Mod.Settings.IsolationPiecesPerTurn = Mod.Settings.IsolationPiecesPerTurn or 1; --default to 1 if not configured
		IsolationPiecesPerTurn = UI.CreateNumberInputField (horzIsolationPiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.IsolationPiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		local horzIsolationCardWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzIsolationCardWeight).SetText("Card weight: ");
		IsolationCardWeight = UI.CreateNumberInputField (horzIsolationCardWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.IsolationCardWeight).SetInteractable(true);
	end
end

function setDefaultValues()
	--print ("[SET DEFAULT VALUES] START");
	--print ("sdv settings.PestCardIn1=="..tostring(Mod.Settings.PestilenceEnabled));
	--print ("sdv settings.PestCardStrength1=="..tostring(Mod.Settings.PestilenceStrength));
	--print ("sdv Mod.Settings.PestilenceEnabled1.5=="..tostring(Mod.Settings.PestilenceEnabled));

	if (Mod.Settings.IsolationEnabled == nil) then -- Isolation has not been enabled yet, so no values in Mod.Settings for Pestilence, thus set to defaults
		Mod.Settings.IsolationEnabled = false;
		Mod.Settings.IsolationDuration = 1;      --default isolation duration is 1
		Mod.Settings.IsolationPiecesNeeded = 10; --default isolation pieces needed is 4
		Mod.Settings.IsolationStartPieces = 1;   --default isolation start pieces is 1
		Mod.Settings.IsolationPiecesPerTurn = 1; --default isolation pieces per turn is 1
		Mod.Settings.IsolationCardWeight = 1.0;  --default isolation card weight is 1
	end

	if (Mod.Settings.NukeEnabled == nil) then -- Nuke has not been enabled yet, so no values in Mod.Settings for Pestilence, thus set to defaults
		Mod.Settings.NukeEnabled = false;
		Mod.Settings.NukeCardMainTerritoryDamage = 50;      --default nuke main territory damage is 75%
		Mod.Settings.NukeCardMainTerritoryFixedDamage = 5;  -- default fixed damage for main territory is 5
		Mod.Settings.NukeCardConnectedTerritoryDamage = 25; --default nuke connected territory damage is 50%
		Mod.Settings.NukeCardConnectedTerritoryFixedDamage = 5;  -- default fixed damage for connected territories is 5
		Mod.Settings.NukeCardNumLevelsConnectedTerritoriesToSpreadTo = 3; -- default nuke blast range is 3 (spreads 3 territories out from epicenter)
		Mod.Settings.NukeCardConnectedTerritoriesSpreadDamageDelta = 5;  -- default damage reduction is 25% with each step away from epicenter
		Mod.Settings.NukeFriendlyfire = true;               --default nuke friendly fire is enabled
		Mod.Settings.NukeImplementationPhase = "BombCards"; --default to BombCards, which means nuke damage occurs during the same phase as Bomb cards
		Mod.Settings.NukeCardPiecesNeeded = 10;             --default nuke pieces needed is 10
		Mod.Settings.NukeCardStartPieces = 1;               --default nuke start pieces is 1
		Mod.Settings.NukeCardPiecesPerTurn = 1;             --default nuke pieces per turn is 1
		Mod.Settings.NukeCardWeight = 1.0;                  --default nuke card weight is 1
	end

	if (Mod.Settings.PestilenceEnabled == nil) then -- Pestilence has not been enabled yet, so no values in Mod.Settings for Pestilence, thus set to defaults
		Mod.Settings.PestilenceEnabled = false;
		Mod.Settings.PestilenceDuration = 1;       --default pestilence duration is 1
		Mod.Settings.PestilenceStrength = 1;       --default pestilence strength is 1
		Mod.Settings.PestilencePiecesNeeded = 10;  --default pestilence pieces needed is 10
		Mod.Settings.PestilenceStartPieces = 1;    --default pestilence start pieces is 1
		Mod.Settings.PestilencePiecesPerTurn = 1;  --default pestilence pieces per turn is 1
		Mod.Settings.PestilenceCardWeight = 1.0;   -- default nuke card weight is 1
		--future use :: straight damage each turn vs increasing to max @ final duration turn vs start at max and taper down
	end

	if (Mod.Settings.ShieldEnabled == nil) then
        Mod.Settings.ShieldEnabled = false;
        Mod.Settings.ShieldDuration = 2;
        Mod.Settings.ShieldPiecesNeeded = 10;
        Mod.Settings.ShieldStartPieces = 1;
        Mod.Settings.ShieldPiecesPerTurn = 1;
        Mod.Settings.ShieldCardWeight = 1.0;
    end

	if (Mod.Settings.PhantomEnabled == nil) then Mod.Settings.PhantomEnabled = false; end
	if (Mod.Settings.PhantomDuration == nil) then Mod.Settings.PhantomDuration = 3; end
	if (Mod.Settings.PhantomFogLevel == nil) then Mod.Settings.PhantomFogLevel = WL.StandingFogLevel.Fogged; end --FogMod level options: WL.StandingFogLevel.Visible, WL.StandingFogLevel.OwnerOnly, or WL.StandingFogLevel.Fogged
	if (Mod.Settings.PhantomPiecesNeeded == nil) then Mod.Settings.PhantomPiecesNeeded = 10; end
	if (Mod.Settings.PhantomStartPieces == nil) then Mod.Settings.PhantomStartPieces = 1; end
	if (Mod.Settings.PhantomPiecesPerTurn == nil) then Mod.Settings.PhantomPiecesPerTurn = 1; end
	if (Mod.Settings.PhantomCardWeight == nil) then Mod.Settings.PhantomCardWeight = 1.0; end
	if (Mod.Settings.PhantomFogModPriority == nil) then Mod.Settings.PhantomFogModPriority = 8000; end

	if (Mod.Settings.MonolithEnabled == nil) then
		Mod.Settings.MonolithEnabled = false;
		Mod.Settings.MonolithDuration = 3;
		Mod.Settings.MonolithPiecesNeeded = 10;
		Mod.Settings.MonolithStartPieces = 1;
		Mod.Settings.MonolithPiecesPerTurn = 1;
		Mod.Settings.MonolithCardWeight = 1.0;
	end

	if (Mod.Settings.TornadoEnabled == nil) then
		Mod.Settings.TornadoEnabled = false;
		Mod.Settings.TornadoDuration = 3;
		Mod.Settings.TornadoStrength = 5;
		Mod.Settings.TornadoPiecesNeeded = 10;
		Mod.Settings.TornadoStartPieces = 1;
		Mod.Settings.TornadoPiecesPerTurn = 1;
		Mod.Settings.TornadoCardWeight = 1.0;
	end

	if (Mod.Settings.EarthquakeEnabled == nil) then
		Mod.Settings.EarthquakeEnabled = false;
		Mod.Settings.EarthquakeDuration = 3;
		Mod.Settings.EarthquakeStrength = 3;
		Mod.Settings.EarthquakePiecesNeeded = 10;
		Mod.Settings.EarthquakeStartPieces = 1;
		Mod.Settings.EarthquakePiecesPerTurn = 1;
		Mod.Settings.EarthquakeCardWeight = 1.0;
	end

	if (Mod.Settings.QuicksandEnabled == nil) then
		Mod.Settings.QuicksandEnabled = false;
		Mod.Settings.QuicksandDuration = 2;
		Mod.Settings.QuicksandBlockEntryIntoTerritory = false;
		Mod.Settings.QuicksandBlockAirliftsIntoTerritory = false;
		Mod.Settings.QuicksandBlockAirliftsFromTerritory = true;
		Mod.Settings.QuicksandBlockExitFromTerritory = true;
		Mod.Settings.QuicksandDefenderDamageTakenModifier = 1.5; --increase damage taken by defender 50% while in quicksand
		Mod.Settings.QuicksandAttackerDamageTakenModifier = 0.5; --reduce damage given by defender 50% while in quicksand
		Mod.Settings.QuicksandPiecesNeeded = 10;
		Mod.Settings.QuicksandStartPieces = 1;
		Mod.Settings.QuicksandPiecesPerTurn = 1;
		Mod.Settings.QuicksandCardWeight = 1.0;
	end

	if (Mod.Settings.CardBlockEnabled == nil) then
		Mod.Settings.CardBlockEnabled = false;
		Mod.Settings.CardBlockDuration = 1;
		Mod.Settings.CardBlockPiecesNeeded = 10;
		Mod.Settings.CardBlockStartPieces = 1;
		Mod.Settings.CardBlockPiecesPerTurn = 1;
		Mod.Settings.CardBlockCardWeight = 1.0;
	end

	if (Mod.Settings.CardPiecesEnabled == nil) then
		Mod.Settings.CardPiecesEnabled = false;
		Mod.Settings.CardPiecesNumWholeCardsToGrant = 1;
		Mod.Settings.CardPiecesNumCardPiecesToGrant = 1;
		Mod.Settings.CardPiecesPiecesNeeded = 10;
		Mod.Settings.CardPiecesStartPieces = 1;
		Mod.Settings.CardPiecesPiecesPerTurn = 1;
		Mod.Settings.CardPiecesCardWeight = 1.0;
	end

	if (Mod.Settings.CardHoldEnabled == nil) then
		Mod.Settings.CardHoldEnabled = false;
		Mod.Settings.CardHoldDuration = 1;
		Mod.Settings.CardHoldNewCardHoldLimit = 1;
		Mod.Settings.CardHoldPiecesNeeded = 10;
		Mod.Settings.CardHoldStartPieces = 1;
		Mod.Settings.CardHoldPiecesPerTurn = 1;
		Mod.Settings.CardHoldCardWeight = 1.0;
	end

	if (Mod.Settings.NeutralizeEnabled == nil) then
		Mod.Settings.NeutralizeEnabled = false;
		Mod.Settings.NeutralizeDuration = 3;
		Mod.Settings.NeutralizeRange = 2;
		Mod.Settings.NeutralizeCanUseOnCommander = false;
		Mod.Settings.NeutralizeCanUseOnSpecials = false;
		Mod.Settings.NeutralizePiecesNeeded = 10;
		Mod.Settings.NeutralizeStartPieces = 1;
		Mod.Settings.NeutralizePiecesPerTurn = 1;
		Mod.Settings.NeutralizeCardWeight = 1.0;
	end

	if (Mod.Settings.DeneutralizeEnabled == nil) then
		Mod.Settings.DeneutralizeEnabled = false;
		Mod.Settings.DeneutralizeRange = 2;
		Mod.Settings.DeneutralizeImplementationPhase = WL.TurnPhase.ReceiveCards;
		Mod.Settings.DeneutralizePiecesNeeded = 10;
		Mod.Settings.DeneutralizeStartPieces = 1;
		Mod.Settings.DeneutralizePiecesPerTurn = 1;
		Mod.Settings.DeneutralizeCanUseOnNeutralizedTerritories = true;
		Mod.Settings.DeneutralizeCanUseOnNaturalNeutrals = true;
		Mod.Settings.DeneutralizeCanAssignToSelf = true;
		Mod.Settings.DeneutralizeCanAssignToAnotherPlayer = false; --set to False for now; not implementing this option at this point; will only assign territory to self
		Mod.Settings.DeneutralizeCardWeight = 1.0;
	end

	if (Mod.Settings.AirstrikeEnabled == nil) then Mod.Settings.AirstrikeEnabled = false; end
	if (Mod.Settings.AirstrikeDeploymentYield == nil) then Mod.Settings.AirstrikeDeploymentYield = 75; end
	if (Mod.Settings.AirstrikeCanTargetNeutrals == nil) then Mod.Settings.AirstrikeCanTargetNeutrals = true; end
	if (Mod.Settings.AirstrikeCanTargetPlayers == nil) then Mod.Settings.AirstrikeCanTargetPlayers = true; end
	if (Mod.Settings.AirstrikeCanTargetFoggedTerritories == nil) then Mod.Settings.AirstrikeCanTargetFoggedTerritories = true; end
	if (Mod.Settings.AirstrikeCanTargetCommanders == nil) then Mod.Settings.AirstrikeCanTargetCommanders = true; end
	if (Mod.Settings.AirstrikeCanTargetSpecialUnits == nil) then Mod.Settings.AirstrikeCanTargetSpecialUnits = true; end
	if (Mod.Settings.AirstrikeCanTargetStructures == nil) then Mod.Settings.AirstrikeCanTargetStructures = true; end
	if (Mod.Settings.AirstrikeCanSendRegularArmies == nil) then Mod.Settings.AirstrikeCanSendRegularArmies = true; end
	if (Mod.Settings.AirstrikeCanSendSpecialUnits == nil) then Mod.Settings.AirstrikeCanSendSpecialUnits = true; end
	if (Mod.Settings.AirstrikePiecesNeeded == nil) then Mod.Settings.AirstrikePiecesNeeded = 10; end
	if (Mod.Settings.AirstrikeStartPieces == nil) then Mod.Settings.AirstrikeStartPieces = 1; end
	if (Mod.Settings.AirstrikePiecesPerTurn == nil) then Mod.Settings.AirstrikePiecesPerTurn = 1; end
	if (Mod.Settings.AirstrikeCardWeight == nil) then Mod.Settings.AirstrikeCardWeight = 1.0; end
	if (Mod.Settings.AirstrikeMoveUnitsWithAirliftCard == nil) then Mod.Settings.AirstrikeMoveUnitsWithAirliftCard = true; end

	if (Mod.Settings.ForestFireEnabled == nil) then
		Mod.Settings.ForestFireEnabled = false;
		Mod.Settings.ForestFireDuration = 3;
		Mod.Settings.ForestFirePiecesNeeded = 10;
		Mod.Settings.ForestFireStartPieces = 1;
		Mod.Settings.ForestFirePiecesPerTurn = 1;
		Mod.Settings.ForestFireCardWeight = 1.0;
	end

	--print ("SET DEFAULT VALUES] END");
end

--update Mod.Settings values with the values in the UI controls; check if the controls are present, and if so grab the values (else don't, b/c values will be nil and will generate error)
function updateModSettingsFromUI()
	--update Pestilence settings
	if (not UI.IsDestroyed (vertPestiSettingsDetails)) then   --if the UI for Pestilence settings is up, capture the values into Mod.Settings (in case the UI elements are destroyed)
		Mod.Settings.PestilenceDuration = PestilenceDuration.GetValue();
		Mod.Settings.PestilenceStrength = PestCardStrength.GetValue();
		Mod.Settings.PestilencePiecesNeeded = PestNumPiecesNeeded.GetValue();
		Mod.Settings.PestilenceStartPieces = PestStartingCardPieceQty.GetValue();
		Mod.Settings.PestilencePiecesPerTurn = PestilencePiecesPerTurn.GetValue();
		Mod.Settings.PestilenceCardWeight = PestilenceCardWeight.GetValue();
	end

	--update Shield settings
	if (not UI.IsDestroyed (vertShieldSettingsDetails)) then
        Mod.Settings.ShieldDuration = ShieldDuration.GetValue();
        Mod.Settings.ShieldPiecesNeeded = ShieldPiecesNeeded.GetValue();
        Mod.Settings.ShieldStartPieces = ShieldStartPieces.GetValue();
        Mod.Settings.ShieldPiecesPerTurn = ShieldPiecesPerTurn.GetValue();
        Mod.Settings.ShieldCardWeight = ShieldCardWeight.GetValue();
    end

	--update Phantom settings
	if (not UI.IsDestroyed (vertPhantomSettingsDetails)) then
        Mod.Settings.PhantomDuration = PhantomDuration.GetValue();

		--only 2 radio buttons, so if 1st one (Normal fog) isn't checked, it's the 2nd one (Light fog)
		--FogMod level options: WL.StandingFogLevel.Visible, WL.StandingFogLevel.OwnerOnly, or WL.StandingFogLevel.Fogged
		if (PhantomFog_Normal.GetIsChecked () == true) then Mod.Settings.PhantomFogLevel = WL.StandingFogLevel.Fogged; print ("Fogged");
		else Mod.Settings.PhantomFogLevel = WL.StandingFogLevel.OwnerOnly; print ("OwnerOnly");
		end
		-- print ("\n\n\nFOG "..tostring (PhantomFog_Normal.GetIsChecked ()), tostring (PhantomFog_Light.GetIsChecked ()),Mod.Settings.PhantomFogLevel,WL.StandingFogLevel.Fogged,WL.StandingFogLevel.OwnerOnly);

		Mod.Settings.PhantomFogModPriority = PhantomFogModPriority.GetValue();
		if (Mod.Settings.PhantomFogModPriority < 0) then Mod.Settings.PhantomFogModPriority = 0; --make sure priority is not negative
		elseif (Mod.Settings.PhantomFogModPriority > 8999) then Mod.Settings.PhantomFogModPriority = 8999; --set max to 8999 b/c >=9000 means territory owners cannot see their own units on that territory and can't commit in non-Commerce games and will boot
		end

		Mod.Settings.PhantomPiecesNeeded = PhantomPiecesNeeded.GetValue();
        Mod.Settings.PhantomStartPieces = PhantomStartPieces.GetValue();
        Mod.Settings.PhantomPiecesPerTurn = PhantomPiecesPerTurn.GetValue();
        Mod.Settings.PhantomCardWeight = PhantomCardWeight.GetValue();
    end

    -- Update Card Block settings
    if (not UI.IsDestroyed (vertCardBlockSettingsDetails)) then
        Mod.Settings.CardBlockDuration = CardBlockDuration.GetValue();
        Mod.Settings.CardBlockPiecesNeeded = CardBlockPiecesNeeded.GetValue();
        Mod.Settings.CardBlockStartPieces = CardBlockStartPieces.GetValue();
        Mod.Settings.CardBlockPiecesPerTurn = CardBlockPiecesPerTurn.GetValue();
		Mod.Settings.CardBlockCardWeight = CardBlockCardWeight.GetValue();
    end

	-- Update Card Pieces settings
    if (not UI.IsDestroyed (vertCardPiecesSettingsDetails)) then
        Mod.Settings.CardPiecesNumWholeCardsToGrant = CardPiecesNumWholeCardsToGrant.GetValue();
        Mod.Settings.CardPiecesNumCardPiecesToGrant = CardPiecesNumCardPiecesToGrant.GetValue();
        Mod.Settings.CardPiecesPiecesNeeded = CardPiecesPiecesNeeded.GetValue();
        Mod.Settings.CardPiecesStartPieces = CardPiecesStartPieces.GetValue();
        Mod.Settings.CardPiecesCardWeight = CardPiecesCardWeight.GetValue();
		Mod.Settings.CardPiecesPiecesPerTurn = CardPiecesPiecesPerTurn.GetValue();
    end

	-- Update Card Hold settings
	if (not UI.IsDestroyed (vertCardHoldSettingsDetails)) then
		Mod.Settings.CardHoldDuration = CardHoldDuration.GetValue();
		Mod.Settings.CardHoldNewCardHoldLimit = CardHoldNewCardHoldLimit.GetValue();
		Mod.Settings.CardHoldPiecesNeeded = CardHoldPiecesNeeded.GetValue();
		Mod.Settings.CardHoldStartPieces = CardHoldStartPieces.GetValue();
		Mod.Settings.CardHoldPiecesPerTurn = CardHoldPiecesPerTurn.GetValue();
		Mod.Settings.CardHoldCardWeight = CardHoldCardWeight.GetValue();
	end

	-- Update Earthquake settings
    if (not UI.IsDestroyed (vertEarthquakeSettingsDetails)) then
        Mod.Settings.EarthquakeDuration = EarthquakeDuration.GetValue();
        Mod.Settings.EarthquakeStrength = EarthquakeStrength.GetValue();
        Mod.Settings.EarthquakePiecesNeeded = EarthquakePiecesNeeded.GetValue();
        Mod.Settings.EarthquakeStartPieces = EarthquakeStartPieces.GetValue();
        Mod.Settings.EarthquakePiecesPerTurn = EarthquakePiecesPerTurn.GetValue();
		Mod.Settings.EarthquakeCardWeight = EarthquakeCardWeight.GetValue();
    end

    -- Update Tornado settings
    if (not UI.IsDestroyed (vertTornadoSettingsDetails)) then
        Mod.Settings.TornadoDuration = TornadoDuration.GetValue();
        Mod.Settings.TornadoStrength = TornadoStrength.GetValue();
        Mod.Settings.TornadoPiecesNeeded = TornadoPiecesNeeded.GetValue();
        Mod.Settings.TornadoStartPieces = TornadoStartPieces.GetValue();
        Mod.Settings.TornadoPiecesPerTurn = TornadoPiecesPerTurn.GetValue();
		Mod.Settings.TornadoCardWeight = TornadoCardWeight.GetValue();
    end

    -- Update Quicksand settings
    if (not UI.IsDestroyed (vertQuicksandSettingsDetails)) then
		Mod.Settings.QuicksandDuration = QuicksandDuration.GetValue();
        Mod.Settings.QuicksandBlockEntryIntoTerritory = QuicksandBlockEntryIntoTerritory.GetIsChecked();
        Mod.Settings.QuicksandBlockAirliftsIntoTerritory = QuicksandBlockAirliftsIntoTerritory.GetIsChecked();
        Mod.Settings.QuicksandBlockAirliftsFromTerritory = QuicksandBlockAirliftsFromTerritory.GetIsChecked();
        Mod.Settings.QuicksandBlockExitFromTerritory = QuicksandBlockExitFromTerritory.GetIsChecked();
        Mod.Settings.QuicksandDefenderDamageTakenModifier = QuicksandDefenderDamageTakenModifier.GetValue();
        Mod.Settings.QuicksandAttackerDamageTakenModifier = QuicksandAttackerDamageTakenModifier.GetValue();
        Mod.Settings.QuicksandPiecesNeeded = QuicksandPiecesNeeded.GetValue();
        Mod.Settings.QuicksandStartPieces = QuicksandStartPieces.GetValue();
        Mod.Settings.QuicksandPiecesPerTurn = QuicksandPiecesPerTurn.GetValue();
		Mod.Settings.QuicksandCardWeight = QuicksandCardWeight.GetValue();
    end

	if (UI.IsDestroyed (vertNukeSettingsDetails) == false) then   --if the UI for Nuke settings is up, capture the values into Mod.Settings (in case the UI elements are destroyed)
		Mod.Settings.NukeCardMainTerritoryDamage = NukeCardMainTerritoryDamage.GetValue ();
		Mod.Settings.NukeCardMainTerritoryFixedDamage = NukeCardMainTerritoryFixedDamage.GetValue();
		Mod.Settings.NukeCardConnectedTerritoryFixedDamage = NukeCardConnectedTerritoryFixedDamage.GetValue();
		Mod.Settings.NukeCardConnectedTerritoryDamage = NukeCardConnectedTerritoryDamage.GetValue();
		Mod.Settings.NukeCardNumLevelsConnectedTerritoriesToSpreadTo = NukeCardNumLevelsConnectedTerritoriesToSpreadTo.GetValue()
		Mod.Settings.NukeCardConnectedTerritoriesSpreadDamageDelta = NukeCardConnectedTerritoriesSpreadDamageDelta.GetValue();
		Mod.Settings.NukeImplementationPhase = NukeImplementationPhase.GetText();
		Mod.Settings.NukeFriendlyfire = NukeFriendlyfire.GetIsChecked();
		Mod.Settings.NukeCardPiecesNeeded = NukeCardPiecesNeeded.GetValue();
		Mod.Settings.NukePiecesPerTurn = NukePiecesPerTurn.GetValue();
		Mod.Settings.NukeCardStartPieces = NukeCardStartPieces.GetValue();
		Mod.Settings.NukeCardWeight = NukeCardWeight.GetValue();
	end

	if (not UI.IsDestroyed (vertMonolithSettingsDetails)) then   --if the UI for Monolith settings is up, capture the values into Mod.Settings (in case the UI elements are destroyed)
		Mod.Settings.MonolithDuration = MonolithDuration.GetValue();
		Mod.Settings.MonolithPiecesNeeded = MonolithPiecesNeeded.GetValue();
		Mod.Settings.MonolithStartPieces = MonolithStartPieces.GetValue();
		Mod.Settings.MonolithPiecesPerTurn = MonolithPiecesPerTurn.GetValue();
		Mod.Settings.MonolithCardWeight = MonolithCardWeight.GetValue();
	end

	if (not UI.IsDestroyed (vertIsolationSettingsDetails)) then   --if the UI for Isolation settings is up, capture the values into Mod.Settings (in case the UI elements are destroyed)
		Mod.Settings.IsolationDuration = IsolationDuration.GetValue();
		Mod.Settings.IsolationPiecesNeeded = IsolationNumPiecesNeeded.GetValue();
		Mod.Settings.IsolationStartPieces = IsolationStartingCardPieceQty.GetValue();
		Mod.Settings.IsolationPiecesPerTurn = IsolationPiecesPerTurn.GetValue();
		Mod.Settings.IsolationCardWeight = IsolationCardWeight.GetValue();
	end

	if (not UI.IsDestroyed (vertNeutralizeSettingsDetails)) then
		Mod.Settings.NeutralizeDuration = NeutralizeCardDuration.GetValue();
		Mod.Settings.NeutralizeRange = NeutralizeRange.GetValue();
		Mod.Settings.NeutralizeCanUseOnCommander = NeutralizeCanUseOnCommander.GetIsChecked();
		Mod.Settings.NeutralizeCanUseOnSpecials = NeutralizeCanUseOnSpecials.GetIsChecked();
		Mod.Settings.NeutralizePiecesNeeded = NeutralizePiecesNeeded.GetValue();
		Mod.Settings.NeutralizeStartPieces = NeutralizeStartPieces.GetValue();
		Mod.Settings.NeutralizeCardWeight = NeutralizeCardWeight.GetValue();
		Mod.Settings.NeutralizePiecesPerTurn = NeutralizePiecesPerTurn.GetValue();
	end

	if (not UI.IsDestroyed (vertDeneutralizeSettingsDetails)) then
		Mod.Settings.DeneutralizeRange = DeneutralizeRange.GetValue ();
		-- Mod.Settings.DeneutralizeImplementationPhase = DeneutralizeImplementationPhase.GetValue (); --this is set when the button is clicked; also the control is a Button and doesn't have a .GetValue method
		Mod.Settings.DeneutralizeImplementationPhase = DeneutralizeImplementationPhase;
		Mod.Settings.DeneutralizePiecesNeeded = DeneutralizeCardPiecesNeeded.GetValue();
		Mod.Settings.DeneutralizeStartPieces = DeneutralizeCardStartPieces.GetValue();
		Mod.Settings.DeneutralizeCanUseOnNaturalNeutrals = DeneutralizeCanUseOnNaturalNeutrals.GetIsChecked();
		Mod.Settings.DeneutralizeCanUseOnNeutralizedTerritories = DeneutralizeCanUseOnNeutralizedTerritories.GetIsChecked();
		Mod.Settings.DeneutralizeCanAssignToSelf = DeneutralizeCanAssignToSelf.GetIsChecked();
		Mod.Settings.DeneutralizeCanAssignToAnotherPlayer = DeneutralizeCanAssignToAnotherPlayer.GetIsChecked();
		Mod.Settings.DeneutralizeCardWeight = DeneutralizeCardWeight.GetValue();
		Mod.Settings.DeneutralizePiecesPerTurn = DeneutralizePiecesPerTurn.GetValue();
	end

	if (not UI.IsDestroyed (vertAirstrikeSettingsDetails)) then
		Mod.Settings.AirstrikeDeploymentYield = AirstrikeDeploymentYield.GetValue();
		Mod.Settings.AirstrikeCanTargetNeutrals = AirstrikeCanTargetNeutrals.GetIsChecked();
		Mod.Settings.AirstrikeCanTargetPlayers = AirstrikeCanTargetPlayers.GetIsChecked();
		Mod.Settings.AirstrikeCanTargetFoggedTerritories = AirstrikeCanTargetFoggedTerritories.GetIsChecked();
		Mod.Settings.AirstrikeCanTargetCommanders = AirstrikeCanTargetCommanders.GetIsChecked();
		Mod.Settings.AirstrikeCanTargetSpecialUnits = AirstrikeCanTargetSpecialUnits.GetIsChecked();
		Mod.Settings.AirstrikeCanTargetStructures = AirstrikeCanTargetStructures.GetIsChecked();
		Mod.Settings.AirstrikeCanSendRegularArmies = AirstrikeCanSendRegularArmies.GetIsChecked();
		Mod.Settings.AirstrikeCanSendSpecialUnits = AirstrikeCanSendSpecialUnits.GetIsChecked();
		Mod.Settings.AirstrikeMoveUnitsWithAirliftCard = AirstrikeMoveUnitsWithAirliftCard.GetIsChecked();
		Mod.Settings.AirstrikePiecesNeeded = AirstrikeCardPiecesNeeded.GetValue();
		Mod.Settings.AirstrikeStartPieces = AirstrikeCardStartPieces.GetValue();
		Mod.Settings.AirstrikeCardWeight = AirstrikeCardWeight.GetValue();
		Mod.Settings.AirstrikePiecesPerTurn = AirstrikeCardPiecesPerTurn.GetValue();
	end

	if (not UI.IsDestroyed (vertForestFireSettingsDetails)) then
		Mod.Settings.ForestFireDuration = ForestFireCardDuration.GetValue();
		Mod.Settings.ForestFirePiecesNeeded = ForestFireCardPiecesNeeded.GetValue();
		Mod.Settings.ForestFireStartPieces = ForestFireCardStartPieces.GetValue();
		Mod.Settings.ForestFirePiecesPerTurn = ForestFirePiecesPerTurn.GetValue();
		Mod.Settings.ForestFireCardWeight = ForestFireCardWeight.GetValue();
		Mod.Settings.ForestFireSpreadRange = ForestFireSpreadRange.GetValue();
		Mod.Settings.ForestFireDamageDeltaWithSpread = ForestFireDamageDeltaWithSpread.GetValue();
		Mod.Settings.ForestFireDamagePercent = ForestFireDamagePercent.GetValue();
		Mod.Settings.ForestFireDamage = ForestFireDamage.GetValue();
		Mod.Settings.ForestFireAllowFriendlyFire = ForestFireFriendlyFire.GetIsChecked ();
		Mod.Settings.ForestFireAffectNeutrals = ForestFireAffectNeutrals.GetIsChecked ();
	end
end

function pestilenceCheckboxClicked()
	Mod.Settings.PestilenceEnabled = PestilenceCheckbox.GetIsChecked();

	if (PestilenceCheckbox.GetIsChecked() == false) then
		if (vertPestiSettingsDetails ~= nil) then
			updateModSettingsFromUI();
			UI.Destroy(vertPestiSettingsDetails);
		else
		end
	else
		vertPestiSettingsDetails = UI.CreateVerticalLayoutGroup (vertPestiSettingsHeading);
		UIcontainer = vertPestiSettingsDetails;

		horzPestilenceDuration = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestilenceDuration).SetText("Duration: ");
		PestilenceDuration = UI.CreateNumberInputField (horzPestilenceDuration).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.PestilenceDuration).SetWholeNumbers(true).SetInteractable(true);

		horzPestCardStrength = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestCardStrength).SetText("Strength: ");
		PestCardStrength = UI.CreateNumberInputField (horzPestCardStrength).SetSliderMinValue(1).SetSliderMaxValue(5).SetValue(Mod.Settings.PestilenceStrength).SetWholeNumbers(true).SetInteractable(true);

		horzPestNumPiecesNeeded = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestNumPiecesNeeded).SetText("Number of pieces to divide the card into: ");
		PestNumPiecesNeeded = UI.CreateNumberInputField (horzPestNumPiecesNeeded).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PestilencePiecesNeeded).SetWholeNumbers(true).SetInteractable(true);

		horzPestilencePiecesPerTurn = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestilencePiecesPerTurn).SetText("Minimum pieces awarded per turn: ");
		PestilencePiecesPerTurn = UI.CreateNumberInputField (horzPestilencePiecesPerTurn).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PestilencePiecesPerTurn).SetWholeNumbers(true).SetInteractable(true);

		horzPestStartingCardPieceQty = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestStartingCardPieceQty).SetText("Pieces given to each player at the start: ");
		PestStartingCardPieceQty = UI.CreateNumberInputField (horzPestStartingCardPieceQty).SetSliderMinValue(1).SetSliderMaxValue(10).SetValue(Mod.Settings.PestilenceStartPieces).SetWholeNumbers(true).SetInteractable(true);

		-- Add a weight setting for the Pestilence card
		horzPestilenceWeight = UI.CreateHorizontalLayoutGroup (UIcontainer);
		UI.CreateLabel (horzPestilenceWeight).SetText("Card weight: ");
		-- PestilenceCardWeight=1.0;Mod.Settings.PestilenceCardWeight=1.0;
		PestilenceCardWeight = UI.CreateNumberInputField (horzPestilenceWeight).SetSliderMinValue(0).SetSliderMaxValue(10).SetWholeNumbers(false).SetValue(Mod.Settings.PestilenceCardWeight).SetInteractable(true);
	end
end
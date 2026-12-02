--SimpleConfig options
-- 1 = create 1x Worker SU @ game start time; used in "Cites FTW"
-- 2 = create 1x Recruiter SU @ game start time (not used currently; actually not implemented currently)
-- 100 = Bomber's Paradise - create bunch of SUs @ game start time: 1x each of Super Worker, Super Recruiter, Super Tank, Super Phantom (each has 100 Health)
-- 101 = Special Disaster Battle - create 1 Recruiter at start of T1~T5 on a random territory
-- 1001 = create bunch of SUs @ game start time: AI1 (player ID 1) gets 1x Behemoth (200 Health), all other players (player IDs 2 and higher) get 2x Tank, 1 Behemoth (265 Health); used for SP testing

function Client_PresentConfigureUI(rootParent)

	local horzSimpleConfig = UI.CreateHorizontalLayoutGroup (rootParent).SetFlexibleWidth (1);
	UI.CreateLabel (horzSimpleConfig).SetText ("SimpleConfig variant: ").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);
    NIFsimpleConfig = UI.CreateNumberInputField (horzSimpleConfig).SetSliderMinValue (1).SetSliderMaxValue (10).SetWholeNumbers (true).SetValue (Mod.Settings.SimpleConfig or 1).SetFlexibleWidth (1);

	UI.CreateLabel (rootParent).SetText ("\nSimpleConfig Options:").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left).SetColor ("#FFFF00");
	UI.CreateLabel (rootParent).SetText ("• 1 = create 1x Worker SU @ game start time; used in template 'Cites FTW'").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (rootParent).SetText ("• 2 = create 1x Recruiter SU @ game start time (not used currently; actually not implemented currently)").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (rootParent).SetText ("• 100 = Bomber's Paradise - create bunch of SUs @ game start time: 1x each of Super Worker, Super Recruiter, Super Tank, Super Phantom (each has 100 Health)").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (rootParent).SetText ("• 101 = Special Disaster Battle - create 1 Recruiter at start of T1~T5 on a random territory").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);
	UI.CreateLabel (rootParent).SetText ("• 1001 = create bunch of SUs @ game start time: AI1 (player ID 1) gets 1x Behemoth (200 Health), all other players (player IDs 2 and higher) get 2x Tank, 1 Behemoth (265 Health); used for SP testing").SetFlexibleWidth (1).SetAlignment (WL.TextAlignmentOptions.Left);

	-- local horz = UI.CreateHorizontalLayoutGroup (rootParent);
	-- -- UI.CreateLabel (horz).SetText ("text here").SetPreferredWidth(290);
	-- NeutralizeCanUseOnCommander = UI.CreateCheckBox (horz).SetIsChecked(Mod.Settings.NeutralizeCanUseOnCommander).SetInteractable(true).SetText("Can use on Commander");
    -- EliminationTurnFrequency = UI.CreateNumberInputField (horz).SetSliderMinValue (1).SetSliderMaxValue (10).SetWholeNumbers (true).SetValue (Mod.Settings.EliminationTurnFrequency or 5);

	-- EliminationStartTurn = UI.CreateNumberInputField (horz).SetSliderMinValue (1).SetSliderMaxValue (10).SetWholeNumbers (true).SetValue (Mod.Settings.EliminationStartTurn or 5);

    -- local horz = UI.CreateHorizontalLayoutGroup (rootParent);
	-- UI.CreateLabel (horz).SetText ('Frequency for eliminations\n(# of turns before each additional player is eliminated)').SetPreferredWidth(290);
    -- EliminationTurnFrequency = UI.CreateNumberInputField (horz).SetSliderMinValue (1).SetSliderMaxValue (10).SetWholeNumbers (true).SetValue (Mod.Settings.EliminationTurnFrequency or 5);

	-- horzPhantomFogLevel = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- groupPhantomFogLevel = UI.CreateRadioButtonGroup(horzPhantomFogLevel);
	-- UI.CreateLabel (horzPhantomFogLevel).SetText("Fog level: ");
	-- PhantomFog_Normal = UI.CreateRadioButton(horzPhantomFogLevel).SetGroup(groupPhantomFogLevel).SetText('Normal Fog').SetIsChecked (Mod.Settings.PhantomFogLevel == WL.StandingFogLevel.Fogged);
	-- PhantomFog_Light = UI.CreateRadioButton(horzPhantomFogLevel).SetGroup(groupPhantomFogLevel).SetText('Light Fog').SetIsChecked (Mod.Settings.PhantomFogLevel == WL.StandingFogLevel.OwnerOnly);
	-- UI.CreateLabel (UIcontainer).SetText("• Normal Fog - can't see units or owner of Phantom fogged territories\n• Light Fog - can see owner but not units");

	-- --only 2 radio buttons, so if 1st one (Normal fog) isn't checked, it's the 2nd one (Light fog)
	-- --FogMod level options: WL.StandingFogLevel.Visible, WL.StandingFogLevel.OwnerOnly, or WL.StandingFogLevel.Fogged
	-- if (PhantomFog_Normal.GetIsChecked () == true) then Mod.Settings.PhantomFogLevel = WL.StandingFogLevel.Fogged; print ("Fogged");
	-- else Mod.Settings.PhantomFogLevel = WL.StandingFogLevel.OwnerOnly; print ("OwnerOnly");
	-- end
	-- print ("\n\n\nFOG "..tostring (PhantomFog_Normal.GetIsChecked ()), tostring (PhantomFog_Light.GetIsChecked ()),Mod.Settings.PhantomFogLevel,WL.StandingFogLevel.Fogged,WL.StandingFogLevel.OwnerOnly);

end
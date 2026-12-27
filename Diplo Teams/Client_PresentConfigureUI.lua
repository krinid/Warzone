--TODO:
--when leaving team as last active member, retain cards --> currently only retaining cards owned by self, not by whole team
--need to get list of cards of whole team --> also use this for Team Commanders compatibility w/Resurrection (any team member can use a Team cards = a card possessed by anyone on the team)

function Client_PresentConfigureUI (rootParent)
	local UIcontainer = UI.CreateVerticalLayoutGroup (rootParent).SetFlexibleWidth (1);
	Mod.Settings.AllowAIDeclaration = Mod.Settings.AllowAIDeclaration == nil and true or Mod.Settings.AllowAIDeclaration;
	Mod.Settings.AIsDeclareAIs = Mod.Settings.AIsDeclareAIs == nil and true or Mod.Settings.AIsDeclareAIs;
	Mod.Settings.SanctionCardRequireWar = Mod.Settings.SanctionCardRequireWar == nil and true or Mod.Settings.SanctionCardRequireWar;
	Mod.Settings.SanctionCardRequirePeace = Mod.Settings.SanctionCardRequirePeace == nil and false or Mod.Settings.SanctionCardRequirePeace;
	Mod.Settings.SanctionCardRequireAlly = Mod.Settings.SanctionCardRequireAlly == nil and false or Mod.Settings.SanctionCardRequireAlly;
	Mod.Settings.BombCardRequireWar = Mod.Settings.BombCardRequireWar == nil and true or Mod.Settings.BombCardRequireWar;
	Mod.Settings.BombCardRequirePeace = Mod.Settings.BombCardRequirePeace == nil and false or Mod.Settings.BombCardRequirePeace;
	Mod.Settings.BombCardRequireAlly = Mod.Settings.BombCardRequireAlly == nil and false or Mod.Settings.BombCardRequireAlly;
	Mod.Settings.GiftCardRequireWar = Mod.Settings.GiftCardRequireWar == nil and false or Mod.Settings.GiftCardRequireWar;
	Mod.Settings.GiftCardRequirePeace = Mod.Settings.GiftCardRequirePeace == nil and true or Mod.Settings.GiftCardRequirePeace;
	Mod.Settings.GiftCardRequireAlly = Mod.Settings.GiftCardRequireAlly == nil and true or Mod.Settings.GiftCardRequireAlly;
	Mod.Settings.SpyCardRequireWar = Mod.Settings.SpyCardRequireWar == nil and true or Mod.Settings.SpyCardRequireWar;
	Mod.Settings.SpyCardRequirePeace = Mod.Settings.SpyCardRequirePeace == nil and true or Mod.Settings.SpyCardRequirePeace;
	Mod.Settings.SpyCardRequireAlly = Mod.Settings.SpyCardRequireAlly == nil and true or Mod.Settings.SpyCardRequireAlly;

	UI.CreateLabel (UIcontainer).SetText("This mod has default settings that are sufficient for most games. It will start all players at war with other and impose no limitations on team size or when or how often they can join or leave teams. If you are content with these settings, leave all options below as-is.");

	local allow = true; --set Interactable to true
	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText('- - AI Settings - -').SetColor ("#FFFF00");
	local horzAIoptions = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzAIoptions).SetText('AIs can declare on:');
	cboxAIdeclareOnPlayers = UI.CreateCheckBox (horzAIoptions).SetInteractable (allow).SetText ('Players').SetIsChecked (Mod.Settings.AllowAIDeclaration);
	UI.CreateLabel (horzAIoptions).SetText('  ');
	cboxAIdeclareOnAIs = UI.CreateCheckBox (horzAIoptions).SetInteractable (allow).SetText ('Other AIs').SetIsChecked (Mod.Settings.AIsDeclareAIs);
	UI.CreateLabel (UIcontainer).SetText ('• AIs declare on Players: permits AIs to declare on players they have opportunity to attack or target with cards plays');
	UI.CreateLabel (UIcontainer).SetText ('• AIs declare on AIs: AIs permits AIs to declare on other AIs that they have opportunity to attack or target with cards plays');

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ('- - War/Peace Start Settings - -').SetColor ("#FFFF00");
	UI.CreateLabel (UIcontainer).SetText ("When the game starts, players will start:");
	local horzWarStartState = UI.CreateHorizontalLayoutGroup (UIcontainer);
	local grouphorzWarStartState = UI.CreateRadioButtonGroup (horzWarStartState);
	Mod.Settings.WarStateState = Mod.Settings.WarStateState ~= nil and Mod.Settings.WarStateState or Mod.Settings.WarStateState == nil and "ATWAR"; --default to "ATWAR", options are "ATWAR" or "ATPEACE"
	WarStartState_AtWar = UI.CreateRadioButton (horzWarStartState).SetInteractable (allow).SetGroup (grouphorzWarStartState).SetText ("AT WAR with one another").SetIsChecked (Mod.Settings.WarStartState == "ATWAR");
	WarStartState_AtPeace = UI.CreateRadioButton (horzWarStartState).SetInteractable (allow).SetGroup (grouphorzWarStartState).SetText ("AT PEACE with one another").SetIsChecked (Mod.Settings.WarStartState == "ATPEACE");
	UI.CreateLabel (UIcontainer).SetText("• AT WAR - players can attack each other as soon as the game starts");
	UI.CreateLabel (UIcontainer).SetText("• AT PEACE - players can't attack each other when the game starts, need to declare on players they wish to attack");

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ('- - Join/Depart Team Settings - -').SetColor ("#FFFF00");
	local horzMaxJoins = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzMaxJoins).SetText ("Max team joins per player per game").SetPreferredWidth (400);
	UI.CreateNumberInputField (horzMaxJoins).SetInteractable (allow).SetValue (Mod.Settings.MaxTeamJoinsPerPlayer or -1).SetPreferredWidth (50).SetInteractable (false);

	local horzMaxDepartures = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzMaxDepartures).SetText ("Max team departures per player per game").SetPreferredWidth (400);
	UI.CreateNumberInputField (horzMaxDepartures).SetInteractable (allow).SetValue (Mod.Settings.MaxTeamDeparturesPerPlayer or -1).SetPreferredWidth (50).SetInteractable (false);
	-- UI.CreateNumberInputField (UIcontainer).SetInteractable (allow).SetText ("Max team departures per player per game").SetValue (Mod.Settings.MaxTeamDeparturesPerPlayer or -1).SetPreferredWidth (200);
	UI.CreateLabel (UIcontainer).SetText("• Use -1 for Unlimited, or 1+ to specify a limit");
	UI.CreateLabel (UIcontainer).SetText("• Use 0 to disable; only use this setting if you define teams before game starts (or don't want to use teams at all) and want to permit players to be able to Declare War/Propose NAP but not be able to create or change Teams");

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ('- - Team Size Settings - -').SetColor ("#FFFF00");
	local horzMaxTeamSize = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzMaxTeamSize).SetText ("Maximum team size").SetPreferredWidth (400);
	NIFmaxTeamSize = UI.CreateNumberInputField (horzMaxTeamSize).SetInteractable (allow).SetPreferredWidth (50).SetInteractable (true).SetSliderMinValue (2).SetSliderMaxValue (10).SetWholeNumbers (true).SetValue (Mod.Settings.MaxTeamSize or 2);
	UI.CreateLabel (UIcontainer).SetText("• Max team size prevents teams from growing beyond a given # of players");
	print ("MaxTeamSize " ..tostring (Mod.Settings.MaxTeamSize));

	local horzMinTeamSize = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzMinTeamSize).SetText ("Minimum team size").SetPreferredWidth (150);
	UI.CreateNumberInputField (horzMinTeamSize).SetInteractable (allow).SetValue (Mod.Settings.MinTeamSize or -1).SetPreferredWidth (50).SetInteractable (false);
	UI.CreateLabel (horzMinTeamSize).SetText ("Must join team by turn").SetPreferredWidth (150);
	UI.CreateNumberInputField (horzMinTeamSize).SetInteractable (allow).SetValue (Mod.Settings.MustJoinTeamByTurn or -1).SetPreferredWidth (50).SetInteractable (false);
	-- UI.CreateNumberInputField (UIcontainer).SetInteractable (allow).SetText ("Max team departures per player per game").SetValue (Mod.Settings.MaxTeamDeparturesPerPlayer or -1).SetPreferredWidth (200);
	UI.CreateLabel (UIcontainer).SetText("• Min team size forces players to join a team by a given turn #, and will auto-join them with other players if they fail to do so");

	local horzCanReplaceTeammates = UI.CreateHorizontalLayoutGroup (UIcontainer);
	UI.CreateLabel (horzCanReplaceTeammates).SetText ("Can replace teammates who are: ");--.SetPreferredWidth (150);
	UI.CreateCheckBox (horzCanReplaceTeammates).SetText ("AI").SetIsChecked (Mod.Settings.CanReplaceAIteammates or false).SetInteractable (false); --.SetPreferredWidth (50);
	UI.CreateCheckBox (horzCanReplaceTeammates).SetText ("Eliminated/booted").SetIsChecked (Mod.Settings.CanReplaceEliminatedTeammates or false).SetInteractable (false); --.SetPreferredWidth (100);
	UI.CreateLabel (UIcontainer).SetText("• Allows teammates to kick AI, booted or eliminated teammates from their team without penalty and open up a spot to invite another player");
	-- UI.CreateNumberInputField (horzCanReplaceTeammates).SetInteractable (allow).SetValue (Mod.Settings.MaxTeamSize or 2).SetPreferredWidth (50);

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ("- - First/Last turns for War/Peace/Team Settings - -").SetColor ("#FFFF00");
	local vertFirstLastTurnLimiters = UI.CreateHorizontalLayoutGroup (UIcontainer).SetFlexibleWidth (1).SetPreferredWidth (600);
	local vertFirstLastTurnLimiters_Text = UI.CreateVerticalLayoutGroup (vertFirstLastTurnLimiters).SetFlexibleWidth (1).SetPreferredWidth (400);
	local vertFirstLastTurnLimiters_FirstTurn = UI.CreateVerticalLayoutGroup (vertFirstLastTurnLimiters).SetFlexibleWidth (1).SetPreferredWidth (100);
	local vertFirstLastTurnLimiters_LastTurn = UI.CreateVerticalLayoutGroup (vertFirstLastTurnLimiters).SetFlexibleWidth (1).SetPreferredWidth (100);
	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (vertFirstLastTurnLimiters_Text)).SetText (' ');
	UI.CreateLabel (vertFirstLastTurnLimiters_FirstTurn).SetText ("First Turn");--.SetPreferredWidth (200);
	UI.CreateLabel (vertFirstLastTurnLimiters_LastTurn).SetText ("Last Turn");--.SetPreferredWidth (200);

	-- UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText ("First turn players can:").SetColor ("#00FFFF");
	-- local horzFirstTurnCanDeclareWar = UI.CreateHorizontalLayoutGroup (vertFirstLastTurnLimiters_Text).SetFlexibleWidth (1);
	-- local horzFirstTurnCanProposeeNAP = UI.CreateHorizontalLayoutGroup (vertFirstLastTurnLimiters_FirstTurn);
	-- local horzFirstTurnCanProposeTeam = UI.CreateHorizontalLayoutGroup (vertFirstLastTurnLimiters_LastTurn);
	UI.CreateLabel (vertFirstLastTurnLimiters_Text).SetText ("Declare War").SetPreferredHeight (30);--.SetPreferredWidth (200);
	UI.CreateLabel (vertFirstLastTurnLimiters_Text).SetText ("Declare Peace (NAP)").SetPreferredHeight (30);--.SetPreferredWidth (200);
	UI.CreateLabel (vertFirstLastTurnLimiters_Text).SetText ("Propose Team/Invite to Team").SetPreferredHeight (30);--.SetPreferredWidth (200);
	-- UI.CreateLabel (horzFirstTurnCanDeclareWar).SetText ("First turn players can Declare War").SetPreferredWidth (400);
	-- UI.CreateLabel (horzFirstTurnCanProposeeNAP).SetText ("First turn players can Declare Peace (NAP)").SetPreferredWidth (400);
	-- UI.CreateLabel (horzFirstTurnCanProposeTeam).SetText ("First turn players can Propose Team/Invite to Team").SetPreferredWidth (400);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_FirstTurn).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_DeclareWar or 0).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (0).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_FirstTurn).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_ProposeeNAP or 0).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (0).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_FirstTurn).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_ProposeWar or 0).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (0).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_LastTurn).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_DeclareWar or -1).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (-1).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_LastTurn).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_ProposeeNAP or -1).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (-1).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateNumberInputField (vertFirstLastTurnLimiters_LastTurn).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_ProposeTeam or -1).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (-1).SetSliderMaxValue (50).SetPreferredHeight (30).SetInteractable (false);
	UI.CreateLabel (UIcontainer).SetText("• First Turn: Use 0 to permit declarations/proposals from start of game");
	UI.CreateLabel (UIcontainer).SetText("• First Turn: Use >=1 to specify turn number whereby Declarations/Proposals can't be made until that turn # is reached in-game");
	UI.CreateLabel (UIcontainer).SetText("• Last Turn: Use -1 to disable, players can make Declarations/Proposals for the entire game");
	UI.CreateLabel (UIcontainer).SetText("• Last Turn: Use >=1 to specify turn number whereby Declarations/Proposals can't be made after that turn # is reached in-game");

	-- UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	-- UI.CreateLabel (UIcontainer).SetText ("First turn players can:").SetColor ("#00FFFF");
	-- local horzFirstTurnCanDeclareWar = UI.CreateHorizontalLayoutGroup (UIcontainer).SetFlexibleWidth (1);
	-- local horzFirstTurnCanProposeeNAP = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- local horzFirstTurnCanProposeTeam = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- UI.CreateLabel (horzFirstTurnCanDeclareWar).SetText ("   Declare War").SetPreferredWidth (400);
	-- UI.CreateLabel (horzFirstTurnCanProposeeNAP).SetText ("   Declare Peace (NAP)").SetPreferredWidth (400);
	-- UI.CreateLabel (horzFirstTurnCanProposeTeam).SetText ("   Propose Team/Invite to Team").SetPreferredWidth (400);
	-- -- UI.CreateLabel (horzFirstTurnCanDeclareWar).SetText ("First turn players can Declare War").SetPreferredWidth (400);
	-- -- UI.CreateLabel (horzFirstTurnCanProposeeNAP).SetText ("First turn players can Declare Peace (NAP)").SetPreferredWidth (400);
	-- -- UI.CreateLabel (horzFirstTurnCanProposeTeam).SetText ("First turn players can Propose Team/Invite to Team").SetPreferredWidth (400);
	-- UI.CreateNumberInputField (horzFirstTurnCanDeclareWar).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_DeclareWar or 0).SetFlexibleWidth (1).SetPreferredWidth (50).SetSliderMinValue (1).SetSliderMaxValue (50);
	-- UI.CreateNumberInputField (horzFirstTurnCanProposeeNAP).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_DeclareWar or 0).SetPreferredWidth (50);
	-- UI.CreateNumberInputField (horzFirstTurnCanProposeTeam).SetInteractable (allow).SetWholeNumbers (true).SetValue (Mod.Settings.FirstTurnPermitted_DeclareWar or 0).SetPreferredWidth (50);

	-- local horzLastTurnCanDeclareWar = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- local horzLastTurnCanProposeeNAP = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- local horzLastTurnCanProposeTeam = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- UI.CreateLabel (horzLastTurnCanDeclareWar).SetText ("Last turn players can Declare War").SetPreferredWidth (200);
	-- UI.CreateLabel (horzLastTurnCanProposeeNAP).SetText ("Last turn players can Declare Peace (NAP)").SetPreferredWidth (200);
	-- UI.CreateLabel (horzLastTurnCanProposeTeam).SetText ("Last turn players can Propose Team/Invite to Team").SetPreferredWidth (200);
	-- UI.CreateNumberInputField (horzLastTurnCanDeclareWar).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_DeclareWar or 0).SetPreferredWidth (50);
	-- UI.CreateNumberInputField (horzLastTurnCanProposeeNAP).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_DeclareWar or 0).SetPreferredWidth (50);
	-- UI.CreateNumberInputField (horzLastTurnCanProposeTeam).SetInteractable (allow).SetValue (Mod.Settings.LastTurnPermitted_DeclareWar or 0).SetPreferredWidth (50);

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ('- - Card Settings - -').SetColor ("#FFFF00");
	UI.CreateLabel (UIcontainer).SetText ("Indicates whether cards can be played on:\n(A) Teammates/Allies\n(B) players you're at War with\n(C) players you're at peace with");

	local horzCards = UI.CreateHorizontalLayoutGroup (UIcontainer);
	local vertCardName = UI.CreateVerticalLayoutGroup (horzCards);
	local vertAllies = UI.CreateVerticalLayoutGroup (horzCards);
	local vertWar = UI.CreateVerticalLayoutGroup (horzCards);
	local vertPeace = UI.CreateVerticalLayoutGroup (horzCards);

	UI.CreateLabel (vertCardName).SetText ("CARD").SetColor ("#00AAFF").SetPreferredWidth (100);
	UI.CreateLabel (vertAllies).SetText ("ON ALLIES").SetColor ("#00AAFF").SetPreferredWidth (100);
	UI.CreateLabel (vertWar).SetText ("AT WAR").SetColor ("#00AAFF").SetPreferredWidth (100);
	UI.CreateLabel (vertPeace).SetText ("AT PEACE").SetColor ("#00AAFF").SetPreferredWidth (100);

	UI.CreateLabel (vertCardName).SetText ("Sanction").SetPreferredHeight (30);
	inputSanctionCardRequireAlly = UI.CreateCheckBox (vertAllies).SetInteractable (allow).SetIsChecked (Mod.Settings.SanctionCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	inputSanctionCardRequireWar = UI.CreateCheckBox (vertWar).SetInteractable (allow).SetIsChecked (Mod.Settings.SanctionCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	inputSanctionCardRequirePeace = UI.CreateCheckBox (vertPeace).SetInteractable (allow).SetIsChecked (Mod.Settings.SanctionCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	UI.CreateLabel (vertCardName).SetText ("Bomb").SetPreferredHeight (30);
	inputBombCardRequireAlly = UI.CreateCheckBox (vertAllies).SetInteractable (allow).SetIsChecked (Mod.Settings.BombCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	inputBombCardRequireWar = UI.CreateCheckBox (vertWar).SetInteractable (allow).SetIsChecked (Mod.Settings.BombCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	inputBombCardRequirePeace = UI.CreateCheckBox (vertPeace).SetInteractable (allow).SetIsChecked (Mod.Settings.BombCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	UI.CreateLabel (vertCardName).SetText ("Gift").SetPreferredHeight (30);
	inputGiftCardRequireAlly = UI.CreateCheckBox (vertAllies).SetInteractable (allow).SetIsChecked (Mod.Settings.GiftCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	inputGiftCardRequireWar = UI.CreateCheckBox (vertWar).SetInteractable (allow).SetIsChecked (Mod.Settings.GiftCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	inputGiftCardRequirePeace = UI.CreateCheckBox (vertPeace).SetInteractable (allow).SetIsChecked (Mod.Settings.GiftCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	UI.CreateLabel (vertCardName).SetText ("Spy").SetPreferredHeight (30);
	inputSpyCardRequireAlly = UI.CreateCheckBox (vertAllies).SetInteractable (allow).SetIsChecked (Mod.Settings.SpyCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	inputSpyCardRequireWar = UI.CreateCheckBox (vertWar).SetInteractable (allow).SetIsChecked (Mod.Settings.SpyCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	inputSpyCardRequirePeace = UI.CreateCheckBox (vertPeace).SetInteractable (allow).SetIsChecked (Mod.Settings.SpyCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	-- UI.CreateLabel (UIcontainer).SetText('- - AI Settings - -').SetColor ("#FFFF00");
	-- local horzAIoptions = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- UI.CreateLabel (horzAIoptions).SetText('AIs can declare on:');
	-- AIDeclarationcheckbox = UI.CreateCheckBox (horzAIoptions).SetText ('Players').SetIsChecked (Mod.Settings.AllowAIDeclaration);
	-- UI.CreateLabel (horzAIoptions).SetText('  ');
	-- AIsDeclareAIsinitcheckbox = UI.CreateCheckBox (horzAIoptions).SetText ('Other AIs').SetIsChecked (Mod.Settings.AIsDeclareAIs);

	-- UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	-- UI.CreateLabel (UIcontainer).SetText ('- - War/Peace Start Settings - -').SetColor ("#FFFF00");
	-- UI.CreateLabel (UIcontainer).SetText ("When the game starts, players will start:");
	-- local horzWarStartState = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- local grouphorzWarStartState = UI.CreateRadioButtonGroup (horzWarStartState);
	-- Mod.Settings.WarStateState = Mod.Settings.WarStateState ~= nil and Mod.Settings.WarStateState or Mod.Settings.WarStateState == nil and "ATWAR"; --default to "ATWAR", options are "ATWAR" or "ATPEACE"
	-- WarStartState_AtWar = UI.CreateRadioButton (horzWarStartState).SetGroup (grouphorzWarStartState).SetText ("AT WAR with one another").SetIsChecked (Mod.Settings.WarStartState == "ATWAR");
	-- WarStartState_AtPeace = UI.CreateRadioButton (horzWarStartState).SetGroup (grouphorzWarStartState).SetText ("AT PEACE with one another").SetIsChecked (Mod.Settings.WarStartState == "ATPEACE");
	-- -- PhantomFog_Normal = UI.CreateRadioButton(horzPhantomFogLevel).SetGroup(groupPhantomFogLevel).SetText('Normal Fog').SetIsChecked (Mod.Settings.PhantomFogLevel == WL.StandingFogLevel.Fogged);
	-- UI.CreateLabel (UIcontainer).SetText("• AT WAR - players can attack each other as soon as the game starts");
	-- UI.CreateLabel (UIcontainer).SetText("• AT PEACE - players can't attack each other when the game starts, need to declare on players they wish to attack");

	-- UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	-- UI.CreateLabel (UIcontainer).SetText ('- - Card Settings - -').SetColor ("#FFFF00");
	-- UI.CreateLabel (UIcontainer).SetText ("Indicates whether cards can be played on:\n(A) Teammates/Allies\n(B) players you're at War with\n(C) players you're at peace with");

	-- local horzCards = UI.CreateHorizontalLayoutGroup (UIcontainer);
	-- local vertCardName = UI.CreateVerticalLayoutGroup (horzCards);
	-- local vertAllies = UI.CreateVerticalLayoutGroup (horzCards);
	-- local vertWar = UI.CreateVerticalLayoutGroup (horzCards);
	-- local vertPeace = UI.CreateVerticalLayoutGroup (horzCards);

	-- UI.CreateLabel (vertCardName).SetText ("CARD").SetColor ("#00AAFF").SetPreferredWidth (100);
	-- UI.CreateLabel (vertAllies).SetText ("ON ALLIES").SetColor ("#00AAFF").SetPreferredWidth (100);
	-- UI.CreateLabel (vertWar).SetText ("AT WAR").SetColor ("#00AAFF").SetPreferredWidth (100);
	-- UI.CreateLabel (vertPeace).SetText ("AT PEACE").SetColor ("#00AAFF").SetPreferredWidth (100);

	-- UI.CreateLabel (vertCardName).SetText ("Sanction").SetPreferredHeight (30);
	-- inputSanctionCardRequireAlly = UI.CreateCheckBox (vertAllies).SetIsChecked (Mod.Settings.SanctionCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	-- inputSanctionCardRequireWar = UI.CreateCheckBox (vertWar).SetIsChecked (Mod.Settings.SanctionCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	-- inputSanctionCardRequirePeace = UI.CreateCheckBox (vertPeace).SetIsChecked (Mod.Settings.SanctionCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	-- UI.CreateLabel (vertCardName).SetText ("Bomb").SetPreferredHeight (30);
	-- inputBombCardRequireAlly = UI.CreateCheckBox (vertAllies).SetIsChecked (Mod.Settings.BombCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	-- inputBombCardRequireWar = UI.CreateCheckBox (vertWar).SetIsChecked (Mod.Settings.BombCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	-- inputBombCardRequirePeace = UI.CreateCheckBox (vertPeace).SetIsChecked (Mod.Settings.BombCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	-- UI.CreateLabel (vertCardName).SetText ("Gift").SetPreferredHeight (30);
	-- inputGiftCardRequireAlly = UI.CreateCheckBox (vertAllies).SetIsChecked (Mod.Settings.GiftCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	-- inputGiftCardRequireWar = UI.CreateCheckBox (vertWar).SetIsChecked (Mod.Settings.GiftCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	-- inputGiftCardRequirePeace = UI.CreateCheckBox (vertPeace).SetIsChecked (Mod.Settings.GiftCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	-- UI.CreateLabel (vertCardName).SetText ("Spy").SetPreferredHeight (30);
	-- inputSpyCardRequireAlly = UI.CreateCheckBox (vertAllies).SetIsChecked (Mod.Settings.SpyCardRequireAlly or false).SetText ("").SetPreferredHeight (30);
	-- inputSpyCardRequireWar = UI.CreateCheckBox (vertWar).SetIsChecked (Mod.Settings.SpyCardRequireWar or false).SetText ("").SetPreferredHeight (30);
	-- inputSpyCardRequirePeace = UI.CreateCheckBox (vertPeace).SetIsChecked (Mod.Settings.SpyCardRequirePeace or false).SetText ("").SetPreferredHeight (30);

	UI.CreateLabel (UI.CreateHorizontalLayoutGroup (UIcontainer)).SetText (' ');
	UI.CreateLabel (UIcontainer).SetText ('- - Role Playing (RP) Settings - -').SetColor ("#FFFF00");
	UI.CreateLabel (UIcontainer).SetText ("Enables players to specify a different name than their War.App player name for themselves for this game, assign a team name, indicate vassals and home territory/bonuses they rule over");
	inputEnableRP = UI.CreateCheckBox (UIcontainer).SetInteractable (false).SetIsChecked (Mod.Settings.EnableRP or true).SetText ("Enable Role Playing (RP) settings");
end
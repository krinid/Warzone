--SimpleConfig options
-- 1 = create 1x Worker SU @ game start time; used in "Cites FTW"
-- 2 = create 1x Recruiter SU @ game start time (not used currently; actually not implemented currently)
-- 100 = Bomber's Paradise - create bunch of SUs @ game start time: 1x each of Super Worker, Super Recruiter, Super Tank, Super Phantom (each has 100 Health)
-- 101 = Special Disaster Battle - create 1 Recruiter at start of T1~T5 on a random territory
-- 1001 = create bunch of SUs @ game start time: AI1 (player ID 1) gets 1x Behemoth (200 Health), all other players (player IDs 2 and higher) get 2x Tank, 1 Behemoth (265 Health); used for SP testing

function Client_PresentSettingsUI (rootParent)
	local intGameStyle = Mod.Settings.SimpleConfig or 1; --default to game style 1 if not configured; in future other config styles beyond 'simple config' may be added but currently that's all there is

	--show a message to players indicating what the mod does (how it 'helps')
	UI.CreateLabel (rootParent).SetText ("Running in Simple Config mode, variant " ..tostring (intGameStyle) .. tostring (Mod.Settings.SimpleConfig == nil and " (default from nil)" or ""));
	if (tonumber (intGameStyle) == 1) then
		UI.CreateLabel (rootParent).SetText("\nWhen game starts, each player will receive the following Special Units on a random territory:\n• 1x Worker");
	elseif (tonumber (intGameStyle) == 2) then
		UI.CreateLabel (rootParent).SetText("\nWhen game starts, each player will receive the following Special Units on a random territory:\n• 1x Recruiter");
	elseif (tonumber (intGameStyle) == 100) then
		UI.CreateLabel (rootParent).SetText("\nWhen game starts, each player will receive the following Special Units on a random territory:\n• 1x Super Recruiter\n• 1x Super Worker\n• 1x Super Tank\n• 1x Super Phantom");
	elseif (tonumber (intGameStyle) == 101) then
		UI.CreateLabel (rootParent).SetText("\nAt start of T1~T5, each player will receive the following Special Units on a random territory:\n• 1x Recruiter");
	end
end
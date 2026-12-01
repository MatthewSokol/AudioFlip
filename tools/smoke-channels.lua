-- Every sound channel (volume and on/off) is saved per output and comes back when you flip to it.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex = "1"
-- An older build saved a number per output: its master volume.
AudioFlipDB = { volumes = { [DEVICES[3]] = 0.4 }, setupDone = true }
local ns = LOGIN()
EXPECT("five channels", #ns.CHANNELS == 5 and ns.Channel("Dialog").cvar == "Sound_DialogVolume")
EXPECT("old saved number read as master", ns.Saved(DEVICES[3]).master == 0.4)

-- Speakers: music low, dialog loud, ambience off.
ns.SetVolume(0.2, "music"); ns.SetVolume(0.9, "dialog"); ns.SetOn("ambience", false)
EXPECT("music cvar set", CVARS.Sound_MusicVolume == "0.2", CVARS.Sound_MusicVolume)
EXPECT("ambience switched off", CVARS.Sound_EnableAmbience == "0")
EXPECT("speakers saved music", ns.Saved(DEVICES[2]).music == 0.2)

-- Flip to headphones: master 40% from the old save; music, dialog and ambience stay as they were.
ns.SwitchTo(2)
EXPECT("headphones master from the old save", CVARS.Sound_MasterVolume == "0.4", CVARS.Sound_MasterVolume)
EXPECT("headphones never saved music: unchanged", CVARS.Sound_MusicVolume == "0.2")
-- Headphones: music up, ambience on.
ns.SetVolume(0.8, "music"); ns.SetOn("ambience", true)

-- Back to speakers: their whole mix returns.
ns.SwitchTo(1)
EXPECT("speakers music back", CVARS.Sound_MusicVolume == "0.2", CVARS.Sound_MusicVolume)
EXPECT("speakers dialog back", CVARS.Sound_DialogVolume == "0.9", CVARS.Sound_DialogVolume)
EXPECT("speakers ambience off again", CVARS.Sound_EnableAmbience == "0")
EXPECT("speakers master back", CVARS.Sound_MasterVolume == "1", CVARS.Sound_MasterVolume)
ns.SwitchTo(2)
EXPECT("headphones music back", CVARS.Sound_MusicVolume == "0.8")
EXPECT("headphones ambience on again", CVARS.Sound_EnableAmbience == "1")

-- The mixer: one row per channel; a slider and a box change and save that channel.
ns.ToggleVolume()
EXPECT("mixer open", AudioFlipVolume:IsShown() and #ns.mixerRows == 5)
EXPECT("music slider shows 80", AudioFlipSlidermusic:GetValue() == 80, AudioFlipSlidermusic:GetValue())
AudioFlipSliderdialog:SetValue(50)
EXPECT("dialog slider sets and saves", CVARS.Sound_DialogVolume == "0.5" and ns.Saved(DEVICES[3]).dialog == 0.5)
AudioFlipOnsfx:SetChecked(false)
CALL("untick effects", AudioFlipOnsfx:GetScript("OnClick"), AudioFlipOnsfx)
EXPECT("effects off and saved", CVARS.Sound_EnableSFX == "0" and ns.Saved(DEVICES[3]).off.sfx == true)
EXPECT("box follows", AudioFlipOnsfx:GetChecked() == false)
CALL("wheel on music", AudioFlipSlidermusic:GetScript("OnMouseWheel"), AudioFlipSlidermusic, -1)
EXPECT("wheel moves music 5%", CVARS.Sound_MusicVolume == "0.75", CVARS.Sound_MusicVolume)

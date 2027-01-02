-- The output in use is found by name: when Windows changes its default output, the game's list reorders (0 System
-- Default, 1 Windows' default, then the rest), but the saved number stays, so it now points at another output.
local SPK, PHONES, STEAM = "Speakers (Test Audio)", "Headphones (Test USB)", "Speakers (Test Virtual)"
DEVICES = { "System Default", SPK, PHONES, STEAM }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_OutputDriverName = "2", PHONES
local ns = LOGIN()
ns.SetFavorite(SPK, true); ns.SetFavorite(PHONES, true)
CVARS.Sound_MasterVolume = "0.07"
EXPECT("in use: headphones", ns.CurrentName() == PHONES and ns.CurrentIndex() == 2)

-- Windows' default becomes the virtual speakers: the list reorders, the number 2 now means the real speakers.
DEVICES = { "System Default", STEAM, SPK, PHONES }
EXPECT("still headphones, by name", ns.CurrentName() == PHONES and ns.CurrentIndex() == 3, ns.CurrentName())
local restarts = RESTARTS
ns.Flip()
EXPECT("flip goes to the speakers", CVARS.Sound_OutputDriverIndex == "2" and RESTARTS == restarts + 1)
EXPECT("the game is told the name too", CVARS.Sound_OutputDriverName == SPK, CVARS.Sound_OutputDriverName)
EXPECT("headphones' volumes saved under the headphones", AudioFlipDB.volumes[PHONES].master == 0.07)
EXPECT("speakers' volumes not overwritten", AudioFlipDB.volumes[SPK] == nil or AudioFlipDB.volumes[SPK].master ~= 0.07)

-- The wanted output has the number already set (the list moved under it): still switches, by the name.
CVARS.Sound_OutputDriverIndex, CVARS.Sound_OutputDriverName = "2", PHONES
DEVICES = { "System Default", STEAM, PHONES, SPK }
EXPECT("in use: headphones at 2", ns.CurrentIndex() == 2)
DEVICES = { "System Default", STEAM, SPK, PHONES }
restarts = RESTARTS
EXPECT("switch to the speakers at the number already set", ns.SwitchTo(2) and RESTARTS == restarts + 1)
EXPECT("now the speakers", ns.CurrentName() == SPK)

-- The game's Options pick another output and write only the number: the old name doesn't win.
CVARS.Sound_OutputDriverIndex = "1"
EXPECT("Options changed the number only: the number", ns.CurrentName() == STEAM, ns.CurrentName())
CVARS.Sound_OutputDriverIndex = "2"

-- A client without the name setting: the name Audio Flip wrote last counts while the number is still the one it wrote.
CVARS.Sound_OutputDriverName = nil
ns.SwitchTo(3)
DEVICES = { "System Default", PHONES, STEAM, SPK }
EXPECT("no name setting: the name we wrote", ns.CurrentName() == PHONES and ns.CurrentIndex() == 1, ns.CurrentName())
CVARS.Sound_OutputDriverIndex = "2" -- changed elsewhere (the game's own menu): the number counts
EXPECT("number changed elsewhere: the number", ns.CurrentName() == STEAM)

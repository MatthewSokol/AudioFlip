-- Switching devices, per-device volume and flipping between favorites.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)", "Monitor (Test HDMI)" }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_MasterVolume = "1", "1"
local ns = LOGIN()
local SPK, PHONES, HDMI = DEVICES[2], DEVICES[3], DEVICES[4]

EXPECT("four devices listed", #ns.Devices() == 4)
EXPECT("current device by name", ns.CurrentName() == SPK, ns.CurrentName())

ns.SetVolume(0.8)
EXPECT("volume set", CVARS.Sound_MasterVolume == "0.8", CVARS.Sound_MasterVolume)
EXPECT("volume saved for the device in use", AudioFlipDB.volumes[SPK].master == 0.8)
ns.SetVolume(1.7)
EXPECT("volume clamped to 100%", ns.GetVolume() == 1)
ns.SetVolume(0.8)

ns.SwitchTo(2)
EXPECT("switched driver", CVARS.Sound_OutputDriverIndex == "2")
EXPECT("sound system restarted", RESTARTS == 1, RESTARTS)
EXPECT("unknown device keeps the volume", ns.GetVolume() == 0.8)
ns.SetVolume(0.4)
ns.SwitchTo(1)
EXPECT("speakers come back at 80%", ns.GetVolume() == 0.8, ns.GetVolume())
CVARS.Sound_MasterVolume = "0.7" -- changed with the game's own slider
ns.SwitchTo(2)
EXPECT("headphones come back at 40%", ns.GetVolume() == 0.4, ns.GetVolume())
EXPECT("game slider change kept for speakers", AudioFlipDB.volumes[SPK].master == 0.7, AudioFlipDB.volumes[SPK].master)
EXPECT("switching to the device in use does nothing", ns.SwitchTo(2) and RESTARTS == 3, RESTARTS)
EXPECT("no such device", ns.SwitchTo(9) == false)

-- No favorites yet: flip steps through every device, and hints once.
local before = #CHAT
ns.Flip()
EXPECT("no favorites: next device", ns.CurrentIndex() == 3)
ns.Flip()
EXPECT("no favorites: wraps around", ns.CurrentIndex() == 0)
local hints = 0
for i = before + 1, #CHAT do if CHAT[i]:find("give two") then hints = hints + 1 end end
EXPECT("hint shown once", hints == 1, hints)

-- Favorites: speakers and headphones, by name.
ns.SetFavorite(SPK, true); ns.SetFavorite(PHONES, true)
ns.Flip()
EXPECT("not on a favorite: goes to the first", ns.CurrentName() == SPK, ns.CurrentName())
ns.Flip()
EXPECT("flips to headphones", ns.CurrentName() == PHONES)
ns.Flip()
EXPECT("flips back to speakers", ns.CurrentName() == SPK)

-- A device unplugged: indexes shift, names still match.
DEVICES = { "System Default", PHONES, HDMI, SPK }
CVARS.Sound_OutputDriverIndex = "3"
ns.Flip()
EXPECT("found headphones at their new index", ns.CurrentName() == PHONES and ns.CurrentIndex() == 1)
DEVICES = { "System Default", PHONES }
ns.Flip()
EXPECT("one favorite plugged in: steps through all", ns.CurrentIndex() == 0)

ns.SetFavorite(SPK, false)
EXPECT("unfavorite", not ns.IsFavorite(SPK) and ns.IsFavorite(PHONES))
ns.SetFavorite(PHONES, true)
EXPECT("ticking twice keeps one entry", #AudioFlipDB.favorites == 1)
EXPECT("percent text", ns.Percent(0.355) == "36%", ns.Percent(0.355))

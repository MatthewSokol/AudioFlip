-- Test builds saved six plain colors; the icon set keeps each output in the rotation on the nearest icon.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)", "Monitor (Test HDMI)" }
AudioFlipDB = { favorites = { DEVICES[2], DEVICES[3], DEVICES[4] },
  colors = { [DEVICES[2]] = "green", [DEVICES[3]] = "pink", [DEVICES[4]] = "teal", [DEVICES[1]] = "red" },
  volumes = {}, setupDone = true }
local ns = LOGIN()
EXPECT("green became emerald", AudioFlipDB.colors[DEVICES[2]] == "emerald", AudioFlipDB.colors[DEVICES[2]])
EXPECT("unknown color got a free icon", AudioFlipDB.colors[DEVICES[3]] == "blue", AudioFlipDB.colors[DEVICES[3]])
EXPECT("teal kept", AudioFlipDB.colors[DEVICES[4]] == "teal")
EXPECT("a color without the rotation is dropped", AudioFlipDB.colors[DEVICES[1]] == nil)
EXPECT("rotation kept", #AudioFlipDB.favorites == 3)
EXPECT("ten icons", #ns.COLORS == 10)

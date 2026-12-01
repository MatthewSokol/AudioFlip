-- Test builds saved icons of other sets; each output stays in the rotation on a free icon of this set.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)", "Monitor (Test HDMI)" }
AudioFlipDB = { favorites = { DEVICES[2], DEVICES[3], DEVICES[4] },
  colors = { [DEVICES[2]] = "green", [DEVICES[3]] = "teal", [DEVICES[4]] = "gold-speaker", [DEVICES[1]] = "red" },
  volumes = {}, setupDone = true }
local ns = LOGIN()
EXPECT("current icon kept", AudioFlipDB.colors[DEVICES[4]] == "gold-speaker")
EXPECT("old icons got free ones", AudioFlipDB.colors[DEVICES[2]] == "silver-speaker" and AudioFlipDB.colors[DEVICES[3]] == "silver-headphones",
  tostring(AudioFlipDB.colors[DEVICES[2]]) .. " " .. tostring(AudioFlipDB.colors[DEVICES[3]]))
EXPECT("an icon without the rotation is dropped", AudioFlipDB.colors[DEVICES[1]] == nil)
EXPECT("rotation kept", #AudioFlipDB.favorites == 3)
EXPECT("ten icons", #ns.COLORS == 10 and ns.COLORS[1].key == "silver-speaker" and ns.COLORS[10].label == "Red headphones")

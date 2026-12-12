-- The demo guard (Devices.lua): while the demo runs, the game's own sound source refuses every change, whatever
-- calls it, and the saved settings in use are the demo's in-memory copy.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_MasterVolume = "1", "0.5"
local ns = LOGIN()
AudioFlipDB.setupDone = true

local function Snapshot() local t = {}; for k, v in pairs(CVARS) do t[k] = v end; return t end
local function Same(a, b) for k, v in pairs(a) do if b[k] ~= v then return false, k end end return true end

-- The guard on its own: the game's source while ns.demo is set.
ns.demo = true
local before, restarts = Snapshot(), RESTARTS
EXPECT("guard: Set refused", ns.gameSource.Set("Sound_MasterVolume", 0.1) == false)
EXPECT("guard: Restart refused", ns.gameSource.Restart() == false)
CALL("SetVolume", ns.SetVolume, 0.2)
CALL("SetOn", ns.SetOn, "music", false)
CALL("SwitchTo", ns.SwitchTo, 2)
CALL("Flip", ns.Flip)
CALL("binding volume up", AudioFlip_VolumeUp)
SAY("volume dialog off"); SAY("use 3")
local same, key = Same(before, CVARS)
EXPECT("guard: no CVar changed", same, key)
EXPECT("guard: sound system never restarted", RESTARTS == restarts)
local said = SAY("up")
local refused = false
for _, l in ipairs(said) do if l:find("Not in demo mode", 1, true) then refused = true end end
EXPECT("guard: says why", refused)

-- The settings in use while the demo runs are its copy: writing them leaves AudioFlipDB alone.
ns.demoDB = { volumes = {}, favorites = {}, colors = {}, chatLog = "basic" }
EXPECT("demo: settings are the copy", ns.DB() == ns.demoDB)
SAY("log verbose")
EXPECT("demo: log level goes to the copy", ns.demoDB.chatLog == "verbose" and AudioFlipDB.chatLog == nil, AudioFlipDB.chatLog)
ns.demo, ns.demoDB = nil, nil

-- After the demo: changes work again.
SAY("volume 40")
EXPECT("after: volume works", CVARS.Sound_MasterVolume == "0.4", CVARS.Sound_MasterVolume)
SAY("use 3")
EXPECT("after: switching works", CVARS.Sound_OutputDriverIndex == "2")

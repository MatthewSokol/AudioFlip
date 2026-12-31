-- LagLens context (LagLens.lua): a real sound restart is counted, marked and timed; the tour's pretend restarts
-- and refused ones are not; the state table is small, plain and reading it changes nothing; without LagLens
-- nothing breaks.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex = "1"

-- A pretend LagLens that records what Audio Flip tells it.
local counts, marks, provided, times = {}, {}, {}, {}
LagLens = {
  Count = function(addon, key, n) counts[#counts + 1] = { addon, key, n } end,
  Mark = function(addon, text) marks[#marks + 1] = { addon, text } end,
  Provide = function(addon, fn) provided[addon] = fn end,
  Time = function(addon, ms) times[#times + 1] = { addon, ms } end,
}
local ns = LOGIN()
AudioFlipDB.setupDone = true

EXPECT("provider registered for AudioFlip", type(provided.AudioFlip) == "function")
local s0 = provided.AudioFlip("api")
EXPECT("state: outputs", s0.outputs == 3, s0.outputs)
EXPECT("state: no restarts yet", s0.soundRestarts == 0 and s0.lastRestartMs == nil)
EXPECT("state: demo off", s0.demo == false)

local restarts = RESTARTS
CALL("SwitchTo", ns.SwitchTo, 2)
EXPECT("switch restarted the sound", RESTARTS == restarts + 1)
EXPECT("one count: soundRestart", #counts == 1 and counts[1][1] == "AudioFlip" and counts[1][2] == "soundRestart"
  and counts[1][3] == 1)
EXPECT("one mark", #marks == 1 and marks[1][1] == "AudioFlip" and marks[1][2]:find("restarted", 1, true))
local s0b = provided.AudioFlip("snapshot")
EXPECT("not timed until the next frame", s0b.soundRestarts == 1 and s0b.lastRestartMs == nil)
RUN_TIMERS()
EXPECT("next frame: a mark with the length", #marks == 2 and marks[2][2]:find("^sound restart: %d+%.%d%d s$"), marks[2] and marks[2][2])
EXPECT("no Time sent (LagLens would book it to the wrong frame)", #times == 0)
local s1 = provided.AudioFlip("snapshot")
EXPECT("state: one restart, timed", s1.soundRestarts == 1 and type(s1.lastRestartMs) == "number" and s1.lastRestartMs >= 0)
EXPECT("state: age is a number", type(s1.lastRestartAgeSec) == "number")
local s2 = provided.AudioFlip("api")
EXPECT("reading changes nothing", s2.soundRestarts == 1 and s2.lastRestartMs == s1.lastRestartMs)

-- Small and plain: numbers, booleans and short strings only, at most 20 keys.
local n, plain = 0, true
for k, v in pairs(s2) do
  n = n + 1
  local t = type(v)
  if type(k) ~= "string" or not (t == "number" or t == "boolean" or (t == "string" and #v <= 40)) then plain = false end
end
EXPECT("state: plain and small", plain and n <= 20, n)

-- The demo guard refuses the restart: nothing counted.
ns.demo = true
EXPECT("refused restart", ns.gameSource.Restart() == false)
ns.demo = nil
EXPECT("refused restart not counted", #counts == 1 and #marks == 2 and provided.AudioFlip("api").soundRestarts == 1)

-- Without LagLens: a switch still works, and the state still reads.
LagLens = nil
restarts = RESTARTS
CALL("SwitchTo without LagLens", ns.SwitchTo, 1)
RUN_TIMERS()
EXPECT("switch without LagLens", RESTARTS == restarts + 1 and ns.LagLensState().soundRestarts == 2)
EXPECT("nothing more sent", #counts == 1 and #marks == 2 and #times == 0)

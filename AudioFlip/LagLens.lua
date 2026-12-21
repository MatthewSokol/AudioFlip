-- Context for LagLens (the lag snapshot recorder; optional, see its API.md): a flip restarts the game's sound
-- system, which can stall the game for a moment, so each restart is counted, marked and timed, and LagLens's
-- snapshots can read how many outputs and rotation entries there are. Every call is guarded: without LagLens (or
-- with an older one) nothing here does anything but keep the numbers.
local _, ns = ...
local ADDON = "AudioFlip"
local clock = GetTimePreciseSec

local restarts, lastMs, lastAt = 0, nil, nil

-- Wrap the game's own sound restart (Devices.lua): ns.src is this same table unless the tour has swapped it, so
-- the tour's pretend restarts are never counted.
local restart = ns.gameSource.Restart
ns.gameSource.Restart = function()
    local t0 = clock and clock()
    local ok = restart()
    if ok then
        restarts = restarts + 1
        if t0 then lastMs, lastAt = (clock() - t0) * 1000, clock() end
        local LL = LagLens
        -- The stall belongs to Audio Flip, but the profiler charges it to the bar addon whose button ran it (or to
        -- none, from a menu or the chat box), so it is reported as Audio Flip's own time. LagLens 0.2.0 has no Time.
        if t0 and LL and LL.Time then LL.Time(ADDON, lastMs) end
        if LL and LL.Count then LL.Count(ADDON, "soundRestart", 1) end
        if LL and LL.Mark then LL.Mark(ADDON, "sound system restarted (output switch)") end
    end
    return ok
end

-- State for each snapshot and /laglens api: reading it changes nothing, and it scans nothing.
local function State()
    local db = AudioFlipDB
    return {
        outputs = ns.gameSource.NumDrivers(),
        rotation = db and db.favorites and #db.favorites or 0,
        demo = ns.demo and true or false,
        soundRestarts = restarts,
        lastRestartMs = lastMs and math.floor(lastMs + 0.5) or nil,
        lastRestartAgeSec = lastAt and math.floor(clock() - lastAt) or nil,
    }
end
if LagLens and LagLens.Provide then LagLens.Provide(ADDON, State) end
ns.LagLensState = State -- for tools/smoke-laglens.lua

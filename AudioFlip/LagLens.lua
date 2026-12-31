-- Context for LagLens (the lag snapshot recorder; optional, see its API.md): a flip restarts the game's sound
-- system, which can stall the game for a moment, so each restart is counted and marked, with how long the game
-- took (read in the next frame), and LagLens's snapshots can read how many outputs and rotation entries there are. Every call is guarded: without LagLens (or
-- with an older one) nothing here does anything but keep the numbers.
local _, ns = ...
local ADDON = "AudioFlip"
local clock = GetTimePreciseSec

local restarts, lastMs, lastAt = 0, nil, nil

-- Wrap the game's own sound restart (Devices.lua): ns.src is this same table unless the tour has swapped it, so
-- the tour's pretend restarts are never counted. The call itself returns at once: the game restarts its sound after
-- it, before the next frame. So the clock is read again in the next frame, and that length (the stall a player
-- feels) goes into its own mark and the state. It isn't sent as LagLens.Time: LagLens books Time to the frame it
-- arrives in, which by then is the frame after the stall.
local restart = ns.gameSource.Restart
ns.gameSource.Restart = function()
    local t0 = clock and clock()
    local ok = restart()
    if ok then
        restarts = restarts + 1
        local LL = LagLens
        if LL and LL.Count then LL.Count(ADDON, "soundRestart", 1) end
        if LL and LL.Mark then LL.Mark(ADDON, "sound system restarted (output switch)") end
        if t0 and C_Timer then
            C_Timer.After(0, function()
                local now = clock()
                lastMs, lastAt = (now - t0) * 1000, now
                local L = LagLens
                if L and L.Mark then L.Mark(ADDON, ("sound restart: %.2f s"):format(lastMs / 1000)) end
            end)
        end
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

-- Sound output devices: switching, favorites and each device's own channel volumes.
-- Devices are remembered by name: the game's driver index shifts when a device is plugged in or out.
local _, ns = ...

local DRIVER = "Sound_OutputDriverIndex"
local DRIVER_NAME = "Sound_OutputDriverName" -- the name the game keeps next to the number (not on every client)
local wrote = {} -- the number and name Audio Flip set last, for a client without DRIVER_NAME

-- Everything Audio Flip reads from or does to the game's sound goes through ns.src: the game's own (below), or the
-- demo tour's pretend outputs (Demo.lua), which it swaps in so the tour never changes your real sound.
-- The guard: while the demo runs, the game's source refuses every change, whatever calls it.
local function Refused()
    if ns.demo then ns.Print("Not in demo mode: your real sound settings stay as they are."); return true end
end
ns.gameSource = {
    NumDrivers = function() return Sound_GameSystem_GetNumOutputDrivers() or 0 end,
    DriverName = function(i) return Sound_GameSystem_GetOutputDriverNameByIndex(i) end,
    Get = function(cvar) return GetCVar(cvar) end,
    Set = function(cvar, v) if Refused() then return false end SetCVar(cvar, v); return true end,
    Restart = function() if Refused() then return false end Sound_GameSystem_RestartSoundSystem(); return true end,
}
ns.src = ns.gameSource
function ns.DriverName(i) return ns.src.DriverName(i) end

ns.onChange = {} -- functions to run after the device or volume changes (the bar button, open windows)
function ns.Changed() for _, fn in ipairs(ns.onChange) do fn() end end

-- Every output device the game offers: { { index = 0, name = "System Default" }, ... }
function ns.Devices()
    local list = {}
    for i = 0, ns.src.NumDrivers() - 1 do
        list[#list + 1] = { index = i, name = ns.DriverName(i) or ("Device " .. i) }
    end
    return list
end
-- The output in use, by name: the number alone goes stale when Windows changes its default output (the game lists
-- 0 System Default, 1 Windows' default, then the rest, and keeps the saved number). The number counts only when no
-- name is known or that name isn't in the list.
function ns.CurrentIndex()
    local n = tonumber(ns.src.Get(DRIVER)) or 0
    local name = ns.src.Get(DRIVER_NAME)
    if (name == nil or name == "") and wrote.index == n then name = wrote.name end
    -- The number moved but the name is still the one Audio Flip wrote: something else (the game's Options) picked
    -- an output and left the name behind, so the number counts. A reordered list never moves the number.
    if wrote.index and wrote.index ~= n and name == wrote.name then name = nil end
    return name and name ~= "" and ns.IndexOf(name) or n
end
function ns.CurrentName() return ns.DriverName(ns.CurrentIndex()) or "?" end
function ns.IndexOf(name)
    for _, d in ipairs(ns.Devices()) do if d.name == name then return d.index end end
end

-- The game's sound channels, each with a volume (0..1) and an on/off switch. Each device keeps its own.
ns.CHANNELS = {
    { key = "master",   label = "Master",   cvar = "Sound_MasterVolume",   enable = "Sound_EnableAllSound" },
    { key = "sfx",      label = "Effects",  cvar = "Sound_SFXVolume",      enable = "Sound_EnableSFX" },
    { key = "music",    label = "Music",    cvar = "Sound_MusicVolume",    enable = "Sound_EnableMusic" },
    { key = "ambience", label = "Ambience", cvar = "Sound_AmbienceVolume", enable = "Sound_EnableAmbience" },
    { key = "dialog",   label = "Dialog",   cvar = "Sound_DialogVolume",   enable = "Sound_EnableDialog" },
}
local CH = {}
for _, c in ipairs(ns.CHANNELS) do CH[c.key] = c end
function ns.Channel(key) return CH[(key or ""):lower()] end

-- What a device has saved: { master = 0.5, music = 0.3, off = { music = true } }. Older builds saved a number:
-- the master volume.
function ns.Saved(name)
    local v = ns.DB().volumes[name]
    if type(v) == "number" then v = { master = v }; ns.DB().volumes[name] = v end
    return v
end
local function Mine()
    local name = ns.CurrentName()
    local s = ns.Saved(name)
    if not s then s = {}; ns.DB().volumes[name] = s end
    return s
end

-- A channel's volume, 0..1 (master by default).
function ns.GetVolume(key) return tonumber(ns.src.Get(CH[key or "master"].cvar)) or 1 end
local function Clamp(v) return math.floor(math.max(0, math.min(1, v)) * 100 + 0.5) / 100 end
-- Sets a channel's volume (master by default) and saves it for the device in use.
function ns.SetVolume(v, key)
    key = key or "master"
    v = Clamp(v)
    ns.src.Set(CH[key].cvar, v)
    Mine()[key] = v
    ns.Changed()
end
function ns.NudgeVolume(delta, key) ns.SetVolume(ns.GetVolume(key) + delta, key) end
function ns.Percent(v) return ("%d%%"):format(math.floor((v or ns.GetVolume()) * 100 + 0.5)) end
-- A channel on or off (the game's own switches); saved for the device in use.
function ns.IsOn(key) return ns.src.Get(CH[key].enable) ~= "0" end
function ns.SetOn(key, on)
    ns.src.Set(CH[key].enable, on and 1 or 0)
    local s = Mine()
    if not s.off then -- the first switch saved for this device: keep the others as they are now
        s.off = {}
        for _, c in ipairs(ns.CHANNELS) do if not ns.IsOn(c.key) then s.off[c.key] = true end end
    end
    s.off[key] = (not on) or nil
    ns.Changed()
end

-- Everything now in use is saved for the device we leave (whatever changed it: our sliders or the game's own),
-- and the new device's saved channels return; a channel it never saved stays as it is.
local function Capture(name)
    local s = ns.Saved(name) or {}
    s.off = {}
    for _, c in ipairs(ns.CHANNELS) do
        s[c.key] = ns.GetVolume(c.key)
        if not ns.IsOn(c.key) then s.off[c.key] = true end
    end
    ns.DB().volumes[name] = s
end
local function Apply(name)
    local s = ns.Saved(name)
    if not s then return end
    for _, c in ipairs(ns.CHANNELS) do
        if s[c.key] then ns.src.Set(c.cvar, s[c.key]) end
        if s.off then ns.src.Set(c.enable, s.off[c.key] and 0 or 1) end
    end
end

-- Switch to the device at a driver index, keeping each device's channels.
function ns.SwitchTo(index)
    local name = ns.DriverName(index)
    if not name then return false end
    if index == ns.CurrentIndex() then return true end
    Capture(ns.CurrentName())
    if ns.src.Get(DRIVER_NAME) ~= nil then ns.src.Set(DRIVER_NAME, name) end
    ns.src.Set(DRIVER, index)
    wrote.index, wrote.name = index, name
    ns.src.Restart()
    Apply(name)
    ns.Log("basic", ("sound now on %s at %s."):format(name, ns.Percent()))
    ns.Changed()
    return true
end

-- Favorites: the devices right-click flips between, in the order first marked. A favorite always has a color
-- (Colors.lua): marking one without a color gives it the first free one, and un-marking it frees its color.
function ns.IsFavorite(name)
    for _, n in ipairs(ns.DB().favorites) do if n == name then return true end end
    return false
end
function ns.SetFavorite(name, on)
    local db = ns.DB()
    if on then
        if not ns.IsFavorite(name) then db.favorites[#db.favorites + 1] = name end
        db.colors[name] = db.colors[name] or ns.FreeColor()
    else
        for i = #db.favorites, 1, -1 do if db.favorites[i] == name then table.remove(db.favorites, i) end end
        db.colors[name] = nil
    end
    ns.Changed()
end
-- The favorites plugged in right now, as driver indexes.
function ns.FavoriteIndexes()
    local list = {}
    for _, name in ipairs(ns.DB().favorites) do
        local i = ns.IndexOf(name)
        if i then list[#list + 1] = i end
    end
    return list
end

-- Right-click: the next favorite after the one in use (the first one if you're on another device). With fewer than
-- two favorites plugged in, it steps through every device instead, and says once how to pick favorites.
local hinted
function ns.Flip()
    local list = ns.FavoriteIndexes()
    if #list < 2 then
        list = {}
        for _, d in ipairs(ns.Devices()) do list[#list + 1] = d.index end
        if not hinted then
            hinted = true
            ns.Print("give two or more outputs an icon (Shift + right-click the bar button) to flip between just those.")
        end
    end
    if #list == 0 then return false end
    local cur, nextIndex = ns.CurrentIndex(), list[1]
    for pos, i in ipairs(list) do
        if i == cur then nextIndex = list[pos % #list + 1] end
    end
    return ns.SwitchTo(nextIndex)
end

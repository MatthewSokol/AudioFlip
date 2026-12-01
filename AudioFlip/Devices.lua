-- Sound output devices: switching, favorites and each device's own volume.
-- Devices are remembered by name: the game's driver index shifts when a device is plugged in or out.
local _, ns = ...

local VOLUME, DRIVER = "Sound_MasterVolume", "Sound_OutputDriverIndex"

ns.onChange = {} -- functions to run after the device or volume changes (the bar button, open windows)
function ns.Changed() for _, fn in ipairs(ns.onChange) do fn() end end

-- Every output device the game offers: { { index = 0, name = "System Default" }, ... }
function ns.Devices()
    local list = {}
    for i = 0, (Sound_GameSystem_GetNumOutputDrivers() or 0) - 1 do
        list[#list + 1] = { index = i, name = Sound_GameSystem_GetOutputDriverNameByIndex(i) or ("Device " .. i) }
    end
    return list
end
function ns.CurrentIndex() return tonumber(GetCVar(DRIVER)) or 0 end
function ns.CurrentName() return Sound_GameSystem_GetOutputDriverNameByIndex(ns.CurrentIndex()) or "?" end
function ns.IndexOf(name)
    for _, d in ipairs(ns.Devices()) do if d.name == name then return d.index end end
end

-- Master volume, 0..1.
function ns.GetVolume() return tonumber(GetCVar(VOLUME)) or 1 end
local function Clamp(v) return math.floor(math.max(0, math.min(1, v)) * 100 + 0.5) / 100 end
-- Sets the volume and saves it for the device in use.
function ns.SetVolume(v)
    v = Clamp(v)
    SetCVar(VOLUME, v)
    ns.DB().volumes[ns.CurrentName()] = v
    ns.Changed()
end
function ns.NudgeVolume(delta) ns.SetVolume(ns.GetVolume() + delta) end
function ns.Percent(v) return ("%d%%"):format(math.floor((v or ns.GetVolume()) * 100 + 0.5)) end

-- Switch to the device at a driver index, keeping each device's volume: the volume now in use is saved for the
-- device we leave (whatever changed it: our slider or the game's own), and the new device's saved volume returns.
function ns.SwitchTo(index)
    local name = Sound_GameSystem_GetOutputDriverNameByIndex(index)
    if not name then return false end
    if index == ns.CurrentIndex() then return true end
    local db = ns.DB()
    db.volumes[ns.CurrentName()] = ns.GetVolume()
    SetCVar(DRIVER, index)
    Sound_GameSystem_RestartSoundSystem()
    if db.volumes[name] then SetCVar(VOLUME, db.volumes[name]) end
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
            ns.Print("give two or more devices a color (Shift + right-click the bar button) to flip between just those.")
        end
    end
    if #list == 0 then return false end
    local cur, nextIndex = ns.CurrentIndex(), list[1]
    for pos, i in ipairs(list) do
        if i == cur then nextIndex = list[pos % #list + 1] end
    end
    return ns.SwitchTo(nextIndex)
end

-- Icons mark the rotation: give an output an icon and right-click flips to it; the bar shows that icon and the
-- output's name in the icon's color, so you can tell at a glance which output is on. Each icon belongs to one
-- output at a time. (In the code an icon is a "color" and an output in the rotation a "favorite".)
local _, ns = ...

local function Icon(key) return [[Interface\AddOns\AudioFlip\Media\Icon-]] .. key end
ns.COLORS = {
    { key = "teal",     label = "Teal",     r = 0.25, g = 0.90, b = 0.85 },
    { key = "blue",     label = "Blue",     r = 0.25, g = 0.65, b = 1.00 },
    { key = "emerald",  label = "Emerald",  r = 0.25, g = 0.85, b = 0.45 },
    { key = "jade",     label = "Jade",     r = 0.50, g = 1.00, b = 0.65 },
    { key = "violet",   label = "Violet",   r = 0.70, g = 0.35, b = 1.00 },
    { key = "amethyst", label = "Amethyst", r = 0.85, g = 0.60, b = 1.00 },
    { key = "magenta",  label = "Magenta",  r = 1.00, g = 0.30, b = 0.75 },
    { key = "ember",    label = "Ember",    r = 1.00, g = 0.55, b = 0.15 },
    { key = "flame",    label = "Flame",    r = 1.00, g = 0.35, b = 0.20 },
    { key = "gold",     label = "Gold",     r = 1.00, g = 0.80, b = 0.25 },
}
local BY_KEY = {}
for _, c in ipairs(ns.COLORS) do c.icon = Icon(c.key); BY_KEY[c.key] = c end
-- "|T...|t Teal": the icon inline, for menus and chat.
function ns.IconLabel(c, size) return ("|T%s:%d|t %s"):format(c.icon, size or 16, c.label) end

-- Test builds before the icon set had six plain colors: keep each output in the rotation, on the nearest icon.
local OLD = { green = "emerald", purple = "violet", orange = "ember", red = "flame" }
table.insert(ns.onLoad, function()
    local colors = ns.DB().colors
    for name, key in pairs(colors) do
        if not BY_KEY[key] then colors[name] = OLD[key] or nil end
    end
    for name in pairs(colors) do if not ns.IsFavorite(name) then colors[name] = nil end end
    for _, name in ipairs(ns.DB().favorites) do colors[name] = colors[name] or ns.FreeColor() end
end)

-- The color of a device (a ns.COLORS entry), or nil if it isn't a favorite.
function ns.ColorOf(name)
    local key = ns.DB().colors[name]
    return key and BY_KEY[key]
end
local function Byte(v) return math.floor(v * 255 + 0.5) end
function ns.Hex(c) return ("|cff%02x%02x%02x"):format(Byte(c.r), Byte(c.g), Byte(c.b)) end
-- A device name in its color, for the bar, menus and chat.
function ns.Colored(name, text)
    local c = ns.ColorOf(name)
    text = text or name
    return c and (ns.Hex(c) .. text .. "|r") or text
end
function ns.IconOf(name)
    local c = ns.ColorOf(name)
    return c and c.icon or ns.ICON
end

-- Give a device a color (it becomes a favorite; the color leaves any other device), or nil to un-favorite it.
function ns.SetColor(name, key)
    if key ~= nil and not BY_KEY[key] then return false end
    local colors = ns.DB().colors
    if key then
        for other, k in pairs(colors) do if k == key and other ~= name then ns.SetFavorite(other, false) end end
    end
    colors[name] = key
    ns.SetFavorite(name, key ~= nil)
    return true
end

-- The first color no device has, for a device ticked as a favorite without picking one.
function ns.FreeColor()
    local used = {}
    for _, k in pairs(ns.DB().colors) do used[k] = true end
    for _, c in ipairs(ns.COLORS) do if not used[c.key] then return c.key end end
    return ns.COLORS[1].key
end

-- A dropdown's choices for one device's color: "No color" (not a favorite), then every color, ticked at the
-- device's own; a color another device has says whose it is. add(info) adds one UIDropDownMenu button.
function ns.AddColorChoices(name, add)
    if not name then return end
    local colors = ns.DB().colors
    local owner = {}
    for dev, k in pairs(colors) do owner[k] = dev end
    local none = UIDropDownMenu_CreateInfo()
    none.text, none.checked = "No icon (not in the rotation)", colors[name] == nil
    none.func = function() ns.SetColor(name, nil); CloseDropDownMenus() end
    add(none)
    for _, c in ipairs(ns.COLORS) do
        local info = UIDropDownMenu_CreateInfo()
        local taken = owner[c.key] and owner[c.key] ~= name
        info.text = "|T" .. c.icon .. ":16|t " .. ns.Hex(c) .. c.label .. "|r"
            .. (taken and ("  |cff888888(" .. ns.ShortName(owner[c.key]) .. ")|r") or "")
        info.checked = colors[name] == c.key
        info.func = function() ns.SetColor(name, c.key); CloseDropDownMenus() end
        add(info)
    end
end

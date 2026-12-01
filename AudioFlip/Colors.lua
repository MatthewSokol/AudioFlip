-- Colors mark favorites: give a device a color and right-click flips to it; the bar shows the device in its
-- color (and that color's icon, where there is one), so you can tell at a glance which output is on.
-- Each color belongs to one device at a time.
local _, ns = ...

ns.COLORS = {
    { key = "teal",   label = "Teal",   r = 0.25, g = 0.90, b = 0.85, icon = ns.ICON },
    { key = "blue",   label = "Blue",   r = 0.30, g = 0.55, b = 1.00 },
    { key = "green",  label = "Green",  r = 0.35, g = 0.95, b = 0.35 },
    { key = "purple", label = "Purple", r = 0.75, g = 0.45, b = 1.00 },
    { key = "orange", label = "Orange", r = 1.00, g = 0.60, b = 0.20 },
    { key = "red",    label = "Red",    r = 1.00, g = 0.30, b = 0.30 },
}
local BY_KEY = {}
for _, c in ipairs(ns.COLORS) do BY_KEY[c.key] = c end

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
    none.text, none.checked = "No color (not a favorite)", colors[name] == nil
    none.func = function() ns.SetColor(name, nil); CloseDropDownMenus() end
    add(none)
    for _, c in ipairs(ns.COLORS) do
        local info = UIDropDownMenu_CreateInfo()
        local taken = owner[c.key] and owner[c.key] ~= name
        info.text = ns.Hex(c) .. c.label .. "|r" .. (taken and ("  |cff888888(" .. ns.ShortName(owner[c.key]) .. ")|r") or "")
        info.checked = colors[name] == c.key
        if c.icon then info.icon = c.icon end
        info.func = function() ns.SetColor(name, c.key); CloseDropDownMenus() end
        add(info)
    end
end

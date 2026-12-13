-- The bar button: one LibDataBroker data object, which Titan Panel, Bazooka and other
-- Broker bars show. Left-click: volume slider. Right-click: next favorite. Shift + right-click: device menu.
local _, ns = ...

-- "Speakers (Realtek(R) Audio)" -> "Speakers": short enough for a bar.
function ns.ShortName(name)
    local short = (name or "?"):match("^(.-)%s*%(") or name or "?"
    if short == "" then short = name end
    if #short > 24 then short = short:sub(1, 23) .. "…" end
    return short
end

local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
local obj

local function Refresh()
    if not obj then return end
    local name = ns.CurrentName()
    obj.text = ns.DemoTag() .. ns.Colored(name, ns.ShortName(name)) .. " " .. ns.Percent()
    obj.icon = ns.IconOf(name)
end
table.insert(ns.onChange, Refresh)

-- Shift + right-click: every device (pick one), then favorites (tick the ones right-click flips between).
local menu
function ns.OpenDeviceMenu(anchor)
    if not (UIDropDownMenu_Initialize and ToggleDropDownMenu) then
        ns.Print("this client has no dropdown menus; /aflip list and /aflip use <number> switch devices.")
        return
    end
    menu = menu or CreateFrame("Frame", "AudioFlipMenu", UIParent, "UIDropDownMenuTemplate")
    UIDropDownMenu_Initialize(menu, function(_, level)
        local function Add(info) UIDropDownMenu_AddButton(info, level) end
        if level == 2 then return ns.AddColorChoices(UIDROPDOWNMENU_MENU_VALUE, Add) end
        local head = UIDropDownMenu_CreateInfo()
        head.text, head.isTitle, head.notCheckable = ns.DemoTag() .. "Output device", true, true
        Add(head)
        for _, d in ipairs(ns.Devices()) do
            local saved = ns.Saved(d.name)
            local info = UIDropDownMenu_CreateInfo()
            info.text = ns.Colored(d.name) .. (saved and saved.master and ("  |cff888888" .. ns.Percent(saved.master) .. "|r") or "")
            info.checked = d.index == ns.CurrentIndex()
            info.func = function() ns.SwitchTo(d.index); CloseDropDownMenus() end
            Add(info)
        end
        local favHead = UIDropDownMenu_CreateInfo()
        favHead.text, favHead.isTitle, favHead.notCheckable = "Rotation (right-click flips between these)", true, true
        Add(favHead)
        for _, d in ipairs(ns.Devices()) do
            local c = ns.ColorOf(d.name)
            local info = UIDropDownMenu_CreateInfo()
            info.text = ns.Colored(d.name) .. "  |cff888888" .. (c and ns.IconLabel(c, 14) or "no icon") .. "|r"
            info.notCheckable, info.hasArrow, info.value = true, true, d.name
            Add(info)
        end
        local setup = UIDropDownMenu_CreateInfo()
        setup.text, setup.notCheckable = "Setup...", true
        setup.func = function() CloseDropDownMenus(); ns.OpenSetup() end
        Add(setup)
    end, "MENU")
    ToggleDropDownMenu(1, nil, menu, anchor or "cursor", 0, 0)
end

local function Tooltip(tt)
    tt:AddLine(ns.DemoTag() .. "Audio Flip")
    tt:AddDoubleLine("Device", ns.CurrentName(), 1, 1, 1, 1, 1, 1)
    for _, ch in ipairs(ns.CHANNELS) do
        local on = ns.IsOn(ch.key)
        tt:AddDoubleLine(ch.label, ns.Percent(ns.GetVolume(ch.key)) .. (on and "" or " (off)"),
            1, 1, 1, on and 1 or 0.5, on and 1 or 0.5, on and 1 or 0.5)
    end
    local favs = {}
    for _, name in ipairs(ns.DB().favorites) do favs[#favs + 1] = ns.Colored(name, ns.ShortName(name)) end
    tt:AddDoubleLine("Rotation", #favs > 0 and table.concat(favs, ", ") or "none yet", 1, 1, 1, 0.7, 0.7, 0.7)
    tt:AddLine(" ")
    tt:AddLine("Left-click: mixer (every channel, saved for this output)", 0.6, 0.6, 0.6)
    tt:AddLine("Right-click: next output in the rotation", 0.6, 0.6, 0.6)
    tt:AddLine("Shift + right-click: all outputs and their icons", 0.6, 0.6, 0.6)
end

-- The bar addon asks for the tooltip once, when it shows it. A flip or a volume change while it's open (a right-click
-- on the button under the mouse, a key binding) refills it, so it never shows the output you just left.
local shownTip, shownOwner
local function RefreshTooltip()
    if not (shownTip and shownTip:IsShown()) then return end
    if shownTip.GetOwner and shownTip:GetOwner() ~= shownOwner then shownTip = nil; return end -- someone else's now
    shownTip:ClearLines()
    Tooltip(shownTip)
    shownTip:Show()
end
table.insert(ns.onChange, RefreshTooltip)

table.insert(ns.onLoad, function()
    if not LDB then ns.Print("LibDataBroker is missing: the bar button is off. /aflip help lists the commands."); return end
    obj = LDB:NewDataObject("Audio Flip", {
        type = "data source",
        label = "Audio Flip",
        icon = ns.ICON,
        text = "",
        OnClick = function(frame, button)
            if button == "RightButton" then
                if IsShiftKeyDown() then ns.OpenDeviceMenu(frame) else ns.Flip() end
            else
                ns.ToggleVolume(frame)
            end
        end,
        OnTooltipShow = function(tt)
            Refresh(); Tooltip(tt)
            shownTip, shownOwner = tt, tt.GetOwner and tt:GetOwner()
        end,
    })
    ns.broker = obj
    Refresh()
end)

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
    obj.text = ns.Colored(name, ns.ShortName(name)) .. " " .. ns.Percent()
    obj.icon = ns.IconOf(name)
end
table.insert(ns.onChange, Refresh)

-- Volume slider, under (or over) the bar button. Its value is 0..100; moving it saves that device's volume.
local panel, slider, title, updating
local function BuildPanel()
    panel = CreateFrame("Frame", "AudioFlipVolume", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    panel:SetSize(200, 64)
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    if panel.SetBackdrop then
        panel:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        panel:SetBackdropColor(0, 0, 0, 0.9)
    end
    title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOP", 0, -10)
    slider = CreateFrame("Slider", "AudioFlipVolumeSlider", panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    slider:SetOrientation("HORIZONTAL")
    slider:SetSize(170, 16)
    slider:SetPoint("BOTTOM", 0, 12)
    slider:SetMinMaxValues(0, 100)
    slider:SetValueStep(1)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    if slider.SetBackdrop then
        slider:SetBackdrop({ bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 6, bottom = 6 } })
    end
    slider:SetScript("OnValueChanged", function(_, value)
        if updating then return end
        ns.SetVolume(math.floor(value + 0.5) / 100)
    end)
    slider:EnableMouseWheel(true)
    slider:SetScript("OnMouseWheel", function(_, delta) ns.NudgeVolume(delta * 0.05) end)
    tinsert(UISpecialFrames, "AudioFlipVolume") -- Escape closes it
    panel:Hide()
end

local function RefreshPanel()
    if not (panel and panel:IsShown()) then return end
    title:SetText(ns.ShortName(ns.CurrentName()) .. ": " .. ns.Percent())
    updating = true
    slider:SetValue(math.floor(ns.GetVolume() * 100 + 0.5))
    updating = false
end
table.insert(ns.onChange, RefreshPanel)

-- Opens the slider by the bar button (or the cursor's side of the screen), or closes it if it's open.
function ns.ToggleVolume(anchor)
    if not panel then BuildPanel() end
    if panel:IsShown() then panel:Hide(); return end
    panel:ClearAllPoints()
    local y
    if anchor and anchor.GetCenter then y = select(2, anchor:GetCenter()) end
    if y and UIParent:GetHeight() and y > UIParent:GetHeight() / 2 then
        panel:SetPoint("TOP", anchor, "BOTTOM", 0, -2)
    elseif y then
        panel:SetPoint("BOTTOM", anchor, "TOP", 0, 2)
    else
        panel:SetPoint("CENTER")
    end
    panel:Show()
    RefreshPanel()
end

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
        head.text, head.isTitle, head.notCheckable = "Output device", true, true
        Add(head)
        for _, d in ipairs(ns.Devices()) do
            local saved = ns.DB().volumes[d.name]
            local info = UIDropDownMenu_CreateInfo()
            info.text = ns.Colored(d.name) .. (saved and ("  |cff888888" .. ns.Percent(saved) .. "|r") or "")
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
    tt:AddLine("Audio Flip")
    tt:AddDoubleLine("Device", ns.CurrentName(), 1, 1, 1, 1, 1, 1)
    tt:AddDoubleLine("Volume", ns.Percent(), 1, 1, 1, 1, 1, 1)
    local favs = {}
    for _, name in ipairs(ns.DB().favorites) do favs[#favs + 1] = ns.Colored(name, ns.ShortName(name)) end
    tt:AddDoubleLine("Rotation", #favs > 0 and table.concat(favs, ", ") or "none yet", 1, 1, 1, 0.7, 0.7, 0.7)
    tt:AddLine(" ")
    tt:AddLine("Left-click: volume slider", 0.6, 0.6, 0.6)
    tt:AddLine("Right-click: next output in the rotation", 0.6, 0.6, 0.6)
    tt:AddLine("Shift + right-click: all outputs and their icons", 0.6, 0.6, 0.6)
end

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
        OnTooltipShow = function(tt) Refresh(); Tooltip(tt) end,
    })
    ns.broker = obj
    Refresh()
end)

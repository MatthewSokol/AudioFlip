-- The mixer: left-click the bar button for one slider and on/off box per sound channel (Master, Effects, Music,
-- Ambience, Dialog). Every change is saved for the output in use, so each output keeps its own mix.
local _, ns = ...

local ROW_H, WIDTH = 26, 300
local panel, title, rows, updating = nil, nil, {}, false
ns.mixerRows = rows -- for the smoke tests

local function Row(i, ch)
    local r = {}
    local y = -30 - (i - 1) * ROW_H
    r.on = CreateFrame("CheckButton", "AudioFlipOn" .. ch.key, panel, "UICheckButtonTemplate")
    r.on:SetSize(22, 22)
    r.on:SetPoint("TOPLEFT", 10, y + 3)
    r.on:SetScript("OnClick", function(self) ns.SetOn(ch.key, self:GetChecked() and true or false) end)
    r.label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.label:SetPoint("TOPLEFT", 36, y - 2)
    r.label:SetText(ch.label)
    r.slider = CreateFrame("Slider", "AudioFlipSlider" .. ch.key, panel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    r.slider:SetOrientation("HORIZONTAL")
    r.slider:SetSize(150, 16)
    r.slider:SetPoint("TOPLEFT", 100, y)
    r.slider:SetMinMaxValues(0, 100)
    r.slider:SetValueStep(1)
    r.slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    if r.slider.SetBackdrop then
        r.slider:SetBackdrop({ bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 6, bottom = 6 } })
    end
    r.slider:SetScript("OnValueChanged", function(_, value)
        if not updating then ns.SetVolume(math.floor(value + 0.5) / 100, ch.key) end
    end)
    r.slider:EnableMouseWheel(true)
    r.slider:SetScript("OnMouseWheel", function(_, delta) ns.NudgeVolume(delta * 0.05, ch.key) end)
    r.value = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.value:SetPoint("TOPLEFT", 258, y - 2)
    r.ch = ch
    rows[i] = r
end

local function Build()
    panel = CreateFrame("Frame", "AudioFlipVolume", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    panel:SetSize(WIDTH, 30 + #ns.CHANNELS * ROW_H + 8)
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
    for i, ch in ipairs(ns.CHANNELS) do Row(i, ch) end
    tinsert(UISpecialFrames, "AudioFlipVolume") -- Escape closes it
    panel:Hide()
end

local function Refresh()
    if not (panel and panel:IsShown()) then return end
    local name = ns.CurrentName()
    title:SetText(ns.DemoTag() .. ns.Colored(name, ns.ShortName(name)) .. "|cff888888: saved for this output|r")
    updating = true
    for _, r in ipairs(rows) do
        local on = ns.IsOn(r.ch.key)
        r.on:SetChecked(on)
        r.slider:SetValue(math.floor(ns.GetVolume(r.ch.key) * 100 + 0.5))
        r.value:SetText((on and "" or "|cff888888") .. ns.Percent(ns.GetVolume(r.ch.key)))
    end
    updating = false
end
table.insert(ns.onChange, Refresh)

-- Opens the mixer by the bar button (or mid-screen), or closes it if it's open.
function ns.ToggleVolume(anchor)
    if not panel then Build() end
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
    Refresh()
end

-- The setup window (also the settings): your outputs, a color for each one you want as a favorite, and the
-- chat log level. It opens by itself until you press Done once; after that /aflip or Shift + right-click opens it.
local _, ns = ...

local ROW_H, WIDTH = 30, 420
local frame, rows, logDD = nil, {}, nil
local ddCount = 0

-- A dropdown whose menu is filled by fill(add) at open; its text is set by the caller.
local function DropDown(parent, width, fill)
    ddCount = ddCount + 1
    local dd = CreateFrame("Frame", "AudioFlipSetupDropDown" .. ddCount, parent, "UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(dd, width)
    UIDropDownMenu_Initialize(dd, function(_, level)
        fill(function(info) UIDropDownMenu_AddButton(info, level) end)
    end)
    return dd
end

local function ColorText(name)
    local c = ns.ColorOf(name)
    return c and (ns.Hex(c) .. c.label .. "|r") or "No color"
end

local function LogChoices(add)
    for _, level in ipairs(ns.LOG_NAMES) do
        if level ~= "verbose" or ns.IsDevBuild() or ns.ChatLevel() == "verbose" then
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.checked = level:sub(1, 1):upper() .. level:sub(2), ns.ChatLevel() == level
            info.tooltipTitle, info.tooltipOnButton = info.text, true
            info.tooltipText = ({ off = "Only replies to your commands, warnings and errors.",
                basic = "Also a line each time the sound moves to another device.",
                verbose = "Also detail for chasing problems (test builds)." })[level]
            info.func = function() ns.SetChatLevel(level); ns.RefreshSetup() end
            add(info)
        end
    end
end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Frame", nil, frame)
    r:SetSize(WIDTH - 32, ROW_H)
    r:SetPoint("TOPLEFT", 16, -96 - (i - 1) * ROW_H)
    r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.label:SetPoint("LEFT", 0, 0)
    r.label:SetWidth(230)
    r.label:SetJustifyH("LEFT")
    r.dd = DropDown(r, 110, function(add) ns.AddColorChoices(r.device, add) end)
    r.dd:SetPoint("RIGHT", 16, -2)
    rows[i] = r
    return r
end

local function Build()
    frame = CreateFrame("Frame", "AudioFlipSetup", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    frame:SetFrameStrata("DIALOG")
    frame:SetPoint("CENTER")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetTexture(ns.ICON)
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    title:SetText("Audio Flip")
    local intro = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", 16, -56)
    intro:SetWidth(WIDTH - 32)
    intro:SetJustifyH("LEFT")
    intro:SetText("Here are your outputs. Give a color to each one you use: those are your favorites. "
        .. "Right-click the bar button to flip between them, Shift + right-click to pick any output.")
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    frame.logLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.logLabel:SetText("Chat log")
    logDD = DropDown(frame, 90, LogChoices)
    frame.done = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.done:SetSize(90, 24)
    frame.done:SetText("Done")
    frame.done:SetScript("OnClick", function() ns.DB().setupDone = true; frame:Hide() end)
    tinsert(UISpecialFrames, "AudioFlipSetup")
    frame:Hide()
end

-- Lays out one row per output, with its color, then the chat log choice and Done.
function ns.RefreshSetup()
    if not (frame and frame:IsShown()) then return end
    local devices = ns.Devices()
    for i, d in ipairs(devices) do
        local r = Row(i)
        r.device = d.name
        r.label:SetText(ns.Colored(d.name) .. (d.index == ns.CurrentIndex() and "  |cff888888(in use)|r" or ""))
        UIDropDownMenu_SetText(r.dd, ColorText(d.name))
        r:Show()
    end
    for i = #devices + 1, #rows do rows[i]:Hide() end
    local bottom = -96 - #devices * ROW_H - 12
    frame.logLabel:ClearAllPoints()
    frame.logLabel:SetPoint("TOPLEFT", 16, bottom - 8)
    logDD:ClearAllPoints()
    logDD:SetPoint("LEFT", frame.logLabel, "RIGHT", -8, -2)
    UIDropDownMenu_SetText(logDD, ns.ChatLevel():sub(1, 1):upper() .. ns.ChatLevel():sub(2))
    frame.done:ClearAllPoints()
    frame.done:SetPoint("TOPRIGHT", -16, bottom - 4)
    frame:SetSize(WIDTH, -bottom + 48)
end
table.insert(ns.onChange, ns.RefreshSetup)

function ns.OpenSetup(auto)
    if not (UIDropDownMenu_Initialize and UIDropDownMenu_SetText) then
        if auto then return end
        ns.Print("this client has no dropdown menus; /aflip help lists the commands that set colors.")
        return
    end
    if not frame then Build() end
    frame:Show()
    ns.RefreshSetup()
end

-- First run: open once the game has settled after login, until Done is pressed.
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
    if ns.DB() and not ns.DB().setupDone then C_Timer.After(3, function() ns.OpenSetup(true) end) end
end)

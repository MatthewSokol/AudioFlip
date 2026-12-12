-- The setup window (also the settings): a bank of the ten icons, and one row per output. Drag an icon onto an
-- output to put it in the rotation (or click the icon, then the output); drag it off, back onto the bank, or
-- right-click it to take the output out. It opens by itself until you press Done once; after that /aflip or
-- Shift + right-click > Setup opens it.
local _, ns = ...

local WIDTH, BANK, SLOT, ROW_H = 440, 36, 32, 38
local frame, bank, rows, logDD = nil, {}, {}, nil
local carry -- the icon on the cursor while dragging or after a click: { key = ..., from = device or nil }
ns.setupRows, ns.setupBank = rows, bank -- for the smoke tests

local function Tip(owner, title, text)
    owner:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(title())
        local t = text and text()
        if t then GameTooltip:AddLine(t, 0.8, 0.8, 0.8, true) end
        GameTooltip:Show()
    end)
    owner:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- The icon that follows the cursor.
local cursor
local function ShowCarry()
    if not cursor then
        cursor = CreateFrame("Frame", "AudioFlipCarry", UIParent)
        cursor:SetSize(SLOT, SLOT)
        cursor:SetFrameStrata("TOOLTIP")
        cursor.tex = cursor:CreateTexture(nil, "OVERLAY")
        cursor.tex:SetAllPoints()
        cursor:SetScript("OnUpdate", function(self)
            local x, y = GetCursorPosition()
            local s = UIParent:GetEffectiveScale() or 1
            self:ClearAllPoints()
            self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
        end)
    end
    cursor.tex:SetTexture(ns.COLORS[carry.index].icon)
    cursor:Show()
end
local function DropCarry()
    carry = nil
    if cursor then cursor:Hide() end
end

local function IndexOf(key)
    for i, c in ipairs(ns.COLORS) do if c.key == key then return i end end
end
-- Pick up an icon from the bank (from = nil) or from an output's slot (from = that output).
function ns.PickIcon(key, from)
    carry = { key = key, index = IndexOf(key), from = from }
    ShowCarry()
end
-- Put the carried icon where the mouse is: on an output (it joins the rotation with that icon), on the bank
-- (an icon taken from an output leaves the rotation), or anywhere else (nothing changes).
function ns.DropIcon()
    if not carry then return end
    local c = carry
    DropCarry()
    for _, r in ipairs(rows) do
        if r:IsShown() and r:IsMouseOver() then
            if r.device ~= c.from then ns.SetColor(r.device, c.key) end
            return
        end
    end
    if c.from and frame.bankFrame:IsMouseOver() then ns.SetColor(c.from, nil) end
end
function ns.CarriedIcon() return carry and carry.key end

local function BankButton(i)
    local c = ns.COLORS[i]
    local b = CreateFrame("Button", "AudioFlipBank" .. i, frame.bankFrame)
    b:SetSize(BANK, BANK)
    b:SetPoint("TOPLEFT", (i - 1) * (BANK + 4), 0)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints()
    b.tex:SetTexture(c.icon)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() ns.PickIcon(c.key) end)
    b:SetScript("OnDragStop", ns.DropIcon)
    b:SetScript("OnClick", function()
        if carry then DropCarry() else ns.PickIcon(c.key) end -- click: carry it; click again: put it back
    end)
    Tip(b, function() return ns.Hex(c) .. c.label .. "|r" end, function()
        for dev, k in pairs(ns.DB().colors) do
            if k == c.key then return "On " .. ns.ShortName(dev) .. ". Drag it to another output to move it." end
        end
        return "Drag onto an output (or click it, then click the output) to put that output in the rotation."
    end)
    bank[i] = b
end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", "AudioFlipRow" .. i, frame)
    r:SetSize(WIDTH - 32, ROW_H - 4)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:RegisterForDrag("LeftButton")
    r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    r.slot = r:CreateTexture(nil, "ARTWORK")
    r.slot:SetSize(SLOT, SLOT)
    r.slot:SetPoint("LEFT", 2, 0)
    r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.label:SetPoint("LEFT", r.slot, "RIGHT", 10, 0)
    r.label:SetPoint("RIGHT", -4, 0)
    r.label:SetJustifyH("LEFT")
    r:SetScript("OnClick", function(self, button)
        if carry then ns.DropIcon()
        elseif button == "RightButton" then ns.SetColor(self.device, nil)
        else
            local c = ns.ColorOf(self.device)
            if c then ns.PickIcon(c.key, self.device) end
        end
    end)
    r:SetScript("OnDragStart", function(self)
        local c = ns.ColorOf(self.device)
        if c then ns.PickIcon(c.key, self.device) end
    end)
    r:SetScript("OnDragStop", ns.DropIcon)
    Tip(r, function() return ns.Colored(r.device) end, function()
        return ns.ColorOf(r.device) and "In the rotation. Drag its icon to another output or back to the bank; right-click to take it out."
            or "Not in the rotation. Drag an icon here to add it."
    end)
    rows[i] = r
    return r
end

local function LogChoices(_, level)
    for _, name in ipairs(ns.LOG_NAMES) do
        if name ~= "verbose" or ns.IsDevBuild() or ns.ChatLevel() == "verbose" then
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.checked = name:sub(1, 1):upper() .. name:sub(2), ns.ChatLevel() == name
            info.tooltipTitle, info.tooltipOnButton = info.text, true
            info.tooltipText = ({ off = "Only replies to your commands, warnings and errors.",
                basic = "Also a line each time the sound moves to another output.",
                verbose = "Also detail for chasing problems (test builds)." })[name]
            info.func = function() ns.SetChatLevel(name); ns.RefreshSetup() end
            UIDropDownMenu_AddButton(info, level)
        end
    end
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
    frame:SetScript("OnHide", function()
        DropCarry()
        local after = ns.afterSetup -- What's new waits for this window (WhatsNew.lua)
        ns.afterSetup = nil
        if after then C_Timer.After(1, after) end
    end)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetTexture(ns.ICON)
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    local intro = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    intro:SetPoint("TOPLEFT", 16, -54)
    intro:SetWidth(WIDTH - 32)
    intro:SetJustifyH("LEFT")
    intro:SetText("Drag an icon onto each output you use: those are your rotation. Right-click the bar button to "
        .. "flip between them. Right-click an output here to take it out.")
    frame.bankFrame = CreateFrame("Frame", nil, frame)
    frame.bankFrame:SetSize(#ns.COLORS * (BANK + 4), BANK)
    frame.bankFrame:SetPoint("TOP", 0, -88)
    for i = 1, #ns.COLORS do BankButton(i) end
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    frame.logLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.logLabel:SetText("Chat log")
    logDD = CreateFrame("Frame", "AudioFlipSetupLog", frame, "UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(logDD, 90)
    UIDropDownMenu_Initialize(logDD, LogChoices)
    frame.done = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.done:SetSize(90, 24)
    frame.done:SetText("Done")
    frame.done:SetScript("OnClick", function() ns.DB().setupDone = true; frame:Hide() end)
    -- the welcome on a fresh install: the setup window opens by itself, with the tour one click away
    frame.tour = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.tour:SetSize(110, 24)
    frame.tour:SetText("Take the tour")
    frame.tour:SetScript("OnClick", function() frame:Hide(); ns.DemoStart() end)
    tinsert(UISpecialFrames, "AudioFlipSetup")
    frame:Hide()
end

-- Lays out the bank (icons on an output dimmed), one row per output, then the chat log choice and Done.
function ns.RefreshSetup()
    if not (frame and frame:IsShown()) then return end
    frame.title:SetText(ns.DemoTag() .. "Audio Flip")
    local used = {}
    for _, k in pairs(ns.DB().colors) do used[k] = true end
    for i, c in ipairs(ns.COLORS) do bank[i].tex:SetAlpha(used[c.key] and 0.35 or 1) end
    local top = -88 - BANK - 14
    local devices = ns.Devices()
    for i, d in ipairs(devices) do
        local r = Row(i)
        r.device = d.name
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 16, top - (i - 1) * ROW_H)
        local c = ns.ColorOf(d.name)
        r.slot:SetTexture(c and c.icon or "Interface\\Buttons\\UI-EmptySlot-Disabled")
        r.label:SetText(ns.Colored(d.name) .. (d.index == ns.CurrentIndex() and "  |cff888888(in use)|r" or ""))
        r:Show()
    end
    for i = #devices + 1, #rows do rows[i]:Hide() end
    local bottom = top - #devices * ROW_H - 10
    frame.logLabel:ClearAllPoints()
    frame.logLabel:SetPoint("TOPLEFT", 16, bottom - 8)
    logDD:ClearAllPoints()
    logDD:SetPoint("LEFT", frame.logLabel, "RIGHT", -8, -2)
    UIDropDownMenu_SetText(logDD, ns.ChatLevel():sub(1, 1):upper() .. ns.ChatLevel():sub(2))
    frame.done:ClearAllPoints()
    frame.done:SetPoint("TOPRIGHT", -16, bottom - 4)
    frame.tour:ClearAllPoints()
    frame.tour:SetPoint("RIGHT", frame.done, "LEFT", -6, 0)
    frame.tour:SetShown(not ns.demo)
    frame:SetSize(WIDTH, -bottom + 48)
end
table.insert(ns.onChange, ns.RefreshSetup)

function ns.OpenSetup(auto)
    if not (UIDropDownMenu_Initialize and UIDropDownMenu_SetText) then
        if auto then return end
        ns.Print("this client has no dropdown menus; /aflip help lists the commands that set icons.")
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

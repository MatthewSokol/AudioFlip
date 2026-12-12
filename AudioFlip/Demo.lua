-- The demo tour: /aflip demo walks through each feature in the real setup window, mixer, menu and bar button,
-- with pretend outputs. While it runs, ns.src is the pretend sound below and ns.DB() an in-memory copy of made-up
-- settings: flipping, sliders and icons all work on those, your real sound never changes (the guard in
-- Devices.lua refuses it) and nothing is saved. /reload or logging out ends it.
local _, ns = ...
local Print = ns.Print

-- Pretend outputs, by driver index (0 is the game's System Default, as in game).
local DEVICES = { [0] = "System Default", "Demo Speakers", "Demo Headphones (USB)", "Demo TV (HDMI)" }
local SPEAKERS, HEADPHONES = DEVICES[1], DEVICES[2]

local function DemoSource()
    local cvars = { Sound_OutputDriverIndex = "2", Sound_MasterVolume = "0.45", Sound_SFXVolume = "0.8",
        Sound_MusicVolume = "0.3", Sound_AmbienceVolume = "0.6", Sound_DialogVolume = "1",
        Sound_EnableAllSound = "1", Sound_EnableSFX = "1", Sound_EnableMusic = "0", Sound_EnableAmbience = "1",
        Sound_EnableDialog = "1" }
    return {
        NumDrivers = function() return #DEVICES + 1 end,
        DriverName = function(i) return DEVICES[tonumber(i) or -1] end,
        Get = function(cvar) return cvars[cvar] end,
        Set = function(cvar, v) cvars[cvar] = tostring(v); return true end,
        Restart = function() return true end,
    }
end
-- Made-up settings: speakers and headphones in the rotation, each with its own mix (headphones: music off).
local function DemoSettings()
    local real = ns.DB() or {}
    return {
        favorites = { SPEAKERS, HEADPHONES },
        colors = { [SPEAKERS] = "gold-speaker", [HEADPHONES] = "blue-headphones" },
        volumes = {
            [SPEAKERS] = { master = 0.8, sfx = 1, music = 0.5, ambience = 0.7, dialog = 1, off = {} },
            [HEADPHONES] = { master = 0.45, sfx = 0.8, music = 0.3, ambience = 0.6, dialog = 1, off = { music = true } },
        },
        setupDone = true,
        chatLog = real.chatLog,
    }
end

-- One step per feature, in the README's order. at: the frame the step shows ("setup", "mixer", "menu" or none).
local STEPS = {
    { name = "setup", at = "setup", lines = {
        "The setup window: a bank of ten icons above your outputs (these are pretend ones).",
        "Drag an icon onto an output to put it in your rotation; right-click an output to take it out. Try it: nothing in the tour is saved.",
    } },
    { name = "bar", lines = {
        "Your bar button (Titan Panel, Bazooka or any Broker bar) now shows the pretend output in use, with its icon, color and volume.",
        "Hover it: every channel and your rotation. No bar addon? /aflip list shows the same.",
    } },
    { name = "mixer", at = "mixer", lines = {
        "Left-click the bar button for the mixer: Master, Effects, Music, Ambience and Dialog, each a slider and an on/off box.",
        "The mix is saved for the output in use. These headphones have Music off.",
    } },
    { name = "flip", at = "mixer", flip = true, lines = {
        "Right-click the bar button to flip to the next output in your rotation. The tour just did it for you.",
        "Demo Speakers came back with their own mix: Music on at 50%. Right-click to flip back; your real sound stays put.",
    } },
    { name = "menu", at = "menu", lines = {
        "Shift + right-click the bar button: every output (pick one), a Rotation section to give any output an icon, and Setup...",
    } },
    { name = "commands", lines = {
        "Everything works from chat too: /aflip flip, /aflip volume music 30, /aflip up and /aflip down. Try one now.",
        "Key bindings for flip, volume and the mixer: Options > Keybindings > AddOns > Audio Flip.",
    } },
    { name = "start", lines = {
        "That's the tour. To start for real, type /aflip: give an icon to each output you use, then right-click the bar button to flip.",
        "/aflip help lists every command; /aflip demo runs this tour again.",
    } },
}
ns.DEMO_STEPS = STEPS

local current, panel, opened = 0, nil, {}

local function Frame(name) return rawget(_G, name) end
local function Close(which)
    local f = Frame(which == "setup" and "AudioFlipSetup" or "AudioFlipVolume")
    if opened[which] and f and f:IsShown() then f:Hide() end
    opened[which] = nil
end
local function Open(which)
    local name = which == "setup" and "AudioFlipSetup" or "AudioFlipVolume"
    local f = Frame(name)
    if not (f and f:IsShown()) then
        if which == "setup" then ns.OpenSetup() else ns.ToggleVolume() end
        opened[which] = true
    end
    return Frame(name)
end

-- The tour panel, in the mixer's tooltip style: the step's lines, Back, Next, End tour and the step count.
-- It sits beside the right edge of the frame the step shows (top center for none) until you drag it.
local function Panel()
    if panel then return panel end
    local p = CreateFrame("Frame", "AudioFlipTourPanel", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    p:SetSize(300, 150)
    p:SetFrameStrata("FULLSCREEN_DIALOG")
    p:SetMovable(true)
    p:EnableMouse(true)
    p:SetClampedToScreen(true)
    p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart", p.StartMoving)
    p:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self.moved = true end)
    if p.SetBackdrop then
        p:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        p:SetBackdropColor(0, 0, 0, 0.9)
    end
    p.title = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    p.title:SetPoint("TOPLEFT", 12, -10)
    p.count = p:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    p.count:SetPoint("TOPRIGHT", -12, -10)
    p.text = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    p.text:SetPoint("TOPLEFT", 12, -32)
    p.text:SetWidth(276)
    p.text:SetJustifyH("LEFT")
    p.text:SetSpacing(2)
    local function Button(label, x, onClick)
        local b = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
        b:SetSize(84, 22)
        b:SetPoint("BOTTOMLEFT", x, 10)
        b:SetText(label)
        b:SetScript("OnClick", onClick)
        return b
    end
    p.back = Button("Back", 12, function() ns.DemoGo(current - 1) end)
    p.next = Button("Next", 108, function() ns.DemoGo(current + 1) end)
    Button("End tour", 204, function() ns.DemoStop() end)
    panel = p
    return p
end
local function Place(p, anchor)
    if p.moved then return end -- you dragged it: it stays where you put it
    p:ClearAllPoints()
    if anchor then p:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, 0)
    else p:SetPoint("TOP", UIParent, "TOP", 0, -120) end
end
function ns.DemoRefreshPanel()
    if panel then panel.title:SetText(ns.DemoTag() .. "Audio Flip tour") end
end
table.insert(ns.onChange, ns.DemoRefreshPanel)

-- Show step i: its frame, the panel beside it, and its lines in the panel and in chat (always printed: you
-- asked for the tour).
function ns.DemoGo(i)
    if not ns.demo or i < 1 or i > #STEPS then return end
    current = i
    local step = STEPS[i]
    if CloseDropDownMenus then CloseDropDownMenus() end
    if step.at ~= "setup" then Close("setup") end
    if step.at ~= "mixer" then Close("mixer") end
    local p = Panel()
    p:Show()
    local anchor
    if step.at == "setup" or step.at == "mixer" then anchor = Open(step.at) end
    if step.flip then
        -- flip to the speakers (from the headphones the tour starts on), as a right-click does
        if ns.CurrentName() ~= SPEAKERS then ns.Flip() end
    end
    Place(p, anchor)
    if step.at == "menu" then ns.OpenDeviceMenu(p) end
    p.count:SetText(("%d/%d"):format(i, #STEPS))
    p.text:SetText(table.concat(step.lines, "\n\n"))
    p:SetHeight(math.max(120, (p.text:GetStringHeight() or 0) + 76))
    p.back:SetEnabled(i > 1)
    p.next:SetEnabled(i < #STEPS)
    ns.DemoRefreshPanel()
    for k, line in ipairs(step.lines) do
        Print((k == 1 and ("tour %d/%d: "):format(i, #STEPS) or "") .. line)
    end
end

function ns.DemoStart(name)
    local first = 1
    if name then
        first = nil
        for i, s in ipairs(STEPS) do if s.name == name then first = i end end
        if not first then Print(("no tour step '%s'. /aflip demo list names them."):format(name)); return end
    end
    if not ns.demo then
        ns.demoDB = DemoSettings()
        ns.demo, ns.src = true, DemoSource()
        opened = {}
        if panel then panel.moved = nil end
        ns.Changed() -- the bar button and any open window show the pretend outputs
    end
    ns.DemoGo(first)
end

function ns.DemoStop()
    if not ns.demo then Print("the tour isn't running. /aflip demo starts it."); return end
    if CloseDropDownMenus then CloseDropDownMenus() end
    Close("setup"); Close("mixer")
    ns.demo, ns.demoDB, ns.demoShots, ns.src = nil, nil, nil, ns.gameSource
    if panel then panel:Hide() end
    ns.Changed() -- your own outputs and settings again
    Print("tour ended; your own sound and settings are back, untouched. /aflip demo runs it again.")
end

-- /aflip demo [next || back || off || list || <step>]
function ns.DemoCommand(arg)
    arg = (arg or ""):lower()
    if arg == "" then ns.DemoStart()
    elseif arg == "next" or arg == "back" then
        if not ns.demo then Print("the tour isn't running. /aflip demo starts it."); return end
        ns.DemoGo(current + (arg == "next" and 1 or -1))
    elseif arg == "off" or arg == "end" or arg == "stop" then ns.DemoStop()
    elseif arg == "list" then
        local names = {}
        for _, s in ipairs(STEPS) do names[#names + 1] = s.name end
        Print("tour steps: " .. table.concat(names, ", ") .. " (/aflip demo <step> jumps to one).")
    elseif arg == "shots" and ns.DemoShots then ns.DemoShots()
    else ns.DemoStart(arg) end
end

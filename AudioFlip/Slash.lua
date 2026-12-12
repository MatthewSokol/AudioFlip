-- Slash commands (/aflip, /audioflip) and key bindings: a second and third way to do what the bar button does.
local _, ns = ...
local Print = ns.Print

local function Esc(t) return (tostring(t):gsub("|", "||")) end

local function List()
    Print("outputs (/aflip use <number> switches; /aflip icon <number> <icon||none> puts one in the rotation):")
    for _, d in ipairs(ns.Devices()) do
        local c, saved = ns.ColorOf(d.name), ns.Saved(d.name)
        print(("  %d. %s%s%s%s"):format(d.index + 1, ns.Colored(d.name),
            c and ("  " .. ns.IconLabel(c, 14)) or "",
            saved and saved.master and ("  |cff888888" .. ns.Percent(saved.master) .. "|r") or "",
            d.index == ns.CurrentIndex() and "  |cff33ff99(in use)|r" or ""))
    end
end

-- "2" (as /aflip list numbers them) or part of a device's name -> driver index.
local function FindDevice(word)
    local n = tonumber(word)
    if n then return ns.DriverName(n - 1) and n - 1 end
    word = (word or ""):lower()
    if word == "" then return end
    for _, d in ipairs(ns.Devices()) do
        if d.name:lower():find(word, 1, true) then return d.index end
    end
end

local function Now() Print(("%s at %s."):format(ns.Colored(ns.CurrentName()), ns.Percent())) end

local function Channels()
    local parts = {}
    for _, ch in ipairs(ns.CHANNELS) do
        parts[#parts + 1] = ("%s %s%s"):format(ch.label, ns.Percent(ns.GetVolume(ch.key)), ns.IsOn(ch.key) and "" or " (off)")
    end
    Print(("%s: %s."):format(ns.Colored(ns.CurrentName()), table.concat(parts, ", ")))
end

-- /aflip volume [channel] [0-100 | +N | -N | on | off]; no channel means master, nothing at all lists them.
local USAGE = "usage: /aflip volume [master||sfx||music||ambience||dialog] 0-100 (or +10, -10, on, off)"
local function Volume(arg)
    local first, rest = arg:match("^(%S*)%s*(.-)$")
    local ch = ns.Channel(first)
    if ch then arg = rest else ch = ns.Channel("master") end
    arg = arg:lower()
    if arg == "" then return Channels() end
    if arg == "on" or arg == "off" then ns.SetOn(ch.key, arg == "on"); return Channels() end
    local sign, num = arg:match("^([+-]?)(%d+)%%?$")
    if not num then Print(USAGE); return end
    if sign == "" then ns.SetVolume(tonumber(num) / 100, ch.key)
    else ns.NudgeVolume(tonumber(sign .. num) / 100, ch.key) end
    Channels()
end

local function Color(arg)
    local which, key = arg:match("^(.-)%s+(%S+)$")
    local index = which and FindDevice(which)
    local colors = {}
    for _, c in ipairs(ns.COLORS) do colors[#colors + 1] = c.key end
    key = key and key:lower()
    if not index or not key or (key ~= "none" and not ns.SetColor(ns.DriverName(index), key)) then
        Print("usage: /aflip icon <number from /aflip list> " .. table.concat(colors, "||") .. "||none")
        return
    end
    local name = ns.DriverName(index)
    if key == "none" then ns.SetColor(name, nil) end
    local c = ns.ColorOf(name)
    Print(("%s: %s."):format(ns.Colored(name), c and (ns.IconLabel(c, 14) .. ", in the rotation") or "no icon, not in the rotation"))
end

local function Help()
    Print("commands (/aflip or /audioflip; /aflip alone opens the setup window):")
    print("  /aflip settings  - the setup window: your outputs and their icons (also /aflip options, setup)")
    print("  /aflip flip  - the next output in the rotation (also right-click the bar button, or a key binding)")
    print("  /aflip list  - every output, its icon and saved volume")
    print("  /aflip use <number or name>  - switch to an output")
    print("  /aflip icon <number> <icon||none>  - give an output an icon (puts it in the rotation) or take it away")
    print("  /aflip volume  - every channel (master, sfx, music, ambience, dialog) for this output")
    print("  /aflip volume [channel] 0-100 || +N || -N || on || off  - set one (master if no channel)")
    print("  /aflip up || down  - master 5% louder or quieter")
    print("  /aflip log off || basic || verbose  - chat logging; /aflip log shows it")
    print("  /aflip demo  - a two-minute tour of every feature, on pretend outputs (next, back, off)")
    print("  /aflip whatsnew  - what's new in this version")
    print("  Key bindings: Esc > Options > Keybindings > AddOns > Audio Flip")
end

local SETTINGS = { [""] = true, settings = true, options = true, config = true, setup = true }

SLASH_AUDIOFLIP1, SLASH_AUDIOFLIP2 = "/aflip", "/audioflip"
SlashCmdList.AUDIOFLIP = function(msg)
    if not ns.DB() then return end
    local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = cmd:lower()
    if SETTINGS[cmd] then ns.OpenSetup()
    elseif cmd == "help" or cmd == "?" then Help()
    elseif cmd == "flip" or cmd == "toggle" or cmd == "next" then
        if ns.Flip() then Now() end
    elseif cmd == "list" or cmd == "status" then List()
    elseif cmd == "use" then
        local index = FindDevice(arg)
        if index then ns.SwitchTo(index); Now() else Print("usage: /aflip use <number from /aflip list, or part of a name>") end
    elseif cmd == "icon" or cmd == "color" or cmd == "colour" then Color(arg)
    elseif cmd == "volume" or cmd == "vol" then Volume(arg)
    elseif cmd == "up" then ns.NudgeVolume(0.05); Now()
    elseif cmd == "down" then ns.NudgeVolume(-0.05); Now()
    elseif cmd == "demo" or cmd == "tour" then ns.DemoCommand(arg)
    elseif cmd == "whatsnew" or cmd == "news" then ns.WhatsNewCommand()
    elseif cmd == "log" then
        local level = arg:lower()
        if level ~= "" and not ns.SetChatLevel(level) then Print("usage: /aflip log off || basic || verbose"); return end
        ns.Changed()
        Print("chat log: " .. ns.ChatLevel() .. ".")
    else
        Print("Unknown command '" .. Esc(cmd) .. "': /aflip help lists them.")
    end
end

-- Key bindings (Bindings.xml; the game loads it by itself, it isn't in the .toc).
BINDING_HEADER_AUDIOFLIP = "Audio Flip"
BINDING_NAME_AUDIOFLIP_FLIP = "Flip to the next output in the rotation"
BINDING_NAME_AUDIOFLIP_VOLUP = "Volume up 5% (this output)"
BINDING_NAME_AUDIOFLIP_VOLDOWN = "Volume down 5% (this output)"
BINDING_NAME_AUDIOFLIP_SLIDER = "Show or hide the mixer"
function AudioFlip_Flip() if ns.DB() then ns.Flip() end end
function AudioFlip_VolumeUp() if ns.DB() then ns.NudgeVolume(0.05) end end
function AudioFlip_VolumeDown() if ns.DB() then ns.NudgeVolume(-0.05) end end
function AudioFlip_Slider() if ns.DB() then ns.ToggleVolume() end end

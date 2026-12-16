-- Audio Flip: shared namespace, saved settings and chat logging. The features live in the files the .toc
-- lists after this one.
local ADDON_NAME, ns = ...
ns.ADDON_NAME = ADDON_NAME
ns.ICON = [[Interface\AddOns\AudioFlip\Media\Icon]]

ns.DEFAULTS = {
    volumes = {},   -- device name -> { master = 0.5, sfx = ..., off = { music = true } } (Devices.lua)
    favorites = {}, -- device names, in the order marked: right-click flips through these
    colors = {},    -- device name -> color key (Colors.lua): every favorite has one
}

function ns.Print(msg) print("|cff33ff99Audio Flip|r: " .. msg) end

-- Chat logging: off, basic or verbose (/aflip log, the settings dropdown). It limits logging only: replies to
-- what you typed, warnings and errors always print through ns.Print. Off unless you choose otherwise, on every
-- build; your choice is saved and never reset.
local LOG_LEVEL = { off = 0, basic = 1, verbose = 2 }
ns.LOG_NAMES = { "off", "basic", "verbose" }
local GetMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
function ns.Version() return (GetMeta and GetMeta(ADDON_NAME, "Version")) or "" end
-- Only a clean release tag is a release: 1.2.0 or v1.2.0. Anything else (git describe output, a bare hash,
-- candidate/..., dev, "", the unfilled @project-version@, or a -beta suffix) is a dev build.
function ns.IsDevBuild(v)
    v = v or ns.Version()
    return v:match("^v?%d+%.%d+%.%d+$") == nil
end
function ns.ChatLevel()
    local db = ns.DB()
    local v = db and db.chatLog
    if LOG_LEVEL[v] then return v end
    return "off"
end
-- level: "off" | "basic" | "verbose". Returns false for an unknown level.
function ns.SetChatLevel(level)
    if not LOG_LEVEL[level] then return false end
    ns.DB().chatLog = level
    return true
end
function ns.Log(level, msg)
    if LOG_LEVEL[ns.ChatLevel()] >= LOG_LEVEL[level] then ns.Print(msg) end
end

-- The saved settings, or the demo tour's in-memory copy while it runs (Demo.lua): the tour never writes yours.
function ns.DB() return ns.demoDB or AudioFlipDB end

-- The mixer's and the tour panel's look: a tooltip border around a solid dark background. The tooltip texture is
-- see-through, so other addons' text showed behind the sliders; a plain white texture tinted dark doesn't.
function ns.PanelBackdrop(f)
    if not f.SetBackdrop then return end
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = false, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    f:SetBackdropColor(0.04, 0.04, 0.06, 0.96)
end

-- The setup and What's new windows: the game's dialog border around a solid background (the dialog texture is
-- see-through, so the HUD showed behind them).
function ns.DialogBackdrop(f)
    if not f.SetBackdrop then return end
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = false, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    f:SetBackdropColor(0.06, 0.06, 0.08, 0.97)
end
-- "DEMO " in red, for every Audio Flip frame's title while the tour runs (hidden in the dev-only screenshot
-- mode, DemoShots.lua).
function ns.DemoTag() return (ns.demo and not ns.demoShots) and "|cffff4040DEMO|r " or "" end

-- Fill in missing settings without touching the ones already saved.
local function Merge(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            Merge(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

ns.onLoad = {} -- functions other files add, run once the saved settings are loaded
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON_NAME then return end
    self:UnregisterEvent("ADDON_LOADED")
    ns.freshInstall = AudioFlipDB == nil -- WhatsNew.lua: the setup window welcomes a fresh install
    AudioFlipDB = AudioFlipDB or {}
    Merge(AudioFlipDB, ns.DEFAULTS)
    for _, fn in ipairs(ns.onLoad) do fn() end
    ns.Log("basic", "loaded " .. ns.Version() .. ". Type /aflip help for commands.")
end)

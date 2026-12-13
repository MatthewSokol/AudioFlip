-- What's new: one small window, once, after an update with highlights since the version you last saw, with Take
-- the tour (the demo, Demo.lua) and Close. /aflip whatsnew shows it again. The version seen is saved as
-- lastSeenVersion when the window closes. On a fresh install the setup window is the welcome (it opens by itself
-- and has its own Take the tour button), so this window waits for an update.
local _, ns = ...

-- Highlights, newest first: one short line in player words per changelog bullet worth telling (its bold lead),
-- at most three per version. A fix-only patch adds none. tools/smoke-whatsnew.lua checks the table.
ns.WhatsNew = {
    { v = "1.1.0",
        "A demo tour: /aflip demo shows every feature in two minutes, on pretend outputs.",
        "This window: what's new after each update, with a Take the tour button.",
    },
}
-- Installs from before this window existed saved no version: they've seen everything up to this one.
local BEFORE = "1.0.0"
local MAX_LINES = 8

-- "1.2.3" (also from v1.2.3, 1.2.3-beta or v1.2.3-4-gabc1234) as three numbers, or nil.
function ns.ParseVersion(v)
    local a, b, c = tostring(v or ""):match("(%d+)%.(%d+)%.(%d+)")
    if not a then return nil end
    return { tonumber(a), tonumber(b), tonumber(c) }
end
-- -1, 0 or 1; a version that can't be read counts as 0.0.0.
function ns.CompareVersions(x, y)
    local a, b = ns.ParseVersion(x) or { 0, 0, 0 }, ns.ParseVersion(y) or { 0, 0, 0 }
    for i = 1, 3 do
        if a[i] ~= b[i] then return a[i] < b[i] and -1 or 1 end
    end
    return 0
end

-- The entries newer than last. A release build shows none newer than itself; a dev build (git describe, its
-- X.Y.Z is the last tag) shows them all, so a test install sees the highlights it's testing.
function ns.WhatsNewSince(last)
    local running, list = ns.Version(), {}
    for _, e in ipairs(ns.WhatsNew) do
        if ns.CompareVersions(e.v, last) > 0 and (ns.IsDevBuild(running) or ns.CompareVersions(e.v, running) <= 0) then
            list[#list + 1] = e
        end
    end
    return list
end

-- The window's text for a list of entries: each version's lines, newest first, at most MAX_LINES in all.
function ns.WhatsNewText(list)
    local out, n, more = {}, 0, false
    for _, e in ipairs(list) do
        if n >= MAX_LINES then more = true; break end
        out[#out + 1] = "|cffffd100" .. e.v .. "|r"
        for _, line in ipairs(e) do
            if n >= MAX_LINES then more = true; break end
            out[#out + 1] = "- " .. line
            n = n + 1
        end
    end
    if more then out[#out + 1] = "and more: see the changelog." end
    return table.concat(out, "\n")
end

-- Saved once the window closes: the running version, or the newest highlight shown if that's newer (dev builds).
local shownNewest
function ns.WhatsNewSeen()
    local db = AudioFlipDB
    if not db or ns.demo then return end -- the tour never writes saved data
    local seen = (ns.Version():match("%d+%.%d+%.%d+")) or BEFORE
    local newest = ns.WhatsNew[1] and ns.WhatsNew[1].v
    if newest and ns.CompareVersions(newest, seen) > 0 and ns.IsDevBuild() then seen = newest end
    if shownNewest and ns.CompareVersions(shownNewest, seen) > 0 then seen = shownNewest end
    if ns.CompareVersions(seen, db.lastSeenVersion) >= 0 then db.lastSeenVersion = seen end
end
-- What to show at login: the entries since the version you last saw, or nil (and the version is saved as seen).
function ns.WhatsNewDue()
    local db = AudioFlipDB
    if not db then return nil end
    local list = ns.WhatsNewSince(db.lastSeenVersion or BEFORE)
    if #list > 0 then return list end
    ns.WhatsNewSeen()
    return nil
end

-- The window, in the setup window's style.
local frame
local function Build()
    local f = CreateFrame("Frame", "AudioFlipWhatsNew", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(400, 200)
    f:SetPoint("CENTER", 0, 120)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    tinsert(UISpecialFrames, "AudioFlipWhatsNew") -- Escape closes it
    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:SetTexture(ns.ICON)
    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.text:SetPoint("TOPLEFT", 20, -58)
    f.text:SetWidth(360)
    f.text:SetJustifyH("LEFT")
    f.text:SetSpacing(3)
    local function Button(label, x, onClick)
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(120, 24)
        b:SetPoint("BOTTOMLEFT", x, 18)
        b:SetText(label)
        b:SetScript("OnClick", onClick)
        return b
    end
    Button("Take the tour", 20, function() f:Hide(); ns.DemoStart() end)
    Button("Close", 148, function() f:Hide() end)
    f:SetScript("OnHide", ns.WhatsNewSeen)
    f:Hide()
    return f
end

-- The title's version: the running X.Y.Z, or the newest entry shown when that's newer. A dev build's X.Y.Z is
-- the last tag (1.0.0) while it shows the coming version's highlights (1.1.0); the title must match them.
function ns.WhatsNewTitleVersion(list)
    local version = ns.Version():match("%d+%.%d+%.%d+") or ns.Version()
    local newest = list and list[1] and list[1].v
    if newest and ns.CompareVersions(newest, version) > 0 then version = newest end
    return version
end

function ns.ShowWhatsNew(list)
    frame = frame or Build()
    frame.title:SetText("What's new in Audio Flip " .. ns.WhatsNewTitleVersion(list))
    shownNewest = list[1] and list[1].v
    frame.text:SetText(ns.WhatsNewText(list))
    frame:SetHeight(math.max(160, (frame.text:GetStringHeight() or 0) + 110))
    frame:Show()
end

-- /aflip whatsnew: the latest highlights, whatever you've seen.
function ns.WhatsNewCommand()
    if #ns.WhatsNew == 0 then ns.Print("nothing new to show."); return end
    ns.ShowWhatsNew(ns.WhatsNewSince("0.0.0"))
end

-- At login, once things settle; never in combat, during the tour or over the setup window (it waits for it).
local function Offer()
    if ns.demo then return end
    local setup = rawget(_G, "AudioFlipSetup")
    if setup and setup:IsShown() then ns.afterSetup = Offer; return end
    local list = ns.WhatsNewDue()
    if list then ns.ShowWhatsNew(list) end
end
ns.WhatsNewOffer = Offer
-- A fresh install has seen this version: the setup window is its welcome.
table.insert(ns.onLoad, function() if ns.freshInstall then ns.WhatsNewSeen() end end)
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        C_Timer.After(5, function()
            if InCombatLockdown() then self:RegisterEvent("PLAYER_REGEN_ENABLED") else Offer() end
        end)
    elseif event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        Offer()
    end
end)

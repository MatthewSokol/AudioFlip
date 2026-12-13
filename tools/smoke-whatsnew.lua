-- What's new (WhatsNew.lua): the highlights table, and the window once after an update from 1.0.0.
STUB_VERSION = "1.1.0" -- a release build
UIDropDownMenu_Initialize = function() end
UIDropDownMenu_SetText, UIDropDownMenu_SetWidth = function() end, function() end
AudioFlipDB = { setupDone = true, favorites = {}, colors = {}, volumes = {}, chatLog = "basic" } -- a 1.0.0 install
local ns = LOGIN()
local function Has(lines, text)
  for _, l in ipairs(lines) do if l:find(text, 1, true) then return true end end
  return false
end

-- The table: newest first, valid X.Y.Z, at most three short lines each.
local prev
for _, e in ipairs(ns.WhatsNew) do
  EXPECT("table: " .. tostring(e.v) .. " is X.Y.Z", type(e.v) == "string" and e.v:match("^%d+%.%d+%.%d+$"))
  if prev then EXPECT("table: " .. e.v .. " older than " .. prev, ns.CompareVersions(e.v, prev) < 0) end
  EXPECT("table: " .. e.v .. " has 1-3 lines", #e >= 1 and #e <= 3, #e)
  for _, line in ipairs(e) do EXPECT("table: line under 90 characters", #line <= 90, line) end
  prev = e.v
end

EXPECT("not before login settles", not (rawget(_G, "AudioFlipWhatsNew") and AudioFlipWhatsNew:IsShown()))
FIRE("PLAYER_ENTERING_WORLD"); RUN_TIMERS()
EXPECT("upgrade from 1.0.0: What's new shows", AudioFlipWhatsNew and AudioFlipWhatsNew:IsShown())
EXPECT("title has the version", (AudioFlipWhatsNew.title:GetText() or ""):find("1.1.0", 1, true))
EXPECT("text has the 1.1.0 highlights", (AudioFlipWhatsNew.text:GetText() or ""):find("demo tour", 1, true))
EXPECT("nothing saved while it's open", AudioFlipDB.lastSeenVersion == nil)
AudioFlipWhatsNew:Hide()
EXPECT("closing saves the version seen", AudioFlipDB.lastSeenVersion == "1.1.0", AudioFlipDB.lastSeenVersion)
EXPECT("seen: nothing due", ns.WhatsNewDue() == nil)
EXPECT("/aflip whatsnew shows it again", (SAY("whatsnew") and AudioFlipWhatsNew:IsShown()))
AudioFlipWhatsNew:Hide()
EXPECT("help lists whatsnew", Has(SAY("help"), "/aflip whatsnew"))

-- A fix-only patch has no highlights: nothing shows, and it's saved as seen.
STUB_VERSION = "1.1.1"
EXPECT("patch: nothing due", ns.WhatsNewDue() == nil and AudioFlipDB.lastSeenVersion == "1.1.1", AudioFlipDB.lastSeenVersion)
-- A dev build shows the highlights it's testing, once.
STUB_VERSION = "v1.0.0-5-gabc1234"
AudioFlipDB.lastSeenVersion = "1.0.0"
EXPECT("dev build: due", ns.WhatsNewDue() ~= nil)
ns.ShowWhatsNew(ns.WhatsNewDue()); AudioFlipWhatsNew:Hide()
EXPECT("dev build: seen once", ns.WhatsNewDue() == nil and AudioFlipDB.lastSeenVersion == "1.1.0", AudioFlipDB.lastSeenVersion)

-- Take the tour starts the full tour; the tour never saves the version seen.
AudioFlipDB.lastSeenVersion = "1.0.0"
SAY("whatsnew")
EXPECT("whatsnew shown again", AudioFlipWhatsNew:IsShown())
ns.demo = true; ns.WhatsNewSeen(); ns.demo = nil
EXPECT("the tour writes nothing", AudioFlipDB.lastSeenVersion == "1.0.0")

-- A dev build (git describe from the 1.0.0 tag) showing the coming 1.1.0 highlights: the title says 1.1.0.
STUB_VERSION = "v1.0.0-6-gc17101c"
local dev = ns.WhatsNewSince("1.0.0")
EXPECT("dev build: title is the newest shown", ns.WhatsNewTitleVersion(dev) == "1.1.0", ns.WhatsNewTitleVersion(dev))
SAY("whatsnew")
EXPECT("dev build: window title says 1.1.0", (AudioFlipWhatsNew.title:GetText() or ""):find("1.1.0", 1, true), AudioFlipWhatsNew.title:GetText())
-- A fix-only patch after it (no entry of its own) keeps its own number.
STUB_VERSION = "1.1.1"
EXPECT("release 1.1.1 showing 1.1.0 lines: title 1.1.1", ns.WhatsNewTitleVersion(ns.WhatsNewSince("1.0.0")) == "1.1.1")

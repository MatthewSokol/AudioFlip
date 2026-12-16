-- The demo tour (Demo.lua): every step runs, the frames show pretend outputs marked DEMO, flipping and the mixer
-- work on the pretend sound, and nothing real changes: no CVar, no sound restart, no saved setting.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_MasterVolume = "1", "0.5"
-- dropdown menus, so the setup window and the Shift + right-click menu open
UIDropDownMenu_Initialize = function() end
UIDropDownMenu_SetText, UIDropDownMenu_SetWidth = function() end, function() end
ToggleDropDownMenu, CloseDropDownMenus = function() end, function() end
UIDropDownMenu_CreateInfo, UIDropDownMenu_AddButton = function() return {} end, function() end
AudioFlipDB = { setupDone = true, chatLog = "basic", favorites = { DEVICES[2] } }
local ns = LOGIN()
local function Copy(t) local c = {}; for k, v in pairs(t) do c[k] = type(v) == "table" and Copy(v) or v end; return c end
local function Same(a, b)
  if type(a) ~= type(b) then return false end
  if type(a) ~= "table" then return a == b end
  for k, v in pairs(a) do if not Same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end
local cvars, db, restarts = Copy(CVARS), Copy(AudioFlipDB), RESTARTS
local function Has(lines, text)
  for _, l in ipairs(lines) do if l:find(text, 1, true) then return true end end
  return false
end

local said = SAY("demo")
EXPECT("tour starts at step 1", Has(said, "tour 1/7: The setup window"))
EXPECT("setup window open", AudioFlipSetup and AudioFlipSetup:IsShown())
EXPECT("setup window marked DEMO", (AudioFlipSetup.title:GetText() or ""):find("DEMO", 1, true))
EXPECT("tour hides its own Take the tour button", not AudioFlipSetup.tour:IsShown())
SAY("demo shots")
EXPECT("screenshot mode: no DEMO marker", not (AudioFlipSetup.title:GetText() or ""):find("DEMO", 1, true))
EXPECT("screenshot mode: Take the tour shows, as players see it", AudioFlipSetup.tour:IsShown())
SAY("demo shots")
EXPECT("screenshot mode off: button hidden again", not AudioFlipSetup.tour:IsShown())
EXPECT("panel shown", AudioFlipTourPanel:IsShown())
EXPECT("pretend outputs", ns.CurrentName() == "Demo Headphones (USB)", ns.CurrentName())
EXPECT("bar button marked DEMO", ns.broker and ns.broker.text:find("DEMO", 1, true), ns.broker and ns.broker.text)
for step = 2, 7 do
  said = SAY("demo next")
  EXPECT("step " .. step .. " prints", Has(said, ("tour %d/7: "):format(step)))
  if step == 3 then EXPECT("mixer open", AudioFlipVolume:IsShown()); EXPECT("setup closed", not AudioFlipSetup:IsShown()) end
  if step == 4 then
    EXPECT("flip step flipped to the speakers", ns.CurrentName() == "Demo Speakers", ns.CurrentName())
    EXPECT("speakers' own mix came back", ns.IsOn("music") and ns.GetVolume("music") == 0.5, ns.GetVolume("music"))
  end
  if step == 5 then EXPECT("mixer closed", not AudioFlipVolume:IsShown()) end
end
EXPECT("next past the end stays", not Has(SAY("demo next"), "tour 8/"))
-- the player plays with it: none of this is real
SAY("flip"); SAY("volume music 10"); SAY("volume dialog off"); SAY("icon 4 red-speaker"); SAY("log verbose")
CALL("binding volume up", AudioFlip_VolumeUp)
EXPECT("pretend changes work", ns.GetVolume("music") == 0.1)
EXPECT("no real CVar changed", Same(cvars, CVARS))
EXPECT("sound never restarted", RESTARTS == restarts)
EXPECT("saved settings untouched", Same(db, AudioFlipDB))
EXPECT("back works", Has(SAY("demo back"), "tour 6/7"))
EXPECT("jump to a step", Has(SAY("demo mixer"), "tour 3/7"))
EXPECT("unknown step", Has(SAY("demo bogus"), "no tour step 'bogus'"))
EXPECT("list", Has(SAY("demo list"), "setup, bar, mixer, flip, menu, commands, start"))

said = SAY("demo off")
EXPECT("ended", Has(said, "tour ended") and not ns.demo)
EXPECT("panel hidden", not AudioFlipTourPanel:IsShown())
EXPECT("mixer the tour opened is closed", not AudioFlipVolume:IsShown())
EXPECT("real output back", ns.CurrentName() == DEVICES[2], ns.CurrentName())
EXPECT("no DEMO on the bar", not ns.broker.text:find("DEMO", 1, true))
EXPECT("still nothing changed", Same(cvars, CVARS) and Same(db, AudioFlipDB))
EXPECT("off when not running", Has(SAY("demo off"), "isn't running"))
SAY("volume 40")
EXPECT("real changes work again", CVARS.Sound_MasterVolume == "0.4")
EXPECT("help lists demo", Has(SAY("help"), "/aflip demo"))

-- screenshot mode (dev builds only): hides the markers
SAY("demo")
SAY("demo shots")
EXPECT("shots: no DEMO marker", not ns.broker.text:find("DEMO", 1, true))
SAY("demo shots")
EXPECT("shots off: marker back", ns.broker.text:find("DEMO", 1, true))
SAY("demo off")

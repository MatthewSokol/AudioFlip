-- The setup window: opens on the first login; drag icons from the bank onto outputs (or click, then click);
-- drag them off or right-click to take an output out of the rotation; Done stops it opening by itself.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex = "1"

local menus = {}
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_AddButton = function(info) menus[#menus + 1] = info end
UIDropDownMenu_Initialize = function(frame, init) frame.__init = init end
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_SetText = function(frame, text) frame.__ddtext = text end
CloseDropDownMenus = function() end

local ns = LOGIN() -- runs the timers: the first-run window opens
EXPECT("opens on first login", AudioFlipSetup and AudioFlipSetup:IsShown())
EXPECT("bank has the ten icons", #ns.setupBank == 10)
EXPECT("one row per output", #ns.setupRows == 3 and ns.setupRows[2].device == DEVICES[2])
EXPECT("chat log shows off", AudioFlipSetupLog.__ddtext == "Off", AudioFlipSetupLog.__ddtext)

-- The mouse is over one thing at a time.
local over
local function Hover(f)
  if over then rawset(over, "IsMouseOver", nil) end
  over = f
  if f then rawset(f, "IsMouseOver", function() return true end) end
end
local speakers, phones = ns.setupRows[2], ns.setupRows[3]

-- Drag the blue speaker (bank 3) onto the speakers row.
local blue = ns.setupBank[3]
CALL("drag start", blue:GetScript("OnDragStart"), blue)
EXPECT("carrying the blue speaker", ns.CarriedIcon() == "blue-speaker")
Hover(speakers)
CALL("drag stop", blue:GetScript("OnDragStop"), blue)
EXPECT("speakers in the rotation with it", AudioFlipDB.colors[DEVICES[2]] == "blue-speaker" and ns.IsFavorite(DEVICES[2]))
EXPECT("nothing carried after the drop", ns.CarriedIcon() == nil)

-- Click mode: click the gold headphones (bank 8), then click the headphones row.
local gold = ns.setupBank[8]
Hover(gold)
CALL("click icon", gold:GetScript("OnClick"), gold, "LeftButton")
EXPECT("click picks it up", ns.CarriedIcon() == "gold-headphones")
Hover(phones)
CALL("click row", phones:GetScript("OnClick"), phones, "LeftButton")
EXPECT("headphones got it", AudioFlipDB.colors[DEVICES[3]] == "gold-headphones")
EXPECT("rotation has two", #AudioFlipDB.favorites == 2)

-- Clicking a bank icon twice puts it back.
CALL("click", gold:GetScript("OnClick"), gold, "LeftButton")
CALL("click again", gold:GetScript("OnClick"), gold, "LeftButton")
EXPECT("second click cancels", ns.CarriedIcon() == nil)

-- Drag the speakers' icon onto the headphones: it moves (headphones lose gold).
CALL("drag from row", speakers:GetScript("OnDragStart"), speakers)
EXPECT("picked from a row", ns.CarriedIcon() == "blue-speaker")
CALL("drop on headphones", speakers:GetScript("OnDragStop"), speakers)
EXPECT("headphones now blue speaker", AudioFlipDB.colors[DEVICES[3]] == "blue-speaker")
EXPECT("speakers left the rotation", not ns.IsFavorite(DEVICES[2]))

-- Drag the headphones' icon back onto the bank: out of the rotation.
CALL("drag from row", phones:GetScript("OnDragStart"), phones)
Hover(AudioFlipSetup.bankFrame)
CALL("drop on bank", phones:GetScript("OnDragStop"), phones)
EXPECT("dropped on the bank: out", not ns.IsFavorite(DEVICES[3]))

-- Dropping a bank icon on nothing changes nothing.
CALL("drag", gold:GetScript("OnDragStart"), gold)
Hover(nil)
CALL("drop on nothing", gold:GetScript("OnDragStop"), gold)
EXPECT("nothing changed", next(AudioFlipDB.colors) == nil and ns.CarriedIcon() == nil)

-- Right-click an output in the rotation takes it out.
ns.SetColor(DEVICES[2], "red-speaker")
CALL("right-click", speakers:GetScript("OnClick"), speakers, "RightButton")
EXPECT("right-click takes it out", not ns.IsFavorite(DEVICES[2]))

-- Chat log choices: off, basic, verbose (dev build).
menus = {}
AudioFlipSetupLog.__init(AudioFlipSetupLog, 1)
EXPECT("dev build offers verbose", #menus == 3, #menus)
CALL("pick basic", menus[2].func)
EXPECT("chat log basic", ns.ChatLevel() == "basic")

-- Done: closes, and the window no longer opens by itself.
CALL("done", AudioFlipSetup.done:GetScript("OnClick"))
EXPECT("closed", not AudioFlipSetup:IsShown())
EXPECT("setup marked done", AudioFlipDB.setupDone == true)
FIRE("PLAYER_LOGIN"); RUN_TIMERS()
EXPECT("doesn't reopen after Done", not AudioFlipSetup:IsShown())
ns.OpenSetup()
EXPECT("opens on demand", AudioFlipSetup:IsShown())

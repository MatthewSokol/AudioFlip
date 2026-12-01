-- The setup window: opens on the first login, one row per output with its color, Done stops it opening.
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
-- Dropdowns are numbered as made: the chat log one first, then one per row.
LOGDD, ROW1DD, ROW2DD = AudioFlipSetupDropDown1, AudioFlipSetupDropDown2, AudioFlipSetupDropDown3
EXPECT("opens on first login", AudioFlipSetup and AudioFlipSetup:IsShown())
EXPECT("first row dropdown says no icon", ROW1DD.__ddtext == "No icon", ROW1DD.__ddtext)
EXPECT("chat log dropdown shows off", LOGDD.__ddtext == "Off", LOGDD.__ddtext)

-- Open the second row's dropdown (speakers) and pick Green.
menus = {}
ROW2DD.__init(ROW2DD, 1)
EXPECT("row dropdown lists no color + colors", #menus == 1 + #ns.COLORS, #menus)
CALL("pick blue speaker", menus[4].func)
EXPECT("speakers: blue speaker", AudioFlipDB.colors[DEVICES[2]] == "blue-speaker")
EXPECT("row text follows, with the icon", ROW2DD.__ddtext:find("Icon%-blue%-speaker:14") and ROW2DD.__ddtext:find("Blue speaker"), ROW2DD.__ddtext)

-- Chat log choices: off, basic, verbose (dev build).
menus = {}
LOGDD.__init(LOGDD, 1)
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

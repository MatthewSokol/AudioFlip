-- The bar button: its text, tooltip, clicks, volume slider and device menu.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_MasterVolume = "1", "0.5"

-- A menu system that records what it was asked to show.
local menuItems, menuShown = {}, 0
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_AddButton = function(info) menuItems[#menuItems + 1] = info end
UIDropDownMenu_Initialize = function(frame, init) frame.__init = init end
ToggleDropDownMenu = function(_, _, frame) menuShown = menuShown + 1; menuItems = {}; frame.__init(frame, 1) end
CloseDropDownMenus = function() end

local ns = LOGIN()
local obj = LibStub("LibDataBroker-1.1"):GetDataObjectByName("Audio Flip")
EXPECT("data object made", obj ~= nil)
EXPECT("is a data source", obj and obj.type == "data source")
EXPECT("text shows device and volume", obj.text == "Speakers 50%", obj.text)
EXPECT("short name", ns.ShortName("Speakers (Realtek(R) Audio)") == "Speakers")
EXPECT("short name without brackets", ns.ShortName("HDMI Out") == "HDMI Out")

local button = CreateFrame("Button", "TestBarButton")
-- Right-click flips (no favorites: next device); text follows.
CALL("right-click", obj.OnClick, button, "RightButton")
EXPECT("right-click went to the next device", ns.CurrentIndex() == 2)
EXPECT("text follows", obj.text == "Headphones 50%", obj.text)

-- Shift + right-click opens the menu instead of flipping.
IsShiftKeyDown = function() return true end
CALL("shift right-click", obj.OnClick, button, "RightButton")
IsShiftKeyDown = function() return false end
EXPECT("menu shown", menuShown == 1)
EXPECT("still on the same device", ns.CurrentIndex() == 2)
-- 2 titles + 3 devices + 3 color rows + Setup
EXPECT("menu has every device twice, and Setup", #menuItems == 9 and menuItems[9].text == "Setup...", #menuItems)
EXPECT("current device ticked", menuItems[4].checked == true and not menuItems[3].checked)
EXPECT("color rows open a submenu", menuItems[7].hasArrow and menuItems[7].value == DEVICES[2])
CALL("pick speakers", menuItems[3].func)
EXPECT("picked from the menu", ns.CurrentIndex() == 1)
-- The color submenu for speakers: no color, then each color.
menuItems = {}
UIDROPDOWNMENU_MENU_VALUE = DEVICES[2]
AudioFlipMenu.__init(AudioFlipMenu, 2)
EXPECT("submenu: none + every color", #menuItems == 1 + #ns.COLORS, #menuItems)
EXPECT("no color ticked", menuItems[1].checked == true)
CALL("pick blue", menuItems[3].func)
EXPECT("speakers are blue", AudioFlipDB.colors[DEVICES[2]] == "silver-headphones" and ns.IsFavorite(DEVICES[2]))
EXPECT("bar text in blue", obj.text:find("^|cffcce0f2") ~= nil, obj.text)
EXPECT("bar icon is the blue one", obj.icon:find("Icon%-silver%-headphones$") ~= nil, obj.icon)
CALL("headphones blue too", function() ns.SetColor(DEVICES[3], "silver-headphones") end)
EXPECT("a color belongs to one device", not ns.IsFavorite(DEVICES[2]) and AudioFlipDB.colors[DEVICES[3]] == "silver-headphones")
ns.SetColor(DEVICES[3], nil)
ns.SetColor(DEVICES[2], "blue-speaker")
EXPECT("blue speaker has its own icon", obj.icon:find("Icon%-blue%-speaker$") ~= nil, obj.icon)
ns.SetColor(DEVICES[2], nil)
EXPECT("not in the rotation: the main icon", obj.icon == ns.ICON)
ns.SetColor(DEVICES[2], "blue-speaker")

-- Left-click opens the slider; moving it sets and saves the volume.
CALL("left-click", obj.OnClick, button, "LeftButton")
EXPECT("slider open", AudioFlipVolume and AudioFlipVolume:IsShown())
EXPECT("slider at the volume", AudioFlipSlidermaster:GetValue() == 50, AudioFlipSlidermaster:GetValue())
AudioFlipSlidermaster:SetValue(30)
EXPECT("slider sets volume", CVARS.Sound_MasterVolume == "0.3", CVARS.Sound_MasterVolume)
EXPECT("saved for this device", AudioFlipDB.volumes[DEVICES[2]].master == 0.3)
EXPECT("bar text follows", obj.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") == "Speakers 30%", obj.text)
CALL("wheel", AudioFlipSlidermaster:GetScript("OnMouseWheel"), AudioFlipSlidermaster, 1)
EXPECT("wheel up 5%", CVARS.Sound_MasterVolume == "0.35", CVARS.Sound_MasterVolume)
CALL("left-click again", obj.OnClick, button, "LeftButton")
EXPECT("second left-click closes it", not AudioFlipVolume:IsShown())
EXPECT("Escape closes it", UISpecialFrames[1] == "AudioFlipVolume")

local lines = {}
local tt = { AddLine = function(_, t) lines[#lines + 1] = t end,
  AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. ": " .. b end }
CALL("tooltip", obj.OnTooltipShow, tt)
EXPECT("tooltip names the device", lines[2] == "Device: " .. DEVICES[2], lines[2])
EXPECT("tooltip lists favorites in color", lines[8] == "Rotation: " .. ns.Colored(DEVICES[2], "Speakers"), lines[8])
EXPECT("tooltip has every channel", lines[3] == "Master: 35%" and lines[5]:find("^Music: ") ~= nil, lines[3])

-- A flip while the tooltip is open refills it (the bar addon asks for it only once, when it shows it).
local owner = CreateFrame("Button", "TestTipOwner")
local live = {}
local tip = { shown = true, AddLine = function(_, t) live[#live + 1] = t end,
  AddDoubleLine = function(_, a, b) live[#live + 1] = a .. ": " .. b end,
  ClearLines = function() live = {} end, Show = function(self) self.shown = true end,
  IsShown = function(self) return self.shown end, GetOwner = function() return owner end }
CALL("tooltip shown", obj.OnTooltipShow, tip)
local before = live[2]
ns.Flip()
EXPECT("open tooltip refilled after a flip", live[2] ~= before and live[2] == "Device: " .. ns.CurrentName(), live[2])
tip.shown = false
local hidden = live[2]
ns.Flip()
EXPECT("a hidden tooltip is left alone", live[2] == hidden)

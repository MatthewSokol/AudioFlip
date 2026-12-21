-- Minimal WoW Forever (16001) API stubs: enough to load AudioFlip, switch sound devices and run its slash
-- commands. Smoke scripts set DEVICES, CVARS and AudioFlipDB as they need, call LOGIN(), then use SAY().

-- Only events that exist on Forever: registering an unknown event throws in game and stops the file loading,
-- so the stub does the same.
KNOWN_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true, PLAYER_LOGOUT = true, PLAYER_ENTERING_WORLD = true,
  PLAYER_REGEN_ENABLED = true }

-- Everything printed is kept in CHAT (one entry per print) as well as shown.
CHAT = {}
local realPrint = print
print = function(...)
  local parts = {}
  for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
  CHAT[#CHAT + 1] = table.concat(parts, " ")
  realPrint(...)
end

local frames = {}
local function stub(name)
  local o = { __name = name }
  return setmetatable(o, { __index = function(t, k)
    return function(self, ...)
      local a = { ... }
      if k == "CreateTexture" or k == "CreateFontString" then return stub(name .. "." .. k) end
      if k == "GetText" then return rawget(t, "__text") end
      if k == "SetText" then rawset(t, "__text", a[1]); return end
      if k == "GetValue" then return rawget(t, "__value") or 0 end
      if k == "SetValue" then
        rawset(t, "__value", a[1])
        local fn = rawget(t, "__s_OnValueChanged")
        if fn then fn(t, a[1], true) end
        return
      end
      if k == "SetChecked" then rawset(t, "__checked", a[1] and true or false); return end
      if k == "GetChecked" then return rawget(t, "__checked") or false end
      if k == "IsShown" or k == "IsVisible" then return rawget(t, "__shown") or false end
      if k == "Show" then rawset(t, "__shown", true); return end
      if k == "SetShown" then rawset(t, "__shown", a[1] and true or false); return end
      if k == "Hide" then
        local was = rawget(t, "__shown")
        rawset(t, "__shown", false)
        local fn = rawget(t, "__s_OnHide")
        if was and fn then fn(t) end -- as in game: OnHide runs when a shown frame hides
        return
      end
      if k == "GetName" then return name end
      if k == "SetScript" then rawset(t, "__s_" .. a[1], a[2]); return end
      if k == "GetScript" then return rawget(t, "__s_" .. a[1]) end
      if k == "RegisterEvent" then
        if not KNOWN_EVENTS[a[1]] then error("Frame:RegisterEvent(): Attempt to register unknown event \"" .. tostring(a[1]) .. "\"", 2) end
        local ev = rawget(t, "__ev") or {}; ev[a[1]] = true; rawset(t, "__ev", ev); return
      end
      if k == "UnregisterEvent" then local ev = rawget(t, "__ev"); if ev then ev[a[1]] = nil end return end
      return nil
    end
  end })
end
STUBFRAME = stub

function CreateFrame(kind, name)
  local f = stub(name or kind)
  frames[#frames + 1] = f
  if name then _G[name] = f end
  return f
end

function FIRE(event, ...)
  for _, f in ipairs(frames) do
    local ev, fn = rawget(f, "__ev"), rawget(f, "__s_OnEvent")
    if ev and ev[event] and fn then
      local ok, err = xpcall(fn, debug.traceback, f, event, ...)
      if not ok then print("ERROR in " .. event .. ": " .. err) end
    end
  end
end

function CALL(label, fn, ...)
  if type(fn) ~= "function" then return print("ERROR " .. label .. ": not a function") end
  local ok, err = xpcall(fn, debug.traceback, ...)
  if not ok then print("ERROR " .. label .. ": " .. err) end
end
function EXPECT(label, cond, detail)
  print((cond and "ok    " or "FAIL  ") .. label .. ((not cond and detail) and (": " .. tostring(detail)) or ""))
end

-- C_Timer: callbacks queue up; RUN_TIMERS() drains them (including ones they add), like time passing.
local timers = {}
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
function RUN_TIMERS()
  local n = 0
  while #timers > 0 and n < 1000 do
    local fn = table.remove(timers, 1); n = n + 1
    local ok, err = xpcall(fn, debug.traceback)
    if not ok then print("ERROR in timer: " .. err) end
  end
end

-- Sound: DEVICES[1] is driver index 0 ("System Default" in game). CVars are strings, as in game.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS = { Sound_OutputDriverIndex = "0", Sound_MasterVolume = "1", Sound_SFXVolume = "1", Sound_MusicVolume = "0.4",
  Sound_AmbienceVolume = "0.6", Sound_DialogVolume = "1", Sound_EnableAllSound = "1", Sound_EnableSFX = "1",
  Sound_EnableMusic = "1", Sound_EnableAmbience = "1", Sound_EnableDialog = "1" }
RESTARTS = 0
function GetCVar(k) return CVARS[k] end
function SetCVar(k, v) CVARS[k] = tostring(v) end
function Sound_GameSystem_GetNumOutputDrivers() return #DEVICES end
function Sound_GameSystem_GetOutputDriverNameByIndex(i) return DEVICES[(tonumber(i) or -1) + 1] end
function Sound_GameSystem_RestartSoundSystem() RESTARTS = RESTARTS + 1 end

UIParent = CreateFrame("Frame", "UIParent")
GameTooltip = CreateFrame("GameTooltip", "GameTooltip")
local no = function() return false end
IsControlKeyDown, IsAltKeyDown, IsShiftKeyDown = no, no, no
InCombatLockdown = no
SlashCmdList = {}
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
unpack = table.unpack
strmatch, format = string.match, string.format
tinsert, tremove = table.insert, table.remove
securecallfunction = function(fn, ...) return fn(...) end

STUB_VERSION = "v0.1.0-1-gabc1234" -- a dev build (git describe output)
C_AddOns = {
  GetAddOnMetadata = function(_, key) return key == "Version" and STUB_VERSION or nil end,
}

-- Globals AudioFlip checks for on purpose; reading them while they're nil is fine.
local OPTIONAL = { BINDINGS_XML = true, AudioFlipDB = true, LibStub = true, LibDataBroker = true, Settings = true, AddonCompartmentFrame = true,
  UIDropDownMenu_Initialize = true, CloseDropDownMenus = true, ToggleDropDownMenu = true,
  UIDropDownMenu_CreateInfo = true, UIDropDownMenu_AddButton = true, BackdropTemplateMixin = true,
  UIDROPDOWNMENU_MENU_VALUE = true, UIDropDownMenu_SetWidth = true, UIDropDownMenu_SetText = true, LagLens = true }
UISpecialFrames = {}
STUB_NOW = 1000
function GetTimePreciseSec() STUB_NOW = STUB_NOW + 0.012; return STUB_NOW end
setmetatable(_G, { __index = function(_, k)
  if OPTIONAL[k] then return nil end
  print("UNDEFINED global read: " .. tostring(k))
end })

function LOAD_ADDON()
  local ns = {}
  for _, f in ipairs(ADDON_FILES) do
    local chunk, err = load(f.src, "@" .. f.name)
    if not chunk then
      print("COMPILE ERROR " .. err)
    else
      local ok, e = xpcall(chunk, debug.traceback, ADDON_NAME, ns)
      if not ok then print("LOAD ERROR " .. f.name .. ": " .. e) end
    end
  end
  return ns
end

function LOGIN()
  local ns = LOAD_ADDON()
  FIRE("ADDON_LOADED", ADDON_NAME)
  FIRE("PLAYER_LOGIN")
  RUN_TIMERS()
  return ns
end

-- SAY("help"): runs /aflip help and returns what it printed, one line per entry.
function SAY(msg)
  local before = #CHAT
  CALL("/aflip " .. msg, SlashCmdList.AUDIOFLIP, msg)
  RUN_TIMERS()
  local said = {}
  for i = before + 1, #CHAT do said[#said + 1] = CHAT[i] end
  return said
end

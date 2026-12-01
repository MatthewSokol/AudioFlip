-- Slash commands and key binding functions.
DEVICES = { "System Default", "Speakers (Test Audio)", "Headphones (Test USB)" }
CVARS.Sound_OutputDriverIndex, CVARS.Sound_MasterVolume = "1", "0.5"
local ns = LOGIN()
AudioFlipDB.setupDone = true

local function Has(lines, text)
  for _, l in ipairs(lines) do if l:find(text, 1, true) then return true end end
  return false
end

EXPECT("help lists settings", Has(SAY("help"), "/aflip settings"))
EXPECT("unknown word", Has(SAY("bogus"), "Unknown command 'bogus': /aflip help lists them."))
EXPECT("list shows outputs", Has(SAY("list"), "3. Headphones (Test USB)"))
SAY("use 3")
EXPECT("use by number", ns.CurrentIndex() == 2)
SAY("use speak")
EXPECT("use by part of a name", ns.CurrentIndex() == 1)
EXPECT("use: nothing found", Has(SAY("use 9"), "usage: /aflip use"))

SAY("volume 40")
EXPECT("volume 40", ns.GetVolume() == 0.4, ns.GetVolume())
SAY("volume +10")
EXPECT("volume +10", ns.GetVolume() == 0.5, ns.GetVolume())
SAY("down")
EXPECT("down 5%", ns.GetVolume() == 0.45, ns.GetVolume())
EXPECT("volume shows it", Has(SAY("vol"), "45%"))
EXPECT("bad volume", Has(SAY("volume loud"), "usage: /aflip volume"))

SAY("icon 2 red-speaker"); SAY("color 3 gold-headphones")
EXPECT("icon by number (color still works)", ns.ColorOf(DEVICES[2]).key == "red-speaker" and ns.IsFavorite(DEVICES[3]))
EXPECT("bad icon", Has(SAY("icon 2 pink"), "usage: /aflip icon"))
SAY("flip")
EXPECT("flip to the next favorite", ns.CurrentIndex() == 2)
SAY("icon 3 none")
EXPECT("color none un-favorites", not ns.IsFavorite(DEVICES[3]))

EXPECT("log shows the level", Has(SAY("log"), "chat log: off."))
SAY("log verbose")
EXPECT("log verbose", ns.ChatLevel() == "verbose")
EXPECT("bad log level", Has(SAY("log loud"), "usage: /aflip log"))

for _, word in ipairs({ "", "settings", "options" }) do
  CALL("/aflip " .. word, SlashCmdList.AUDIOFLIP, word)
end
EXPECT("bindings: XML file present", BINDINGS_XML and BINDINGS_XML:find("AudioFlip_Flip()", 1, true))
for _, fn in ipairs({ "AudioFlip_Flip", "AudioFlip_VolumeUp", "AudioFlip_VolumeDown", "AudioFlip_Slider" }) do
  EXPECT("binding function " .. fn, type(rawget(_G, fn)) == "function")
  EXPECT("bindings call " .. fn, BINDINGS_XML:find(fn .. "()", 1, true) ~= nil)
end
EXPECT("headphones came back at their own 50%", ns.GetVolume() == 0.5, ns.GetVolume())
SAY("up")
CALL("binding volume up", AudioFlip_VolumeUp)
EXPECT("up and binding: +5% each", ns.GetVolume() == 0.6, ns.GetVolume())
SAY("volume music 30")
EXPECT("volume music 30", CVARS.Sound_MusicVolume == "0.3", CVARS.Sound_MusicVolume)
SAY("volume dialog off")
EXPECT("volume dialog off", CVARS.Sound_EnableDialog == "0")
EXPECT("volume lists every channel", Has(SAY("volume"), "Dialog 100% (off)"))
EXPECT("bad channel value", Has(SAY("volume music loud"), "usage: /aflip volume"))

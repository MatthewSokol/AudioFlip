-- Loads the addon on a fresh install: no errors, defaults filled in, chat logging off and silent.
local ns = LOGIN()
local printed = #CHAT
EXPECT("nothing printed at login", printed == 0, CHAT[1])
EXPECT("saved settings made", type(AudioFlipDB) == "table")
EXPECT("volumes table", type(AudioFlipDB.volumes) == "table")
EXPECT("favorites table", type(AudioFlipDB.favorites) == "table")
EXPECT("chat log off on a fresh install", ns.ChatLevel() == "off", ns.ChatLevel())
EXPECT("git describe is a dev build", ns.IsDevBuild("v0.1.0-1-gabc1234"))
EXPECT("v1.2.0 is a release", not ns.IsDevBuild("v1.2.0"))
EXPECT("unfilled version is a dev build", ns.IsDevBuild("@project-version@"))
EXPECT("LibDataBroker loaded", LibStub and LibStub("LibDataBroker-1.1", true) ~= nil)

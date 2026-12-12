-- A fresh install: the setup window is the welcome (with Take the tour); What's new doesn't show, and the version
-- is saved as seen. An upgrade with the setup window still open waits for it to close.
STUB_VERSION = "1.1.0"
UIDropDownMenu_Initialize = function() end
UIDropDownMenu_SetText, UIDropDownMenu_SetWidth = function() end, function() end
local ns = LOGIN() -- no AudioFlipDB: a fresh install
EXPECT("fresh: setup window opens (the welcome)", AudioFlipSetup and AudioFlipSetup:IsShown())
EXPECT("fresh: it has Take the tour", AudioFlipSetup.tour and AudioFlipSetup.tour:GetText() == "Take the tour")
FIRE("PLAYER_ENTERING_WORLD"); RUN_TIMERS()
EXPECT("fresh: no What's new", not (rawget(_G, "AudioFlipWhatsNew") and AudioFlipWhatsNew:IsShown()))
EXPECT("fresh: version saved as seen", AudioFlipDB.lastSeenVersion == "1.1.0", AudioFlipDB.lastSeenVersion)
CALL("Take the tour", AudioFlipSetup.tour:GetScript("OnClick"))
EXPECT("Take the tour: the tour runs", ns.demo == true)
EXPECT("Take the tour: from step 1", AudioFlipTourPanel.count:GetText() == "1/7", AudioFlipTourPanel.count:GetText())
ns.DemoStop()

-- An upgrade where the setup window is open (Done never pressed): What's new waits for it.
AudioFlipDB.lastSeenVersion, ns.freshInstall = "1.0.0", nil
ns.OpenSetup()
CALL("offer", ns.WhatsNewOffer); RUN_TIMERS()
EXPECT("waits for the setup window", not (rawget(_G, "AudioFlipWhatsNew") and AudioFlipWhatsNew:IsShown()))
AudioFlipSetup:Hide(); RUN_TIMERS()
EXPECT("shows once it closes", rawget(_G, "AudioFlipWhatsNew") and AudioFlipWhatsNew:IsShown())

-- Dev builds only (the .toc loads this file inside a do-not-package block; .pkgmeta ignores it, package.ps1 leaves
-- it out and tools/check-zip.js fails a zip that has it): /aflip demo shots hides the DEMO markers for listing
-- screenshots.
local _, ns = ...

function ns.DemoShots()
    if not ns.demo then ns.Print("start the tour first (/aflip demo), then /aflip demo shots."); return end
    ns.demoShots = not ns.demoShots
    ns.Changed()
    ns.Print("screenshot mode " .. (ns.demoShots and "on: DEMO markers hidden" or "off: DEMO markers shown") .. ".")
end

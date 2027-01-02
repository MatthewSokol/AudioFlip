# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-19: gallery, description and listing settings (plan section 3)

- **Plan:** CurseForge update plan page, section 3 (project 1845609):
  - 3.1.1 delete gallery image `flip-png.png`
  - 3.1.2 delete gallery image `setup-png.png`
  - 3.1.3 delete gallery image `mixer-png.png`
  - 3.1.4 delete gallery image `tooltip-png.png`
  - 3.1.5 delete gallery image `menu-png.png`
  - 3.2.1 upload `01 - flip.gif`: title "Flip in action", caption "Right-click the bar button with its tooltip open: the sound flips, and the button and tooltip follow.", featured
  - 3.2.2 upload `02 - flip.png`: title "Flip between outputs", caption "Right-click the bar button: the sound flips between your outputs, and the icon and color follow."
  - 3.2.3 upload `03 - setup.png`: title "Setup", caption "Drag an icon onto each output you use: those are your rotation."
  - 3.2.4 upload `04 - mixer.png`: title "Mixer", caption "Left-click: each output keeps its own Master, Effects, Music, Ambience and Dialog."
  - 3.2.5 upload `05 - tooltip.png`: title "Tooltip", caption "Hover: the output in use, every channel, and your rotation."
  - 3.2.6 upload `06 - menu.png`: title "Output menu", caption "Shift + right-click: pick any output, or change its icon."
  - 3.2.7 upload `07 - demo.png`: title "Demo tour", caption "/aflip demo: a two-minute tour of every feature on pretend outputs; nothing is saved."
  - 3.3.1 replace the description with the approved text (4,274 characters; shown as a diff against the live text)
  - 3.4.1 File: AudioFlip 1.1.0 (file 10428597): set Release type to Release and Display name to "AudioFlip 1.1.0" (three promote runs reported success, but the live page still shows Beta)
  - 3.4.2 Relations: add Embedded Library LibStub
  - 3.4.3 Relations: add Embedded Library CallbackHandler-1.0
  - 3.4.4 Relations: add Embedded Library LibDataBroker-1.1
  - 3.4.5 Relations: add Optional Dependency Titan Panel
  - 3.4.6 Relations: add Optional Dependency Bazooka
- **Approved:** 19 of 19 rows ticked on the plan page and "Proceed with UI driven update" clicked 2026-12-19 18:50 UTC (ticked content matched each row's hash). Then every row of sections 3-15 was approved in chat: "Ok all are approved, run them all then give me the validation page".
- **Backup:** `docs/curseforge-backup/2026-12-19/`: the live description, gallery (images, titles, captions, featured), relations and general settings as read at 19:12 UTC, before any change.
- **Done (2026-12-19, after the backup above; finished by 20:10 UTC):** signed in and on project 1845609 checked first; then:
  - 3.1.1-3.1.5 deleted 5 (server list empty)
  - 3.2.1-3.2.7 uploaded 7, titles/captions/featured read back twice
  - 3.3.1 description saved, words and URLs match after reload
  - 3.4.1 no change needed: 1.1.0 already Release, name AudioFlip 1.1.0
  - 3.4.2-3.4.6 relations saved, reload lists LibStub, CallbackHandler-1.0, LibDataBroker-1.1 (Embedded), Titan Panel, Bazooka (Optional)
- **Not done:** nothing skipped.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1845609): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/AudioFlip; Source → Source Code: GitHub, https://github.com/MatthewSokol/AudioFlip; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/AudioFlip; source host GitHub, https://github.com/MatthewSokol/AudioFlip, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.

## 2027-01-02: LagLens default relation (project 1845609)

- **Plan:** https://claude.ai/artifact/7HSTQCUjorZvWipuGTATEA, rows 11.1:
  - 11.1 LagLens (1888231) as an Optional Dependency by default
- **Approved:** every row ticked and "Proceed with UI driven update" clicked 2027-01-02 02:16:46 UTC; what was ticked matched each row.
- **Backup:** `docs/curseforge-backup/2027-01-02/`: description, summary, relations and newest files, read 02:35:51 UTC, before any change.
- **Done (project id and sign-in checked first):**
  - 11.1 saved and read back 02:38:50 UTC; the other five relations are unchanged.
- **Not done:** nothing in the plan. Adding the relations to the 1.1.0 file was not in the plan and was not done.
- **Public pages:** at 02:54 UTC, signed out, the relations page listed nothing, as it reads the newest file (1.1.0), which has no relations of its own. The defaults show from the next upload on.
- **Validation:** https://claude.ai/artifact/PixM95DRUgK2aeUt25GbRp, section 12, pending the user's check.

# Release testing checklist

The standing next-release checklist. Each unit of work adds its own group under 2 when it starts, so this
always holds everything the next release needs tested. Rows you can try during normal play are also queued
in Mod Todo.

**Waiting since the last release** (1.0.0): **1 change, 4 rows** (2.2).

**Build under test:** top of the stack `docs/demo-whats-new` (PRs #20 to #23), installed 2026-12-12.

Tags: **auto executed** (Claude runs it), **auto validated** (a check proves it). Untagged rows are yours.

## 1 Automated checks

- [x] 1.1 `pipeline.js loop` passes: brackets, TOC lists every file, smoke tests, installed copy matches. *auto executed · after every edit; auto validated*

## 2 Changes

### 2.1 Bar button, rotation icons, setup window, commands (#1 to #8) [beta]

- [ ] 2.1.1 After a full game restart, no Lua errors from Audio Flip at login (`/console scriptErrors 1`). *auto validated (BugGrabber)* [backlog] [P2]
- [ ] 2.1.2 About 3 seconds after the first login, the setup window opens: the Audio Flip icon, the intro, a bank of ten icons, one row per output (the one in use marked) with an empty slot, Chat log, Done. [backlog] [P3]
- [ ] 2.1.3 In the setup window, drag an icon from the bank onto one output, and click another icon then another output: each row shows its icon, and used icons dim in the bank. Drag one row's icon onto another row (it moves), drag one back onto the bank (out of the rotation), right-click a row (out). [backlog] [P3]
- [ ] 2.1.4 Press Done, `/reload`: the window doesn't open again. `/aflip` and `/aflip settings` open it. [backlog] [P3]
- [ ] 2.1.5 Titan Panel shows an "Audio Flip" button (Titan's plugin menu > Data Broker, or it's already there): the icon, then the output in use with its icon, its name in that color, then its volume. [backlog] [P3]
- [ ] 2.1.6 Right-click the button: the sound moves to the other output in your rotation (you hear it switch), and the icon, text and color follow. Right-click again: back. [backlog] [P3]
- [ ] 2.1.7 Left-click the button: the mixer opens by the button with five rows (Master, Effects, Music, Ambience, Dialog), each a box and a slider. Drag a slider: that channel gets louder or quieter (the bar % follows Master). The mouse wheel on a slider moves 5%. Untick a box: that channel goes silent. Escape or a second left-click closes it. [backlog] [P3]
- [ ] 2.1.8 Give speakers and headphones different mixes (e.g. music low on speakers, Dialog off on headphones), then right-click back and forth: each output comes back with its whole mix. [backlog] [P3]
- [ ] 2.1.9 Change the volume with the game's own Sound settings, flip away and back: the game-slider volume came back. [backlog] [P3]
- [ ] 2.1.10 Shift + right-click the button: a menu of every output in its color with its saved volume (pick one switches), a Rotation section with an icon submenu per output, and Setup... at the bottom. [backlog] [P3]
- [ ] 2.1.11 Hover the button: the output, volume, the rotation in its colors, and the three click hints. [backlog] [P3]
- [ ] 2.1.12 `/aflip list`, `/aflip use 2`, `/aflip flip`, `/aflip volume 40`, `/aflip up`, `/aflip icon 2 blue-speaker` each do what `/aflip help` says. [backlog] [P3]
- [ ] 2.1.13 Key bindings (Options > Keybindings > AddOns > Audio Flip): flip, volume up, volume down, slider each work. [backlog] [P3]
- [ ] 2.1.14 With Bazooka (if you use it): the same button shows there, and the three clicks work the same. [backlog] [P4]
- [ ] 2.1.15 `/aflip volume` lists the five channels; `/aflip volume music 30` and `/aflip volume dialog off` change them. [backlog] [P3]

### 2.2 Demo tour and What's new (#20 to #23) [beta]

- [x] 2.2.21.1 After a full game restart, `/aflip demo`: the tour panel opens beside the setup window (DEMO in both titles) with pretend outputs; Next through all 7 steps: the mixer, the flip to Demo Speakers (Music back on at 50%), the Shift + right-click menu, the bar button text says DEMO. [backlog] [P2]
- [x] 2.2.21.2 During the tour, right-click the bar button, move a mixer slider, `/aflip volume 10`: your real sound never changes (no switch, no volume change). End tour: your own output, mix and settings are back. [backlog] [P2]
- [x] 2.2.22.1 After the full restart onto this build, about 5 s after login: the What's new window (1.1.0: the demo tour and this window), Take the tour starts step 1/7; `/reload` doesn't show it again; `/aflip whatsnew` does. [backlog] [P2]
- [ ] 2.2.22.2 Fresh install (clean profile): the setup window opens with a Take the tour button, and no What's new window. *needs a clean install* [backlog] [P3]

### 2.3 Fixes from screenshot review (#24, #26) [beta]

- [ ] 2.3.1 Hover the bar button so its tooltip shows, then right-click without moving the mouse: the tooltip switches to the other output (Device and Master follow the button). [backlog] [P2]
- [ ] 2.3.2 Open the mixer over a busy scene (bright spell effects or another addon's text behind it): nothing shows through behind the sliders. [backlog] [P2]

### 2.4 LagLens context [beta]

- [ ] 2.4.1 With LagLens on, right-click the bar button twice (flip and back), then `/laglens api`: Audio Flip is listed with outputs, rotation, soundRestarts 2 and lastRestartMs; no Lua errors. [beta] [P1]
- [ ] 2.4.3 With LagLens on, flip a few times until a hitch snapshot is taken, then `/laglens`: the snapshot shows the mark "sound restart: 0.xx s" right after "sound system restarted", about as long as the slow frame. [release] [P2]
- [ ] 2.4.2 Without LagLens (disabled at character select): flipping works as before, no Lua errors. [release] [P2]

### 2.5 Output found by name after Windows changes its default [beta]

- [ ] 2.5.1 In Windows, make another output the default (Sound settings), start the game, then `/dump GetCVar("Sound_OutputDriverIndex"), GetCVar("Sound_OutputDriverName")`: note both, and which output plays. The name is not nil. Then pick another output in the game's own Options (Sound) and `/dump` again: both values name the new output. [beta] [P1]
- [ ] 2.5.2 Then right-click the bar button: it switches to the other output in your rotation (you hear it change), and the tooltip names it. Flip back: each output has its own mix (`/aflip` mixer). No Lua errors. [beta] [P1]

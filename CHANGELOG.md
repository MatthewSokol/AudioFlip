# Changelog

## [Unreleased]

### Added

- **LagLens context:** with LagLens installed, each switch of the sound output shows in its lag reports (the game restarts its sound system then, which can stall it for a moment), with how long the restart took, how many outputs there are and how many are in your rotation. Nothing changes without LagLens.

### Fixed

- **Outputs after Windows changes its default:** Audio Flip now finds the output in use by its name. Before, a flip after Windows changed its default output could save your volumes under the wrong output (overwriting its own mix) or switch to the output already in use.

## [1.1.0] - 2026-12-19

### Fixed

- **Bar tooltip:** it now updates while open, so a right-click flip no longer leaves it showing the output you just left.
- **Solid backgrounds:** the mixer, the setup window and the tour panels no longer let other addons' text or the HUD show through.

### Added

- **A demo tour:** `/aflip demo` shows every feature in two minutes, in the real setup window, mixer, menu and bar button, on pretend outputs. A small panel steps you through (Back, Next, End tour); every Audio Flip frame says DEMO while it runs, your real sound never changes, and nothing is saved.
- **What's new after each update:** a small window with the highlights of each version since the one you last saw, and a Take the tour button. `/aflip whatsnew` shows it again. On a fresh install the setup window welcomes you, now with its own Take the tour button.

### Known issues

- Released without an in-game test pass: the demo tour, the What's new window, the tooltip refresh and the solid mixer background passed the automated tests but haven't been checked in game yet.

## [1.0.0] - 2026-12-12

### Changed
- First full release. The same features as the 0.1.1 Beta: each output keeps its own mix, one of ten icons puts an output in your rotation, the setup window, the Titan Panel and Bazooka bar button, slash commands and key bindings.

## [0.1.1] - 2026-12-02

### Fixed

- **First upload:** 0.1.0's release build stopped before reaching CurseForge, so this is the first version there. It has everything in 0.1.0:
  - A bar button for Titan Panel and Bazooka (any LibDataBroker display): left-click for the mixer, right-click to flip to the next output in your rotation, Shift + right-click for a menu of every output and its icon.
  - Each output keeps its own mix: Master, Effects, Music, Ambience and Dialog volumes, and which of them are on. Left-click the bar button for the mixer.
  - Give an output one of ten icons (a speaker or headphones in five colors) to put it in your rotation: the bar shows the output in use with its icon and in its color.
  - A setup window on first login: drag icons from a bank onto your outputs (or click, then click) to build your rotation; drag them off or right-click to take an output out. Also the chat log level. Shift + right-click > Setup opens it again.
  - Slash commands (`/aflip flip`, `list`, `use`, `icon`, `volume`, `up`, `down`, `log`) and key bindings for flip, volume up and down, and the slider.

## [0.1.0] - 2026-12-02

### Added

- A bar button for Titan Panel and Bazooka (any LibDataBroker display): left-click for the mixer, right-click to flip to the next output in your rotation, Shift + right-click for a menu of every output and its icon.
- Each output keeps its own mix: Master, Effects, Music, Ambience and Dialog volumes, and which of them are on. Left-click the bar button for the mixer.
- Give an output one of ten icons (a speaker or headphones in five colors) to put it in your rotation: the bar shows the output in use with its icon and in its color.
- A setup window on first login: drag icons from a bank onto your outputs (or click, then click) to build your rotation; drag them off or right-click to take an output out. Also the chat log level. Shift + right-click > Setup opens it again.
- Slash commands (`/aflip flip`, `list`, `use`, `icon`, `volume`, `up`, `down`, `log`) and key bindings for flip, volume up and down, and the slider.


# Audio Flip

WoW **Forever** addon (interface 16001). The addon lives in `AudioFlip/`; `README.md` documents its features.

## Workflow

Follow the `wow-mod-dev` skill after every edit. Chat logging: `/aflip log off|basic|verbose`.

- Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after edits,
  `candidate` at merge, `prep` for a release). Versions come from the tag (the `.toc` says `@project-version@`);
  changes go under `## [Unreleased]` in `CHANGELOG.md`.
- Tests: `node tools/harness.js tools/smoke-*.lua` (Lua VM with stubbed WoW API; setup once: `cd tools && npm install`).
- Devices are remembered by name, not driver index: indexes shift when a device is plugged in or out.
- Screenshots for public pages must not show character, player, guild or realm names.

## Demo

`/aflip demo` (`AudioFlip/Demo.lua`) swaps `ns.src` (the game's sound, `Devices.lua`) for pretend outputs and
`ns.DB()` for made-up settings, so flipping, the mixer and icons all work in the tour without touching real
sound or SavedVariables. The guard: while `ns.demo` is set, `ns.gameSource` refuses every CVar change and sound
restart (`tools/smoke-demo-guard.lua`). Every frame's title gets `ns.DemoTag()`; `/aflip demo shots`
(`DemoShots.lua`, dev builds only) hides it.

| Step | Shows | Screenshot |
|---|---|---|
| `setup` | Setup window: icon bank, three pretend outputs, two in the rotation | setup.png |
| `bar` | Bar button text and tooltip on Demo Headphones | tooltip.png |
| `mixer` | Mixer: headphones' mix, Music off | mixer.png |
| `flip` | The tour flips to Demo Speakers: their own mix comes back | flip.png |
| `menu` | Shift + right-click menu | menu.png |
| `commands` | Chat commands and key bindings (no frame) | - |
| `start` | How to start for real, how to replay (no frame) | - |

Welcome: the setup window opens by itself on a fresh install and has a Take the tour button, so it is the welcome;
`WhatsNew.lua` saves the version as seen on a fresh install and shows only after updates.

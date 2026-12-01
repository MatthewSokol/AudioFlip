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

# Backlog

Work to pick from. One line per item: `- [ ] P3 **Title:** what and why (source; level)`. P0-P5 priority; untagged counts as P3.

## Inbox

## Next

- [ ] P2 **CurseForge: LagLens relation on the 1.2.0 file:** LagLens is now a default Optional Dependency (PR #33). After the 1.2.0 upload, check that its file carries all six default relations (the API upload sends none itself); then close this line. (LagLens 1.0.0; none)
- [ ] P2 **Output found by name:** after Windows changes its default output, the game keeps the old number, so a flip saved volumes under the wrong output or went to the one in use. Fix on `fix/output-by-name`; waits on in-game rows 2.5.1-2.5.2. (Perf Tuning review; patch)
- [ ] P3 **Profiles per output (1.1.0):** one output in the rotation more than once with different mixes (Speakers, Speakers loud, Speakers quiet dialog). Each profile has its own icon and mix; flipping between two profiles of the same output only applies the mix (no sound restart). Setup: rows per profile, + button to add one. Saved data changes from one mix per output to a list per output. (user idea; minor)

## Later


## Done

- [x] **CurseForge: 1.1.0 shown as a Beta after promote:** the change showed up later; the live file is "AudioFlip 1.1.0", Release.
- [x] **Feature status section:** the README has Released / In Beta sections (feature-status.js --write, at 1.1.0).

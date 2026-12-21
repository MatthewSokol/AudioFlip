# Audio Flip

Switch the game's sound output between speakers and headphones from a button on Titan Panel or Bazooka, and
each output keeps its own volume. For WoW Forever.

![Right-click flips the bar button between speakers and headphones](docs/screenshots/flip.gif)

*Right-click the bar button: the sound flips between your outputs, and the icon and color follow.*

## What makes Audio Flip different

- It lives on your bar. Good sound-device switchers already exist, but none of them sit on Titan Panel or
  Bazooka; Audio Flip is a Broker button, so it does.
- Right-click flips between just the outputs in your rotation, not every device Windows knows about.
- Each output has its own icon on the bar, so you see at a glance which one is on.
- Each output comes back with its own mix (master, effects, music, ambience, dialog, and which are on), however
  you changed it.

## Setup

New here? Type `/aflip demo` for a two-minute tour of every feature, on pretend outputs: your real sound
never changes.

![The demo tour beside the mixer](docs/screenshots/demo.png)

*The tour steps through the real windows on pretend outputs; nothing is saved.*

The first time you log in, Audio Flip shows a bank of icons and your outputs. Drag an icon onto each output you
use (or click the icon, then the output): those are your rotation. Drag an icon to another output to move it,
back onto the bank or right-click the output to take it out. Press Done, and you're set.

![The setup window: a bank of ten icons above your outputs](docs/screenshots/setup.png)

*Drag an icon onto each output you use: those are your rotation.*

Ten icons: a speaker and headphones in each of silver, blue, purple, gold and red.

## On the bar

- **Left-click:** a mixer for the output you're using: Master, Effects, Music, Ambience and Dialog, each with
  a slider (the mouse wheel works on it too) and an on/off box. The whole mix is saved for that output.
- **Right-click:** flip to the next output in your rotation, with the mix you last used on it.
- **Shift + right-click:** a menu of every output: pick one, or change its icon. Setup... reopens the setup
  window.
- **Hover:** the output, every channel's volume and your rotation.

![The mixer](docs/screenshots/mixer.png)

*Left-click: each output keeps its own Master, Effects, Music, Ambience and Dialog.*

![The tooltip](docs/screenshots/tooltip.png)

*Hover: the output in use, every channel, and your rotation.*

![The Shift + right-click menu](docs/screenshots/menu.png)

*Shift + right-click: pick any output, or change its icon.*

It works on any LibDataBroker display: Titan Panel, Bazooka, ChocolateBar and others.

With LagLens installed (optional), each switch of the sound output shows in its lag snapshots, with how long the game took to restart its sound, so a hitch right after a flip is easy to explain.

## Commands

`/aflip` or `/audioflip` opens the setup window; `/aflip help` lists every command:

- `/aflip flip`: the next output in the rotation. `/aflip list`, `/aflip use <number>`: every output, and switch
  to one.
- `/aflip icon <number> <icon|none>`: give an output an icon (puts it in the rotation), or take it away.
- `/aflip volume` lists every channel; `/aflip volume [master|sfx|music|ambience|dialog] 0-100|on|off` sets one;
  `/aflip up`, `/aflip down`: master 5%.
- `/aflip demo`: the tour (`next`, `back`, `off`). `/aflip whatsnew`: what's new in this version.
- `/aflip log off|basic|verbose`: chat logging.

Key bindings (Options > Keybindings > AddOns > Audio Flip): flip, volume up, volume down, mixer.

<!-- feature-status:start -->
## Feature status

### Released

- **A demo tour:** `/aflip demo` shows every feature in two minutes, in the real setup window, mixer, menu and bar button, on pretend outputs. A small panel steps you through (Back, Next, End tour); every Audio Flip frame says DEMO while it runs, your real sound never changes, and nothing is saved.
- **What's new after each update:** a small window with the highlights of each version since the one you last saw, and a Take the tour button. `/aflip whatsnew` shows it again. On a fresh install the setup window welcomes you, now with its own Take the tour button.
- A bar button for Titan Panel and Bazooka (any LibDataBroker display): left-click for the mixer, right-click to flip to the next output in your rotation, Shift + right-click for a menu of every output and its icon.
- Each output keeps its own mix: Master, Effects, Music, Ambience and Dialog volumes, and which of them are on. Left-click the bar button for the mixer.
- Give an output one of ten icons (a speaker or headphones in five colors) to put it in your rotation: the bar shows the output in use with its icon and in its color.
- A setup window on first login: drag icons from a bank onto your outputs (or click, then click) to build your rotation; drag them off or right-click to take an output out. Also the chat log level. Shift + right-click > Setup opens it again.
- Slash commands (`/aflip flip`, `list`, `use`, `icon`, `volume`, `up`, `down`, `log`) and key bindings for flip, volume up and down, and the slider.

<!-- feature-status:end -->

## Support

Report bugs and ideas in the CurseForge comments.

## License

MIT. Embeds LibStub, CallbackHandler-1.0 and LibDataBroker-1.1, each under its own license.

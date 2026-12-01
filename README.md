# Audio Flip

Switch the game's sound between speakers and headphones from a button on Titan Panel or Bazooka, and each
device keeps its own volume. For WoW Forever.

> Work in progress: screenshots and the first release are on the way.

## What makes Audio Flip different

- It lives on your bar. Good sound-device switchers already exist, but none of them sit on Titan Panel or
  Bazooka; Audio Flip is a Broker button, so it does.
- Right-click flips between just the outputs in your rotation, not every device Windows knows about.
- Each output has its own icon on the bar, so you see at a glance which one is on.
- Each output comes back at the volume you last used on it, however you changed it.

## Setup

The first time you log in, Audio Flip shows a bank of icons and your outputs. Drag an icon onto each output you
use (or click the icon, then the output): those are your rotation. Drag an icon to another output to move it,
back onto the bank or right-click the output to take it out. Press Done, and you're set.

![A speaker icon](docs/icons/blue-speaker.png)

Ten icons: a speaker and headphones in each of silver, blue, purple, gold and red.

## On the bar

- **Left-click:** a volume slider for the output you're using (the mouse wheel works on it too). The volume is
  saved for that output.
- **Right-click:** flip to the next output in your rotation, at the volume you last used on it.
- **Shift + right-click:** a menu of every output: pick one, or change its icon. Setup... reopens the setup
  window.
- **Hover:** the output, its volume and your rotation.

It works on any LibDataBroker display: Titan Panel, Bazooka, ChocolateBar and others.

## Commands

`/aflip` or `/audioflip` opens the setup window; `/aflip help` lists every command:

- `/aflip flip`: the next output in the rotation. `/aflip list`, `/aflip use <number>`: every output, and switch
  to one.
- `/aflip icon <number> <icon|none>`: give an output an icon (puts it in the rotation), or take it away.
- `/aflip volume 0-100`, `/aflip up`, `/aflip down`: this output's volume.
- `/aflip log off|basic|verbose`: chat logging.

Key bindings (Options > Keybindings > AddOns > Audio Flip): flip, volume up, volume down, volume slider.

## License

MIT. Embeds LibStub, CallbackHandler-1.0 and LibDataBroker-1.1, each under its own license.

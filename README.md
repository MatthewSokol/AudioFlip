# Audio Flip

Switch the game's sound between speakers and headphones from a button on Titan Panel or Bazooka, and each
device keeps its own volume. For WoW Forever.

> Work in progress: screenshots and the first release are on the way.

## What makes Audio Flip different

- It lives on your bar. Good sound-device switchers already exist, but none of them sit on Titan Panel or
  Bazooka; Audio Flip is a Broker button, so it does.
- Right-click flips between just your favorite devices, not every device Windows knows about.
- Each device comes back at the volume you last used on it, however you changed it.

## On the bar

- **Left-click:** a volume slider for the device you're using (the mouse wheel works on it too). The volume is
  saved for that device.
- **Right-click:** flip to your next favorite device, at the volume you last used on it.
- **Shift + right-click:** a menu of every output device: pick one, or give it a color. A device with a color
  is a favorite, and the bar shows it in that color.
- **Hover:** the device, its volume and your favorites.

It works on any LibDataBroker display: Titan Panel, Bazooka, ChocolateBar and others.

## Commands

`/aflip` or `/audioflip` opens the setup window; `/aflip help` lists every command:

- `/aflip flip`: the next favorite. `/aflip list`, `/aflip use <number>`: every output, and switch to one.
- `/aflip color <number> <color|none>`: give an output a color, which makes it a favorite.
- `/aflip volume 0-100`, `/aflip up`, `/aflip down`: this output's volume.
- `/aflip log off|basic|verbose`: chat logging.

Key bindings (Options > Keybindings > AddOns > Audio Flip): flip, volume up, volume down, volume slider.

## License

MIT. Embeds LibStub, CallbackHandler-1.0 and LibDataBroker-1.1, each under its own license.

# dotfiles

My desktop configs, the current ones and the old ones. Everything here runs on Arch with the CachyOS kernel, on a laptop with an Intel iGPU and an RTX 5070 Ti.

- [`hyprland/`](hyprland): what I use now. Plain Hyprland with a flat dark look.
- [`plasma/`](plasma): KDE Plasma, my other desktop. Both are installed side by side.
- [`wallpapers/`](wallpapers): the pictures I use on both.
- [`omarchy/`](omarchy): the Omarchy desktop on a normal Arch install. Used until October 2026.
- [`walltone/`](walltone): changes the wallpaper and takes Kitty's colours from the same picture. From before that.

## Hyprland

Hyprland's main branch with Lua config, waybar, fuzzel, dunst, hyprlock and Kitty. The font is [Departure Mono](https://departuremono.com). The look is copied from vaxry's desktop, minus the blur.

Things in there that might be useful to you:

- **`hypr/session`** starts Hyprland with its own config folder (`~/.config-hyprland`), so it can live next to Plasma without the two changing each other's themes, fonts and default apps.
- **`hypr/titlebar.lua`** adds title bars you can drag, double click and close with.
- **`hypr/hyprland.lua`**
  - floats a single window with Super+Space, or the whole workspace with Super+Shift+Space
  - minimizes windows, and brings them back when you open the app again
  - runs on the Intel GPU and only adds the NVIDIA card when a monitor is plugged into it
- **`hypr/osd`** shows volume and brightness with dunst.
- **`hypr/wallpaper`** is a wallpaper picker built on Kitty's file chooser.
- **`build/`** builds Hyprland main and a few of its apps next to the packaged version, with two patches of mine: opaque windows no longer have the wallpaper drawn behind them, and frames skip an extra copy when no effect needs it. With both, a spinning cube in a window took 3.3 % of the iGPU instead of 8.8 %.

To use it, copy the folders to `~/.config` (`kitty`, `fastfetch` and `starship.toml` go to `~/.config-hyprland`) and fix the paths in `hypr/sddm/*.desktop`. The keyboard layout is Croatian and the screen is set to 2560x1600 at 165 Hz, so change both in `hyprland.lua`.

## Plasma

Breeze Dark with a grey-blue accent, Papirus icons, one floating panel at the bottom and no tiling. Kitty is dark indigo with light red.

- **`kwin-scripts/restore-last-minimized`** is a small KWin script of mine. Super+Shift+Down minimizes the window, Super+Shift+Up brings the last one back, Super+F is fullscreen, and Super+1 to 9 open the entries of the task bar.
- **`config/kglobalshortcutsrc`** has the shortcuts: Super+T for Kitty, Super+B for btop, Super+D for the launcher, Super+Q to close a window.
- **`config/kglobalaccelrc`** is a list of the only shortcuts that are allowed to fire. A shortcut that isn't on it looks set in the settings but does nothing, so add yours or delete the file.

To use it, copy `config` to `~/.config`, `applications` to `~/.local/share/applications` and `kwin-scripts` to `~/.local/share/kwin/scripts`, replace `/home/you` with your home folder, then log out and back in.

## Updating

`./update` copies my live configs and wallpapers into this repo.

## Omarchy

The desktop part of Omarchy Quattro without the distro: Hyprland, the Quickshell bar and panels, launcher, lock screen, themes. It runs as its own session and doesn't touch the rest of the system. I no longer use it, but it worked when I stopped. Setup is in [its README](omarchy/README.md).

This is a snapshot. The full history of Omarchy itself is [upstream](https://github.com/basecamp/omarchy).

## walltone

A Bash script: pick a picture, set it as the wallpaper, run [matugen](https://github.com/InioX/matugen) on it, reload Kitty. Needs `matugen`, plus `dms`, `swww` or `hyprpaper` for the wallpaper. Usage is in [its README](walltone/README.md).

## License

MIT, except for `omarchy/`, which keeps [its own MIT license](omarchy/LICENSE) from Omarchy.

The wallpapers are not mine and not covered by the license. They belong to the artists who drew them. If one is yours and you want it gone, open an issue.

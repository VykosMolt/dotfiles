# walltone

I spent way too much time on this, so here it is.

Picks a wallpaper from a folder, sets it, and takes Kitty's colours from the same picture. I wrote it because Plasma can rotate wallpapers and matugen can turn a picture into a palette, but nothing connected the two.

`walltone static` switches back to a fixed dark palette.

## Install

Needs [matugen](https://github.com/InioX/matugen) on `PATH`. A wallpaper backend is optional (`dms`, `swww`, or `hyprpaper`). Without one it still writes the Kitty theme.

```bash
cd walltone
install -Dm755 walltone ~/.local/bin/walltone
install -Dm644 share/palettes/breeze-dark.conf ~/.config/kitty/palettes/breeze-dark.conf
```

Kitty has to include the generated file:

```text
# ~/.config/kitty/kitty.conf
allow_remote_control yes
include dynamic-theme.conf
```

## Usage

```bash
walltone next                     # new slide + palette from that slide
walltone apply ~/Pictures/x.png   # this file, both jobs
walltone static                   # stop matching the wallpaper
walltone toggle                   # dynamic ↔ static
walltone status
```

| Variable | Default |
|---|---|
| `WALLTONE_DIR` | `~/Pictures/Slideshow` |
| `WALLTONE_BACKEND` | first of `dms`, `swww`, `hyprpaper`, else `none` |
| `WALLTONE_THEME_FILE` | `~/.config/kitty/dynamic-theme.conf` |
| `WALLTONE_STATIC` | `share/palettes/breeze-dark.conf` next to the script |

```bash
WALLTONE_BACKEND=none walltone next   # palette only, if something else owns the wallpaper
```

Use `none` if you already have a slideshow. Then call `walltone apply "$file"` with the picture it just set.

## Timer

To change the wallpaper on a timer:

```bash
install -Dm644 contrib/walltone.service ~/.config/systemd/user/walltone.service
install -Dm644 contrib/walltone.timer ~/.config/systemd/user/walltone.timer
systemctl --user daemon-reload
systemctl --user enable --now walltone.timer
```

The first run is 30 seconds after login, then every 10 minutes.

## License

MIT.

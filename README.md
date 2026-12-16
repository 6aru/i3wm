# i3wm

A simple monochrome i3wm setup. Black, white, gray. Nothing else.

<!-- Add a screenshot here -->
<!-- ![screenshot](screenshots/desktop.png) -->

## What's inside

| Part | Tool |
| --- | --- |
| Window manager | i3 (with gaps) + autotiling |
| Bar | polybar (floating bottom dock, auto-hide) |
| Launcher and menus | rofi |
| Notifications | dunst |
| Compositor | picom |
| Lock screen | i3lock-color |
| Clipboard | clipcat |
| Terminal | kitty |
| Font | JetBrains Mono Nerd Font |
| GTK theme | Orchis-Grey-Dark |
| Icons | Papirus-Dark |

## Quick install

Made for Debian 13. Other distros are in the wiki.

```bash
git clone https://github.com/<your-username>/i3wm.git
cd i3wm
cp -r ~/.config ~/.config.bak        # back up first
cp -r .config/* ~/.config/
chmod +x ~/.config/i3/scripts/* ~/.config/polybar/launch.sh ~/.config/polybar/switch-bar.sh \
         ~/.config/polybar/scripts/* ~/.config/dunst/*/*.sh ~/.config/rofi/*/*.sh
```

Then install the dependencies. The full list is on the
[Installation](../../wiki/Installation) page.

Log out, pick **i3**, log in.

## Keybinds

Press `Super + /` to open the keybind list. The full table is on the
[Keybinds](../../wiki/Keybinds) page.

## Wiki

- [Home](../../wiki)
- [Installation](../../wiki/Installation)
- [Keybinds](../../wiki/Keybinds)
- [Other distros](../../wiki/Other-Distros)
- [Features](../../wiki/Features)

## Colors

| | Hex | Used for |
| --- | --- | --- |
| Black | `#0a0a0a` | window background |
| Dark gray | `#151515` | dock, popups |
| Gray | `#3a3a3a` | borders, handle |
| Light gray | `#d9d9d9` | focused border |
| White | `#e6e6e6` | text |
| Red | `#ff5c5c` | urgent only |

## Credits

- [i3](https://i3wm.org), [polybar](https://github.com/polybar/polybar), [rofi](https://github.com/davatorium/rofi), [dunst](https://github.com/dunst-project/dunst), [picom](https://github.com/yshui/picom)
- [autotiling](https://github.com/nwg-piotr/autotiling), [clipcat](https://github.com/xrelkd/clipcat), [i3lock-color](https://github.com/Raymo111/i3lock-color)
- [rofi-bluetooth](https://github.com/nickclyde/rofi-bluetooth), [networkmanager-dmenu](https://github.com/firecat53/networkmanager-dmenu)
- [Orchis](https://github.com/vinceliuice/Orchis-theme), [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)

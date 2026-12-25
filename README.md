# Ghost in the Shell — NET DIVE (Vesktop theme)

Section 9 public-safety HUD styling for [Vesktop](https://github.com/Vencord/Vesktop)
(the Vencord-bundled Discord client): void-teal surfaces, bright HUD-teal accents,
amber alerts, CRT scanlines + vignette. No patterned overlay on top of content —
game and screen streams stay clean.

## Contents

| file | purpose |
|---|---|
| `themes/ghost-in-the-shell.css` | the theme (plain Vencord theme file) |
| `install.sh` | install on any machine; idempotent, flatpak-aware |
| `uninstall.sh` | remove theme, restore previous QuickCSS from backup |

## Install on a new device

```bash
git clone <this-repo-url>
cd vesktop-ghost-in-the-shell
./install.sh
```

- Works with Vesktop running or closed: the QuickCSS copy hot-reloads live into a
  running client; restarting Vesktop additionally registers it as a Vencord theme
  (`enabledThemes`) so it loads on launch.
- Uses `~/.config/vesktop` (native) or `~/.var/app/io.github.vesktop/config/vesktop`
  (flatpak), whichever exists.
- Backs up any existing `settings/quickCss.css` before overwriting it.
- Only touches four things: the theme file, the QuickCSS mirror, Vencord's
  `enabledThemes` list, and Vesktop's splash color. No other settings are changed.

## Palette

| role | hex |
|---|---|
| void background | `#0a1416` |
| panel / sidebar | `#0d1a1c` |
| HUD teal accent (links, buttons, focus, online) | `#3ce6b8` |
| muted teal text | `#6f9c94` |
| alert amber (unread, mentions, idle) | `#f0a044` |

## Uninstall

```bash
./uninstall.sh   # then restart Vesktop
```

## Notes

- The hex-grid overlay was deliberately removed (2026-12): as a fixed top layer it
  tinted everything, game streams included. Scanlines + vignette remain, pointer-transparent.
- The theme is pure CSS overrides of Discord's `.theme-dark` custom properties plus a
  few stable hooks (`#app-mount::after`, scrollbar, badge selectors). No plugins needed.
- `install.sh` requires only `bash` and `python3` (both present on CachyOS/Arch, and
  the python step degrades gracefully if a settings file is missing).
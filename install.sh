#!/usr/bin/env bash
# Install the "Ghost in the Shell — NET DIVE" theme into Vesktop.
# Idempotent: safe to re-run. Backs up any existing QuickCSS first.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="ghost-in-the-shell"

# Locate Vesktop config dir (native first, then flatpak)
CFG="$HOME/.config/vesktop"
if [ ! -d "$CFG" ] && [ -d "$HOME/.var/app/io.github.vesktop/config/vesktop" ]; then
  CFG="$HOME/.var/app/io.github.vesktop/config/vesktop"
fi
mkdir -p "$CFG/themes" "$CFG/settings"

# 1. Theme file (Vencord loads it on launch via enabledThemes)
cp "$SRC/themes/$THEME.css" "$CFG/themes/$THEME.css"

# 2. QuickCSS mirror — hot-reloads into a running Vesktop, no restart needed
if [ -f "$CFG/settings/quickCss.css" ] && ! cmp -s "$SRC/themes/$THEME.css" "$CFG/settings/quickCss.css"; then
  if [ -s "$CFG/settings/quickCss.css" ]; then
    cp "$CFG/settings/quickCss.css" "$CFG/settings/quickCss.css.bak-$(date +%Y%m%d-%H%M%S)"
    echo "backed up previous quickCss.css"
  fi
fi
cp "$SRC/themes/$THEME.css" "$CFG/settings/quickCss.css"

# 3. Register in Vencord's enabledThemes
python3 - "$CFG/settings/settings.json" <<'PY'
import json, os, sys
p = sys.argv[1]
data = {}
if os.path.exists(p):
    try:
        with open(p) as f:
            data = json.load(f)
    except Exception:
        data = {}
et = data.get("enabledThemes")
if not isinstance(et, list):
    et = []
if "ghost-in-the-shell" not in et:
    et.append("ghost-in-the-shell")
    data["enabledThemes"] = et
    with open(p, "w") as f:
        json.dump(data, f, indent=4)
    print("enabledThemes:", et)
else:
    print("enabledThemes already contains the theme")
PY

# 4. Splash tint (Vesktop's own settings.json) — best effort
python3 - "$CFG/settings.json" <<'PY'
import json, os, sys
p = sys.argv[1]
if not os.path.exists(p):
    sys.exit(0)
try:
    with open(p) as f:
        d = json.load(f)
except Exception:
    sys.exit(0)
if d.get("splashColor") != "rgb(60, 230, 184)":
    d["splashColor"] = "rgb(60, 230, 184)"
    with open(p, "w") as f:
        json.dump(d, f, indent=4)
    print("set splashColor to HUD teal")
else:
    print("splashColor already teal")
PY

echo
echo "Installed. A running Vesktop picks this up via QuickCSS hot-reload;"
echo "restart Vesktop to also load it as a Vencord theme on launch."
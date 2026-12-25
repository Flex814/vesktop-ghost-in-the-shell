#!/usr/bin/env bash
# Remove the "Ghost in the Shell — NET DIVE" theme and restore previous QuickCSS.
set -euo pipefail

CFG="$HOME/.config/vesktop"
if [ ! -d "$CFG" ] && [ -d "$HOME/.var/app/io.github.vesktop/config/vesktop" ]; then
  CFG="$HOME/.var/app/io.github.vesktop/config/vesktop"
fi

rm -f "$CFG/themes/ghost-in-the-shell.css"

# restore the newest quickCss backup if install.sh made one
newest=$(ls -1t "$CFG/settings/quickCss.css.bak-"* 2>/dev/null | head -1 || true)
if [ -n "$newest" ]; then
  mv "$newest" "$CFG/settings/quickCss.css"
  echo "restored quickCss.css from backup"
else
  rm -f "$CFG/settings/quickCss.css"
fi

python3 - "$CFG/settings/settings.json" <<'PY'
import json, os, sys
p = sys.argv[1]
if not os.path.exists(p):
    sys.exit(0)
try:
    with open(p) as f:
        d = json.load(f)
except Exception:
    sys.exit(0)
et = d.get("enabledThemes")
if isinstance(et, list) and "ghost-in-the-shell" in et:
    et.remove("ghost-in-the-shell")
    d["enabledThemes"] = et
    with open(p, "w") as f:
        json.dump(d, f, indent=4)
    print("removed from enabledThemes")
PY

echo "Uninstalled. Restart Vesktop to see default styling."
#!/bin/sh
# Builds and installs (or updates) the helper and the Herdr mod.
set -e
cd "$(dirname "$0")/.."
command -v swiftc >/dev/null || { echo "swiftc is missing. Run: xcode-select --install" >&2; exit 1; }
HERDR="$HOME/.local/bin/herdr-app"
[ -x "$HERDR" ] || { echo "Herdr's command line tool was not found at $HERDR" >&2; exit 1; }
DATA="$HOME/.local/share/herdr-mail-drop"
MOD="$HOME/.config/herdr-app/mods/mail-drop"

./scripts/build.sh
mkdir -p "$DATA" "$MOD"
chmod 700 "$DATA"
pkill -x herdr-mail-drop || true
rm -rf "$DATA/Herdr Mail Drop.app"
cp -R "build/Herdr Mail Drop.app" "$DATA/"
cp mods/mail-drop/main.js mods/mail-drop/mod.json "$MOD/"
"$HERDR" check "$MOD"

# mod.open toggles, so only call it when the mod is not open yet.
if STATUS=$("$HERDR" status 2>/dev/null); then
  case "$STATUS" in
    *'"mail-drop"'*) open -g "$DATA/Herdr Mail Drop.app" ;;
    *) "$HERDR" do mod.open '{"name":"mail-drop"}' >/dev/null ;;
  esac
  echo "Installed. Drag a mail from Apple Mail onto Herdr."
else
  echo "Installed. Start Herdr, then run: herdr-app do mod.open '{\"name\":\"mail-drop\"}'"
fi

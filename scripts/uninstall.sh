#!/bin/sh
# Removes the mod and the helper. Saved mails stay unless --purge is given.
set -e
HERDR="$HOME/.local/bin/herdr-app"
DATA="$HOME/.local/share/herdr-mail-drop"
is_open() { "$HERDR" status 2>/dev/null | grep -q '"mail-drop"'; }
# mod.open toggles. A window Herdr reopened itself may be replaced on the first
# call and only close on the next one, so check and repeat.
for _ in 1 2 3; do
  is_open || break
  "$HERDR" do mod.open '{"name":"mail-drop"}' >/dev/null
  sleep 1
done
if is_open; then echo "Could not close the mod in Herdr. Nothing was removed." >&2; exit 1; fi
pkill -x herdr-mail-drop || true
rm -rf "$HOME/.config/herdr-app/mods/mail-drop" "$DATA/Herdr Mail Drop.app"
if [ "$1" = "--purge" ]; then rm -rf "$DATA"; echo "Removed, including saved mails."
else echo "Removed. Saved mails are still in $DATA/inbox (use --purge to delete them)."; fi

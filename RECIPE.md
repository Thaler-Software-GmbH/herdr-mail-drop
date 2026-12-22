# Herdr Mail Drop

Apple Mail drag and drop to Herdr. Drag a mail onto the Herdr window and the path of its
`.eml` file appears in the active terminal, ready for your agent. Enter is not pressed.

![Herdr Mail Drop](preview.png)

## To add it

Clone the repository and run `./scripts/install.sh`. Copying `mods/mail-drop`
alone is not enough: the mod needs the helper app, which the script builds with `swiftc`.
It runs programs (`open`, `herdr-app`) and writes to `~/.local/share/herdr-mail-drop`.
It does not use the network.

## What you see

Nothing until a mail is dragged. When the drag is over Herdr, the whole
window dims (black, 25%) with a 4 px accent-color outline (10 px corners) and the centered
text "Paste into the active terminal" (German on German systems).

## How it behaves

Leaving the window removes the dimming. Dropping saves the files, pastes
their quoted paths into the focused terminal and brings Herdr to the front. A failed drop
beeps. Ordinary file drags are left to Herdr.

## Built from

The mod `mail-drop` (`exec`, `home`, `checking`, `notify`), opened as a 1×1
overlay with `kind: "window"`, `frame: "none"`, a `key` and `keep: true`. It runs
`open -g` on a Swift helper app (`helper/`) that uses `NSFilePromiseReceiver` and a
non-activating `NSPanel` ordered directly above Herdr's window, then runs
`herdr-app do terminal.paste` with the files on the clipboard.

## Watch out

- Mods cannot receive file promises: `on_drop` only gets finished paths.
- The panel must not be fully transparent, or it gets no drag events.
- `mod.open` toggles. Calling it while the mod is open closes it for good.
  After a Herdr restart the first call may only replace the window; check `herdr-app status`.
- `herdr-app check` runs `init()`: do not start the helper when `checking()` is true.
- macOS only. Needs `swiftc` to build.

## Done when

- `herdr-app check` passes and `herdr-app status` lists `mail-drop` under `overlays`.
- A mail dropped on Herdr shows its path in the focused terminal, without Enter.
- The previous clipboard content is back about two seconds later.
- A file dragged from the Finder still works as before.

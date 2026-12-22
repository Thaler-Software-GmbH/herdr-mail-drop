# Herdr Mail Drop

**Apple Mail drag and drop to Herdr**

![A mail being dragged from Apple Mail onto a Herdr window, which shows "Paste into the active terminal"](preview.png)

*Illustration with made-up mails.*

Drag a mail from Apple Mail straight onto [Herdr](https://herdr.dev). It is saved as an
`.eml` file and its path is pasted into the active terminal, ready for Claude Code or any
other program. Enter is not pressed, so you can add your own text first.

## Why this exists

Apple Mail does not drag a finished file. It offers a *file promise*: the `.eml` is only
written once the drop target asks for it. Herdr (tested with 0.1.21) accepts finished files
only, so without this you have to drop the mail in the Finder first and drag it from there.

## Requirements

- macOS 13 or later (so far only tested on macOS 27, Apple silicon)
- Herdr, with `herdr-app` in `~/.local/bin`
- Xcode Command Line Tools (`xcode-select --install`)

## Install

```sh
git clone https://github.com/Thaler-Software-GmbH/herdr-mail-drop.git
cd herdr-mail-drop
./scripts/install.sh
```

The script builds the helper app on your Mac, adds the mod to Herdr and starts both. There is
no prebuilt app to download. To update, run `git pull` and then the script again.

## Use

1. Click the terminal in Herdr that should receive the mail.
2. Drag a mail from the message list in Apple Mail onto the Herdr window.
3. Herdr dims and shows "Paste into the active terminal". Drop the mail.

## How it works

- **The mod** (`mods/mail-drop`) starts the helper. It lives in an invisible 1×1 window
  that Herdr reopens on each start, so your layout is not changed.
- **The helper** (`helper/`) is a small Swift app without a Dock icon. While the mouse button
  is down it checks whether a file promise is being dragged. If so, it puts a transparent
  drop target over Herdr, receives the files and runs `herdr-app do terminal.paste`.
  It quits when Herdr quits.

## Privacy

- Nothing is sent over the network by the mod or the helper.
- Mails are saved in `~/.local/share/herdr-mail-drop/inbox`, readable only by your user.
  **They are not deleted automatically.**
- `log.txt` next to the inbox contains no subjects or file names.
- The clipboard is used briefly for pasting and then restored. Clipboard managers may still
  record the file path.

## Limitations

- The mail goes to the *active* terminal, not to the one under the pointer.
- Attachments stay inside the `.eml`.
- The mod reopens with the layout it was installed in. To use it in another layout, switch
  to that layout and run `herdr-app do mod.open '{"name":"mail-drop"}'` once.
- Other apps that drag file promises should work too, but this is untested.

## Troubleshooting

Look at `~/.local/share/herdr-mail-drop/log.txt`. A working drop logs
`promise drag detected`, `drop targets`, `dropped`, `file delivered` and `pasted`.

## Uninstall

```sh
./scripts/uninstall.sh           # keeps saved mails
./scripts/uninstall.sh --purge   # deletes them too
```

This is an independent project, not affiliated with Herdr or Apple.

## License

[MIT](LICENSE)

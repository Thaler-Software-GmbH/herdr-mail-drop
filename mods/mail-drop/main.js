// Starts the helper that accepts mails dragged from Apple Mail onto Herdr.
// Draws nothing: it lives in a 1x1 window that Herdr reopens on every start.
import { View, div } from "gpui-kit";
import { exec, home, checking, notify } from "herdr";

export default class MailDrop extends View {
  init(_props, cx) {
    if (checking()) return;
    cx.spawn(async () => {
      const app = `${home()}/.local/share/herdr-mail-drop/Herdr Mail Drop.app`;
      const r = await exec("/usr/bin/open", ["-g", app]);
      if (r.code) notify({ title: "Mail Drop could not start", body: "Run scripts/install.sh from the herdr-mail-drop repository.", level: "error" });
    });
  }
  render() { return div().size_full(); }
}

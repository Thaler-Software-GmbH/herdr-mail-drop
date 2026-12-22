import AppKit

let herdrBundleID = "dev.herdr.app"

private let home = FileManager.default.homeDirectoryForCurrentUser
let herdrCLI = home.appendingPathComponent(".local/bin/herdr-app")
let dataFolder = home.appendingPathComponent(".local/share/herdr-mail-drop")
let inbox = dataFolder.appendingPathComponent("inbox")
let logFile = dataFolder.appendingPathComponent("log.txt")
let privateFolder: [FileAttributeKey: Any] = [.posixPermissions: 0o700]

/// German on German systems, English everywhere else.
let dropHint = Locale.preferredLanguages.first?.hasPrefix("de") == true
    ? "Ins aktive Terminal einfügen"
    : "Paste into the active terminal"

func runningHerdr() -> NSRunningApplication? {
    NSRunningApplication.runningApplications(withBundleIdentifier: herdrBundleID).first
}

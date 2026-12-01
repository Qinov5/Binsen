# Binsen (便箋)

[简体中文](README.md) | **English** | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [Español](README.es.md)

Jot down a quick line on your iPhone; seconds later, it quietly appears as a brand-new note in the built-in macOS **Stickies** app.

https://github.com/user-attachments/assets/688a91cc-31d6-4a06-9918-e7378b5915f1

Named after the Japanese word **便箋 (*binsen*, stationery pad)**, Binsen bridges fleeting thoughts on your phone straight onto your Mac desktop—without servers, accounts, open ports, or clipboard clutter.

```text
iPhone Shortcut "Binsen" (Share Sheet / Action Button / Voice)
  ├─ Recommended: add to "Binsen" Reminders list ──▶ iCloud, syncs in seconds
  └─ Legacy: save .txt ──▶ iCloud Drive/Shortcuts/Binsen
                            └─ Binsen running quietly on your Mac receives it
                                  ├─ Creates a Stickies note without stealing focus (! + #tag to color or append)
                                  ├─ Marks the reminder completed ──▶ iPhone shows "Pasted on your Mac ✓"
                                  └─ Archives file to Binsen/已处理; original deleted after 7 days
```

## Highlights

* **Truly Native**: Writes directly into Apple's built-in **Stickies.app**, not a custom floating-window clone.
* **Zero Interruption**: Never steals window focus while you're typing on your Mac. New notes stack down from the top-right corner of the screen instead of covering the ones you already have. If Stickies isn't running yet, Binsen launches it quietly and reuses its default blank note—leaving zero extra blank notes behind.
* **Delivery Receipts**: After sending, your iPhone tells you **Pasted on your Mac ✓**, or that the Mac seems to be asleep and the note will be pasted when it wakes. Nothing gets lost.
* **Quick Tags**: Start a message with `!` for a pink note, `+` to append to the previous note, or `#work` to color it by tag.
* **Hands Off Your Clipboard**: Leaves your system pasteboard completely untouched.
* **Self-Cleaning**: Once pasted, the original text is deleted from iCloud after 7 days.
* **Pure iCloud Sync**: No server, no sign-up, no network listeners. Everything stays in your own iCloud (Reminders or iCloud Drive).
* **Auditable & Minimal**: A single dependency-free Swift file.

## Requirements

* macOS 13 or later (Apple silicon or Intel)
* Both Mac and iPhone signed into the same Apple Account, with **Reminders** turned on in iCloud (the older file-based shortcut also needs **iCloud Drive**)

## Setup

### 1. Install on Mac

Open **Terminal**, paste this line and press Return:

```bash
curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | zsh
```

No Xcode, no compiling. The installer downloads a prebuilt universal Binsen into `~/Applications/Binsen.app`, creates the inbox folder in iCloud Drive, registers a `LaunchAgent` for login startup, and tests both the iCloud Drive and the Reminders channel. Once **`Binsen is connected ✅`** and **`Binsen Reminders channel works ✅`** pop up in Stickies, you're good to go.

> The installer follows your Mac's language: Chinese on a Chinese system, English everywhere else. To force English, run `curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | BINSEN_LANG=en zsh`. The log file is still in Simplified Chinese.
>
> The downloaded build is ad-hoc signed, so after an update you may need to grant permission again (the self-test tells you and opens System Settings).
>
> **Install with Homebrew** instead:
> ```bash
> brew tap qinov5/binsen https://github.com/Qinov5/Binsen
> brew install qinov5/binsen/binsen
> binsen setup
> ```
> `binsen setup` builds Binsen on your Mac and runs the same install and self-tests as above (it signs with your `Apple Development` certificate if you have one, so permissions survive updates). Later, update with `binsen update`, check on it with `binsen status`, and send a note from the Mac with `binsen send "text"`. Run `binsen` to see every command.
>
> **Build from source** instead (needs Xcode or the Command Line Tools, `xcode-select --install`):
> ```bash
> git clone https://github.com/Qinov5/Binsen.git && cd Binsen && zsh install.sh
> ```
> If an `Apple Development` certificate is in your keychain, the installer signs with it so permissions survive updates.

### 2. Grant Permission (Recommended)

Allow Binsen to control **Stickies** only:
* **macOS 27.3+**: In the prompt, click **Choose Apps**, add **Stickies**, and set it to **At Any Time** (manageable later under *System Settings → Privacy & Security → System & App Protection Override*).
* **Earlier macOS**: Enable **Binsen** under *System Settings → Privacy & Security → Accessibility* (or *Device Control and Data Access* on early macOS 27 builds).

**Reminders**: during installation macOS asks whether Binsen may access Reminders—click **Allow**. Binsen only reads and writes the **Binsen** list (it creates the list in iCloud if needed) and marks each reminder as completed once it has been pasted. If you missed the prompt, enable Binsen under *System Settings → Privacy & Security → Reminders* and run the install command again.

*Without this permission, Binsen gracefully falls back to the macOS `Make Sticky` system service, which brings Stickies to the front and may leave an extra blank note on cold launch.*

### 3. Add the iPhone Shortcut

The **Reminders** version is recommended: reminders sync right away, and in testing a note showed up on the Mac about 10 seconds after it was sent.

On your iPhone, open a link below in Safari, download the file, open it and tap **Add Shortcut**:

**[Binsen shortcut](https://github.com/Qinov5/Binsen/raw/main/shortcuts/en/Binsen.shortcut)**

Other languages: [简体中文](https://github.com/Qinov5/Binsen/raw/main/shortcuts/Binsen.shortcut) · [繁體中文](https://github.com/Qinov5/Binsen/raw/main/shortcuts/zh-Hant/Binsen.shortcut) · [日本語](https://github.com/Qinov5/Binsen/raw/main/shortcuts/ja/Binsen.shortcut) · [Español](https://github.com/Qinov5/Binsen/raw/main/shortcuts/es/Binsen.shortcut)

* **Sending**: select text or a web page in any app → Share → **Binsen**. Run it directly (Action Button, Home Screen, Siri) and it first asks **Voice** or **Text**: for voice, just talk and tap when you're done; for text, type in the box.
* **Delivery receipt**: once the Mac has pasted the note you get a notification, `Pasted on your Mac ✓`. If it isn't pasted within about 30 seconds you see `Your Mac may be asleep. It'll paste as soon as it wakes up.` The text is already saved in Reminders, so nothing is lost.

The shortcut uses the **Binsen** reminders list, which appears once Binsen is installed on your Mac. After adding it, open it once: if the **Add New Reminder** step shows a list other than Binsen, tap it and pick **Binsen** (it finds the list by name anyway, but picking it is more robust).

*(Tip: bind **Binsen** to your iPhone's **Action Button** for instant one-press capture.)*

<details>
<summary>Prefer to build it yourself? (no receipt or Share Sheet)</summary>

1. **Ask for Input** (`Text`)
2. **Add New Reminder** — Reminder: *Provided Input*, List: **Binsen** (if it isn't there yet, open the Reminders app once so it syncs)
</details>

<details>
<summary>Older version: save a file to iCloud Drive (can be delayed for a long time)</summary>

Open **[Add the older Binsen Shortcut](https://www.icloud.com/shortcuts/22b6bb3e26b046278a8ee42ee9dd0edd)**, or build it yourself: **Ask for Input** (`Text`) → **Save File** (Input: *Provided Input*, turn off *Ask Where to Save*, Subpath: `/Binsen/`).

> The iPhone often doesn't upload files saved by Shortcuts right away; the upload may not start until you open the Files app, so notes can be minutes or hours late. The Mac still watches this folder, so the older shortcut keeps working.
</details>

## Prefix Commands (optional)

Start your text with one of these and Binsen acts on it; the symbol itself doesn't end up on the note:

| You send | What happens |
| :--- | :--- |
| `! Report due 9am` | The new note turns **pink**, so urgent things stand out (the full-width `！` works too) |
| `+ one more thing` | Instead of a new note, the text is **appended** to the last note Binsen created (if that note was closed, a new one is created) |
| `#work Standup moved to Thursday` | The note is **colored by tag**: `#work` blue, `#life` green, `#study` purple; any other tag always gets the same one of blue / green / purple / gray (you can pick colors in Settings). Put a space after the tag |

They can be combined, e.g. `! #work …` or `+ #study …`. A plus sign followed directly by a digit (`+1 555…`) and Markdown headings (`# Title`) are pasted as is.

> **About colors**: Stickies can't change a note's color while it's in the background, so Binsen waits for a pause (no keyboard or mouse input for 5 seconds), brings Stickies to the front for about half a second to set the color, then switches back. While you're typing or using a full-screen app it waits, and it also catches up whenever you switch to Stickies yourself. When you send from your iPhone you're usually not using the Mac, so it happens right away.

## Maintenance

* **Logs**: `tail -20 ~/Library/Logs/Binsen.log`
* **Update**: run the install command again (from source: `git pull && zsh install.sh`)
* **Uninstall**: `curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/uninstall.sh | zsh`, or `zsh uninstall.sh` in the project folder, or `binsen uninstall && brew uninstall binsen && brew untap qinov5/binsen` if you installed with Homebrew *(your inbox folder, the Binsen reminders list and existing Stickies remain untouched)*

## Settings

```bash
# Keep Stickies in front after a note is created (by default focus goes back to the previous window)
defaults write io.github.qinov5.binsen RestoreFocus -bool false

# Watch a different inbox folder
defaults write io.github.qinov5.binsen InboxPath "~/some-folder"

# Watch a different Reminders list (default: Binsen, created if missing)
defaults write io.github.qinov5.binsen RemindersList "some-list"

# Turn off the Reminders channel and use only iCloud Drive files
defaults write io.github.qinov5.binsen UseReminders -bool false

# Where new notes go: by default they stack down from the top-right corner without covering existing notes;
# cascade offsets each one down and to the right from Stickies' default spot; off leaves them where Stickies puts them
defaults write io.github.qinov5.binsen NotePlacement cascade

# Turn off prefix commands (! + #tag are pasted as is)
defaults write io.github.qinov5.binsen PrefixCommands -bool false

# Pick colors for tags (yellow blue green pink purple gray)
defaults write io.github.qinov5.binsen TagColors -dict work blue groceries green

# Days to keep the original text after pasting; then files in 已处理 and completed reminders are deleted (default 7; 0 = keep forever)
# If RemindersList points at a list of your own, that list is only cleaned when you set this explicitly
defaults write io.github.qinov5.binsen KeepDays -int 30

# Restart the background service to apply changes
launchctl kickstart -k gui/$(id -u)/io.github.qinov5.binsen
```

## Troubleshooting

* **A note took a long time to show up**: find the `收到：` (received) line in the log. It records how long iCloud took to deliver it to this Mac, and how long the Mac slept in the meantime. From `收到` to `已贴到便笺` (pasted) usually takes 1–2 seconds, so delays almost always happen in iCloud.
* **Notes sent while the Mac was closed or asleep**: a sleeping Mac can't create notes. Once it wakes, iCloud catches up and the note is pasted on its own, usually within tens of seconds.
* **With the older Save File shortcut, notes don't arrive until you open the Files app**: the iPhone doesn't upload files saved by Shortcuts right away. Switch to the Reminders version above.
* **Still slow with the Mac awake and the note already sent**: a proxy or VPN is probably blocking iCloud push notifications, so the Mac never hears about the change. If Shadowrocket, Clash or a similar tool sets a system proxy, add `*.push.apple.com` and `17.0.0.0/8` to its skip-proxy list.
* **The receipt says the Mac may be asleep, but it's awake**: iCloud was slow this time (over about 30 seconds). Nothing is lost—the note shows up in Stickies once it arrives. If it happens often, check the proxy note above.
* **A note sent with `!` or `#tag` didn't change color**: while you're using the Mac or a full-screen app, coloring waits for a pause (see Prefix Commands). The log says `等你停手后再标成…` (waiting) and `已补上颜色` (color applied).
* **The log says `提醒事项：没有访问权限` (no Reminders access)**: enable Binsen under *System Settings → Privacy & Security → Reminders*, then run `launchctl kickstart -k gui/$(id -u)/io.github.qinov5.binsen`.

## How It Works & Project Structure

* **Lightweight & Resident**: `Binsen.app` runs in the background with no Dock icon, started at login by a `LaunchAgent`. It watches the inbox folder via `FSEvents` (with a 2-second fallback poll) so files are processed as soon as they arrive. Failed note creation retries with exponential backoff (2, 4, 8… seconds) until pasted.
* **Reminders Channel**: Watches the **Binsen** list via `EventKit` (plus an active refresh once a minute), pastes new reminders into Stickies, and marks them completed. Reminders sync over CloudKit so the iPhone uploads them right away, whereas files saved by Shortcuts wait until iCloud Drive chooses to upload them.
* **On-Demand Cloud Downloads**: A `.txt` just synced from the iPhone may arrive on the Mac as a dataless placeholder. Binsen enables on-demand materialization via `setiopolicy_np` and triggers `brctl download` when needed. File reads happen on a background queue so a slow download never blocks other notes.
* **Zero-Focus Injection**: Uses the Accessibility API to invoke Stickies' **New Note** menu item (`⌘N` matched by shortcut key, independent of UI language) and write text without activating Stickies. On cold launch it starts Stickies in the background and reuses its initial blank note; without permission, it falls back to `NSPerformService("Make Sticky", …)` and restores focus afterward.
* **Delivery Receipts**: After adding a reminder, the shortcut checks every 2 seconds whether any incomplete items remain in the **Binsen** list. Once Binsen marks it completed and iCloud syncs back, the iPhone shows `Pasted on your Mac ✓` (or after 15 checks notes that the Mac may be asleep).
* **Prefix Commands**: Parses leading `!`, `+`, and `#tag` before writing. `+` finds the last note Binsen created (storing its first line so it survives restarts) and appends a new line; colors use Stickies' **Color** menu (`⌘1`–`⌘6`), which requires Stickies to be frontmost for a split second during keyboard/mouse idle.
* **Placement & Cleanup**: Moves new notes via Accessibility to the first open slot in the top-right corner (starting a second column to the left when full, or cascading once both fill up). Original items are kept for 7 days and then automatically removed from `已处理` and Reminders.
* **Universal Releases**: On each GitHub Release, GitHub Actions compiles a universal binary (Apple silicon + Intel) and attaches `Binsen.zip`, which the one-line installer downloads.

```text
Sources/main.swift           Core watcher & Stickies writer (single file, zero dependencies)
Info.plist                   UI-less background app configuration
Binsen.entitlements          Entitlements for Developer ID signing & notarization
Icon/                        App icon (AppIcon.svg source; .icns picked per macOS version)
shortcuts/                   Signed iPhone "Binsen" shortcuts (one folder per language)
scripts/shortcuts.py         Generator script for the shortcuts (all localized strings live here)
scripts/sign-shortcuts.sh    Generates and signs all shortcuts on macOS
Resources/                   Localized permission prompt strings (InfoPlist.strings)
install.sh                   Download or build, install, login item & end-to-end self-test
binsen                       Command line: setup, status, send, update and uninstall after a Homebrew install
uninstall.sh                 Removes the app and LaunchAgent
scripts/package.sh           Builds universal release archives
scripts/update-formula.sh    Updates the Homebrew formula after a release
Formula/binsen.rb            Homebrew formula (this repo is the tap)
.github/workflows/build.yml  Builds on every push and attaches archives on Release
```

## License

[MIT](LICENSE)

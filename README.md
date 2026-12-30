<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/icon-dark.png" />
    <img src=".github/assets/icon-light.png" alt="HiTechCloud Mail" width="128" height="128" />
  </picture>

  <h1>HiTechCloud Mail for iOS</h1>

  <p><strong>English</strong> · <a href="README.vi.md">Tiếng Việt</a></p>

  <p><strong>Blazing fast mail. No bloat.</strong></p>

  <p>
    A native email app for iPhone and iPad, and the companion to <a href="https://github.com/hitechcloudvn/hitechcloud-mail-desktop">HiTechCloud Mail for Mac</a>, written in SwiftUI with Liquid Glass.<br />
    Inbox categories, snooze, signatures per account, and your mail kept on your iPhone.
  </p>

  <p>
    <img src="https://img.shields.io/badge/iOS-26%2B-black?style=flat&logo=apple" alt="iOS 26 or newer" />
    <img src="https://img.shields.io/badge/Swift-6-f05138?style=flat&logo=swift&logoColor=white" alt="Swift 6" />
    <img src="https://img.shields.io/badge/UI-SwiftUI-8b7cff?style=flat" alt="SwiftUI" />
    <img src="https://img.shields.io/badge/status-early-555?style=flat" alt="Early" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-3da639?style=flat" alt="GPL-3.0 license" /></a>
    <a href="https://support.hitechcloud.vn"><img src="https://img.shields.io/badge/support-HiTechCloud-1a8fd1?style=flat" alt="HiTechCloud Support" /></a>
  </p>

  <p>
    <a href="#features">Features</a> ·
    <a href="#get-it">Get it</a> ·
    <a href="#privacy">Privacy</a> ·
    <a href="#telemetry">Telemetry</a> ·
    <a href="docs/development.md">Development</a> ·
    <a href="CONTRIBUTING.md">Contributing</a> ·
    <a href="https://support.hitechcloud.vn">Support</a>
  </p>
</div>

> **HiTechCloud Mail for iOS** is a modified version of an open-source mail app, rebranded by [HiTechCloud](https://hitechcloud.vn) and distributed under the same license (GPL-3.0-or-later). The original project, its authors and the upstream commit are named in [NOTICE](NOTICE); the changes are in [CHANGES-HITECHCLOUD.md](CHANGES-HITECHCLOUD.md).

<p align="center">
  <img src=".github/assets/screens/en-inbox-light.png" alt="The inbox in light" width="24%" />
  <img src=".github/assets/screens/en-thread-dark.png" alt="A signed conversation, in dark" width="24%" />
  <img src=".github/assets/screens/en-compose.png" alt="Writing with attachments" width="24%" />
  <img src=".github/assets/screens/en-security.png" alt="Signing and encrypting with S/MIME or OpenPGP" width="24%" />
</p>

## Features

- **Your accounts.** Gmail, Microsoft, JMAP and any address with IMAP and SMTP servers, found for you or typed in. Several at once, and one you don't need for now can be turned off. A Microsoft account can also open the shared mailboxes it has access to. See [Accounts](#accounts).
- **Inbox categories.** Any account's inbox divided into People, Notifications and Newsletters, or Important and Other, as chips with their unread counts, or left whole, which is how it starts. Threads under Today and Earlier.
- **Verified senders.** A company's own logo (BIMI) with a check when its certificate says the logo is theirs, and S/MIME and OpenPGP signatures checked. Sign and encrypt with your own certificate or key.
- **Threads that read well.** The subject in Geist, its lines balanced as on the Mac, earlier messages folded into one line each, the latest in full with its attachments. Long web links have a compact confirmation with the complete address available before opening.
- **One tap for the usual.** Done, Snooze, Reply and Forward float at the bottom of every thread.
- **Snooze and reminders.** Later today, tomorrow, this weekend or next week, each with the time it comes back, or any date and time; **Only if nobody replies** makes it a reminder.
- **Writing.** From any account, recipients as chips, the signature under what you write, and a formatting bar.
- **Templates.** Keep the messages you write often: add one while you write, or start a new message with it from Mailboxes › Templates.
- **Search, labels and blocking.** Search any account, file threads under labels, and send a sender's mail straight to Blocked.
- **Gatekeeper.** Turned on for an account, the first mail from someone you don't know waits for you to accept or block them, out of your inbox and without notifying.
- **Filters.** Sort new mail as it arrives: skip the inbox, mark as read, star, label, move or bin it. Make one from a message or in Settings, and see how much mail it catches before you save it.
- **Every account in one place.** Accounts, the inbox categories and the mailboxes in Mailboxes, with their counts. The inbox opens where you left it, including All inboxes. On an open iPhone Duo in portrait, each mailbox and conversation fills the screen, and Mailboxes opens over the list.
- **Inbox zero.** The aurora and a line for the day when a category is empty. Pull down to check for new mail, even at Inbox zero.
- **Senders' pictures.** Business logos, Gravatar and website icons over the initials, from the sources you turn on, in the order you choose. Your own mail shows your account's picture: one you choose, or your Gmail or Outlook photo.
- **People in search.** The people you write with as you type; pick one for all the mail exchanged with them.
- **Your language.** HiTechCloud Mail speaks 26 languages, Vietnamese among them, the same as on the Mac, and follows your iPhone's language or the one you pick for it in Settings.
- **Liquid Glass and Dynamic Type.** The tab bar, the actions and the formatting bar are the system's glass; text follows the size you set; light and dark throughout.

## Accounts

| Account | How it connects |
| --- | --- |
| Gmail, Google Workspace | Google sign-in through HiTechCloud ID once HiTechCloud has opened it; until then, **Another address** with an [app password](https://myaccount.google.com/apppasswords) (IMAP and SMTP) |
| Outlook.com, Hotmail, Microsoft 365 | Microsoft sign-in through HiTechCloud ID, once HiTechCloud has opened it |
| Fastmail, Stalwart, any JMAP server | JMAP, with an API token or the password |
| iCloud, Yahoo, Zoho, a company's own server | IMAP and SMTP, servers found from the address, with the password or an app password |

Not supported: POP3, and Exchange over EWS or ActiveSync.

## Get it

Not on the App Store or TestFlight yet. Every [release](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases) carries an IPA for iOS 26 or newer that is **not signed**: an iPhone installs it only after you sign it with an Apple Developer account of your own.

Or build it, with Xcode 26 and [XcodeGen](https://github.com/yonaskolb/XcodeGen) on a Mac:

```sh
brew install xcodegen
xcodegen
open HiTechCloudMail.xcodeproj
```

Run the `HiTechCloud Mail` scheme on an iOS 26 simulator. Any address with an IMAP password works right away. [Developing HiTechCloud Mail for iOS](docs/development.md) has that, the sample mail for screenshots, and how to build against your own copy of the mail engine. No Rust is needed: the engine comes prebuilt from [hitechcloud-mail-core](https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core).

## Privacy

- **Your mail stays on your iPhone.** HiTechCloud Mail talks straight to your mail provider, with no server of its own in between. Signing in to Gmail or Outlook goes through HiTechCloud ID, which keeps that sign-in and gives the app short-lived access; the mail itself does not pass through it.
- **Push, not switched on yet.** HiTechCloud runs no push server yet, so new mail comes with iOS's background refresh. When it does, the server is told this iPhone's push token and, per account, an opaque random id and a hash of the address (Gmail) or Microsoft's subscription id; it never sees your mail or keeps a token. The notification's words are read on the iPhone.
- **Secrets in the Keychain.** Sign-ins and passwords live only in the Keychain (after first unlock, this device only, never synced), and mail in the engine's encrypted store, excluded from backups: never in `UserDefaults`, logs or the repo.
- **Your own resolver.** Finding an address's servers asks the system's DNS, never a DNS-over-HTTPS service.
- **Senders' pictures, on your terms.** Brand logos show only on mail proven to come from its sender (DMARC), the other pictures on any mail that did not fail it, and all are kept encrypted on the iPhone. Each source says what it reveals, in Settings › Appearance › Profile Pictures:
  - **Apple Contacts** (on, once Apple Contacts is): the photo on a person's card, read on the iPhone and never sent anywhere.
  - **Business Logos** (on): a company's own logo (BIMI), from its domain.
  - **Gravatar** (off until you turn it on): Gravatar gets a hash of the sender's address, which can be matched to it, and your IP address.
  - **Website Icons** (off until you turn it on): the sender's company website sees your IP address. Never asked of personal mail providers.
- **Account pictures stay here.** A picture you choose for an account is kept encrypted on the iPhone and never sent anywhere.
- **Apple Contacts, only if you want it.** Off until you turn it on in Settings › Privacy & Security, which is when iOS asks. Your contacts are read on the iPhone, kept encrypted there and never sent anywhere; turning it off forgets them. Contact photos show on mail unless it failed DMARC.
- **No telemetry in HiTechCloud's releases.** See [Telemetry](#telemetry).

## Telemetry

**HiTechCloud's releases send none.** The app has the code for two anonymous counts (how many iPhones and iPads open it each day, and how many times), which only a build given a PostHog key sends, and HiTechCloud's builds are given none. Such a build would send this one event each time it comes to the front to [PostHog](https://posthog.com):

```json
{
  "api_key": "<HiTechCloud Mail's PostHog project key: public, and can only send events>",
  "event": "app_opened",
  "distinct_id": "<random, new for every event>",
  "properties": {
    "first_today": true,
    "app_version": "1.0",
    "os": "ios",
    "os_version": "26",
    "$process_person_profile": false,
    "$geoip_disable": true
  }
}
```

- `os` is `ios` (an iPad's too), as the desktop app's are `macos`, `windows` and `linux`, and `os_version` is the iOS major version.
- `first_today` is true on the first open of the day on that device. Counting those gives daily users; counting every event gives opens. The day of the last open is kept on the device and never sent.
- `distinct_id` is random and new every time, so two opens can't be linked to each other or to you. `$process_person_profile: false` tells PostHog to keep no profile, and `$geoip_disable: true` to skip working out where you are.
- **Never sent:** your name, your addresses, your accounts or which providers you use, anything about your mail (senders, subjects, counts, labels), what you do in the app, crash data, or any ID that lasts beyond one event.
- **Turn it off** in **Settings › Privacy & Security › Anonymous usage counts**. Nothing is sent from debug builds, test runs, builds made without `HITECHCLOUD_MAIL_POSTHOG_KEY` (any build you make yourself), or while you're offline.

[`HiTechCloudMail/Background/UsageCounts.swift`](HiTechCloudMail/Background/UsageCounts.swift) is all of the code, and its tests fail if the event ever carries anything more.

## HiTechCloud Mail everywhere

| Where | Get it | Languages |
| --- | --- | --- |
| [Mac, Windows, Linux](https://github.com/hitechcloudvn/hitechcloud-mail-desktop) | [Releases](https://github.com/hitechcloudvn/hitechcloud-mail-desktop/releases/latest), or [Homebrew](https://github.com/hitechcloudvn/homebrew-tap) | 26 |
| [Android](https://github.com/hitechcloudvn/hitechcloud-mail-android) | [Releases](https://github.com/hitechcloudvn/hitechcloud-mail-android/releases) | 26 |
| [iPhone and iPad](https://github.com/hitechcloudvn/hitechcloud-mail-ios) | [Releases](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases) | 26 |
| [HarmonyOS](https://github.com/hitechcloudvn/hitechcloud-mail-harmony) | [Releases](https://github.com/hitechcloudvn/hitechcloud-mail-harmony/releases) (not run on a device yet) | English, Vietnamese |

All of them run the same [mail engine](https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core), written in Rust.

## Documentation

- [Developing HiTechCloud Mail for iOS](docs/development.md): building, sign-in, the engine, tests and where things live
- [Architecture](docs/architecture.md): the layers, and where a feature plugs in
- [CONTRIBUTING.md](CONTRIBUTING.md): what a good change looks like, and the commit style

## Contributing

Bug fixes are welcome; for anything bigger, start a discussion first. [CONTRIBUTING.md](CONTRIBUTING.md) has how to
run it, what a good change looks like, and the commit style ([Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)).
Found a security problem? Report it privately: see [SECURITY.md](SECURITY.md).
Questions or ideas? Talk to us on [HiTechCloud Support](https://support.hitechcloud.vn).

## License

HiTechCloud Mail is free software, licensed under the GNU General Public License v3.0 or later ([LICENSE](LICENSE)), with an additional permission for app stores ([APP_STORE_EXCEPTION.md](APP_STORE_EXCEPTION.md)): anyone may ship HiTechCloud Mail or a fork through the App Store, Google Play or the Microsoft Store, as long as its source stays available under the same license. Versions released before this change were MIT ([docs/license-history/MIT-LICENSE.txt](docs/license-history/MIT-LICENSE.txt)).

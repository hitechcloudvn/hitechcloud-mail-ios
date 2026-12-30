<p align="center"><img src="images/banner-en.png" alt="HiTechCloud Mail for iPhone and iPad"></p>

# HiTechCloud Mail for iPhone and iPad: showcase

**English** · [Tiếng Việt](SHOWCASE.vi.md) · [Back to README](../../README.md)

SwiftUI mail app for iOS 26, with your mail and sign-ins kept on the device.

Download: [PowerPoint](hitechcloud-mail-ios-en.pptx) · [PDF](hitechcloud-mail-ios-en.pdf)

In Vietnamese: [all guides](../vi/README.md) · [108-slide deck](hitechcloud-mail-ios-day-du-vi.pdf) · [catalog](hitechcloud-mail-ios-catalog-vi.pdf) · [handbook](hitechcloud-mail-ios-so-tay-ky-thuat-vi.pdf)

## Built around the phone, not a cloud service

| Before | With this project |
| --- | --- |
| A push service reads your mail to notify you | New mail is fetched and read on the iPhone itself |
| Every sender gets the same grey initials | Verified logos appear only on mail that passes DMARC |
| Unknown senders land next to family | Gatekeeper holds the first mail until you decide |

## In daily use

<img src="images/features-en.png" alt="Inbox categories; Readable threads; Snooze; S/MIME and OpenPGP; Filters; 26 languages">

## Screenshots

**The inbox on an iPhone, light theme**

<img src="../../.github/assets/screens/en-inbox-light.png" alt="The inbox on an iPhone, light theme">

**A conversation in the dark theme**

<img src="../../.github/assets/screens/en-thread-dark.png" alt="A conversation in the dark theme">

**Inbox with the Vietnamese interface**

<img src="../../.github/assets/screens/vi-inbox-light.png" alt="Inbox with the Vietnamese interface">

## How mail reaches you

<img src="images/flow-en.png" alt="Sign in → Sync → Store → Read">

## In the repository

| Part | What it does |
| --- | --- |
| HiTechCloudMail/ | The app: SwiftUI views, background work, settings |
| Mail engine | Swift package with a prebuilt XCFramework |
| project.yml | XcodeGen description of the Xcode project |
| docs/ | Development guide, sample mail and telemetry |

## Try it on a simulator

1. Install Xcode 26 and XcodeGen on a Mac
2. Run xcodegen and open the project
3. Start the HiTechCloudMail scheme
4. Add an IMAP account with an app password

```bash
git clone https://github.com/hitechcloudvn/hitechcloud-mail-ios
cd hitechcloud-mail-ios

# Xcode 26 on a Mac, no Rust needed
brew install xcodegen
xcodegen
open HiTechCloudMail.xcodeproj

# run the "HiTechCloudMail" scheme on an iOS 26 simulator
```

## Not there yet

- **IPA is not signed.** To install a release, sign it with your own Apple Developer account
- **No App Store or TestFlight.** Releases are on GitHub only
- **Background refresh only.** HiTechCloud runs no push server yet, iOS decides when to check
- **iOS 26 or later.** Older iOS versions are not supported

## Deck preview

[<img src="images/deck-en.png" alt="Deck preview">](hitechcloud-mail-ios-en.pdf)

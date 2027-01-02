# Changes made by HiTechCloud

HiTechCloud Mail for iOS is a modified version of **Nimbra for iOS**
(https://github.com/nimbra-mail/ios) by Luan Gjokaj and the Nimbra contributors,
licensed under the GNU General Public License v3.0 or later with the app store
permission in APP_STORE_EXCEPTION.md. The full upstream git history is kept in this
repository. This file lists what HiTechCloud (Pho Tue Software Solutions JSC,
https://hitechcloud.vn) changed; these changes are licensed under the same terms.

Upstream base: nimbra-mail/ios at commit `184220a2415ebb8779e379125128e759f531a435`
(2026-12-27).

## 2026-12-27: v1.0.0-hitechcloud.1

1. Name: "Nimbra" is "HiTechCloud Mail" everywhere people read it (app name, Settings,
   notifications, all 26 languages in the string catalogs, docs). Code identifiers follow
   (`NimbraX` → `HiTechCloudMailX`, the Xcode target, scheme, folders and tests).
2. Identifiers: bundle id `vn.hitechcloud.mail` (extension `vn.hitechcloud.mail.NotificationService`,
   tests `vn.hitechcloud.mail.tests`), App Group `group.vn.hitechcloud.mail`, Keychain group
   `$(AppIdentifierPrefix)vn.hitechcloud.mail`, background task `vn.hitechcloud.mail.refresh`,
   URL scheme `hitechcloud-mail://`, Microsoft redirect `msauth.vn.hitechcloud.mail://auth`.
3. Icon: the app icon (asset catalog `AppIcon`, 1024 px) and the About picture are made from
   HiTechCloud's own logo file (hitechcloud500.png from hitechcloud.vn) by
   `tools/rebrand/icons.py`; upstream's icon (Icon Composer document) and README screenshots
   are removed.
4. Links: website https://hitechcloud.vn, privacy https://hitechcloud.vn/chinh-sach-bao-mat/,
   terms https://hitechcloud.vn/tos/, help and support https://support.hitechcloud.vn.
5. Nothing points at upstream's servers or accounts: the Apple team id is empty (set
   HiTechCloud's in project.yml), the Gmail Pub/Sub topic is empty, the push server is
   `push-mail.hitechcloud.vn`, a reserved name with no server behind it yet (push is off
   until HiTechCloud runs a push server there), and anonymous usage counts (PostHog) are only sent by a
   build given a key (none is).
   Google and Microsoft sign-in carry no client id: HiTechCloud embeds no Google or
   Microsoft OAuth client (the redirect scheme `msauth.vn.hitechcloud.mail` stays, unused).
   Gmail and Outlook sign in through HiTechCloud ID (IAM), which holds the sign-in with the
   provider and works once HiTechCloud has turned it on at its server; until then Gmail is
   added with IMAP/SMTP and an app password.
6. The engine is HiTechCloud's release of the core: Swift package
   https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core, exact version
   0.1.143-hitechcloud.1 (`HiTechCloudMailCore`).
7. CI builds and tests on GitHub's macOS runners; `.github/workflows/release.yml` publishes an
   UNSIGNED IPA for each `v*-hitechcloud.*` tag. Upstream's signing, TestFlight and
   over-the-air steps need HiTechCloud's own Apple Developer account.
8. Upstream's company name and sample addresses are replaced by example.com samples; sample
   people (including the upstream author's name in demo data) are kept as they were.

## Unreleased

1. **Verified brands.** A blue check beside a sender whose logo a Verified Mark Certificate
   proves to be theirs, and whose it is in the message's details. It needs HiTechCloud's core
   `0.1.142-hitechcloud.1`.
2. **Re-signed copies.** `Shared/Signing.swift` reads the App Group and the Keychain group from the
   provisioning profile the app was signed with, so an IPA signed with another certificate can
   keep a sign-in. Releases also carry `-unsigned-no-extensions.ipa`, without `PlugIns/`.
3. **The iPhone's layout.** A search bar over every list, the mailboxes in a drawer, a floating
   Compose button, a thread's actions in the top bar, and rows with a star
   (`HiTechCloudMail/App/Phone/`) replace upstream's tabs (`MainTabView`, `App/TabBar/`).

## 2026-12-31: merged upstream

1. Merged nimbra-mail/ios up to commit `e2803f8` (2026-12-30): a Space can stand alone, deleting a folder says that its mail goes with it, and deleting a Space in Settings no longer closes the app.

## 2027-01-02: merged upstream

1. Merged nimbra-mail/ios up to commit `f2613dc` (2026-12-31): lists grouped by day, week, month and year, Mark all as
   read with Undo, the strip of inbox categories, account names on rows, mail grouped by sender, the new Search, arrows
   and what follows in an open thread, Settings on one page, sheets as tall as their content, signing in from the
   inbox, and the fixes to Compose, Undo, links and older mail.
2. Left out: the changes to the tab bar at the bottom (its folder button, the accounts in its round button and the
   setting for its side), which the iPhone's layout here does not have. The Inbox and the mailbox listed
   still follow one account, picked in the drawer.
3. Applied three open upstream pull requests: #255, #253 and #251.

## Following upstream

The rebrand is a script, so upstream changes can be merged and rebranded again:

```sh
git remote add upstream https://github.com/nimbra-mail/ios.git   # once
git fetch upstream
git merge upstream/main            # conflicts: take upstream's side, the script redoes ours
python3 tools/rebrand/rebrand.py ios --icons   # needs Pillow for --icons
python3 tools/rebrand/rebrand.py ios --check   # exits 0 when nothing is left
```

Read the script's warnings: a patch whose spot upstream changed is skipped, not guessed.

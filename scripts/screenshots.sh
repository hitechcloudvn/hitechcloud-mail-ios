#!/usr/bin/env bash
# Pictures of the debug build on its sample mail (no account, no network), from a booted
# simulator: scripts/screenshots.sh <HiTechCloudMail.app> <folder>
set -euo pipefail
bundle=$1 out=$2 app=vn.hitechcloud.mail
mkdir -p "$out"
xcrun simctl install booted "$bundle"
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 \
  --wifiBars 3 --cellularBars 4

shot() { # <name> <launch arguments…>
  local name=$1; shift
  xcrun simctl terminate booted $app 2>/dev/null || true
  xcrun simctl launch booted $app -SignedIn YES -AppleLanguages "($language)" -AppleLocale "$locale" "$@" >/dev/null
  sleep "${wait:-7}"
  xcrun simctl io booted screenshot "$out/$name.png" >/dev/null
}

for pair in vi:vi_VN en:en_US; do
  language=${pair%:*} locale=${pair#*:}
  for look in light dark; do
    xcrun simctl ui booted appearance $look
    wait=9 shot "$language-inbox-$look"
    wait=10 shot "$language-thread-$look" -OpenThread first
    shot "$language-drawer-$look" -Drawer YES
    shot "$language-drawer-account-$look" -Drawer YES -EveryAccount NO
    shot "$language-select-$look" -Select 3
    shot "$language-compose-$look" -Compose attachments
    shot "$language-trash-$look" -Mailbox trash
  done
  xcrun simctl ui booted appearance light
  shot "$language-settings" -Present settings
  shot "$language-appearance" -Present settings -SettingsScreen appearance
  shot "$language-security" -Present settings -SettingsScreen security
  shot "$language-gatekeeper" -Gatekeeper YES
  shot "$language-search" -Present search -SearchQuery mi
  shot "$language-search-empty" -Present search
  shot "$language-scheduled" -Mailbox scheduled
  shot "$language-templates" -Mailbox templates
  shot "$language-add-account" -Present add-account
  xcrun simctl ui booted content_size accessibility-medium
  shot "$language-inbox-large-text"
  shot "$language-drawer-large-text" -Drawer YES
  wait=10 shot "$language-thread-large-text" -OpenThread first
  xcrun simctl ui booted content_size large
done

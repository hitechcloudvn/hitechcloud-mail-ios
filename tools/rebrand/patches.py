# SPDX-License-Identifier: GPL-3.0-or-later
#
# HiTechCloud Mail: the repository-specific part of the rebrand (see rebrand.py).
# Each change is a plain text replacement or a small edit that is skipped, with a
# warning, when upstream has changed the spot it applies to, so a rerun after an
# upstream merge never breaks silently: read the warnings.

import re
import shutil
from pathlib import Path

WARNINGS = []


def warn(msg):
    WARNINGS.append(msg)
    print(f"warning: {msg}")


def edit(root: Path, rel: str, old: str, new: str, regex=False, count=0, optional=False):
    """Replaces `old` by `new` in `rel`. Quiet when `new` is already there (a rerun)."""
    path = root / rel
    if not path.exists():
        if not optional:
            warn(f"{rel}: missing")
        return
    text = path.read_text(encoding="utf-8")
    if regex:
        out, n = re.subn(old, new, text, count=count, flags=re.M)
    else:
        n = text.count(old)
        out = text.replace(old, new) if n else text
    if n == 0:
        if (regex or new not in text) and not optional:
            warn(f"{rel}: not found: {old[:70]!r}")
        return
    path.write_text(out, encoding="utf-8")


def remove(root: Path, rel: str):
    path = root / rel
    if path.is_dir():
        shutil.rmtree(path)
    elif path.exists():
        path.unlink()


# --------------------------------------------------------------------------------------
# Every repository.

RUNNERS = [
    (r"blacksmith-\d+vcpu-ubuntu-(\d{2})(\d{2})-arm", r"ubuntu-\1.\2-arm"),
    (r"blacksmith-\d+vcpu-ubuntu-(\d{2})(\d{2})", r"ubuntu-\1.\2"),
    (r"blacksmith-\d+vcpu-macos-(\d+)", r"macos-\1"),
    (r"blacksmith-\d+vcpu-windows-(\d{4})", r"windows-\1"),
]

BOT_NAME = "github-actions[bot]"
BOT_EMAIL = "41898828+github-actions[bot]@users.noreply.github.com"


def workflows(root: Path):
    wf = root / ".github" / "workflows"
    if not wf.is_dir():
        return
    for p in sorted(wf.glob("*.yml")):
        text = p.read_text(encoding="utf-8")
        out = text
        for pat, rep in RUNNERS:
            out = re.sub(pat, rep, out)
        # Upstream's maintainer identity on release commits: the Actions bot instead.
        out = out.replace('git config user.name "Luan Gjokaj"', f'git config user.name "{BOT_NAME}"')
        out = re.sub(r'git config user\.email "[^"]*luangjokaj[^"]*"',
                     f'git config user.email "{BOT_EMAIL}"', out)
        if out != text:
            p.write_text(out, encoding="utf-8")


def before(repo: str, root: Path):
    pass


def after(repo: str, root: Path):
    workflows(root)
    {"core": core, "desktop": desktop, "android": android, "ios": ios, "tap": tap}[repo](root)
    if WARNINGS:
        print(f"{len(WARNINGS)} warnings: check the patches in tools/rebrand/patches.py")


# --------------------------------------------------------------------------------------
# hitechcloud-mail-desktop-core (from nimbra-mail/core)

def core(root: Path):
    # The phone setup file's 8-byte magic (it was the old name and "/1").
    edit(root, "crates/hitechcloud-mail-core/src/phone_setup.rs",
         'const MAGIC: &[u8; 8] = b"HITECHCLOUD_MAIL/1";', 'const MAGIC: &[u8; 8] = b"HITECH/1";')
    # Releases: versions may carry a suffix (0.1.132-hitechcloud.1), and the release
    # runs with the workflow's own token unless a RELEASE_TOKEN is given.
    rel = "scripts/release"
    edit(root, rel,
         r'[[ "$VERSION" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]',
         r'[[ "$VERSION" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?$ ]]')
    edit(root, rel,
         'new = tuple(int(x) for x in sys.argv[1].split("."))\n'
         'last = tuple(int(x) for x in sys.argv[2].split(".")) if sys.argv[2] else None\n'
         'sys.exit(0 if last is None or new > last else 1)',
         '# Semantic versions: 0.1.132-hitechcloud.2 is newer than 0.1.132-hitechcloud.1, and\n'
         '# a first 0.1.132-hitechcloud.1 is newer than the upstream 0.1.132 it is built on.\n'
         'def key(v):\n'
         '    base, _, pre = v.partition("-")\n'
         '    nums = tuple(int(x) for x in base.split("."))\n'
         '    if not pre:\n'
         '        return nums, (1,)\n'
         '    parts = tuple((0, int(p), "") if p.isdigit() else (1, 0, p) for p in pre.split("."))\n'
         '    return nums, (0,) + parts\n'
         'new = key(sys.argv[1])\n'
         'last = key(sys.argv[2]) if sys.argv[2] else None\n'
         'if last and "-" not in sys.argv[2] and "-" in sys.argv[1] and new[0] == last[0]:\n'
         '    sys.exit(0)\n'
         'sys.exit(0 if last is None or new > last else 1)')
    wf = ".github/workflows/release.yml"
    edit(root, wf,
         '''      - name: RELEASE_TOKEN is set
        env:
          RELEASE_TOKEN: ${{ secrets.RELEASE_TOKEN }}
        run: |
          if [ -z "$RELEASE_TOKEN" ]; then
            echo "::error::Add the RELEASE_TOKEN secret to the release environment (docs/releasing.md)."
            exit 1
          fi
''',
         '''      - name: RELEASE_TOKEN or the workflow's token
        env:
          RELEASE_TOKEN: ${{ secrets.RELEASE_TOKEN }}
        run: |
          if [ -z "$RELEASE_TOKEN" ]; then
            echo "::notice::No RELEASE_TOKEN: the workflow's own token pushes the release commit and tag."
          fi
''')
    edit(root, wf, "token: ${{ secrets.RELEASE_TOKEN }}",
         "token: ${{ secrets.RELEASE_TOKEN || github.token }}")
    edit(root, wf, "GH_TOKEN: ${{ secrets.RELEASE_TOKEN }}",
         "GH_TOKEN: ${{ secrets.RELEASE_TOKEN || github.token }}")
    edit(root, wf, '''if [[ ! "$VERSION" =~ ^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)$ ]]; then
            echo "::error::The version must be X.Y.Z, like 0.2.0 (no v)."''',
         '''if [[ ! "$VERSION" =~ ^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?$ ]]; then
            echo "::error::The version must be X.Y.Z or X.Y.Z-suffix, like 0.1.132-hitechcloud.1 (no v)."''')
    edit(root, wf, "description: Version to release, X.Y.Z (no v)",
         "description: Version to release, X.Y.Z or X.Y.Z-hitechcloud.N (no v)")


# --------------------------------------------------------------------------------------
# hitechcloud-mail-desktop (from nimbra-mail/desktop)

def desktop(root: Path):
    pass


# --------------------------------------------------------------------------------------
# hitechcloud-mail-android (from nimbra-mail/android)

def android(root: Path):
    pass


# --------------------------------------------------------------------------------------
# hitechcloud-mail-ios (from nimbra-mail/ios)

def ios(root: Path):
    yml = "project.yml"
    # Upstream's Apple team: none until HiTechCloud's own Team ID is set.
    edit(root, yml, r"^(\s*)DEVELOPMENT_TEAM: \w+$", r'\1DEVELOPMENT_TEAM: ""', regex=True,
         optional=True)
    # The engine: HiTechCloud's release of the core.
    edit(root, yml, r"^(\s*exactVersion:) 0\.1\.132$", r"\1 0.1.143-hitechcloud.1", regex=True,
         optional=True)
    edit(root, yml, "INFOPLIST_KEY_CFBundleDisplayName: HiTechCloudMail\n",
         'INFOPLIST_KEY_CFBundleDisplayName: "HiTechCloud Mail"\n')
    # Upstream's Gmail Pub/Sub topic (its Google Cloud project): none.
    edit(root, "Config/Push.xcconfig", r"^(HITECHCLOUD_MAIL_GMAIL_TOPIC =).*$", r"\1", regex=True)
    # README: upstream's screenshots show its brand (removed), its Discord is HiTechCloud
    # support here, and the first lines say what this repository is.
    remove(root, ".github/assets/showcase.png")
    edit(root, "README.md", r'\n<p align="center">\n  <img src="\.github/assets/showcase\.png"[^\n]*\n</p>\n',
         "\n", regex=True, optional=True)
    edit(root, "README.md",
         '<img src="https://img.shields.io/badge/chat-Discord-5865F2?style=flat&logo=discord&logoColor=white" alt="Discord" />',
         '<img src="https://img.shields.io/badge/support-HiTechCloud-1a8fd1?style=flat" alt="HiTechCloud Support" />',
         optional=True)
    edit(root, "README.md", '<a href="https://support.hitechcloud.vn">Discord</a>',
         '<a href="https://support.hitechcloud.vn">Support</a>', optional=True)
    banner = (
        "> **HiTechCloud Mail for iOS** is a modified version of an open-source mail app, "
        "rebranded by [HiTechCloud](https://hitechcloud.vn) and distributed under the same "
        "license (GPL-3.0-or-later). The original project, its authors and the upstream "
        "commit are named in [NOTICE](NOTICE); the changes are in "
        "[CHANGES-HITECHCLOUD.md](CHANGES-HITECHCLOUD.md).\n"
    )
    readme = root / "README.md"
    text = readme.read_text(encoding="utf-8")
    if "CHANGES-HITECHCLOUD.md" not in text and "</div>\n" in text:
        readme.write_text(text.replace("</div>\n", "</div>\n\n" + banner, 1), encoding="utf-8")
    # Upstream's company (Riangle): HiTechCloud's in the App Store notes, a sample name
    # elsewhere (example.com, as the sample addresses).
    edit(root, "docs/app-store.md", "Riangle doo", "Pho Tue Software Solutions JSC", optional=True)
    for rel in ("HiTechCloudMail/Model/SampleData+SystemContacts.swift",
                "HiTechCloudMail/Features/Compose/FromField.swift",
                "HiTechCloudMailTests/ComposeTests.swift"):
        edit(root, rel, "RIANGLE.COM", "EXAMPLE.COM", optional=True)
        edit(root, rel, '"Riangle"', '"Example"', optional=True)
    # Upstream's Apple team id: HiTechCloud's, given by whoever builds.
    edit(root, "scripts/serve-ipa.sh", 'TEAM="62TSR9B3L6"',
         'TEAM="${HITECHCLOUD_MAIL_TEAM_ID:?Set HITECHCLOUD_MAIL_TEAM_ID to your Apple Developer Team ID}"',
         optional=True)
    for rel in ("docs/development.md", "docs/ota.md"):
        edit(root, rel, "team `62TSR9B3L6`", "your Apple Developer team (Team ID in project.yml)",
             optional=True)
    # Upstream's push server repository has no HiTechCloud counterpart yet.
    edit(root, "docs/development.md",
         "(`https://push-mail.hitechcloud.vn`, the [push](https://github.com/hitechcloudvn/push) repo;",
         "(`https://push-mail.hitechcloud.vn`, a placeholder: no push server runs there yet, so push "
         "is off until HiTechCloud deploys one;", optional=True)
    edit(root, ".github/CODEOWNERS", "* @luangjokaj", "* @thanhan92f1", optional=True)
    # The core's Swift API spells is_hitechcloud_mail_link as UniFFI does.
    edit(root, "HiTechCloudMail/Model/AppModel+Links.swift", "isHiTechCloudMailLink(",
         "isHitechcloudMailLink(", optional=True)
    # App password help: HiTechCloud's support site, keeping the provider's section.
    edit(root, "HiTechCloudMail/Engine/AppPasswordProvider+Help.swift",
         'URL(string: "https://support.hitechcloud.vn\\(section)")',
         'URL(string: "https://support.hitechcloud.vn/#\\(section)")', optional=True)
    for rel, sections in (("HiTechCloudMailTests/ImapSetupTests.swift", ("gmail", "yahoo")),
                          ("HiTechCloudMailTests/SettingsTests.swift", ("yahoo",))):
        path = root / rel
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        out = text.replace('URL(string: "https://support.hitechcloud.vn\\(section)")',
                           'URL(string: "https://support.hitechcloud.vn/#\\(section)")')
        for s in sections:
            out = out.replace('URL(string: "https://support.hitechcloud.vn")',
                              f'URL(string: "https://support.hitechcloud.vn/#{s}")', 1)
        if out != text:
            path.write_text(out, encoding="utf-8")
    # A sample address once at upstream's company domain: example.com now.
    edit(root, "HiTechCloudMailTests/ModelTests.swift", '#expect(account.name == "hitechcloud.vn")',
         '#expect(account.name == "example.com")', optional=True)
    # Folder names that the display rule turned into prose.
    for path in root.rglob("*"):
        if ".git" in path.parts or "tools" in path.parts or not path.is_file():
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        out = re.sub(r"HiTechCloud Mail(?=/|\.xcodeproj|Tests\b)", "HiTechCloudMail", text)
        if out != text:
            path.write_text(out, encoding="utf-8")


# --------------------------------------------------------------------------------------
# homebrew-tap

def tap(root: Path):
    pass

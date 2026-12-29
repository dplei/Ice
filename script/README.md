# Scripts

Local dev and release helpers. Run from the repository root.

## Local development

```bash
# Build Debug and launch the app
./script/run.sh

# Build Release DMG into release/ (optional version override for About)
./script/build.sh [vX.Y.Z]

# Same lint + build as CI — run before pushing (optional tag check)
./script/ci-local.sh [vX.Y.Z]
```

Install SwiftLint first if needed: `brew install swiftlint`.

## Render the README animation

On macOS with Xcode and FFmpeg, run this from the repository root. The Swift script draws a six-second loop in memory using the Ice assets, system symbols and sample badges. It does not launch Ice or read the screen.

```bash
set -o pipefail
swift script/render-ice-bar.swift | ffmpeg -y \
  -f rawvideo -pix_fmt rgba -s 1200x440 -r 20 -i - \
  -filter_complex 'split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle' \
  -loop 0 Resources/vid/ice-bar.gif
```

## Ice Bar regression checks

```bash
swift script/tests/item-discovery.swift
swift script/tests/ice-bar-position.swift
swift script/tests/ax-item-press.swift
swift script/tests/ax-row-filter.swift
swift script/tests/ax-activation.swift
swift script/tests/trailing-pill.swift
```

These checks compile and execute the cache/positioning methods from the current
source with controlled WindowServer and screen inputs. They cover missing
dividers, retries with unchanged window IDs, and positioning without a window
ID. They need Xcode's Swift toolchain, but no privacy grants or running Ice app.
They do not replace testing Accessibility discovery and icon clicks in the app.

The AX check executes the discovery and press implementation against an in-memory
Accessibility tree. It verifies selection for anonymous or identically named
siblings, changing titles, stale elements, and denied permission without clicking
the real menu bar.

The activation check runs the Ice Bar click handler and temporary-reveal lifecycle
against a controlled menu server: originals must be shown before pressing, menus
must remain visible until closed, and cleanup must preserve newer user choices.
It also executes the section's hide/start/stop-rehide methods to check compact
popups, submenu dismissal, automatic rehide suppression and restart after a fired
timer, and explicit hiding while activation is in progress.

The trailing-pill check runs the split shape's measurement helpers: a sweep
that still sees a hidden icon right after a collapse must not widen the pill
again, frames as wide as half the display never count as icons, and the
item-list fallback reads only icons drawn on the measured display.

## After installing a build

```bash
# Clear stale TCC entries so Accessibility / Screen Recording can be re-granted
./script/fix-permissions.sh [/path/to/Ice.app]
```

Ad-hoc signed builds are pinned to a `cdhash` that changes with every build, so the grant recorded for the previous binary stops matching — System Settings shows the toggle on while the app is denied. Releases are signed with the stable `Ice Release` certificate instead, so this is only needed when switching from an ad-hoc build. See [Permissions](../README.md#permissions).

## Signing and updates

The release workflow uses two independent signing identities. The self-signed **Ice Release** certificate signs the app. A dedicated **Sparkle Ed25519 key** signs both the update feed and the ZIP. Keep both backed up securely. Changing the certificate can reset privacy grants. Losing the Sparkle key can require a manual reinstall.

### One-time setup for dplei/Ice

Use the existing certificate if available. Only run `./script/create-release-cert.sh --import` for a new identity. It creates the certificate and password in `~/.ice-signing` and imports the identity into the login keychain.

Use the Sparkle tools from the resolved Xcode package (`SourcePackages/artifacts/sparkle/Sparkle/bin`). Generate a dedicated key once and keep the same account for future releases. The following commands create or reuse the key in the login keychain, export a backup and configure the GitHub Actions repository variable and secrets.

```bash
set -euo pipefail
umask 077
account=dplei.Ice
repo=dplei/Ice
keys="$HOME/.ice-signing"
test ! -e "$keys/sparkle.key"
generate_keys --account "$account"
generate_keys --account "$account" -x "$keys/sparkle.key"
gh variable set SPARKLE_PUBLIC_ED_KEY -R "$repo" --body "$(generate_keys --account "$account" -p)"
gh secret set SPARKLE_PRIVATE_KEY -R "$repo" < "$keys/sparkle.key"
base64 -i "$keys/ice-release.p12" | gh secret set MACOS_CERT_P12 -R "$repo"
gh secret set MACOS_CERT_PASSWORD -R "$repo" < "$keys/ice-release.password"
```

### Test before publishing

Run `swift script/tests/update-source.swift` for the Debug and Release configuration checks. Debug builds and builds without a public key leave Sparkle off. For a local release rehearsal from a full checkout, use the public key when building and supply the private key only to the packaging step.

```bash
SPARKLE_PUBLIC_ED_KEY="$(generate_keys --account dplei.Ice -p)" ./script/build.sh vX.Y.Z
# Use the path printed after "Found app" by build.sh.
SPARKLE_PRIVATE_KEY="$(cat "$HOME/.ice-signing/sparkle.key")" \
  ./script/update-appcast.sh vX.Y.Z /path/to/Ice.app release
```

The packaging script verifies the app signature, generates a signed feed for this tag and verifies both signatures before writing `Ice.zip` and `appcast.xml`. It does not publish anything.

### Publish a stable release

Commit the release changes, then run `./script/release.sh vX.Y.Z` to check, tag and push. Use a new, higher version on a descendant of the last release. CI and local tagged builds use 1117 plus the commit count for Sparkle’s build number.

The Release workflow publishes both assets in the same GitHub Release. The [stable feed](https://github.com/dplei/Ice/releases/latest/download/appcast.xml) points to the latest release, and each enclosure points to its own tag. The feed is available after the first release. Keep both assets on every stable release.

For a live check, open the previous signed release and choose **Ice Settings → About → Check for Updates**. A build that still points at the upstream feed requires a one-time manual installation of this fork.

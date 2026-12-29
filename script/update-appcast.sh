#!/bin/bash
# Build and verify the two release assets locally. Nothing is published here.
# Usage: ./script/update-appcast.sh vX.Y.Z path/to/Ice.app output-directory
# SPARKLE_PRIVATE_KEY is the base64 Sparkle key, read from the environment.
set -euo pipefail

if [[ $# != 3 || ! "$1" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ || ! -d "$2" || "${2##*/}" != Ice.app ]]; then
    echo "usage: $0 vX.Y.Z path/to/Ice.app output-directory" >&2
    exit 1
fi
: "${SPARKLE_PRIVATE_KEY:?Set the Sparkle signing key before packaging}"
tag=$1
app=$2
out=$3
prefix="https://github.com/dplei/Ice/releases/download/$tag/"
plist="$app/Contents/Info.plist"
read_info() { plutil -extract "$1" raw -o - "$plist"; }

if [[ $(read_info SUFeedURL) != https://github.com/dplei/Ice/releases/latest/download/appcast.xml ||
      $(read_info SURequireSignedFeed) != true || $(read_info SUVerifyUpdateBeforeExtraction) != true ||
      $(read_info CFBundleShortVersionString) != "${tag#v}" ]]; then
    echo "Release version or Sparkle feed configuration is incorrect" >&2
    exit 1
fi
public_key=$(read_info SUPublicEDKey)
if [[ -z "$public_key" || "$public_key" == '5giXQMfuJxsXCpuCn1XxL2IFkBoSiNMiP4rNwAanT7A=' ]]; then
    echo "Missing or upstream Sparkle public key" >&2
    exit 1
fi

codesign --verify --deep --strict "$app"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
ditto -c -k --keepParent "$app" "$work/Ice.zip"
printf '%s' "$SPARKLE_PRIVATE_KEY" | generate_appcast --ed-key-file - --download-url-prefix "$prefix" "$work"
feed="$work/appcast.xml"

# generate_appcast can warn about a key mismatch and still produce XML.
# Require both signatures, plus the exact version and download URL we will ship.
printf '%s' "$SPARKLE_PRIVATE_KEY" | sign_update --verify --ed-key-file - "$feed"
signature=$(python3 - "$feed" "${prefix}Ice.zip" "$(read_info CFBundleVersion)" "${tag#v}" <<'PY'
import sys
import xml.etree.ElementTree as ET

feed, url, build, version = sys.argv[1:]
ns = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
item, = ET.parse(feed).findall("channel/item")
archive, = item.findall("enclosure")
if (archive.get("url") != url or item.findtext(ns + "version") != build
        or item.findtext(ns + "shortVersionString") != version):
    raise SystemExit("Unexpected appcast URL or version")
signature = archive.get(ns + "edSignature")
if not signature:
    raise SystemExit("Missing archive signature. Check the Sparkle key pair.")
print(signature)
PY
)
printf '%s' "$SPARKLE_PRIVATE_KEY" | sign_update --verify --ed-key-file - "$work/Ice.zip" "$signature"

mkdir -p "$out"
mv "$work/Ice.zip" "$feed" "$out/"

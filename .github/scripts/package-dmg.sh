#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: package-dmg.sh --app <path> --notices <path> --output <path> --identity <identity> --version <version>

Packages a signed macOS app, third-party notices, and an Applications shortcut
into a read-only DMG with a styled install window, then signs and verifies the
disk image. Needs Python 3.11 or later and network access to PyPI.
EOF
}

app_path=""
notices_path=""
output_path=""
signing_identity=""
version=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --app)
      app_path="$2"
      shift 2
      ;;
    --notices)
      notices_path="$2"
      shift 2
      ;;
    --output)
      output_path="$2"
      shift 2
      ;;
    --identity)
      signing_identity="$2"
      shift 2
      ;;
    --version)
      version="$2"
      shift 2
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$app_path" || -z "$notices_path" || -z "$output_path" || -z "$signing_identity" || -z "$version" ]]; then
  usage >&2
  exit 2
fi

if [[ ! -d "$app_path" || "${app_path##*.}" != "app" ]]; then
  echo "Expected an app bundle at: $app_path" >&2
  exit 2
fi

if [[ ! -f "$notices_path" ]]; then
  echo "Expected third-party notices at: $notices_path" >&2
  exit 2
fi

volume_name="Quorra ${version}"
dmg_resources="$(cd "$(dirname "${BASH_SOURCE[0]}")/../dmg" && pwd)"
tools_directory="$(mktemp -d)"

cleanup() {
  rm -rf "$tools_directory"
}
trap cleanup EXIT

mkdir -p "$(dirname "$output_path")"
rm -f "$output_path"

# dmgbuild writes the window layout itself, so no logged-in Finder is needed.
python3 -m venv "$tools_directory/venv"
"$tools_directory/venv/bin/pip" install \
  --quiet \
  --disable-pip-version-check \
  --only-binary :all: \
  --require-hashes \
  --requirement "$dmg_resources/requirements.txt"

"$tools_directory/venv/bin/dmgbuild" \
  --settings "$dmg_resources/settings.py" \
  -D "app=$app_path" \
  -D "notices=$notices_path" \
  -D "background=$dmg_resources/background.png" \
  "$volume_name" \
  "$output_path"

codesign \
  --force \
  --sign "$signing_identity" \
  --timestamp \
  --identifier dev.ajbeck.quorra.dmg \
  "$output_path"

codesign --verify --verbose=4 "$output_path"

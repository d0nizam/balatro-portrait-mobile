#!/data/data/com.termux/files/usr/bin/bash
# Build Balatro Portrait Mobile with native Discord Rich Presence entirely in Termux.
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"
SDK_ZIP="${BALATRO_DISCORD_SDK_ZIP:-}"
SDK_URL="${BALATRO_DISCORD_SDK_URL:-}"
SDK_SHA256="${BALATRO_DISCORD_SDK_SHA256:-}"
REFERENCE_APK="${BALATRO_DISCORD_REFERENCE_APK:-}"
NDK_ROOT="${BALATRO_DISCORD_RPC_NDK:-}"
NDK_ARCHIVE=""
NDK_SHA256=""
ANDROID_HOME_VALUE="${ANDROID_HOME:-$HOME/android-sdk}"
ANDROID_API="35"
SKIP_PACKAGES=0
ACCEPT_LICENSE=0
TRUST_UNVERIFIED=0
BUILD_ARGS=()

usage() {
  cat <<'EOF'
Balatro Discord RPC — Termux one-command build

Usage:
  bash discord-rpc/tools/termux-build.sh [options]

Options:
  --sdk ZIP|DIR|AAR          Local Discord Social SDK ZIP/folder/AAR (auto-detected in Downloads)
  --sdk-url URL              Private HTTPS URL of SDK ZIP/AAR; token from BALATRO_DISCORD_SDK_TOKEN
  --sdk-sha256 HEX           Expected SHA-256 of the staged discord_partner_sdk.aar
  --reference-apk APK        Original Balatro Portrait Mobile APK (for libc++ exact match)
  --ndk DIR                  Existing Termux Android NDK r25c root
  --ndk-archive FILE         Local Termux NDK r25c archive instead of GitHub download
  --ndk-sha256 HEX           Expected SHA-256 for the NDK archive
  --android-home DIR         SDK root (default: ~/android-sdk)
  --android-api N            Android platform API (default: 35)
  --skip-package-install     Do not run pkg update/install
  --accept-android-sdk-license
                             Accept the Google SDK platform license without prompt
  --trust-unverified-ndk     Allow a GitHub release archive without upstream SHA-256
  --                         End Discord options; pass remaining args to the
                             original balatro-portrait-mobile termux-build.sh
  -h, --help                 Show this help

The command prepares Discord native dependencies, then delegates the actual
Balatro build to the original termux-build.sh. All remaining arguments are
passed through (for example: --steamodded --disable-crt).
EOF
}

while (($#)); do
  case "$1" in
    --sdk) SDK_ZIP="$2"; shift 2 ;;
    --sdk-url) SDK_URL="$2"; shift 2 ;;
    --sdk-sha256) SDK_SHA256="$2"; shift 2 ;;
    --reference-apk) REFERENCE_APK="$2"; shift 2 ;;
    --ndk) NDK_ROOT="$2"; shift 2 ;;
    --ndk-archive) NDK_ARCHIVE="$2"; shift 2 ;;
    --ndk-sha256) NDK_SHA256="$2"; shift 2 ;;
    --android-home) ANDROID_HOME_VALUE="$2"; shift 2 ;;
    --android-api) ANDROID_API="$2"; shift 2 ;;
    --skip-package-install) SKIP_PACKAGES=1; shift ;;
    --accept-android-sdk-license) ACCEPT_LICENSE=1; shift ;;
    --trust-unverified-ndk) TRUST_UNVERIFIED=1; shift ;;
    --) shift; BUILD_ARGS+=("$@"); break ;;
    -h|--help) usage; exit 0 ;;
    *) BUILD_ARGS+=("$1"); shift ;;
  esac
done

# Expand a leading ~/ supplied as a quoted command-line argument.
ANDROID_HOME_VALUE="${ANDROID_HOME_VALUE/#\~/$HOME}"
NDK_ROOT="${NDK_ROOT/#\~/$HOME}"
NDK_ARCHIVE="${NDK_ARCHIVE/#\~/$HOME}"
SDK_ZIP="${SDK_ZIP/#\~/$HOME}"
REFERENCE_APK="${REFERENCE_APK/#\~/$HOME}"

if [[ -z "${PREFIX:-}" || "$PREFIX" != /data/data/com.termux/* ]]; then
  echo "ERROR: This script must run inside Termux (ARM64)." >&2
  exit 1
fi
if [[ "$(uname -m)" != "aarch64" ]]; then
  echo "ERROR: This build currently targets Termux aarch64 only; found $(uname -m)." >&2
  exit 1
fi
if [[ ! -f "$REPO_ROOT/build.py" || ! -d "$REPO_ROOT/src" || ! -f "$REPO_ROOT/termux-build.sh" ]]; then
  echo "ERROR: Could not find build.py, src/ and the upstream termux-build.sh at $REPO_ROOT" >&2
  exit 1
fi

# Convenience discovery for files copied through Android shared storage.
# Precedence: explicit --sdk, then --sdk-url/env URL, then local files.
if [[ -z "$SDK_ZIP" && -z "$SDK_URL" ]]; then
  for candidate in \
    "$HOME/storage/downloads/DiscordSocialSdk.zip" \
    "$HOME/storage/downloads/Discord-Social-SDK.zip" \
    "$HOME/storage/downloads/discord_social_sdk.zip" \
    "$HOME/storage/downloads"/DiscordSocialSdk*.zip \
    "$HOME/storage/downloads"/DiscordSocialSdk*.aar \
    "$HOME/storage/downloads"/discord_partner_sdk*.aar; do
    if [[ -f "$candidate" ]]; then SDK_ZIP="$candidate"; break; fi
  done
fi
if [[ -z "$REFERENCE_APK" ]]; then
  for candidate in \
    "$REPO_ROOT/balatro-portrait-mobile.apk" \
    "$REPO_ROOT/balatro.apk" \
    "$HOME/storage/downloads/balatro-portrait-mobile.apk" \
    "$HOME/storage/downloads/Balatro Portrait Mobile.apk"; do
    if [[ -f "$candidate" ]]; then REFERENCE_APK="$candidate"; break; fi
  done
fi
if [[ -z "$REFERENCE_APK" || ! -f "$REFERENCE_APK" ]]; then
  echo "ERROR: Supply --reference-apk <original-balatro-portrait-mobile.apk>." >&2
  echo "The native step compares libc++_shared.so byte-for-byte before injection." >&2
  exit 1
fi
if [[ -z "$SDK_ZIP" && -z "$SDK_URL" && ! -f "$REPO_ROOT/discord-rpc/vendor/discord_partner_sdk.aar" ]]; then
  echo "ERROR: No Discord SDK source available." >&2
  echo "  Local:           --sdk <DiscordSocialSdk.zip|sdk-folder|discord_partner_sdk.aar>" >&2
  echo "                   (files in ~/storage/downloads/ are auto-detected)" >&2
  echo "  Private artifact: --sdk-url <https-url> with BALATRO_DISCORD_SDK_TOKEN," >&2
  echo "                   or set BALATRO_DISCORD_SDK_URL (+ optional BALATRO_DISCORD_SDK_SHA256)" >&2
  echo "  Or stage the AAR once in discord-rpc/vendor/." >&2
  echo "The official SDK is downloaded by the builder from Discord Developer Portal." >&2
  exit 1
fi

cd "$REPO_ROOT"
echo "[1/4] Checking the existing Balatro build hook…"
"$PYTHON_BIN" "$REPO_ROOT/discord-rpc/tools/patch_build.py" "$REPO_ROOT"

PREPARE=("$PYTHON_BIN" "$REPO_ROOT/discord-rpc/tools/prepare_discord.py" \
  --termux --sdk-root "$ANDROID_HOME_VALUE" --android-api "$ANDROID_API" \
  --reference-apk "$REFERENCE_APK")
if [[ -n "$SDK_ZIP" ]]; then
  PREPARE+=(--sdk "$SDK_ZIP")
elif [[ -n "$SDK_URL" ]]; then
  PREPARE+=(--sdk-url "$SDK_URL")
fi
if [[ -n "$SDK_SHA256" ]]; then PREPARE+=(--expected-sha256 "$SDK_SHA256"); fi
if [[ -n "$NDK_ROOT" ]]; then PREPARE+=(--ndk "$NDK_ROOT"); fi
if [[ -n "$NDK_ARCHIVE" ]]; then PREPARE+=(--ndk-archive "$NDK_ARCHIVE"); fi
if [[ -n "$NDK_SHA256" ]]; then PREPARE+=(--ndk-sha256 "$NDK_SHA256"); fi
if ((SKIP_PACKAGES)); then PREPARE+=(--no-install-termux-packages); fi
if ((ACCEPT_LICENSE)); then PREPARE+=(--accept-android-sdk-license); fi
if ((TRUST_UNVERIFIED)); then PREPARE+=(--trust-unverified-ndk); fi

echo "[2/4] Installing Termux tools, preparing Android SDK/NDK and compiling Discord…"
"${PREPARE[@]}"

export ANDROID_HOME="$ANDROID_HOME_VALUE"
export ANDROID_SDK_ROOT="$ANDROID_HOME_VALUE"
if [[ -d "$ANDROID_HOME_VALUE/ndk/25.2.9519653" ]]; then
  export ANDROID_NDK_HOME="$ANDROID_HOME_VALUE/ndk/25.2.9519653"
elif [[ -n "$NDK_ROOT" ]]; then
  export ANDROID_NDK_HOME="$NDK_ROOT"
else
  echo "ERROR: Termux NDK installation did not produce ANDROID_NDK_HOME." >&2
  exit 1
fi
export ANDROID_NDK_ROOT="$ANDROID_NDK_HOME"
export CMAKE_GENERATOR=Ninja
export BALATRO_DISCORD_RPC=1
export BALATRO_DISCORD_PREPARED=1

echo "[3/4] Delegating to the original Balatro Termux build helper…"
echo "      Forwarded options: ${BUILD_ARGS[*]:-(interactive defaults)}"
bash "$REPO_ROOT/termux-build.sh" --discord-rpc "${BUILD_ARGS[@]}"

echo "[4/4] Original Termux build helper completed and handled the APK output/copy."

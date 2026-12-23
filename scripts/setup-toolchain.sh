#!/usr/bin/env bash
# Installs what a Debian/Ubuntu x86-64 machine needs to build and test this app.
# Safe to run again: finished steps are skipped.
set -euo pipefail

TOOLCHAIN="${TOOLCHAIN:-$HOME/.yt-old-idevice}"
SDKS_COMMIT=0222fd5413cf4b9af096f37b4621afa2688572f7
LDID_COMMIT=18255c55405ab1702d8677bf42018eadc76e0b87
SDK="$TOOLCHAIN/iPhoneOS9.3.sdk"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$TOOLCHAIN"

fetch() { # <repo> <commit> <dir> [sparse path]
  git init -q "$3"
  git -C "$3" remote add origin "https://github.com/$1"
  if [ $# -gt 3 ]; then git -C "$3" sparse-checkout set "$4"; fi
  git -C "$3" fetch -q --depth 1 --filter=blob:none origin "$2"
  git -C "$3" checkout -q FETCH_HEAD
}

sudo=""
[ "$(id -u)" -eq 0 ] || sudo=sudo
$sudo apt-get install -y -q clang llvm make git curl bzip2 zip pkg-config \
  libplist-dev libssl-dev gnustep-make libgnustep-base-dev

if [ ! -d "$SDK" ]; then
  fetch theos/sdks "$SDKS_COMMIT" "$work/sdks" iPhoneOS9.3.sdk
  sdk="$work/sdks/iPhoneOS9.3.sdk"
  # The stubs also claim simulator CPUs, so ld64 takes them for a simulator SDK.
  find "$sdk" -name '*.tbd' -type f -exec sed -i 's/, i386, x86_64 \]/ ]/' {} +
  # libSystem re-exports liblaunch, but this SDK has no stub for it.
  cat > "$sdk/usr/lib/system/liblaunch.tbd" <<'TBD'
---
archs:                 [ armv7, armv7s, arm64 ]
platform:              ios
install-name:          /usr/lib/system/liblaunch.dylib
current-version:       1
compatibility-version: 1
...
TBD
  mv "$sdk" "$SDK"
fi

# LLVM's own linker cannot produce armv7, so use Apple's ld64.
if [ ! -d "$TOOLCHAIN/ld64" ]; then
  curl -sSfL https://conda.anaconda.org/conda-forge/linux-64/micromamba-2.10.0-1.tar.bz2 |
    tar xj -C "$work" bin/micromamba
  "$work/bin/micromamba" create -y -q -r "$work/mamba" -p "$TOOLCHAIN/ld64" \
    --override-channels -c conda-forge ld64_osx-64=530
fi

if [ ! -x "$TOOLCHAIN/ldid" ]; then
  fetch ProcursusTeam/ldid "$LDID_COMMIT" "$work/ldid"
  make -s -C "$work/ldid"
  mv "$work/ldid/ldid" "$TOOLCHAIN/ldid"
fi

echo "Toolchain ready in $TOOLCHAIN"

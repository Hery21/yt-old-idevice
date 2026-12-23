# OldTube

A YouTube player for 32-bit iPads on iOS 9, such as the iPad 3. It needs a jailbreak.

Version 0.1 is a proof of playback: it plays one fixed video at up to 720p or 1080p and logs
each step on screen.

## How it works

1. `YTInnerTube` asks YouTube for the video's HLS playlist.
2. `YTMasterPlaylist` removes the variants the iPad cannot decode.
3. `YTStreamLoader` hands the result to `AVPlayer`, which streams from YouTube directly.

The reasoning is in [docs/ipa-analysis.md](docs/ipa-analysis.md).

## Build

On x86-64 Ubuntu 24.04:

```bash
scripts/setup-toolchain.sh
make test
make
```

This creates `build/oldtube_<version>_iphoneos-arm.deb`.

## Install

Open the `.deb` in Filza on the iPad and tap Install, or copy it over and run as root:

```bash
dpkg -i oldtube_0.1.0_iphoneos-arm.deb
```

## Layout

- `Sources/Core`: logic in plain Foundation, tested on Linux with GNUstep.
- `Sources/App`: UIKit and AVFoundation. Tested on the device only.
- `Package`: app and Debian package metadata.

# OldTube

A YouTube player for 32-bit iPads on iOS 9, such as the iPad 3. It needs a jailbreak.

Version 0.3 searches YouTube and plays videos at up to 1080p. It has not been tried on an iPad
yet: see [docs/handoff.md](docs/handoff.md).

## How it works

1. `YTInnerTube` asks YouTube for the video's HLS playlist.
2. `YTMasterPlaylist` removes the variants the iPad cannot decode.
3. `YTStreamLoader` hands the result to `AVPlayer`, which streams from YouTube directly.

The reasoning is in [docs/ipa-analysis.md](docs/ipa-analysis.md), and what comes next in
[docs/plan.md](docs/plan.md).

## Build

Needs [Theos](https://theos.dev) with the iOS 9.3 SDK:

```bash
make package
```

This creates an `.ipa` in `packages/`.

## Test

The core's tests run on Linux with clang, gcc and GNUstep (`gnustep-make`,
`libgnustep-base-dev`):

```bash
make -C Tests
```

## Install

Needs AppSync Unified on the iPad and libimobiledevice on the PC. Connect the iPad over USB:

```bash
ideviceinstaller install packages/io.github.hery21.oldtube_0.3.0.ipa
```

## Layout

- `Sources/Core`: logic in plain Foundation, tested on Linux with GNUstep.
- `Sources/App`: UIKit and AVFoundation. Tested on the device only.
- `Resources`, `control`: app and package metadata.

# OldTube

A YouTube player for 32-bit iPads on iOS 9, such as the iPad 3. It needs a jailbreak. No Google account.

- Search, channels, playlists and related videos
- Up to 1080p at 30 fps or 720p at 60 fps, with a choice of quality and speed
- Plays on in the background, with controls on the lock screen
- Goes on where you stopped, in each video
- History, watch later and subscriptions, stored only on the iPad
- Subtitles, a dark theme and, if you want, skipping of sponsors

**Status:** version 0.4 has not been tried on an iPad yet. See [docs/handoff.md](docs/handoff.md).

It uses YouTube's private API without permission, which is against YouTube's terms of service, and it can stop working
at any time.

## Install

Needs AppSync Unified on the iPad and libimobiledevice on the PC. Connect the iPad over USB:

```bash
ideviceinstaller install packages/io.github.hery21.oldtube_0.4.0.ipa
```

## Use

- Paste a YouTube link into the search bar to open it.
- In Safari, write `oldtube:` before a YouTube link to open it in the app.
- Hold a video for more choices.
- If something fails, tap "Log" under a video in portrait, or read the log on the PC:

```bash
idevicesyslog --syslog-relay -m 'OT '
```

## If YouTube stops accepting the app

The app poses as two of YouTube's own clients. When YouTube retires one, its replacement can go in a file, without
building the app again. Take current values from yt-dlp (`yt_dlp/extractor/youtube/_base.py`):

```json
{
  "player": {
    "id": "101",
    "userAgent": "...",
    "client": { "clientName": "VISIONOS", "clientVersion": "1.02", "hl": "en", "gl": "US" }
  }
}
```

`"lists"`, for searches and other lists, has the same form. Copy the file over, then restart the app:

```bash
afcclient mkdir /OldTube
```

```bash
afcclient put clients.json /OldTube/clients.json
```

## Build

Needs [Theos](https://theos.dev) with the iOS 9.3 SDK:

```bash
make package
```

## Test

The core's tests run on Linux with clang, gcc and GNUstep (`gnustep-make`, `libgnustep-base-dev`):

```bash
make -C Tests
```

## Layout

- `Sources/Core`: logic in plain Foundation, tested on Linux with GNUstep.
- `Sources/App`: UIKit and AVFoundation. Tested on the device only.
- `Resources`, `control`: app and package metadata.
- `docs`: [plan](docs/plan.md), [handoff](docs/handoff.md), [iPad checklist](docs/device-checklist.md) and
  [research](docs/ipa-analysis.md).

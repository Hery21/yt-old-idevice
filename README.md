# OldTube

A YouTube player for 32-bit iPads on iOS 9, such as the iPad 3, in its own pixel-art look. It needs a jailbreak.

![Mock-up](docs/mockups/blue.png)

- "For you": recommendations made on the iPad from what you watch and follow
- Our own player: up to 1080p at 30 fps or 720p at 60 fps, with a choice of quality, subtitles and speed. It plays on in
  the background
- When YouTube does not give a video to it, YouTube's embedded player takes over, driven by our controls
- A small player in the corner while you look for something else
- Goes on where you stopped
- Three themes: Sky, Denim and Purple
- If you want: your YouTube subscriptions through Google sign-in, and skipping of sponsors

**Status:** in use on an iPad 3, and still changing; the picture is a mock-up. See
[docs/handoff.md](docs/handoff.md).

It uses YouTube's private API without permission, which is against YouTube's terms of service, and it can stop working
at any time.

## Install

Needs AppSync Unified on the iPad and libimobiledevice on the PC. Connect the iPad over USB:

```bash
ideviceinstaller install packages/io.github.hery21.oldtube_0.8.0.ipa
```

## Use

- Paste a YouTube link into the search bar to open it.
- In Safari, write `oldtube:` before a YouTube link to open it in the app.
- Hold a video for more choices.
- If something fails, turn on "Show the log" in Setup, or read the log on the PC:

```bash
idevicesyslog --syslog-relay -m 'OT '
```

## Sign in with Google

Optional. It brings the channels you are subscribed to, once, and then signs out again: the app keeps no key to your
account. It needs your own key from Google, which is free:

1. In the [Google Cloud console](https://console.cloud.google.com), create a project and enable **YouTube Data API v3**.
2. Set up the consent screen for external users, and add your own Google account as a test user.
3. Under Credentials, create an OAuth client ID of the type **TVs and Limited Input devices**, and download its JSON file.
4. Name it `google.json` and copy it to the iPad. Do not share it or commit it.

```bash
afcclient mkdir /OldTube
```

```bash
afcclient put google.json /OldTube/google.json
```

Then choose Setup, Sign in with Google.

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
- `Sources/App`: UIKit, AVFoundation and WebKit. Tested on the device only.
- `Resources`, `control`: app and package metadata, icons, and the font
  [Galmuri](https://github.com/quiple/galmuri) (SIL Open Font License 1.1).
- `docs`: [plan](docs/plan.md), [handoff](docs/handoff.md), [iPad checklist](docs/device-checklist.md) and
  [research](docs/ipa-analysis.md).

# OldTube

A YouTube player for 32-bit iPads on iOS 9, such as the iPad 3, in its own pixel-art look. It needs a jailbreak.

![Mock-up](docs/mockups/blue.png)

- "For you": recommendations made on the iPad from what you watch and follow
- Plays in YouTube's own embedded player, driven by our controls: seek bar, 10 seconds back and on, speed.
  Quality and subtitles, with their language, are in the player's own menu
- A small player in the corner while you look for something else
- Goes on where you stopped
- Three themes: Sky, Denim and Purple
- If you want: your YouTube subscriptions through Google sign-in, and skipping of sponsors

**Status:** in use on an iPad 3, and still changing; the picture is a mock-up. See
[docs/handoff.md](docs/handoff.md).

Searches and lists come from YouTube's private API, without permission. That is against YouTube's terms of service, and it
can stop working at any time. Videos play in the embedded player that YouTube offers for this. It may show ads, and stops when the app is left.

## Install

Needs AppSync Unified on the iPad and libimobiledevice on the PC. Connect the iPad over USB:

```bash
ideviceinstaller install packages/io.github.hery21.oldtube_0.7.1.ipa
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

## If searches stop working

For searches and lists the app poses as YouTube's mobile website. When YouTube no longer accepts its version, a new one can
go in a file, without building the app again. Take current values for `mweb` from yt-dlp
(`yt_dlp/extractor/youtube/_base.py`):

```json
{
  "id": "2",
  "userAgent": "...",
  "client": { "clientName": "MWEB", "clientVersion": "...", "hl": "en", "gl": "US" }
}
```

Name it `client.json`, copy it over, and restart the app:

```bash
afcclient put client.json /OldTube/client.json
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
- `Sources/App`: UIKit and WebKit. Tested on the device only.
- `Resources`, `control`: app and package metadata, icons, and the font
  [Galmuri](https://github.com/quiple/galmuri) (SIL Open Font License 1.1).
- `docs`: [plan](docs/plan.md), [handoff](docs/handoff.md), [iPad checklist](docs/device-checklist.md) and
  [research](docs/ipa-analysis.md).

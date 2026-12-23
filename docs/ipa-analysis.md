# How the IPAs work, and what that means for an iPad 3 app

Static analysis only; none of the apps were run on a device. Analysed December 2026.
Facts are marked with where they came from when it matters.

## Summary

| | YTNine 1.4.1 | YouTube 12.15.11 (Google, April 2017) |
|---|---|---|
| CPU | armv7 + arm64 | armv7 + arm64 |
| Minimum iOS | 6.0 | 9.0 |
| Encrypted (FairPlay) | No, symbols intact | Yes: code is unreadable without a decrypted dump |
| Size | 1.5 MB | 78 MB |
| Language | Objective-C, UIKit, no third-party frameworks | Objective-C/C++, Cronet, custom player |
| Useful as a reference | Yes | Very little |

YTNine already targets this iPad: armv7, iPad layouts, iOS 6 and up.

## YTNine

### Request flow

1. **Data**: `YTDirect` POSTs JSON to YouTube's private "InnerTube" API at
   `youtubei.googleapis.com/youtubei/v1/` (`search`, `browse`, `player`, ...).
   Each request has a `context.client` block saying which official app it claims to be.
2. **Anonymous session**: it keeps the `visitorData` value YouTube returns, sends it
   back on later calls, and replaces it when a video answers `LOGIN_REQUIRED`.
3. **Fast start**: `player` as client `ANDROID`, then the progressive MP4
   (H.264 + AAC in one file, 360p). This needs only a plain `AVPlayer`.
4. **Higher quality**: it probes an adaptive `ANDROID` URL with a small Range request.
   If refused, it asks again as client `VISIONOS`. If that fails too: "360p only".
5. **Live**: takes `hlsManifestUrl`, and has code to pick an SDR, `avc1` + `mp4a.40.2`
   variant from the playlist instead of the HLS master.

There is no JavaScript engine in the app. It never solves YouTube's signature
challenges, so it depends entirely on clients that return ready-to-use URLs.

### Playing 480p/720p on iOS 9

Above 360p YouTube sends video and audio as separate files, which `AVPlayer` cannot
join by itself. YTNine's approach:

- `YTStreamLoader` is an `AVAssetResourceLoaderDelegate`. It answers AVFoundation's
  byte requests with HTTP Range downloads, plus retries and URL refresh.
- One loader for video, one for audio, combined with `AVMutableComposition`.
- `YTStreamCache` stores chunks on disk, indexed in SQLite.
- `YTQualityManager` + `YTMux` is a second path: download both files, then merge them
  with a passthrough `AVAssetExportSession`.
- Limits in code: adaptive streaming needs iOS 9+; H.264 only; at most 720p and 60 fps.

### Sign-in and the developer's server

- Google sign-in is the TV "enter this code" OAuth flow and talks to Google directly.
  The refresh token goes in the Keychain, or in plain preferences if the Keychain refuses it.
- Licence check: sends the licence key to `ytn-lic.himais0giiiin.com`. The app's own
  text says all features work without a licence.
- A "PoToken" (YouTube's anti-bot proof) handoff also uses that server. It sends
  `visitorData`, with `wantsCookies` hard-coded to false. The only caller found is a
  debug-style URL-scheme handler, not normal playback.
- SABR (YouTube's newer streaming protocol) is only a diagnostic probe, not a player.

## YouTube 12.15.11

- `cryptid` is 1 for the main binary and for Cronet, so the logic cannot be read here.
- Visible from resources and unencrypted metadata: InnerTube resources, Google's own
  "Hamplayer" player with a WebM parser, Cronet networking, Core Data for offline video.
- `iTunesMetadata.plist` inside this IPA has the purchaser's name and Apple ID fields.
  **Do not share or commit that IPA.**

## YouTube 10.20.11604 (Google, May 2015, decrypted Clutch dump)

armv7 only, iOS 7.0+, `cryptid` 0, so the code is readable. This is the useful Google build.
It contains three ways to play video:

1. **Normal streaming: HLS made by YouTube's servers** (`MLAVPlayer`, `MLHLSStreamSelector`).
   `AVPlayer` is given a private `mlhls://localhost/master.m3u8` address. The app's
   `AVAssetResourceLoaderDelegate` (`MLHLSProxy`) answers it with a rewritten playlist.
   That is how it chooses quality, limits it to the screen size and offers audio-only in the
   background. AVPlayer itself still does the buffering and decoding.
2. **Offline downloads: a small web server inside the app** (`MLHTTPServer`, on 127.0.0.1).
   It generates a playlist and serves saved segments to `AVPlayer`
   (`MLHLSLocalStreamSelector`). It has a `/ping` self-check and restarts after backgrounding.
3. **"EXO" player** (`MLEXOPlayer`): reads separate audio/video DASH files itself and feeds
   the hardware decoder. Used only when a config flag/availability check allows it.

A DASH-to-HLS converter (`dash2hls`, built from `udt_dash_transmuxer`) is compiled in. Where
it is called from was not traced.

What we can reuse as ideas:

- Method 1 is the simplest good player, but needs YouTube to supply HLS. yt-dlp notes that
  since July 2026 its web client gets HLS only with some logged-in or "trusted" sessions.
  Live streams remain the main use.
- Methods 2 + the converter suggest an alternative to YTNine's composition trick: convert
  H.264/AAC chunks to MPEG-TS on the device and serve them as local HLS. More work, but it
  would allow automatic quality switching. Keep it as a later option.
- Handle the server dying in the background, as Google does, if we ever run one.

Not examined: how this version signs or registers its API requests. Its 2015 API usage is not
a model for today's; use the client table below instead.

## State of the YouTube side

Checked against yt-dlp 2026.12.12 (its client table, from PyPI):

| Client | Status listed there |
|---|---|
| `visionos` | Ready-to-use URLs, no JavaScript, no PoToken requirement. yt-dlp's only default when it has no JS engine. Not available for "made for kids" videos |
| `android` | PoToken listed as required for direct files |
| `android_vr` | All formats refused (403) since 2026-08-17 with version 1.65.10 |
| `web`, `mweb`, `tv` | Need a JavaScript engine and/or PoToken |

Live test from this cloud container: `search` worked; `player` answered "Sign in to
confirm you're not a bot" for `ANDROID`, `VISIONOS` and `ANDROID_VR`. That is common for
datacenter addresses, so it does **not** show what a home connection gets.

## Suggested design for our app

Target: the owner's iPad 3, iOS 9.3.6, jailbroken, so the app can be installed without Apple
signing.

Constraints: iPad 3 has a 32-bit A5X and 1 GB RAM. No Swift UI frameworks, no VP9/AV1
hardware decoding, and no fragmented-MP4 HLS (that arrived in iOS 10).

- Objective-C, UIKit, armv7, deployment target 9.0, system frameworks only.
- Client table (names, versions, user agents, order) in a remotely updatable JSON file.
  This is what breaks most often; YTNine hard-codes it and needs a new release each time.
- `VISIONOS` first, `ANDROID` second.
- Milestones:
  1. Search, thumbnails, tap to play 360p progressive.
  2. 480p/720p through resource loader + `AVMutableComposition`; H.264, prefer 30 fps.
     Then try 1080p30 H.264. YTNine's 720p limit is its own choice, not proof of a hardware
     limit; the owner reports high-resolution YouTube Music videos playing on this iPad.
  3. Channels, playlists, local history and subscriptions (no Google account needed).
- Fallback if on-device extraction stops working: a small home server running yt-dlp and
  ffmpeg, sending ordinary HLS (MPEG-TS, H.264/AAC) to the same app.

Write this from scratch. YTNine is someone else's closed-source app: use it to learn the
approach, not as a source of copied code, fonts, OAuth credentials or server endpoints.
Using InnerTube this way is unofficial and against YouTube's terms of service.

## Not verified

- Playback on the actual iPad, including whether 720p60 is smooth on the A5X.
- Whether `VISIONOS`/`ANDROID` answer on your home connection.
- Building for armv7/iOS 9 from Linux with Theos (its repositories are reachable from
  this environment; no build was attempted).

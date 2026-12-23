# How the IPAs work, and what that means for an iPad 3 app

Static analysis only; none of the apps were run on a device. Analysed December 2026.
Facts are marked with where they came from when it matters.

## What we took, and how it turned out

| Idea | From | In OldTube | So far |
|---|---|---|---|
| InnerTube requests with a client block and visitor ID | YTNine, yt-dlp | `YTInnerTube` | Refused at times, accepted at others |
| Client `VISIONOS`, HLS for ordinary videos | ytm-rs, YTNine, yt-dlp | `YTStreamLoader` | Most likely what played in 0.5.1 |
| Private playlist address, answered with a filtered master playlist | YouTube 10.20 (`MLHLSProxy`) | `YTStreamLoader`, `YTMasterPlaylist` | The same |
| Only H.264 and AAC; lower frame rate at the top quality | YTNine, ytm-rs | `YTMasterPlaylist` | Tested on Linux |
| Original sound of dubbed videos | ytm-rs | `YTPlayerInfo` | Tested with made-up data |
| New streams at most twice | ytm-rs | `YTStreamPlayback` | Not seen |
| Sign-in with a code on another device | YTNine | `YTGoogle`, with the user's own key | Not tried |
| SponsorBlock by hash prefix | ytm-rs | `YTSponsorBlock` | Not seen |

**Left out on purpose:** YTNine's two-file loader, chunk cache and merging (HLS makes them needless); its new visitor ID
after a refusal, its PoToken handoff and licence server; Google's in-app web server and DASH player; ytm-rs's cookies and
JavaScript solver. The first is only work saved, the others would get around YouTube's checks or need a server.

**If HLS ever goes away,** the ideas left are YTNine's (video and audio files joined with `AVMutableComposition`) and Google's
(convert to MPEG-TS and serve it as local HLS). Both are much work, and direct files stopped after about 1 MB in our test.

**The files:** the three IPAs are the user's and are not in this repository. Never add them. The 12.15 one contains
its buyer's name. To look something up again, ask the user for the file; YTNine and 10.20 can be read with `otool`,
`class-dump` or a disassembler, 12.15 cannot (encrypted).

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
  The `visionos` client
  does supply it according to ytm-rs (below), which makes this the preferred method.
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

Live test from this cloud container: `player` answered "Sign in to confirm you're not a bot"
when asked without `visitorData`. With a visitor ID from the `visitor_id` endpoint, `VISIONOS`
answered `OK` with an `hlsManifestUrl` for all five videos tried.

## ytm-rs (github.com/grapedjuice/ytm-rs, commit c750d7e, 2026-12-23)

A desktop YouTube Music player in Rust, GPL-3.0. Read as source; not built or run. It is
current, plays music videos up to 1080p, and documents what works today (`src/innertube.rs`,
`src/hls.rs`, `src/video.rs`, `src/stream.rs`, `src/backend.rs`).

- **Main client is `VISIONOS`**, as in yt-dlp: plain URLs, no signature solving, no PoToken.
  It sends a `visitorData` value taken from a normal page load.
- **The same reply has `hlsManifestUrl` for ordinary videos, not only live ones.** The code
  reads H.264 variants from it as MPEG-TS (it checks for the 0x47 sync byte) and AAC as
  separate packed-audio segments. Both formats are ones iOS 9's HLS player supports.
- **Why it matters:** on some networks YouTube refuses the direct file URLs after the first
  1 MiB. The project reports that HLS segments still play there.
- **Known gaps:** `VISIONOS` refuses "Made for Kids" videos. For songs it falls back to
  client `IOS_PRODUCER` (`92`, version 0.147.945).
- **Fallback order after that** needs signed-in cookies, a JavaScript engine (QuickJS running
  yt-dlp's solver) or yt-dlp itself: too heavy for the iPad, fine for a home server.
- **Small lessons:** at equal height pick the lower frame rate; pick the original audio
  track, since dubs can be listed first; on 403 fetch a fresh URL, at most twice; on
  "not a bot", IPv6 sometimes works where IPv4 is refused; fetch files in 256 KB blocks with
  `&range=a-b`.
- **SponsorBlock** can be queried with only a 4-character hash prefix of the video ID.

Licence: GPL-3.0. Learning from it is fine. Copying its code would make our app GPL-3.0 too.

## The design as first suggested

Kept for its reasons. What was built is in [handoff.md](handoff.md).

Target: the owner's iPad 3, iOS 9.3.6, jailbroken, so the app can be installed without Apple
signing. Constraints: 32-bit A5X, 1 GB RAM, no VP9/AV1 hardware decoding, no fragmented-MP4
HLS (iOS 10+). Objective-C, UIKit, armv7, deployment target 9.0, system frameworks only.

### Playback: HLS first

This joins ytm-rs's source with the technique in Google's own 10.20 app:

1. Ask `player` as `VISIONOS`; take `hlsManifestUrl`.
2. Fetch the master playlist and rewrite it: keep `avc1` + AAC-LC, at most 1080p, prefer
   30 fps, one original-language audio track.
3. Hand it to `AVPlayer` through an `AVAssetResourceLoaderDelegate` with a private URL scheme.
   Segments load straight from YouTube.

iOS then does the buffering, automatic quality switching, seeking and audio/video sync. This
replaces YTNine's two-file loader, chunk cache and composition, which stay as plan B.

First suggested after that: `VISIONOS` direct files, `ANDROID`, `IOS_PRODUCER`, a home server. **Decided against:** one
attempt, then YouTube's embedded player.

The milestones are in [plan.md](plan.md).

Keep client names, versions and order in a JSON file that can be replaced without
reinstalling. This is what breaks most often.

Write it from scratch. The IPAs are closed source: do not copy their code, fonts, OAuth
credentials or server endpoints. Using InnerTube this way is unofficial and against YouTube's
terms of service.

## Not verified

- Smooth 1080p on this iPad. The owner reports high-resolution YouTube Music videos playing on it; YTNine's 720p limit is
  its own choice.
- Whether whole videos play. The ten-video test in the handoff is for that.
- Why YouTube refuses at times. On 2026-12-21, from the home network, client `IOS` got HLS for one video in six.

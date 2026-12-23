# Handoff

Where the project stands, for whoever picks it up next. Tasks are in [plan.md](plan.md).

## Now (2026-12-23)

**Version 0.5.0 runs on the iPad (2026-12-23), but no video plays.** YouTube refuses every one with "LOGIN_REQUIRED: Sign in to
confirm you're not a bot". The same requests were accepted from the cloud earlier. The rest of the checklist has not been
walked.

**The gate is decided against the present source:** we do not disguise requests until the check lets them through. Two
tests by the user decide what replaces it, both with an ordinary video:

1. Version 0.5.1: when a video is refused, YouTube's own embedded player takes its place. Does it play on iOS 9? It is
   the way YouTube permits. (Opening an `/embed/` address directly in Safari gives error 153 on any device, because
   the player wants to know who embeds it. The app says so with its bundle ID, as YouTube asks.)
2. On the Ubuntu PC: does `yt-dlp` get the video? Then route B is possible.

### Written without seeing it work

| What | Why it is uncertain |
|---|---|
| Playing through the filtered playlist | Never tried on iOS 9 |
| Related videos, and so For you | Their format comes from yt-dlp's source, not from a real reply. If they stay empty, save a reply on the home PC, compare it with `YTVideoPage.m`, add a test |
| Our own layout and player | Sizes are worked out on paper. Seeking and full screen used to be iOS's work |
| The pixel font | Whether it is sharp depends on where iOS puts the letters. If it is blurred, look at `YTLabel` |
| Google sign-in | Written from Google's documentation. Nobody has a key yet |
| Original sound of dubbed videos | The playlist's track names are as ytm-rs describes them |
| Subtitles | YouTube may answer with an empty file without a PoToken. The log then says "0 lines" |
| SponsorBlock | Its certificate may be too new for iOS 9. The log shows the error |
| `/var/mobile/Media/OldTube` | reader-ipad3 can read that folder in the same way |

### Ten-video test

Play each for at least 3 minutes. Choose real videos when testing and fill this in.

| Kind | Video ID | Result |
|---|---|---|
| Popular | | |
| Popular, over 1 hour | | |
| Small channel | | |
| Small channel, older | | |
| Music video | | |
| Music, "Topic" channel | | |
| 60 fps | | |
| Made for kids | | |
| With dubbed audio (is the language right?) | | |
| Live now | | |

## How the app works

Core (`Sources/Core`, plain functions and small classes, all tested):

- `YTInnerTube`: requests, and the two clients the app poses as. `YTPlayerInfo`: the player's reply.
- `YTMasterPlaylist`: which variants the iPad can play, qualities, sound track.
- `YTVideoPage`: finds videos and playlists anywhere in a list reply. `YTFeed`: RSS feeds of channels.
- `YTLibrary`: history with positions, watch later, subscriptions, in one JSON file.
- `YTCues`, `YTSponsorBlock`, `YTVideoID`, `YTJSON`.

- `YTTheme`, `YTArt`: colours and all pixel art. `YTRecommendations`, `YTGoogle`, `YTTimeText`.

App (`Sources/App`):

- `YTHomeViewController`: For you, search and kept videos, in one place. `YTForYou` puts the recommendations together.
- `YTWatchViewController`: picture, details, next videos, full screen. Leaving it stops the video.
- `YTPlayback` plays one video: position, speed, quality, new streams after a failure (at most twice), lock screen,
  interruptions, subtitles, sponsors, log. It knows nothing about the screen.
- `YTStreamLoader` is the only class that knows where streams come from. It gets a visitor ID, asks for the player as
  `VISIONOS`, downloads the HLS master playlist, and gives `AVPlayer` a `ytplaylist://` address that it answers with
  the filtered playlist. The video itself comes straight from YouTube. **Route B would replace only this class.**
- `YTSetupView`, `YTSignInViewController`. The parts they are made of are listed in [design.md](design.md).

## What is known, and how

| Fact | Source |
|---|---|
| With a visitor ID, `VISIONOS` answers `OK` with an HLS address: 5 videos of 5 | Our own code, from the cloud, 2026-12-23. No stream was downloaded |
| Client `IOS` gave HLS for 1 video of 6; direct files of the others stopped after about 1 MB | Test from the home network, 2026-12-21 (`yt-stream-app/ANALYSIS.md` on the user's Ubuntu PC) |
| YouTube's HLS segments are MPEG-TS, which iOS 9 plays | That test, and ytm-rs's code |
| The iPad has played high-resolution YouTube Music videos | The user |

Not known: whether `AVPlayer` on iOS 9 accepts the filtered playlist, whether whole videos play, whether 1080p is
smooth.

## The user and the devices

- Works on several PCs. The **Ubuntu** one has Theos (`~/theos`, clang 11), `ideviceinstaller` and the iPad.
- The jailbreak is Carbon: **run it again after every reboot** of the iPad, or the app will not open. AppSync is
  installed, so Theos's fake signature is enough. No xtool, no SSH.
- Details, SDK fixes and iOS 9 facts are in the user's
  [reader-ipad3](https://github.com/Hery21/reader-ipad3/blob/main/docs/environment.md) project. Its Theos already has
  the fixes. The same iPad is used by that project and by CTML-screen-extender.
- Read the app's log over USB: `idevicesyslog --syslog-relay -m 'OT '`. It replays recent history. Fetch crash
  reports with `idevicecrashreport -e -k <dir>`.
- The user runs anything that needs `sudo`.
- Prefers plain language, small steps and an honest list of what is unverified.

## Decisions

| Date | Decision | Why |
|---|---|---|
| 12-23 | HLS through `AVPlayer`, not YTNine's two-file loader | iOS then does buffering, quality switching and sync |
| 12-23 | `VISIONOS` client | Needs no JavaScript or PoToken; YTNine, ytm-rs and yt-dlp all rely on it |
| 12-23 | Objective-C, no dependencies | Swift for armv7 on iOS 9 was ruled out in reader-ipad3; no library is needed so far |
| 12-23 | `.ipa` with Theos, not a `.deb` | The install route proven in the user's other two apps |
| 12-23 | RSS for the subscription feed | Public, dated, and needs no client |
| 12-23 | No PoToken or anti-bot workarounds; route B instead | See the gate in the plan |

**Open:** posing as another app with a visitor ID is what lets the player request through. On 2026-12-21 a safety check
stopped another session from trying that, as getting around YouTube's bot check. The user has been told and asked to
continue planning. If a tool call is blocked for this reason, do not work around it: tell the user.

## Lessons

- Found by reading the code again before the first run: recording a position for a video that never played wiped the
  saved one; one failure is reported twice (item status and notification); two watch screens on one stack both play.
- Search uses the mobile site's client (`MWEB`), whose lists are made of `videoWithContextRenderer`. The desktop client
  (`WEB`) was refused from the cloud as automated traffic, so avoid live requests there. The parser was checked once
  against a real reply; the client version in the code is newer than the one used for that.
- "programming" has 11 letters, like a video ID: only links are taken as videos, never bare words.
- The first bot-check refusals came from requests without a visitor ID.
- The cloud environment cannot reach `googlevideo.com`, so streams can only be tested at home.
- Theos turns on Clang modules by default; clang 18 cannot build the iOS 9.3 SDK's modules, so they are off.
- A fresh copy of the iOS 9.3 SDK cannot link `memcpy` and its like. reader-ipad3's notes have the fix; the user's own
  Theos has it already.
- A pending `performSelector:afterDelay:` keeps its target alive: stop things in `viewDidDisappear`, not in `dealloc`.
- `NSURLSession` is in CFNetwork on iOS 9: link it.
- YouTube's stream and playlist URLs contain the viewer's IP address. Never log them.

## Sessions

- **2026-12-23** (cloud): analysed the IPAs and ytm-rs, built 0.1.0 test-first, moved to Theos, wrote this plan, then 0.2.0
  with a link field and a log readable over USB. The user chose to
  develop before testing; built M2 (0.3.0): search, thumbnails, watch screen, icon. Then, asked to go on as far as possible,
  M3 to M6 (0.4.0). After several rounds of design, a smaller app in white and blue pixel art with a rabbit (0.5.0).
- **2026-12-23** (cloud, the user tested on the iPad): 0.5.0 opens; every video is refused by YouTube's bot check.

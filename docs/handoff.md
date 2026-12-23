# Handoff

Where the project stands, for whoever picks it up next. Tasks are in [plan.md](plan.md).

## Now (2026-12-23)

**0.8.0 is built, and not yet seen on the iPad.** It plays videos with **our own player first**. If YouTube refuses the
streams, it does not ask again: YouTube's embedded player takes over for that video.

What the user saw:

| Version | Seen |
|---|---|
| 0.5.0 | YouTube refused the streams of every video ("confirm you're not a bot") |
| 0.5.1 | Videos played, with our quality and subtitle keys. Those were hidden for the embedded player, so this was our own player: YouTube no longer refused. The same code as in 0.5.0 |
| 0.6.0 to 0.7.1 | Our streams had been removed, on the wrong belief that 0.5.1 played in the embedded player. The user missed quality and subtitles. The embedded player shows no gear on the iPad |

Refusals can come back at any time. **Do not** answer them with more attempts, other clients or tokens.

**Next:** walk [device-checklist.md](device-checklist.md) with 0.8.0. The log says which player is used: "Using YouTube's
player", or "Ready to play" for ours.

### Written without seeing it work

| What | Why it is uncertain |
|---|---|
| Our controls | YouTube's API script may be too new for iOS 9. If it does not answer in 20 seconds, only the player's own controls are left, and the log says so |
| Turning the screen with the expand key in portrait | It sets `UIDevice`'s orientation, which is not public. It may fail with the rotation lock on; the picture is then large in portrait |
| The small player | Its view is resized and never moved to another parent, so that it should play on |
| Related videos, and so For you | Their format comes from yt-dlp's source, not from a real reply. If they stay empty, save a reply on the home PC, compare it with `YTVideoPage.m`, add a test |
| Memory | The web view is a second process on a 1 GB iPad. The log says if it crashed |
| Google sign-in | Written from Google's documentation. The user has no key yet |
| SponsorBlock | Its certificate may be too new for iOS 9. The log shows the error |
| `/var/mobile/Media/OldTube` | reader-ipad3 can read that folder in the same way |

### Limits of the embedded player

They do not hold for our own player.

YouTube's rules and API set these, so do not work around them: nothing may cover the player (so speed has no menu), it must be
at least 200 points high, the API cannot choose the quality, there may be ads, it stops in the background, and some owners allow their videos only on YouTube itself (hold
the video, "Open in Safari").

## How the app works

Core (`Sources/Core`, plain functions and small classes, all tested):

- `YTInnerTube`: requests, and the two clients the app poses as. `YTPlayerInfo`: the player's reply.
- `YTMasterPlaylist`: which variants the iPad can play, qualities, sound track. `YTCues`: subtitles.
- `YTEmbed`: the page with YouTube's player, its messages to the app, and what its errors mean.
- `YTVideoPage`: finds videos and playlists anywhere in a list reply. `YTFeed`: RSS feeds of channels.
- `YTLibrary`: history with positions, watch later, subscriptions, in one JSON file.
- `YTSponsorBlock`, `YTVideoID`, `YTJSON`.

- `YTTheme`, `YTArt`: colours and all pixel art. `YTRecommendations`, `YTGoogle`, `YTTimeText`.

App (`Sources/App`):

- `YTRootViewController`: Home and sign-in below, the watch screen above them, and its small form in a corner.
- `YTHomeViewController`: For you, search and kept videos, in one place. `YTForYou` puts the recommendations together.
- `YTWatchViewController`: picture, details, next videos, in three layouts: details, expanded, mini.
- `YTPlayback` plays one video: what both players share, such as history and sponsors. `YTStreamPlayback` is our own
  player, `YTEmbedPlayback` is YouTube's in a `WKWebView`. `YTWatchViewController` goes from the first to the second.
- `YTStreamLoader` is the only class that knows where streams come from. It gets a visitor ID, asks for the player as
  `VISIONOS`, downloads the HLS master playlist, and gives `AVPlayer` a `ytplaylist://` address that it answers with
  the filtered playlist.
- `YTPictureView` holds the player, `YTPlayerControls` is the bar below it.
- `YTSetupView`, `YTSignInViewController`. The parts they are made of are listed in [design.md](design.md).

## What is known, and how

| Fact | Source |
|---|---|
| Our own player plays on iOS 9.3.6 | Concluded from the keys the user saw in 0.5.1 |
| YouTube's embedded player opens on iOS 9.3.6, without a gear | The user, with 0.7.1 |
| `VISIONOS` with a visitor ID is refused at times, and accepted at others, from the same iPad | The user, with 0.5.0 and 0.5.1 |
| Client `IOS` gave HLS for 1 video of 6; direct files of the others stopped after about 1 MB | Test from the home network, 2026-12-21 (`yt-stream-app/ANALYSIS.md` on the user's Ubuntu PC) |
| An `/embed/` address opened directly gives error 153 | The player wants to know who embeds it. The app gives its bundle ID, as YouTube asks |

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
| 12-23 | Our own player first, YouTube's embedded player if the streams are refused | The user wants quality and subtitles. The second always works, and is the way YouTube permits |
| 12-23 | A small player inside the app, no iOS picture in picture | iOS 9 has it only from the iPad Air and mini 2 on, not on the iPad 3 |
| 12-23 | No PoToken or anti-bot workarounds; route B instead | See the gate in the plan |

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
- The SDK's private frameworks have a WebKit without headers, which Theos finds first: see the Makefile. Check that a
  package was really built before pushing.
- "It works now" does not say what works. Ask, or read the log, before removing the other way of doing it.
- YouTube's stream and playlist URLs contain the viewer's IP address. Never log them.

## Sessions

- **2026-12-23** (cloud): analysed the IPAs and ytm-rs, built 0.1.0 test-first, moved to Theos, wrote this plan, then 0.2.0
  with a link field and a log readable over USB. The user chose to
  develop before testing; built M2 (0.3.0): search, thumbnails, watch screen, icon. Then, asked to go on as far as possible,
  M3 to M6 (0.4.0). After several rounds of design, a smaller app in white and blue pixel art with a rabbit (0.5.0).
- **2026-12-23** (cloud, the user tested on the iPad): 0.5.0 opens; every video is refused by YouTube's bot check. 0.5.1 fell
  back to YouTube's embedded player, which plays. 0.6.0 is built on it, with our controls and lower bars. 0.7.0 answers
  the user's first notes on using it. 0.8.0 brings back our own
  player, which had worked in 0.5.1, with the embedded one behind it.

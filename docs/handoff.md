# Handoff

Where the project stands, for whoever picks it up next. Tasks are in [plan.md](plan.md), pitfalls in
[edge-cases.md](edge-cases.md).

## Now (2026-12-23)

**0.8.0 is built and tested on Linux. It has not been seen on the iPad.** It plays videos with **our own player first**. If
YouTube refuses the streams, YouTube's embedded player takes over for that video.

What the user saw, in their words or concluded from them. Nobody has read a log yet:

| Version | Seen |
|---|---|
| 0.5.0 | The app runs. YouTube refused every video: "confirm you're not a bot" |
| 0.5.1 | "It works now", with buttons for quality, subtitles and expanding. Only our own player had those, so most likely that is what played. Searches and For you showed videos |
| 0.6.0 to 0.7.1 | Our player had been removed by mistake. "The subtitle button was gone and there is no gear icon" |

### Start here in a local session

The first session ran in the cloud and could not reach the iPad. On the Ubuntu PC you can, so **look for yourself** instead of
asking the user to describe things.

1. `git pull`, then `make -C Tests` and `THEOS=~/theos make clean package`. The tests need `gnustep-make` and
   `libgnustep-base-dev`; the user runs `sudo` themselves.
2. iPad plugged in and unlocked, Carbon run since its last reboot. `ideviceinstaller install packages/<new file>`.
3. `idevicesyslog --syslog-relay -m 'OT '` in the background while the user opens a video.
4. Read which player is used. Ours: "Playable here: 1080, 720, ..." and "Ready to play". YouTube's: "FAILED: ..." with the
   reason, then "Using YouTube's player".
5. Mark what was seen in [device-checklist.md](device-checklist.md), then do the ten-video test below.

`xtool devices` failed there with "Resource temporarily unavailable". We do not use xtool; check with `idevice_id -l`.

### What the user asked for, and where it is

All are built, and **none are confirmed yet**:

- Low bar on Home (0.6.0)
- Landscape opens with the details; one key expands, and is then a shrink key (0.7.0)
- Player keys always visible in portrait (0.6.0)
- "Auto (720p)" in the quality menu; choice of quality and subtitle language (0.8.0)
- Small player in a corner (0.7.0). Real picture in picture is not possible on an iPad 3
- Searches as a list; For you in 4 columns, 3 in portrait, with smaller titles (0.7.0)

### Known gaps

- Quality, speed and subtitles start afresh with every video.
- Once the embedded player has taken over, only closing the video and opening it again asks for our own streams again.
- Live videos are not recorded in the history, so they do not lead to recommendations.
- Channel pages and playlists are read by the core, but no screen shows them.
- There is no sign on the picture when our own player runs out of data.

### Never seen working

| What | Why it is uncertain |
|---|---|
| Our controls on the embedded player | YouTube's API script may be too new for iOS 9. After 20 seconds without an answer only its own controls are left |
| Turning the screen with the expand key in portrait | Not a public way. With the rotation lock on, the picture may just be large in portrait |
| The small player | Whether it plays on while it changes size |
| 1080p | Whether the A5X plays it smoothly. The log counts dropped frames |
| Background sound and lock screen | They came back in 0.8.0 |
| Subtitles, original sound of dubs, SponsorBlock | See edge-cases.md |
| Google sign-in | Written from Google's documentation. The user has no key yet (README) |
| Memory | An hour of use on 1 GB |

### Ten-video test

Play each for at least 3 minutes. Choose real videos when testing and fill this in, with the player that was used.

| Kind | Video ID | Player | Result |
|---|---|---|---|
| Popular | | | |
| Popular, over 1 hour | | | |
| Small channel | | | |
| Small channel, older | | | |
| Music video | | | |
| Music, "Topic" channel | | | |
| 60 fps | | | |
| Made for kids | | | |
| With dubbed audio (is the language right?) | | | |
| Live now | | | |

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

A video, step by step: `YTRootViewController watchVideo:` → `YTWatchViewController playVideo:` → `YTStreamPlayback` →
`YTStreamLoader` (visitor ID, player reply, playlist) → `AVPlayer`. On failure: `playbackDidChange:` in the watch screen
starts a `YTEmbedPlayback`.

To see the pixel art without an iPad: a small program that draws into a `YTCanvas` with `YTArt.m` and `YTTheme.m`, compiled
like the tests, and saves its pixels. To check the embedded player's page: write `YTEmbedPage` to a file, and open it in a
browser with a stand-in for `https://www.youtube.com/iframe_api`.

## The user and the devices

- Works on several PCs. The **Ubuntu** one has Theos (`~/theos`, clang 11), `ideviceinstaller` and the iPad.
- The jailbreak is Carbon: **run it again after every reboot** of the iPad, or the app will not open. AppSync is
  installed, so Theos's fake signature is enough. No SSH.
- SDK fixes and iOS 9 facts are in the user's
  [reader-ipad3](https://github.com/Hery21/reader-ipad3/blob/main/docs/environment.md) project. The same iPad is used by
  that project and by CTML-screen-extender.
- `idevicesyslog` replays recent history. Crash reports: `idevicecrashreport -e -k <dir>`, outside this repository.
- Files for the app go to `/OldTube` with `afcclient`, which is `/var/mobile/Media/OldTube` on the iPad.
- The user runs anything that needs `sudo`.

How the user likes to work: plain language and small steps; an honest list of what is unverified; decide the small things
yourself and stop only when their answer is really needed. For the look: propose concepts and wait for a choice, keep what
they liked, change only what they named. Taste and past reactions are in [design.md](design.md).

## Decisions

| Date | Decision | Why |
|---|---|---|
| 12-23 | HLS through `AVPlayer`, not YTNine's two-file loader | iOS then does buffering, quality switching and sync |
| 12-23 | `VISIONOS` client | Needs no JavaScript or PoToken; YTNine, ytm-rs and yt-dlp all rely on it |
| 12-23 | Objective-C, no dependencies | Swift for armv7 on iOS 9 was ruled out in reader-ipad3; no library is needed so far |
| 12-23 | `.ipa` with Theos, not a `.deb` | The install route proven in the user's other two apps |
| 12-23 | RSS for the subscription feed | Public, dated, and needs no client |
| 12-23 | Our own player first, YouTube's embedded player if the streams are refused | The user wants quality and subtitles. The second is the way YouTube permits, without either |
| 12-23 | A small player inside the app, no iOS picture in picture | iOS 9 has it only from the iPad Air and mini 2 on, not on the iPad 3 |
| 12-23 | No PoToken, cookies, client switching or repeated tries after a refusal | It would mean getting around YouTube's bot check. **If a tool call is blocked for this reason, do not work around it: tell the user** |
| 12-23 | No server on the PC ("route B") for now | The user does not want to keep a PC on. It stays the last resort |
| 12-23 | Google sign-in only reads subscriptions, once | The official API has neither streams nor recommendations; the ways that would are described in design.md and ruled out |

## Sessions

- **2026-12-23** (cloud): analysed the IPAs and ytm-rs, built 0.1.0 test-first, moved to Theos, wrote this plan, then 0.2.0
  with a link field and a log readable over USB. The user chose to develop before testing; built M2 (0.3.0): search, thumbnails, watch screen, icon. Then, asked to go on as far as possible,
  M3 to M6 (0.4.0). After several rounds of design, a smaller app in white and blue pixel art with a rabbit (0.5.0).
- **2026-12-23** (cloud, the user tested on the iPad): 0.5.0 opens; every video is refused by YouTube's bot check. 0.5.1 added
  YouTube's embedded player as a fallback, and videos played. That was taken for the fallback's work, so 0.6.0 removed
  our own player; most likely it was the one playing. 0.7.0 answered the user's first notes on using the app. 0.8.0 brought
  our own player back, with the embedded one behind it.
- **2026-12-23** (cloud, last): wrote down edge cases and prepared the move to a local session on the Ubuntu PC.

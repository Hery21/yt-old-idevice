# Handoff

Where the project stands, for whoever picks it up next. Tasks are in [plan.md](plan.md).

## Now (2026-12-23)

**Version 0.3.0. M1 and M2 are written; nothing has run on the iPad yet.** The core is tested on Linux. The screens are
only known to compile, so expect layout fixes on the first run.

**Next step:** M3, then M4 and so on. The user chose on 2026-12-23 to develop before testing. As soon
as the iPad is at hand, do the M1 iPad tasks first: checklist, ten videos, then the gate.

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

`YTSearchViewController` is the first screen. It sends `YTSearchRequest`, and `YTVideoPageFromReply` finds the videos in
the reply; scrolling asks for the next page. A pasted link opens its video directly.

`YTWatchViewController` asks `YTStreamLoader` for a video. The loader:

1. gets an anonymous visitor ID, then asks InnerTube's `player` as the `VISIONOS` client (`YTInnerTube`);
2. downloads the HLS master playlist from the reply and removes what the iPad cannot play (`YTMasterPlaylist`);
3. gives `AVPlayer` a `ytplaylist://` address and answers it with the filtered playlist. The video itself comes
   straight from YouTube.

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
| 12-23 | No PoToken or anti-bot workarounds; route B instead | See the gate in the plan |

**Open:** posing as another app with a visitor ID is what lets the player request through. On 2026-12-21 a safety check
stopped another session from trying that, as getting around YouTube's bot check. The user has been told and asked to
continue planning. If a tool call is blocked for this reason, do not work around it: tell the user.

## Lessons

- Search uses the mobile site's client (`MWEB`), whose lists are made of `videoWithContextRenderer`. The desktop client
  (`WEB`) was refused from the cloud as automated traffic, so avoid live requests there. The parser was checked once
  against a real reply; the client version in the code is newer than the one used for that.
- "programming" has 11 letters, like a video ID: only links are taken as videos, never bare words.
- The first bot-check refusals came from requests without a visitor ID.
- The cloud environment cannot reach `googlevideo.com`, so streams can only be tested at home.
- Theos turns on Clang modules by default; clang 18 cannot build the iOS 9.3 SDK's modules, so they are off.
- `NSURLSession` is in CFNetwork on iOS 9: link it.
- YouTube's stream and playlist URLs contain the viewer's IP address. Never log them.

## Sessions

- **2026-12-23** (cloud): analysed the IPAs and ytm-rs, built 0.1.0 test-first, moved to Theos, wrote this plan, then 0.2.0
  with a link field and a log readable over USB. The user chose to
  develop before testing; built M2 (0.3.0): search, thumbnails, watch screen, icon.

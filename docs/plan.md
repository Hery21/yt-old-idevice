# Plan

The goal: search YouTube on the iPad 3 and watch in up to 1080p, as smoothly as the hardware allows.

`[x]` done, `[ ]` to do. Tasks marked **(iPad)** need the device. Development goes on before the iPad tests, because
only the source of the stream (`YTStreamLoader`) depends on them. Keep it that way: no other class may know where a
stream comes from.

## M0: Foundations (done)

- [x] Analyse YTNine, YouTube 10.20 and 12.15, and ytm-rs; choose a design
- [x] Core test runner on Linux
- [x] Theos build that produces an installable `.ipa`

## M1: Proof of playback

**Question:** do ordinary YouTube videos play on this iPad, from the home network, without help from a PC?

- [x] Core: InnerTube requests and replies
- [x] Core: keep only the playlist variants the iPad can play
- [x] App: play one fixed video, 720/1080 switch, on-screen log
- [x] Core: make `@(YES)` in the player request safe for the test runtime, and test that `contentCheckOk` and
  `racyCheckOk` are sent as `true`
- [x] App: prefix log lines with `OT`, one log call per line, so the log can be read over USB
- [x] Core: `YTVideoIDFromText`, which finds the video ID in a pasted link or a bare ID
- [x] App: a text field to play any video, so the gate can be tested without rebuilding
- [ ] **(iPad)** Install, and walk the M1 part of the checklist
- [ ] **(iPad)** Try 10 ordinary videos for at least 3 minutes each: popular, small channel, music, 60 fps, long,
  "made for kids", dubbed, live. Record each result in the handoff

### Gate: decide with the user once the iPad can be tested

| Result | Then |
|---|---|
| At least 8 of 10 play past 3 minutes | Keep the source |
| AVPlayer rejects the playlist itself | Fix in M1: serve the media playlists through our loader too, as YouTube 10.20 can |
| No playlist, or refused partway, for most videos | Switch the source to **route B**; the app itself stays |

**Route B:** a small server on the user's Ubuntu PC runs yt-dlp and gives the iPad a playable address. It is easier to
keep working, but the PC must be on. In the app only the source of the playlist changes.

We will not try to forge PoTokens or run YouTube's anti-bot code.

## M2: Search and watch

**Done when:** the user finds a video by typing, taps it and watches it, in both orientations.

- [x] Core: search request, and results (ID, title, channel, length, thumbnail) from a saved reply
- [x] Core: the next page of results
- [x] App: search screen with a results list; messages for loading, no results, offline and refused
- [x] App: thumbnails, decoded off the main thread, in a size-limited cache
- [x] App: watch screen: video on top, title and channel below, full screen in landscape
- [x] App: move the log behind a button
- [x] App icon. No launch screen: it needs Xcode's tools, and black until the app is up is acceptable
- [ ] **(iPad)** Checklist

## M3: A good player

**Done when:** it replaces Safari for watching.

- [x] Core: choose the original audio track when a video has dubs
- [x] Core: list the qualities on offer; app: quality menu with Auto
- [x] App: background audio, lock-screen controls, handling of calls and headphones
- [x] Core: remember the position in each video; app: resume there
- [x] App: playback speed
- [x] App: get a fresh playlist when the old one expires or is refused, at most twice, and carry on in place
- [x] Core: client names and versions from a JSON file, with a built-in default, so a YouTube change can be fixed
  without a rebuild
- [ ] Core: a second client for "made for kids" videos, if the gate shows it is needed
- [ ] **(iPad)** Checklist

## M4: Browse

**Done when:** the user can move from video to channel to playlist and back.

- [x] Core and app: channel page (videos, playlists)
- [x] Core and app: playlist page, play through in order
- [x] Core and app: related videos under the player
- [x] App: open `youtube.com` links through the `oldtube:` URL scheme
- [ ] **(iPad)** Checklist

## M5: Library, stored on the iPad

**Done when:** the user can follow channels without a Google account.

- [x] Core: one JSON store for history, subscriptions and watch later: atomic writes, damaged file set aside
- [x] App: history and watch later, with delete
- [x] App: subscribe, and a feed of new videos from subscribed channels, from YouTube's public RSS feeds
- [ ] **(iPad)** Checklist

## M6: Comfort

- [x] SponsorBlock, asked with only the first 4 characters of the video ID's hash. Off until the user turns it on
- [x] Subtitles
- [x] Dark theme
- [ ] **(iPad)** Checklist

## M6b: Our own look, and a smaller app

The user wants no stock iOS components, and only: recommended videos, a screen to watch, our own player, sign-in and
themes. See [design.md](design.md). This replaced the tabs and screens of M2, M4 and M5.

- [x] The user chooses a design
- [x] Core: themes and all pixel art; recommendations; Google's sign-in and subscriptions
- [x] App: our own keys, labels, seek bar, pop-ups and grid
- [x] App: home with For you, search and kept videos; watch screen and player; Setup; sign-in
- [x] App icon
- [ ] The user registers a key with Google (README)
- [ ] **(iPad)** Checklist

Out of sight, but still in the core: channel pages, playlists. Bring them back only if the user misses them.

## M7: Acceptance

- [ ] **(iPad)** Whole checklist, both orientations
- [ ] **(iPad)** One hour of playback without a crash or growing memory
- [ ] README with screenshots, version 1.0

## Not planned

Comments, uploads, casting, Shorts feed, downloads. Ask before adding any of them.

## Core rules

The Linux tests use GNUstep on gcc's old Objective-C runtime, while the app uses ARC. The same code must work in both
(learned in the user's reader-ipad3 project):

- Import only Foundation. Prefer plain functions that return autoreleased objects.
- No `retain`, `release`, `__weak` or `__strong`; no blocks.
- No `array[i]` or `dict[key]`, and no `@YES` or `@(n)`: use `objectAtIndex:`, `objectForKey:` and
  `[NSNumber numberWithBool:]`. Array and dictionary literals are fine.
- If a class is needed: declare its instance variables in the `@interface` and write `@synthesize`.
- Test parsers with small hand-written JSON. Never commit a real reply: it can hold IP addresses.

## Risks

| Risk | Handling |
|---|---|
| YouTube changes or blocks the client we use | Client list in a JSON file (M3), then route B |
| Unofficial use of YouTube's API, against its terms | The user knows and decides; personal use only, no Google account involved |
| 1080p drops frames on the A5X | The log counts them; default to 720p if so |
| Google's certificates stop working on iOS 9 | They chain to a root iOS 9 trusts until January 2028; route B avoids it |
| 1 GB of RAM | Limited caches, decoding off the main thread, soak test in M7 |

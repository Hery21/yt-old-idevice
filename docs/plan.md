# Plan

The goal: search YouTube on the iPad 3 and watch, as smoothly as the hardware allows.

`[x]` done, `[ ]` to do. Tasks marked **(iPad)** need the device. Development goes on before the iPad tests, because
only `YTPlayback` depends on how videos are played. Keep it that way.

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
- [x] **(iPad)** Install and try

**Result:** our streams were refused for every video in 0.5.0, and most likely played in 0.5.1, with the same code. So both ways stay: our
own player first, and YouTube's embedded player when it is refused (M6c). We do not forge PoTokens, run YouTube's anti-bot
code or try again under other names.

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

## M6c: Two players

- [x] Core: the page with the embedded player
- [x] App: our seek bar and keys drive it; landscape has the picture with our bar below it, never over it
- [x] App: a low bar on Home, none on the watch screen
- [x] App: expand and shrink, a small player in a corner, searches as a list, more columns, the present quality
- [x] App: our own player first, with quality, subtitle language and background sound; the embedded one if YouTube refuses
- [x] App: "Open in Safari" for videos that may not be embedded
- [ ] **(iPad)** 0.8.0: read in the log which player is used, for several videos
- [ ] **(iPad)** Ten-video test (handoff). If our own player is refused for most, talk with the user about what to do
- [ ] **(iPad)** The user confirms their notes on 0.5.1 to 0.7.1 (list in the handoff)
- [ ] **(iPad)** Checklist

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
| YouTube refuses our own player | Its embedded player takes over, without quality and subtitles |
| YouTube stops accepting our searches | A new client in a JSON file (README) |
| Unofficial use of YouTube's API, against its terms | The user knows and decides; personal use only |
| Google's certificates stop working on iOS 9 | They chain to a root iOS 9 trusts until January 2028 |
| 1 GB of RAM | Limited caches, decoding off the main thread, soak test in M7 |

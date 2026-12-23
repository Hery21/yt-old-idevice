# Edge cases and lessons

What already went wrong or nearly did, so that nobody has to find it again. Add a line when you learn something new.

Each has its proof: **seen** on the iPad by the user, **tested** on Linux, **read** in code or documentation, or
**expected**, which means not proven at all.

## YouTube: streams

- **Refusals come and go** (seen). The same code was refused for every video ("LOGIN_REQUIRED: Sign in to confirm you're
  not a bot") and played soon after. We do not know why. One refusal proves nothing about the next day, and one success
  neither.
- **A refusal is an answer.** Ask once, then use the embedded player. No second try with a new visitor ID, no other
  client, no PoToken, no cookies. YTNine does swap its visitor ID here; we decided not to.
- New streams are fetched only for a video that had already loaded and then stopped: at most twice, counted anew after 60
  seconds of playing. If YouTube refuses then, the embedded player takes over.
- Without a visitor ID the `player` request was refused in every test (tested live from the cloud).
- `VISIONOS` does not serve "made for kids" videos (read: yt-dlp, ytm-rs). They should end in the embedded player.
- YouTube offers HLS, which iOS 9 plays, only to some clients. Direct files stopped after about 1 MB in a test at home.
- The playlist's variants need filtering (tested): only `avc1` and `mp4a`; up to 1080p at 30 fps or 720p at 60 fps;
  VP9 and AV1 have no hardware decoder. A wide film of 1920 x 818 counts as 1080p, and a portrait video by its short side.
- Dubbed videos can list a dub first. The original is marked in a format's `xtags`, a protobuf in URL-safe Base64 (tested
  with made-up data).
- Subtitles are fetched as `fmt=json3`. Automatic ones have events that only break lines (tested). YouTube may send an
  empty file without a PoToken; the log then says "0 lines" (expected).
- **Stream, playlist and subtitle URLs contain the viewer's IP address.** Never log, commit or paste them. `NSError`'s
  user info can hold them too: log only domain, code and description.

## YouTube: lists

- YouTube has several kinds of list items (`videoWithContextRenderer`, `compactVideoRenderer`, `lockupViewModel` and more)
  and moves them around. `YTVideoPage` therefore searches the whole reply for items and does not follow paths.
- The desktop client `WEB` was refused from the cloud as automated traffic. `MWEB` is used for lists.
- Client versions grow old. Compare them with yt-dlp, and replace them without a build through `clients.json` (README).
- Only links count as videos in the search field. "programming" has 11 letters, like a video ID (tested).
- Feeds of channels have the latest 15 videos, without lengths.

## YouTube's embedded player

- It wants to know who embeds it: load the page with the app's bundle ID as its address, and send `origin` and a referrer
  policy. Opening an `/embed/` address by itself gives **error 153** on any device (seen).
- Errors 101 and 150: the owner allows the video only on YouTube itself. 100: gone or private.
- On the iPad it shows **no gear**, so no quality and no subtitle language (seen). Its API cannot set the quality either.
- Do not hide the web view while it loads, or iOS may halt it. Cover it.
- Do not move it to another parent view, which may stop it. That is why the small player is the same view, resized.
- `loadHTMLString:` during another load reports "cancelled" for the first one. That is no failure.
- The web view keeps its script message handler alive: give it a small object of its own.
- Messages can also come from frames inside the page. Only the main frame counts.
- A web view is a second process. On 1 GB iOS may end it: load again once, then report it.
- YouTube's rules: nothing over the player, at least 200 x 200 points, no playing in the background.
- Its script runs in a desktop browser with a stand-in for YouTube's API. On iOS 9 its age limit is unknown.

## AVPlayer on iOS 9

- `AVURLAssetHTTPHeaderFieldsKey` is undocumented, but the only way to give AVPlayer's requests a user agent.
- An asset does not retain its resource loader's delegate. Keep the loader as long as it plays.
- One failure is reported twice: by the item's status and by a notification. Drop the item at the first.
- A failed item no longer tells its position. Remember it.
- Before the jump to the start position the item is at 0. Recording that would wipe the saved position.
- A live video's duration is not a number. We use 0, and then neither seek nor record.
- KVO may report on a background thread.
- The lock screen's play button always starts at normal speed.
- A player whose picture is on a screen that has gone away pauses. Take the player from its layer in the background, and
  give it back afterwards.
- iOS pauses by itself for a call; going on afterwards is up to the app.
- **Picture in picture** needs an iPad Air or mini 2, not an iPad 3. Hence our own small player.

## UIKit and the look

- The screen is 384 x 512 art pixels of 2 x 2 points. In landscape, title strip (40), 16:9 picture (288) and bar (56) are
  exactly 384.
- The status bar covers the top 10 art pixels.
- Galmuri fonts are sharp only at certain sizes: 12 points for Galmuri11 or 10 for Galmuri9, times 1, 1.5 or 2, without
  antialiasing. PostScript names differ from file names (`Galmuri9-Regular`). Bold has no Cyrillic, Greek, kana or CJK, so
  the regular font is its fallback.
- `performSelector:afterDelay:` keeps its target alive: stop things explicitly, not in `dealloc`.
- Late answers: a reply to an earlier search, picture or video must not replace the present one. Every loader checks this.
- Two watch screens at once both play. There is only one, kept by `YTRootViewController`.
- iOS 9 has no public way to turn the screen. Setting `UIDevice`'s `orientation` may work (expected).

## Building

- Theos turns Clang modules on. Newer clangs cannot build the iOS 9.3 SDK's modules, so they are off, and frameworks are
  linked by name. `NSURLSession` needs CFNetwork.
- The SDK's private frameworks have a WebKit without headers, which Theos finds first. The Makefile sets
  `TARGET_PRIVATE_FRAMEWORK_PATH` to the public ones; `..._INCLUDE_PATH` has no effect.
- A fresh iOS 9.3 SDK cannot link `memcpy`, `memset`, `bzero` and the like: they are missing in
  `usr/lib/system/libsystem_platform.tbd`. Add them to its list. The user's own Theos has this fix.
- LLVM's `lld` cannot link armv7. It has to be Apple's `ld64`, which Theos's Linux toolchain has.
- The tests are compiled by Theos's clang but linked by gcc, or else clang picks Apple's linker.
- An old `.ipa` stays in `packages/`. **Look for the new version's file before you commit, push or send.** Once a commit
  was pushed that did not build.
- `make package | grep error` hides that nothing was built. Check the file, not the silence.

## GNUstep, for the tests

- A nil header value, a nil in a sort descriptor, `array[i]`, `dict[key]`, `@YES` and `@(n)` crash or do not compile with
  gcc's old runtime. The rules are in the plan, under "Core rules".

## Working on this project

- **"It works now" does not say what works.** 0.5.1 had two players, and the wrong one was removed on that sentence. Ask
  what is on the screen, or read the log, before you remove anything.
- **Ask for the version** (Setup shows it) when feedback does not fit the code.
- Do not say that something is impossible because our present way cannot do it.
- When the user misses something, look first at which version had it: `git show <commit>:<file>`.

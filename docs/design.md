# Design

**Status: approved on 2026-12-23 ("Build it") and built. The user has seen 0.5 on the iPad: the top bar was too tall, so
0.6 has a low one. Their later notes led to the layouts of 0.7. Those have not been seen yet.**

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art (40%), dreamy Y2K (30%), deadpan personality (20%), modern refinement
(10%). CTML already has computer monitors with faces, so none here, and no TV sets. The icon is the rabbit.

## Learned from the rounds so far

| Shown | The user said |
|---|---|
| Pastel objects with arms and legs, much pink and lavender | Too childish and feminine |
| Screens drawn as machines of wood and metal | Terrible, too crowded |
| Flat colour, type and one small object | Too plain |
| A 1970s archive, then an orange and black display | Scrapped |
| Four worlds with a scene, character, speech, windows and menus on each screen | Too much stuff; orange as the accent, not purple |
| Three simpler screens with orange | Back to purple, and a smaller app |
| That smaller app in purple | "How about white and blue, like NewJeans" |

So: grown-up proportions, blue, mint, cream and plum before pink; one illustrated part on each screen, clear and simple
around it.

**How to go on with the look:** the user picks from concepts, so propose before you build something new. Authentic pixel art,
stepped shading; no blur, glow, smooth gradients or pixelation filters. Faces are deadpan: square eyes, straight mouth, not
cute. Never use a mascot or gimmick from their other projects again.

## The app the user wants now

One screen of recommended videos, one screen to watch, our own player, sign-in, and themes. No tabs.

![Mock-ups](mockups/blue.png)

The same screens in purple: [purple.png](mockups/purple.png). Purple stays as a theme.

- **Mascot:** a rabbit on the roof whose ears are the antenna ("rabbit ears"). To stay clear of the NewJeans bunny it is a
  heavy square block with one ear bent at a right angle, square eyes and a flat mouth. Four poses: still here, looking for
  it, paused, that did not work. The seek knob is its head.

  ![Poses](mockups/bunny.png)

- **Home, "For you":** a low bar with the rabbit looking over its edge, then three (portrait) or four columns of videos.
  Three keys: search, kept videos, setup. Searches are a list.
- **Watch:** no bar at the top. The player with its controls below the picture, back key and title, Keep, and the next videos.
- **Player:** a chunky seek bar whose knob is the rabbit (eyes closed when paused), pause, 10 seconds back and on,
  subtitles, quality, speed, expand. YouTube's embedded player, the second choice, offers no quality or
  subtitles. Expanded, there is only the picture and, below it, the bar in Denim colours: YouTube does not allow anything
  over its player.
- **Small player:** in a corner over Home, with play, open and close. Titles in lists are set at three quarters of the
  size, so that they fit.
- **Setup,** a pop-up: theme (Sky, Denim, Purple), skip sponsors, show the log, account, clear history.
- **Sign in:** a code to type at google.com/device.

Channel pages and playlists are only in the core. Where they could go in the smaller app is open.

### Signing in

YouTube's official API has no recommendations. So "For you" is made on the iPad, from videos related to the last ones
watched and new ones of followed channels. Signing in with Google brings the user's subscriptions once, then signs out
again: the app keeps no key to the account. New subscriptions need another sign-in.

Copying browser cookies or borrowing another app's OAuth client could show YouTube's own list, but the first hands over
the whole Google account and the second breaks our clean-room rule. Not done.

## Rules

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. All art is drawn by code, in `YTArt.m`.
- **Colours,** in `YTTheme.m`, as background, bars, keys, text, quiet text, accent. All text passes a contrast of 4.5.
  - **Sky,** the default: `#FFFFFF`, `#E3F1FC`, `#C5E1F7`, `#12264D`, `#4F6F9C`, `#2B66D9`.
  - **Denim:** `#172A4A`, `#20385F`, `#2F4F80`, `#F2F8FF`, `#9DBBE0`, `#8CC6F1`.
  - **Purple:** `#1E1733`, `#2A2047`, `#3B2D63`, `#F1E9DA`, `#A396C9`, `#B79DF2`.
- **Shapes:** wide, plain rectangles with one stepped corner pixel.
- **Depth:** only buttons have any: one darker step below. Pressed, they move down 1 pixel.
- **Type:** Galmuri, a pixel font with Latin and Korean, under the SIL Open Font License 1.1. Galmuri11 Bold for titles,
  Galmuri9 for details, on the same grid as everything else.
- **Thumbnails stay real photos,** without frames. No pixelation filter.
- **Motion:** in steps, never eased. So far nothing is animated. Nothing moves while a video plays.
- **Humour:** one dry line where a screen would be empty or an error would show. The real reason always follows it.

## Where it is in the code

- `YTTheme`, `YTArt` (core): colours and all drawing, into plain memory. That way the real drawing can be looked at on
  Linux: draw into a `YTCanvas` in a small program and save its pixels.
- `YTPixelView` shows such art, one canvas pixel to 2 x 2 points. `YTArtRect` places things in art pixels.
- `YTKey` (button), `YTLabel`, `YTSeekBar`, `YTDialog` (pop-ups and menus), `YTVideoGrid`, `YTPictureView`,
  `YTPlayerControls`.

**iOS keeps:** the keyboard, status bar, lock-screen controls and volume display, which apps cannot replace. Invisible
machinery stays too: scrolling, text entry, video decoding. The log is plain text on purpose.

## Risks

- **Player controls:** iOS's player screen gives seeking, buffering signs, full screen and AirPlay for free. Ours has to do
  them again, and can only be proven on the iPad.
- **Readability:** small pixel text is tiring. Judge it on the iPad early.
- **Titles in other scripts:** fall back to the system font where the pixel font has no letters.

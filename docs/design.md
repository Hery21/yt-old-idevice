# Design

**Status: white and blue mock-ups shown on 2026-12-23, "that looks good". Then the mascot became a
rabbit, at the user's wish. That and the start of building await a yes. Do not build before they do.**

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art (40%), dreamy Y2K (30%), deadpan personality (20%), modern refinement
(10%). CTML already has computer monitors with faces, so none here, and the present TV icon goes too.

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

## The app the user wants now

One screen of recommended videos, one screen to watch, our own player, sign-in, and themes. No tabs.

![Mock-ups](mockups/blue.png)

The same screens in purple: [purple.png](mockups/purple.png). Purple stays as a theme.

- **Mascot:** a rabbit on the roof whose ears are the antenna ("rabbit ears"). To stay clear of the NewJeans bunny it is a
  heavy square block with one ear bent at a right angle, square eyes and a flat mouth. Four poses: still here, looking for
  it, paused, that did not work. The seek knob is its head.

  ![Poses](mockups/bunny.png)

- **Home, "For you":** a rooftop strip with the rabbit on top, then two columns of videos. Two keys: search and setup.
- **Watch:** the player with its controls below the picture, title, Keep, and the next videos.
- **Player:** a chunky seek bar whose knob is the rabbit (eyes closed when paused), pause, 10 seconds back and on, quality,
  speed, full screen. Full screen always uses the
  Denim colours, and its controls hide by themselves.
- **Setup,** a pop-up: theme (Sky, Denim, Purple), account, clear history.
- **Sign in:** a code to type at google.com/device.

Channels, playlists, watch later and subtitles already work in the code. Where they go in the smaller app is open.

### Open: what signing in can do

YouTube's official API has no recommendations. So there are two separate parts:

1. **Recommendations without an account:** the app builds "For you" from the history, with videos related to what was
   watched, and new ones from subscribed channels. Everything stays on the iPad.
2. **Official sign-in** (Google's device code, with an OAuth client that the user registers): brings the user's
   subscriptions, playlists and liked videos. Not YouTube's own recommendations.

Copying browser cookies or borrowing another app's OAuth client could show YouTube's own list, but the first hands over
the whole Google account and the second breaks our clean-room rule. Not proposed.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours,** as background, bars, keys, text, quiet text, accent. All text passes a contrast of 4.5.
  - **Sky,** the default: `#FFFFFF`, `#E3F1FC`, `#C5E1F7`, `#12264D`, `#4F6F9C`, `#2B66D9`.
  - **Denim:** `#172A4A`, `#20385F`, `#2F4F80`, `#F2F8FF`, `#9DBBE0`, `#8CC6F1`.
  - **Purple:** `#1E1733`, `#2A2047`, `#3B2D63`, `#F1E9DA`, `#A396C9`, `#B79DF2`.
- **Shapes:** wide, plain rectangles with one stepped corner pixel.
- **Depth:** only buttons have any: one darker step below. Pressed, they move down 1 pixel.
- **Type:** Galmuri, a pixel font with Latin and Korean, under the SIL Open Font License 1.1. Galmuri11 Bold for titles,
  Galmuri9 for details, on the same grid as everything else.
- **Thumbnails stay real photos,** without frames. No pixelation filter.
- **Motion:** in steps, 4 to 6 frames, never eased. Nothing moves while a video plays.
- **Humour:** one dry line where a screen would be empty or an error would show. The real reason always follows it.

## Parts to make

Top bar, tab bar, button, icon button, search field, two-way switch (for Videos/Playlists), menu, dialog, toggle, list
row, video card, player controls with a seek bar, loading picture, message screen. About fourteen; every screen is built
from them.

**iOS keeps:** the keyboard, status bar, lock-screen controls and volume display, which apps cannot replace. Invisible
machinery stays too: scrolling, text entry, video decoding.

## Order of work, after the choice

1. Two still mock-ups, Search and Watch, for the user to correct.
2. The parts, on one test screen in the app.
3. Screens one by one: Search, Watch with our own player controls, the lists, Settings.
4. Icon, character and empty screens. Night theme.

## Risks

- **Player controls:** iOS's player screen gives seeking, buffering signs, full screen and AirPlay for free. Ours has to do
  them again, and can only be proven on the iPad.
- **Readability:** small pixel text is tiring. Judge it on the iPad early.
- **Titles in other scripts:** fall back to the system font where the pixel font has no letters.

# Design

**Status: third round of concepts, 2026-12-23. The user has not chosen yet. Do not build before they do.**

The user saw a picture of the first round and found it too childish and feminine. They want it more masculine, with the
retro technology of the TVA in "Loki" and of the 2025 "Fantastic Four" film. Take the mood of both, never their logos,
characters or props. Pixel art and deadpan humour stay.

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art, soft Y2K colours, deadpan humour. Ordinary objects with tiny square
eyes and straight mouths, never cute faces. Each project gets its own subject. CTML already has computer monitors with
faces, so none here, and the present TV icon goes too.

The second round, screens drawn as machines of wood and metal, was "quite terrible" and "too crowded". So: **the
interface is not an object.** No frames, screws, vents, dials, wood or metal. The period shows in colour, type and
proportion, and in one small pixel object per screen.

## Concepts

1. **After Hours (recommended).** An office at night with one lamp on. Near-black brown, cream text, amber for the one
   thing that matters. The object is a desk lamp.
2. **Form 12-B.** The paperwork of a 1970s bureau. Cream page, dark type, thin rules, large numbers, one orange stamp.
   The object is a rubber stamp.
3. **Model One.** A 1960s space-age appliance, reduced to flat blocks. Powder blue and cream, one orange key. The object
   is a small, squat robot.

## Calm rules

- At least half of a screen is empty. Two columns of large videos, not three of small ones.
- Three colours on a screen: background, text, one accent. Thumbnails bring the rest.
- Flat surfaces. No texture, no outline round everything, no shadow except on what can be pressed.
- Pixels show in the type, icons and the one object, not in decoration.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** ink `#2A211C`, walnut `#6B4530`, cream `#E9DCC0`, burnt orange `#C8642B`, amber `#E0A23A`, olive
  `#6E7049`, petrol `#2F5D62`, powder blue `#8FB0BF`. No pink or lavender. Mostly dark or neutral, with one warm accent.
- **Shapes:** wide, plain rectangles with one stepped corner pixel.
- **Depth:** only buttons have any: one darker step below. Pressed, they move down 1 pixel.
- **Type:** a pixel font with Latin and Korean, free to include. Galmuri is the candidate: check its licence and which
  scripts it covers. Text may use a grid twice as fine, because titles must stay readable.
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

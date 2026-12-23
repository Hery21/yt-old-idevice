# Design

**Status: second round of concepts, 2026-12-23. The user has not chosen yet. Do not build before they do.**

The user saw a picture of the first round and found it too childish and feminine. They want it more masculine, with the
retro technology of the TVA in "Loki" and of the 2025 "Fantastic Four" film. Take the mood of both, never their logos,
characters or props. Pixel art and deadpan humour stay.

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art, soft Y2K colours, deadpan humour. Ordinary objects with tiny square
eyes and straight mouths, never cute faces. Each project gets its own subject. CTML already has computer monitors with
faces, so none here, and the present TV icon goes too.

## Concepts

1. **The Archive (recommended).** From Last Rental: the tape archive of an office nobody remembers founding. Walnut,
   steel drawers, amber screens. The character is a heavy archive tape.
2. **Night Desk.** From Channel 0: a 1960s broadcast control room at 3 a.m. The pigeon stays, as the night engineer.
3. **Flight Deck.** New, the most like Fantastic Four: the bridge of an optimistic 1960s spacecraft, used only to watch
   videos. The character is a squat service robot.
4. **Field Unit.** From Pocket Cart: a rugged portable recorder in a metal case. The character is the unit itself.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** ink `#2A211C`, walnut `#6B4530`, cream `#E9DCC0`, burnt orange `#C8642B`, amber `#E0A23A`, olive
  `#6E7049`, petrol `#2F5D62`, powder blue `#8FB0BF`. No pink or lavender. Mostly dark or neutral, with one warm accent.
- **Shapes:** heavy, wide and squared, with bevelled corners. Screws, vents, labels, switches. No arms, legs or blushes.
- **Depth:** a 1-pixel ink outline, one lighter and one darker step inside. A pressed button moves down 1 pixel.
- **Type:** a pixel font with Latin and Korean, free to include. Galmuri is the candidate: check its licence and which
  scripts it covers. Text may use a grid twice as fine, because titles must stay readable.
- **Thumbnails stay real photos,** in pixel frames. No pixelation filter.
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

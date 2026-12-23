# Design

**Status: concepts proposed on 2026-12-23. The user has not chosen yet. Do not draw or build before they do.**

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art, soft Y2K colours, deadpan humour. Ordinary objects with tiny square
eyes and straight mouths, never cute faces. Each project gets its own subject. CTML already has computer monitors with
faces, so none here, and the present TV icon goes too.

## Concepts

1. **Last Rental (recommended).** A neighbourhood video rental shop, late in the evening. Videos are tapes on shelves.
   The character is a video cassette: its two reels are its eyes.
2. **Channel 0.** A tiny TV station that broadcasts at 3 a.m. Lists are programme guides. The presenter is a pigeon.
3. **Snack Machine.** Videos are drinks behind glass, with number buttons. The character is a can that is never chosen.
4. **Pocket Cart.** A handheld console and a case of cartridges. The character is a cartridge that needs to be blown on.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** ink `#3A2A4D`, night `#241B36`, cream `#F6EBD9`, lavender `#C3B4E6`, mint `#A9DCCB`, pink `#E6B4C2`,
  blue `#8CA8CE`, quiet text `#6F5F82`. At most three pastels on a screen.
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

# Design

**Status: started afresh on 2026-12-23, after five rounds. The user has not chosen yet. Do not build before they do.**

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

So: grown-up proportions, blue, mint, cream and plum before pink; one illustrated part on each screen, clear and simple
around it.

## Concepts

1. **Save Point (recommended).** The menu of a role-playing game that was never released. Videos are items in the
   inventory. The character is a shopkeeper who has seen everything.
2. **Block 7.** An apartment block at dusk. Every video is a lit window. The character is the water tank on the roof.
3. **Sunday OS.** The desktop of a fictional operating system from 1999, on a slow Sunday. The character is the cursor.
4. **Disc Club.** The display of a Y2K portable disc player. Videos are discs. The character is a disc.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** plum ink `#3A2A4D`, night indigo `#241B36`, cream `#F6EBD9`, retro blue `#8CA8CE`, mint `#A9DCCB`, lavender
  `#C3B4E6`. Dusty pink `#E6B4C2` only as a small accent. At most three of these lead on a screen.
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

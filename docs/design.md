# Design

**Status: three mock-ups shown on 2026-12-23. The user has not chosen yet. Do not build before they do.**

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

So: grown-up proportions, blue, mint, cream and plum before pink; one illustrated part on each screen, clear and simple
around it.

## Mock-ups

![Three directions](mockups/three-directions.png)

Drawn on the real grid, with the real font. The photos are stand-ins. All three share one layout: one illustrated strip
on top, one large and two smaller videos, four tabs. Only the strip and the colours differ.

1. **Block 7 (recommended).** The rooftop of an apartment block at dusk, with a water tank that watches. The videos are
   the floors below it. The sky could follow the time of day.
2. **Save Point.** A game's dialogue box: a shopkeeper and one dry line.
3. **Sunday.** A bright, slow landscape from an old desktop. The character is the cursor.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** ink `#171C2B`, navy `#232C42`, cream `#F3E7D0`, blue `#7FA0C4`, mint `#A5D3C0`, orange `#E8823A`. No purple.
  In the interface, orange is only for what is active or in progress.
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

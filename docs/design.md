# Design

**Status: fifth round, 2026-12-23. The user has not chosen yet. Do not build before they do.**

First round, pastel objects: too childish and feminine. The user wants it more masculine, with the retro technology of the
TVA in "Loki" and of the 2025 "Fantastic Four" film. By the TVA they mean **the TemPad: a black screen with orange line
graphics, and a mascot like Miss Minutes**. Not the archive or the offices, as rounds two and four assumed. Take the mood,
never the logos, characters or screens. Pixel art and deadpan humour stay.

The user wants no stock iOS look anywhere: every bar, button, menu, list, pop-up and player control is ours, in their
style, "Soft Pixel Nostalgia": 16/32-bit pixel art, soft Y2K colours, deadpan humour. Ordinary objects with tiny square
eyes and straight mouths, never cute faces. Each project gets its own subject. CTML already has computer monitors with
faces, so none here, and the present TV icon goes too.

The second round decorated everything (wood, screws, dials): "too crowded". The third decorated nothing: "too plain".
So: **one rich place per screen, the rest calm.**

## Direction: Orange Signal

The whole app is one retro display: black, with everything drawn in orange pixel lines. The richness comes from line
diagrams, large numbers and a mascot, not from materials.

**Mascot:** our own, not a clock and not a screen with a face. Proposed: a single frame of film with sprocket holes down
both sides, tiny square eyes, a flat mouth and a stiff posture. It announces things and is not excited by any of them.

Now being asked, three versions of the same screen:

1. **Pure signal:** thumbnails are orange and black too, and turn to full colour when touched.
2. **Colour inside (recommended):** the interface is orange on black, the thumbnails keep their colours.
3. **Two signals:** as 2, with powder blue for whatever is playing or new, from the Fantastic Four side.

## What stays calm

- Lines on black, not filled panels. One diagram and one mascot on a screen.
- Two columns of large videos. While a video plays there is no mascot and no diagram.

## Rules for any concept

- **Grid:** one art pixel is 2 x 2 points, which is 4 x 4 on the iPad 3's screen. The screen is 384 x 512 art pixels.
  Everything sits on that grid. Sprites are small PNGs enlarged with nearest neighbour.
- **Colours:** black `#0B0806`, orange `#F58220`, pale orange `#FFD9A8` for titles, dim orange `#A85A1C` for quiet text and
  lines, deep brown `#2A1408` for the few filled areas. Perhaps powder blue `#8FB0BF` as a second signal.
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

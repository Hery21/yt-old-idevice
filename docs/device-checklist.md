# Device checklist

Walk through this on the iPad before a milestone is called done. Add a line in the same commit as the feature it
covers. ✓ = seen working on the iPad (with date), ✗ = seen failing, ☐ = not yet seen.

Before starting: Carbon active since the last reboot, Wi-Fi on.

## First of all

- ✓ The app installs and opens (0.5.0)
- ✓ A video plays in YouTube's own player (0.5.1)
- ☐ 0.7.1: a video plays with **our** controls below it, and YouTube's appear in the picture when it is tapped
- ☐ Play, pause, 10 seconds back and on, and dragging the rabbit work
- ☐ It plays past 3 minutes

If our controls disappear after 20 seconds, turn on "Show the log" in Setup, open the video again and read it.
`idevicesyslog --syslog-relay -m 'OT '` shows the same on the PC.

## Look

- ☐ The bar on Home is low enough, and the rabbit looks over its edge
- ☐ Pixels are square and sharp everywhere, the same size, also in the letters
- ☐ Titles use the pixel font; Japanese and Cyrillic titles are readable; no letters are cut off at the bottom
- ☐ The small grey text is readable at arm's length
- ☐ Keys go down when pressed
- ☐ The status bar is readable in all three themes
- ☐ The icon looks right on the home screen

## Home

- ☐ At first: "Watch something. I'll take notes."
- ☐ After watching a video, For you fills with related ones
- ☐ While loading, the rabbit raises both ears; without Wi-Fi they are down, and there is a reason
- ☐ Three columns in portrait, four in landscape; titles are readable and mostly complete; searches are a list; scrolling is smooth; a search brings more while scrolling
- ☐ Holding a video offers Keep, Follow channel and Open in Safari; the bookmark key shows kept videos
- ☐ A pasted YouTube link opens its video; so does `oldtube:` before a link in Safari

## Watch

- ☐ The rabbit on the seek bar sleeps while paused; the time is shown while dragging
- ☐ Tapping the speed goes through 1, 1.25, 1.5, 2 and 0.75
- ☐ Under the time stands the present quality, also after choosing another
- ☐ The gear in YouTube's controls chooses the quality and the language of the subtitles, also in the small sizes
- ☐ The next videos appear below; tapping one plays it
- ☐ Keep and Follow change their words
- ☐ The back key, left of the title, stops the sound at once; opening the video again goes on where it was
- ☐ Landscape shows the next videos beside the picture; the expand key makes the picture large, and is then a shrink key
- ☐ In portrait the expand key turns the screen, and the shrink key turns it back
- ☐ The small player goes on playing without a break; it can be dragged to each corner, opened, paused and closed
- ☐ An ad can be skipped
- ☐ Without Wi-Fi, or with a video that may not be embedded: the rabbit with its ears down and a reason

## Setup and sign-in

- ☐ Each theme changes everything at once, and is still there after closing the app
- ☐ With "Skip sponsors" on, a video with a sponsor jumps over it (the log says so)
- ☐ "Clear history" asks once more
- ☐ Without a key, Sign in says so
- ☐ With a key: the code appears, works at google.com/device, and the channels arrive; new videos of theirs are in For you

## At the end

- ☐ An hour of use, both orientations, without a crash or getting slower

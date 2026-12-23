# Device checklist

Walk through this on the iPad before a milestone is called done. Add a line in the same commit as the feature it
covers. ✓ = seen working on the iPad (with date), ✗ = seen failing, ☐ = not yet seen.

Before starting: Carbon active since the last reboot, Wi-Fi on.

## First of all

- ✓ `ideviceinstaller install` succeeds and the app opens (2026-12-23, 0.5.0)
- ✗ Search for something and tap a video: picture **and** sound (2026-12-23: every video is refused, "LOGIN_REQUIRED: Sign in to
  confirm you're not a bot")
- ☐ 0.5.1: when a video is refused, YouTube's own player appears in its place, and plays
- ☐ It plays past 3 minutes

If this fails, turn on "Show the log" in Setup, open the video again and read what it says. The rest can wait.

- ☐ The log lists what YouTube offers, and "Playable here" names some qualities
- ☐ `idevicesyslog --syslog-relay -m 'OT '` shows the log on the PC
- ☐ At 720 the picture size becomes 1280 pixels wide, at 1080 it becomes 1920 (Sintel: `youtu.be/eRsGyueVLvQ`)
- ☐ At 1080, dropped frames stay near 0 (note the number)

## Look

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
- ☐ Two columns in portrait, three in landscape; scrolling is smooth; a search brings more while scrolling
- ☐ Holding a video offers Keep and Follow channel; the bookmark key shows kept videos
- ☐ A pasted YouTube link opens its video; so does `oldtube:` before a link in Safari

## Watch

- ☐ Play, pause, 10 seconds back and on work; tapping the picture pauses too
- ☐ Dragging the rabbit along the seek bar works, and shows the time while dragging
- ☐ The rabbit on the seek bar sleeps while paused
- ☐ Quality, speed and subtitles (key "CC", only if there are some) open pop-ups and work
- ☐ The next videos appear below; tapping one plays it
- ☐ Keep and Follow change their words
- ☐ "Back" stops the sound at once; opening the video again goes on where it was
- ☐ Turning the iPad, or the last key, gives full screen; the dark bar hides after 4 seconds, and a tap brings it back
- ☐ Locking the iPad or pressing Home: the sound goes on; coming back shows the picture again
- ☐ The lock screen shows title, channel and picture, and its controls work; pulling out the headphones pauses
- ☐ A video that cannot play shows the rabbit with its ears down and a reason; the play key tries again
- ☐ A dubbed video plays its original sound

## Setup and sign-in

- ☐ Each theme changes everything at once, and is still there after closing the app
- ☐ With "Skip sponsors" on, a video with a sponsor jumps over it (the log says so)
- ☐ "Clear history" asks once more
- ☐ Without a key, Sign in says so
- ☐ With a key: the code appears, works at google.com/device, and the channels arrive; new videos of theirs are in For you

## At the end

- ☐ An hour of use, both orientations, without a crash or getting slower

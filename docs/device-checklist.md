# Device checklist

Walk through this on the iPad before a milestone is called done. Add a line in the same commit as the feature it
covers. ✓ = seen working on the iPad (with date), ✗ = seen failing, ☐ = not yet seen.

Before starting: Carbon active since the last reboot, Wi-Fi on.

## M1: Proof of playback

- ☐ `ideviceinstaller install` succeeds and the app opens
- ☐ The log shows bytes received for the visitor, player and playlist requests
- ☐ "YouTube offers" lists variants, and "Playable here" keeps some of them
- ☐ (Tap "Log" for these) "Ready to play", then picture **and** sound
- ☐ Plays past 3 minutes without a stream error
- ☐ Seeking forwards and back works
- ☐ At 720 the picture size becomes 1280 pixels wide
- ☐ At 1080 the picture size becomes 1920 pixels wide
- ☐ At 1080, dropped frames stay near 0 (note the number)
- ☐ A link pasted into the search bar plays
- ☐ `idevicesyslog --syslog-relay -m 'OT '` shows the log on the PC
- ☐ Rotating keeps playing and the layout fits

## M2: Search and watch

- ☐ The icon looks right on the home screen
- ☐ The first screen has the search bar in the navigation bar, wide enough to use
- ☐ A search shows "Loading…", then a grid with pictures, lengths, titles and details
- ☐ Three columns in portrait, four in landscape; rotating rearranges them
- ☐ Scrolling is smooth and brings more videos
- ☐ A nonsense search says "No videos found"; without Wi-Fi there is a clear message
- ☐ Tapping a video plays it, with title and channel below in portrait
- ☐ In landscape the video fills the space below the bar; the player's own full-screen button works both ways
- ☐ "Back" stops the sound and returns to the same place in the list
- ☐ "Log" shows and hides the log in portrait
- ☐ Watching several videos in a row works, without the app slowing down
- ☐ Four tabs: Search, Subscriptions, Library, Settings; their titles are readable

## M3: A good player

- ☐ Quality lists Auto and the video's qualities; choosing one goes on at the same place
- ☐ Speed works, sounds natural, and stays after pausing
- ☐ Locking the iPad or pressing Home: the sound goes on; coming back shows the picture again
- ☐ The lock screen shows title, channel and picture; play, pause and both 15-second jumps work
- ☐ Pulling out the headphones pauses
- ☐ Leaving a video and opening it again goes on where it was; also after closing the app
- ☐ Opening a video without Wi-Fi gives a message, and does not lose its position
- ☐ Turning Wi-Fi off for a minute while playing: it recovers, or gives a message
- ☐ A dubbed video plays its original sound

## M4: Browse

- ☐ Below a video: related videos; tapping one plays it in the same screen
- ☐ The channel's name opens the channel, with Videos and Playlists
- ☐ Going from a video to its channel stops the sound; "Back" resumes the video
- ☐ A playlist plays its videos in order
- ☐ In Safari, `oldtube:` before a YouTube link opens it in the app

## M5: Library

- ☐ History shows watched videos, the latest first; holding one removes it
- ☐ Holding a video offers Watch later and its channel; it appears under Library
- ☐ Subscribing works from a video and from a channel
- ☐ Subscriptions shows new videos of all channels by date; "Channels" lists them
- ☐ Everything is still there after closing the app

## M6: Comfort

- ☐ Subtitles appear in time, and also in the player's full screen
- ☐ Dark theme changes every screen; text stays readable
- ☐ With "Skip sponsors" on, a video with a sponsor jumps over it (the log says so)
- ☐ Clear history asks first, then clears

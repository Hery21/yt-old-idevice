# Device checklist

Walk through this on the iPad before a milestone is called done. Add a line in the same commit as the feature it
covers. ✓ = seen working on the iPad (with date), ✗ = seen failing, ☐ = not yet seen.

Before starting: Carbon active since the last reboot, Wi-Fi on.

## M1: Proof of playback

- ☐ `ideviceinstaller install` succeeds and the app opens
- ☐ The log shows bytes received for the visitor, player and playlist requests
- ☐ "YouTube offers" lists variants, and "Playable here" keeps some of them
- ☐ "Ready to play", then picture **and** sound
- ☐ Plays past 3 minutes without a stream error
- ☐ Seeking forwards and back works
- ☐ At 720 the picture size becomes 1280 pixels wide
- ☐ At 1080 the picture size becomes 1920 pixels wide
- ☐ At 1080, dropped frames stay near 0 (note the number)
- ☐ A pasted link plays; nonsense text gives a message; the keyboard hides after Go
- ☐ `idevicesyslog --syslog-relay -m 'OT '` shows the log on the PC
- ☐ Rotating keeps playing and the layout fits

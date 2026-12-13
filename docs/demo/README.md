# Thirty-second demonstration

[Play or download the captioned walkthrough](notice-101-walkthrough.mp4).

The recording shows the current app on an isolated Android emulator. It covers loading, inline expansion and immediate mark-read, the Unread filter, rollback and Retry, Mark all read, the caught-up screen, and swipe with Undo. It finishes in Bangla and dark mode. The harness activates the same fail-next-save setting exposed in debug Preferences.

Captions sit above the app footage and identify each action. The export is 1080 × 2400 at 30 fps and runs for exactly 30 seconds. The separate screenshot gallery uses one physical RMX3750 phone throughout.

| Time | Action |
| --- | --- |
| 0:00 | Loading skeleton |
| 0:06 | Open the first notice. The unread badge drops from 7 to 6. |
| 0:09 | A failed save restores the New label and displays Retry. |
| 0:12 | Retry succeeds. The unread badge drops to 5. |
| 0:15 | Mark all read, then open Unread to see the caught-up screen. |
| 0:19 | Swipe a card to mark it unread, then tap Undo. |
| 0:23 | Switch to Bangla and dark mode. |

To reproduce, start a dedicated Android emulator, activate the pinned Flutter SDK, and run from the repository root:

```bash
python -m pip install imageio-ffmpeg
python tool/record_demo.py --serial emulator-5554 --flutter <path-to-pinned-flutter>
```

The recorder only accepts emulator serials. It resets this fictional app through its integration setup, leaves device network settings alone, and writes intermediates to the ignored `tmp/` folder.

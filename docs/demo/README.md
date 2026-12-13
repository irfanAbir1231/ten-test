# Thirty-second demonstration

[Play or download the MP4](notice-101.mp4).

The recording shows the current app on an isolated Android emulator. It covers loading, inline expansion and immediate mark-read, the Unread filter, rollback and Retry, Mark all read, the caught-up screen, and swipe with Undo. It finishes in Bangla and dark mode. The harness activates the same fail-next-save setting exposed in debug Preferences.

The native capture is normalized to 30 fps and exactly 30.00 seconds for the assessment. No UI states or interaction results were synthesized. The separate screenshot gallery uses one physical RMX3750 phone throughout.

To reproduce, start a dedicated Android emulator, activate the pinned Flutter SDK, and run from the repository root:

```bash
python -m pip install imageio-ffmpeg
python tool/record_demo.py --serial emulator-5554 --flutter <path-to-pinned-flutter>
```

The recorder only accepts emulator serials. It resets this fictional app through its integration setup, leaves device network settings alone, and writes intermediates to the ignored `tmp/` folder.

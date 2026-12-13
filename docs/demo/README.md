# Thirty-second demonstration

This recording shows the initial UI, before the screenshot-matching redesign. It is retained as historical evidence only. No new video was generated for the redesign; the candidate will record the final demonstration.

[Play or download the MP4](notice-101.mp4).

This is native screen recording of the real application on an isolated Android emulator. It shows loading, immediate mark-read, the Unread filter, a deterministic failed save and Retry, Mark all read, caught up, and swipe/Undo. The harness activates the same fail-next-save mechanism exposed in debug preferences; failures are not random. Language and appearance variants are documented in the phone gallery.

The native capture is normalized to 30 fps and exactly 30.00 seconds for the assessment. No UI states or interaction results were synthesized. The separate screenshot gallery uses one physical RMX3750 phone throughout.

To reproduce, start a dedicated Android emulator, activate the pinned Flutter SDK, and run from the repository root:

```bash
python -m pip install imageio-ffmpeg
python tool/record_demo.py --serial emulator-5554 --flutter <path-to-pinned-flutter>
```

The recorder only accepts emulator serials. It resets this fictional app through its integration setup, leaves device network settings alone, and writes intermediates to the ignored `tmp/` folder.

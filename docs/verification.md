# Verification record

Date: 13 December 2026 (Asia/Dhaka). Results describe actual checks, not intended coverage.

## Screenshot-matching redesign

- All **21 tests passed**, including two new regressions for the single heading/filter/card layout and exact custom retry-toast colors.
- `flutter analyze --fatal-infos`: no issues found.
- Physical RMX3750 integration passed again after the redesign, including single/batch rollback, custom RETRY and UNDO, category filters, attachments, language, and dark mode.
- All 15 phone gallery screenshots were regenerated from the redesigned app.
- Applied one Notices heading, `#0891B2` action color, outlined wrapping capsule filters, centered trailing New labels, Inter typography, and a custom navy toast with orange RETRY. Removed extra branding, subtitles, section headings, chevrons, and footer text.
- A fixed app bar keeps the global unread count and Mark all read accessible while scrolling. The sliders icon beside the filter chips opens Preferences.
- The loading test checks an intermediate opacity and the completed fade after the skeleton. The Android integration scrolls the board and verifies the app bar stays in place, then changes English to Bangla, light to dark, and Bangla back to English through Preferences.
- The list builds cards on demand and preserves identity by notice ID. Both translation bundles are ready in memory before the board starts, and theme colors update together without a separate card animation.
- The phone test also checks that the first card and Exams chip retain their bounds when switching to Bangla, and that the Mark all read text aligns with the card's right edge in both languages.
- The updated 30-second recording and phone gallery show the redesigned app. The earlier emulator offline and restart checks are documented below.
- Final light-mode secondary text uses `#667287`, which measures **4.86:1** against white. Collapsed read cards retain their muted titles and icons. Time and category use the full secondary text color. Cyan actions remain `#0891B2`.

## Scroll profiling

The RMX3750 reported 60 Hz for both profile APKs. After the board loaded, ADB sent six alternating vertical swipes, followed by ten more. Each swipe traveled 1,300 physical pixels in 160 ms. Flutter's `FrameTiming` reports supplied the 95th-percentile times below.

| Swipe set | UI before | UI after | Raster before | Raster after |
| --- | ---: | ---: | ---: | ---: |
| First six | 1.91 ms | 1.32 ms | 7.62 ms | 4.18 ms |
| Next ten | 3.35 ms | 1.22 ms | 5.85 ms | 4.84 ms |

Neither profile run recorded a UI or raster stage above 16.7 ms. This comparison measures the work per frame on this phone, separate from the performance of the debug APK. The fix also keeps collapsed details out of layout, including after the closing animation. A widget test checks that the selectable body is mounted only while needed.

## Toolchain

- Isolated Flutter **3.50.3 stable**, framework `493b58a7f9`.
- Dart **3.14.3**.
- Windows development host; primary gallery device **RMX3750**, Android 15, 1080 x 2400, 360 logical-pixel width.
- Isolated `SanketAssistantLive` Android 15 emulator used for native recording, airplane-mode recovery, and process-restart verification.
- Android Gradle configuration follows the current SDK template: Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17 target, explicit modern DSL/built-in Kotlin.

## Executed automated checks

| Check | Observed result |
| --- | --- |
| Freezed, JSON, and Riverpod code generation | Passed |
| `dart analyze` | No issues found |
| Translation parity and presentation import boundaries | Passed |
| `flutter test --coverage` (initial implementation) | **19 tests passed**; redesign suite: **21 passed** |
| Large-text Bangla layout at 200% on a 360-pixel viewport, including expanded actions | Passed after fixing header/metadata/action wrapping |
| Swipe and Undo widget behavior | Passed |

Repository tests exercise 12 bilingual fixture records, endpoint response shapes, unread queries, persistent read/unread hydration, one-shot failures, atomic batch/storage rollback, concurrent saves, offline recovery, and missing-collection empty state. Controller tests cover immediate updates, duplicate suppression, inline Unread retention, single/batch rollback, explicit Retry, stale-refresh protection, independent saves, and filter intersections. Widget tests cover the full five-second skeleton, initial error/recovery, distinct empty states, large Bangla text, and swipe/Undo.

The analyzer found the new SDK's deprecation of `flutter/material.dart`; application imports now use `material_ui`. Its matching global delegates were added so Bangla Material controls are localized correctly.

## Android and media

- **Android debug APK:** built successfully locally and in GitHub Actions. Local output: `build/app/outputs/flutter-apk/app-debug.apk` (generated build output, intentionally not committed).
- **Physical-phone integration:** `flutter drive` completed successfully on the RMX3750, covering open/read, persistent repository rehydration, failed single/batch saves, actual Retry button taps, empty/caught-up/error states, swipe/Undo, category attachment, language, and appearance. Bangla text and actual dark brightness are asserted before capture.
- **Gallery:** 15 real screenshots on that same phone under `docs/screenshots/`. Captures wait for transitions to settle. No fabricated UI screenshots.
- **Recording:** `docs/demo/notice-101-walkthrough.mp4` contains **900 frames at 30 fps**, 1080 × 2400, exactly **30.00 seconds**. The emulator demo test passed. The captioned export shows the failed-save toast, a separate Retry action, the caught-up screen, the swipe gesture and Undo, and the Bangla dark-mode ending. `tool/record_demo.py` reproduces it with Python, ADB, and FFmpeg.
- **Actual offline/reconnect:** airplane mode plus disabled Wi-Fi/mobile data on the isolated emulator produced the friendly load error. Restoring connectivity and tapping Retry loaded all 12 notices. The physical phone's network settings were not changed. Proof: [offline](verification/emulator-offline.png), [recovered](verification/emulator-recovered.png).
- **Actual process restart:** in the ordinary app build, opening `n_001` changed the badge from 7 to 6. After force-stopping and relaunching the emulator app, the badge remained **6**, the first notice remained read, and expansion closed. Proof: [before](verification/restart-before.png), [after](verification/restart-after.png). This check did not reinstall or clear application data between the two observations.
- **CI:** [Flutter checks on `main`](https://github.com/irfanAbir1231/ten-test/actions/workflows/ci.yml?query=branch%3Amain) lists the runs for the submission branch. The quality job checks a fresh checkout, generated files, formatting, feature boundaries, translations, analysis, 21 tests, and the APK build. The Android integration job exercises the full board flow on an emulator.

Early CI exposed a rapid-transition `RenderAnimatedSize` layout error. Cards now use an explicit size-factor transition with hidden content excluded from interaction, focus, and semantics. The corrected device and CI flows passed. Earlier dependency-host HTTP 429 failures are handled by a maximum of three retries limited to network-download failures; ordinary test/code failures remain failures.

## Explicit limits

- No iOS build or device test has been run on this Windows host.
- Connectivity is an interface-presence gate for a fictional server. It is not an internet-reachability or captive-portal detector.
- A real process kill before save acknowledgement can discard an optimistic value. Confirmed flags are the persistence boundary.
- Bundled fonts and the five-second mock delay do not require a remote API.
- Full TalkBack traversal and contrast measurements require a separate manual review; large-text layout and semantic actions are implemented but do not alone prove complete accessibility conformance.

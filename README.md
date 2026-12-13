# Notice 101

A calm, bilingual student notice board. Open a notice in place, see read status change immediately, and recover gracefully if a save fails.

[![Flutter checks](https://github.com/irfanAbir1231/ten-test/actions/workflows/ci.yml/badge.svg)](https://github.com/irfanAbir1231/ten-test/actions/workflows/ci.yml)

<p>
  <img src="docs/screenshots/02-all.png" width="240" alt="Unread notices stand out on the notice board">
  <img src="docs/screenshots/04-save-rollback.png" width="240" alt="Failed save restores unread state and offers Retry">
  <img src="docs/screenshots/10-dark-bangla.png" width="240" alt="Bangla notices in dark mode">
</p>

[Screen gallery](docs/screenshots/README.md) · [Requirement evidence](docs/requirements.md)

The current UI follows the assessment wireframes and supplied corrections: one Notices heading, cyan `#0891B2` actions, outlined wrapping filters, trailing New labels, and a custom navy/orange retry toast. The screenshot gallery reflects this redesign. The candidate will record the final video.

## Run

Use **Flutter 3.50.3 stable / Dart 3.14.3**, pinned in `.fvmrc` and GitHub Actions. Android is the primary assessment target; a web target is included for convenience. No API keys, account, or server are needed.

```bash
git clone https://github.com/irfanAbir1231/ten-test.git
cd ten-test
flutter --version
flutter pub get --enforce-lockfile
flutter run -d <device-id>
```

If you manage SDKs with FVM, run `fvm install` and prefix Flutter/Dart commands with `fvm`. An Android SDK, accepted Android SDK licenses, JDK 17+, and an emulator or USB-connected Android device are needed for Android. Committed generated files mean code generation is not required just to launch.

## Try it in a minute

1. Wait for the five-second initial skeleton. Seven of the 12 fictional notices start unread.
2. Open **Class rescheduled**. Its body expands, the New indicator disappears, and the count decreases immediately.
3. Tap the sliders icon beside the filters to open Preferences. In a debug build, enable **Fail next save once**; open another unread notice. Its unread state returns with a custom **RETRY** toast. Retry succeeds.
4. Tap **Mark all read** to mark every category read; switch to **Unread** to see **You're all caught up**.
5. Swipe a notice to toggle read/unread, then **UNDO**. Screen readers also expose a read/unread action on each card.
6. Use category chips, open an attachment, switch to বাংলা, and try dark mode in preferences.
7. Close and relaunch the app. Confirmed read/unread flags, language, and theme survive.

For a clean seed, use **Reset fictional notice data** in the debug preferences sheet. When the empty or load error screen hides the filter icon, long-press **Notices** in the debug build to reopen Preferences. All data is fictional. A failed save is never persisted.

## Implemented

- Single `/notices` screen with inline expansion and a fixed Notices and Mark all read app bar.
- All/Unread and category chips, global unread badge, pull to refresh.
- Five-second mock GET, skeleton-to-content fade, distinct empty/caught-up/category-empty states.
- Initial-load error with explicit Retry; refresh errors retain existing content.
- Optimistic single and batch read updates; granular rollback and Retry; duplicate-operation guards.
- Local confirmed state merged into the mock API before its first GET.
- All three requested bonuses: category filtering, swipe read/unread with Undo, and attachment chips.
- English/Bangla content and UI via `easy_localization`; bundled Inter and Noto Sans Bengali fonts with OFL licenses.
- Theme tokens, light/dark/system appearance, reduced-motion handling, screen-reader actions, and large-text layout checks.
- Debug-only fail-next-load, fail-next-save, empty-dataset, and offline controls. Release builds omit those controls.

## Architecture and behavior

```text
Screen/widgets -> generated Riverpod controller -> domain repository interface
                                                     |
composition root -> repository implementation -> Dio -> local mock adapter
                                                          |
                                                 serialized preferences store
```

Features use `data`, `domain`, and `presentation` folders. Screens do not import data implementations. `lib/app/providers.dart` is the composition root. Immutable models/state use Freezed; DTO serialization and providers are generated. `go_router` owns the single route.

The controller derives the visible list and count from one canonical list. The badge counts unread notices across **all** categories. The batch action likewise applies across all filters. An expanded notice remains visible in Unread until collapsed or filters change, so its full text does not disappear as soon as it becomes read.

Each save captures the affected flag, updates the UI synchronously, and locks the affected item. Failure restores only that flag; batch failure restores the batch's affected IDs. Batch and individual operations cannot overlap. Independent item commits are serialized at the storage boundary to avoid lost updates. Mutation revisions prevent an older refresh, Retry, or Undo from overwriting a newer action. Swipe retention lasts five seconds; an expanded item has separate retention.

Because the server is fictional and local, save success includes writing the confirmed flags map. A storage-write failure leaves mock memory unchanged and rolls the optimistic UI back. Only confirmed state persists; termination before acknowledgement may discard an in-flight optimistic change.

## Mock API and deterministic scenarios

| Call | Result |
| --- | --- |
| `GET /notices` | `{ server_time, notices: [...] }` |
| `GET /notices?filter=unread` | Same shape; unread only |
| `POST /notices/{id}/read` | `{ id, is_read: true }` |
| `POST /notices/read-all` | `{ updated: count }` |
| `POST /notices/{id}/unread` | Mock-only bonus extension: `{ id, is_read: false }` |

The Dio adapter serves `assets/data/notices.json` locally. No request reaches `notice101.invalid`. Normal filter changes operate on the already-loaded list rather than issuing unnecessary requests. The adapter still implements and tests the required unread query.

GET always takes **five seconds**. Saves take approximately **500 ms**. This resolves conflicting delay instructions in favor of the explicit must-have/loading acceptance requirement. Twelve bilingual records ship; seven extend the brief's five examples. Time-only seed values display localized time of day without inventing dates.

Debug controls consume failures once, with no randomness. Empty mode applies to the next GET; refresh after changing a load-failure or offline switch. The device connectivity gate rejects requests when there is no network interface. To verify manually, enable airplane mode **and disable Wi-Fi**, refresh, restore connectivity, and Retry. Interface presence does not guarantee internet reachability; a local mock cannot detect every captive portal/router outage without a real reachability service. No such service is used.

For the brief's comment-out empty test, temporarily remove/comment the `notices` payload entry in the mock response (leaving the surrounding JSON shape valid), reload, and restore the response before submission. A missing collection is treated as empty; malformed JSON remains an error.

## Verification

```bash
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test integration_test test_driver tool
dart run tool/check_project.dart
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test/app_test.dart -d <device-id>
flutter build apk --debug
```

Generate the real-device state gallery with:

```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart --dart-define=SCREENSHOTS=true -d <device-id>
```

The gallery run resets fictional read flags and appearance before it starts. See [verification results](docs/verification.md) for what was actually executed and any gaps. The GitHub workflow enforces generated-file consistency, formatting, localization parity, presentation imports, analysis, tests, Android integration, and APK build. Its actions are pinned to full commit SHAs and use read-only repository permissions.

The existing recording documents the initial design; it has not been regenerated for the redesign, as requested. Optional recording tooling remains available for a dedicated emulator:

```bash
python -m pip install imageio-ffmpeg
python tool/record_demo.py --serial emulator-5554 --flutter <path-to-pinned-flutter>
```

This runs real widget interactions through `integration_test/demo_test.dart`. The harness activates the same fail-once save control used by the debug UI. It resets only this app's fictional preferences. The screenshot gallery was captured on the connected RMX3750 phone; the recording uses an isolated Android emulator.

## Decisions, cuts, and more time

The [implementation plan](IMPLEMENTATION_PLAN.md) captures the assessment mapping and intended acceptance evidence. Native animation widgets keep motion and skeletons simple. An ordinary repository and a small mock adapter provide testable boundaries without forwarding-only use-case classes. Flutter 3.50 uses `material_ui`; its matching global localization delegates are installed alongside `easy_localization` delegates for Bangla Material controls.

No authentication, real backend, push notifications, analytics, search, or background sync was added. Those features would expand a one-screen exercise substantially. Given more time: verify iOS on macOS, perform broader assistive-technology checks, and add stronger persistence migrations for a growing product. The included release signing configuration is the Flutter template's debug signing setup, suitable for assessment distribution, not store publication.

## AI usage

AI assisted assessment interpretation, implementation, tests, and documentation. Actual user prompts are recorded chronologically, one by one, in [the AI prompt log](docs/ai-prompts.md). Validation and remaining gaps are documented rather than inferred from generated code. No sub-agents were used. The candidate should be prepared to explain the submitted files, save/rollback boundaries, dependency choices, and tradeoffs.

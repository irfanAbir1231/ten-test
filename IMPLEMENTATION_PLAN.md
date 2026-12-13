# Notice 101 implementation plan

Prepared against all four pages and embedded wireframes of `Assessment Brief.pdf` on 13 December 2026. This is a plan, not a claim that the application or its verification is complete.

## 1. Submission objective

Build a calm, single-screen Flutter notice board that is easy to evaluate in under a minute. Prioritize instant read feedback, trustworthy rollback, persistence, English/Bangla quality, and reproducible evidence. Deliver every mandatory requirement and all three requested bonuses. Additional polish must improve this experience rather than expand the product into unrelated features.

Selection cannot be guaranteed. The strongest submission is correct, clear, reproducible, and something the candidate can explain file by file.

## 2. Decisions that resolve the brief

| Ambiguity | Implementation decision | How to demonstrate it |
| --- | --- | --- |
| Fetch delay is specified as both 5 seconds and about half a second | Every mock GET uses **5 seconds**. Saves use approximately 500 ms. The explicit loading-state verification and must-have wording take priority. | Initial skeleton remains visible for the full five-second fetch; document this choice. |
| Requires 12 notices but supplies five | Preserve supplied IDs and meaning; add seven fictional bilingual notices across classes, exams, and general. Correct obvious duplicated Bangla glyphs after visual review. | Fixture validation checks exactly 12 unique IDs and both languages on every record. |
| Local mock must fail when internet is turned off | Inject a connectivity abstraction into the mock transport; reject loads and saves when there is no network interface. Use `connectivity_plus` as the device signal, and airplane mode with Wi-Fi disabled for the demonstration. No real API or reachability endpoint. | A real device/emulator offline test plus deterministic injected offline tests. An interface signal cannot prove internet reachability; document this limitation. |
| Empty-state instruction says to comment out the response | A null/missing response maps to an empty notices collection in this mock-only contract. Supply an `empty dataset` debug option too. | Verify both a temporarily commented-out mock payload and debug empty mode. Restore the normal payload before submission. |
| Wireframe shows relative dates, supplied timestamps contain only times | Display localized time of day from the supplied `HH:mm:ss` values. Do not invent dates or label notices as yesterday. | English/Bangla time checks; inject a clock for `server_time`. |
| Only read endpoints exist, but bonus needs unread and undo | Preserve all specified endpoints; add a documented mock-only `POST /notices/{id}/unread` extension. Undo calls the same command pipeline with the prior value. | Contract tests and README endpoint table. |
| Opening an item removes it from Unread, hiding the text | Retain the currently expanded item in the Unread view until it closes or filters change. Its read styling and global count update immediately. | Open the last unread notice: body remains visible, badge is zero; collapse to see the caught-up state. |

## 3. Requirement-to-evidence checklist

Each row becomes a checked item in `docs/requirements.md` only after the referenced proof exists.

| Brief requirement | Planned implementation | Acceptance evidence |
| --- | --- | --- |
| Latest stable Flutter, Dart 3 | Select current stable at implementation start; pin exact Flutter SDK in `.fvmrc` and CI; use its bundled Dart 3 SDK | README versions, `flutter --version`, successful clean build |
| Riverpod with annotation/codegen, go_router, dio, freezed | Generated async controller/providers, `/notices` route, Dio mock transport, immutable Freezed data/state | Imports, generated files, reproducible code generation |
| Feature folders; screens never import data | Feature data/domain/presentation structure and explicit composition root | Import-boundary script in CI |
| Repository and local JSON mock API | Repository maps Dio DTOs to domain notices; bundled fixture of 12 items | API/repository tests |
| Loading skeletons for five seconds | Initial/retry fetch renders geometry-matched skeleton cards | Virtual-time widget test at 4.9 and 5.0 seconds; on-device recording |
| Empty dataset | Dedicated localized illustration/icon, heading, explanation, refresh | Screenshot and widget test |
| Load error, Retry, offline recovery | Friendly full state on first-load failure; Retry reissues GET | Offline/reconnect device walkthrough and test |
| All/Unread chips, badge, refresh | Canonical full dataset, derived filters and global unread badge; always-scrollable refresh | Widget tests including short/empty lists |
| Expand in place and mark read instantly | One expanded card; optimistic command on opening an unread item | Before/after request-completion assertions |
| Mark all read and rollback | Batch snapshot, instant global update, atomic mock save | Success and failure tests plus screenshot |
| Protect against double taps | Per-ID pending guard, batch guard, idempotent mock commands | Rapid tap and overlapping-operation tests |
| State survives restart | Persist confirmed read flags and hydrate mock memory before first GET | Terminate/relaunch integration test |
| English and Bangla, no hard-coded user text | `easy_localization`, bilingual content, translated chrome and semantics | Translation parity check, screenshots in both languages |
| Theme colors and spacing, light/dark | Semantic color scheme plus spacing/theme extensions | Both themes and contrast review |
| No random failures, next-load/next-save switches | Consumable one-shot fault controls | First request fails, subsequent request succeeds tests |
| Category chips (bonus) | Category AND All/Unread filtering; distinguish category-empty from caught-up | Combined-filter widget test |
| Swipe read/unread with undo (bonus) | Revealed action backgrounds; card remains in list; inverse operation via Undo | Swipe, Undo, failure and restart tests |
| Attachment chip (bonus) | Optional safe HTTPS attachment field, link chip, external launcher | Fixture with links; valid/invalid/unlaunchable link tests |
| At least three meaningful commits | Actual incremental commits grouped by working milestones | `git log --oneline` |
| Clean analyzer and formatting | Required CI commands, no ignored failures | Green CI linked in README |
| README run/decisions/cuts/more time | Reviewer-first setup and tradeoffs documentation | Fresh-clone rehearsal |
| AI prompts logged one by one | README disclosure links to chronological `docs/ai-prompts.md` | Prompt log review against actual work |
| Screenshots and 30-second recording | Same phone and resolution; state gallery plus scripted demo | `docs/screenshots/` and `docs/demo/notice-101-walkthrough.mp4` |

## 4. UX specification

### Screen composition

Stay close to the supplied wireframes: compact top bar with Notices title, unread count, and Mark all read; All/Unread chips; category chips; a vertically scrolling set of cards. Put language and appearance controls in a small menu/sheet on this same route. No detail route, onboarding, authentication, or dashboard.

Use `#0891B2` as the brand seed, `#E6F6FA` for a light supporting surface, `#0F2530` for strong light-theme text, and `#E5484D` as an error reference. Derive semantic light/dark colors and verify actual contrast; do not assume white small text on the seed color passes. Use theme tokens for spacing, radius, typography, elevations, and durations. Suggested spacing scale: 4/8/12/16/24/32 logical pixels.

- Unread cards have a visible localized `New` label, a leading indicator, stronger title weight, and clear border treatment. Read cards use quieter surfaces while preserving readable contrast.
- Collapsed cards contain a category icon, bilingual title in the selected locale, category and localized time, optional attachment indicator, and expansion affordance. Long titles wrap rather than clipping important content.
- Expanded cards reveal full body and attachment action in place. Keep the whole title/header as the expansion target; attachment and action taps do not accidentally toggle the card.
- Animate size and styling over roughly 180-220 ms; preserve scroll position and stable keys. Respect reduced motion. Do not add artificial delay to optimistic feedback.
- Keep only one card expanded. Opening another collapses the first; closing a card never marks it unread. Back closes expansion before leaving the screen when appropriate.
- Global badge counts all unread notices, including those outside the selected category. A localized result label explains the selected category so count behavior is understandable.
- Mark all read means **all notices across all filters**; disable it at zero unread and while a save is pending. Its semantics/tooltip make this scope explicit.
- Preserve category/read filters and expanded state during refresh when the item still exists. Preserve language/theme across restart; expansion does not need persistence.

### State and feedback behavior

| Situation | User experience |
| --- | --- |
| Initial load / Retry after initial failure | Stable header and filters with five-second list skeletons; no premature empty-state flash |
| Refresh with existing content | Keep existing content and scroll position, show pull-to-refresh indicator; await the same five-second GET |
| Refresh failure | Retain existing notices; localized snackbar with Retry; no replacement full-screen error |
| Empty dataset | `No notices yet`, helpful supporting text, refresh affordance |
| Unread empty, all categories | Exact English heading `You're all caught up`, translated Bangla equivalent, option to return to All |
| Category has no matches | Category-specific empty message and Clear filters; avoid claiming globally caught up |
| Single save failure | Restore original read flag/count, retain expanded body, announce `Couldn't mark as read` with Retry |
| Batch save failure | Restore only the batch's affected flags, correct badge, friendly Retry |
| Retry | Retry the failed command once explicitly; never replay unrelated actions |
| Offline | Friendly connection wording; stable read content if already loaded; no raw Dio exceptions |
| Swipe | Clear read/unread label and icon on action background, immediate change, snackbar Undo |
| Unlaunchable attachment | Localized feedback with a sensible dismiss action; never crash |

### Accessibility and language

Use minimum 48 logical-pixel interaction targets, screen-reader labels for expanded/read/category/count states, correct focus order, and polite announcements on rollback. Do not announce every animation frame. Offer an accessible menu/button alternative to swiping. Verify large text at 200%, narrow phone width, TalkBack, light/dark contrast, and long Bangla text. Bundle a licensed Bangla-capable font and its license so rendering does not depend on a font download. Translate snackbars, semantic labels, settings, debug labels, tooltips, and empty states as well as buttons. Dataset text comes from localized fields; no visible Dart string literals for UI copy.

## 5. Architecture and dependencies

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    providers.dart                 # composition root imports data implementations
    theme/                         # semantic colors, spacing, typography
  core/
    connectivity/                  # interface + device implementation
    errors/                        # typed failures; UI maps to translation keys
  features/
    notices/
      domain/
        notice.dart
        notice_repository.dart
        notice_failure.dart
      data/
        dto/notice_dto.dart
        mock/notice_mock_adapter.dart
        local/read_state_store.dart
        notice_repository_impl.dart
      presentation/
        controllers/notices_controller.dart
        controllers/notices_state.dart
        pages/notices_page.dart
        widgets/                   # cards, chips, skeletons, empty/error views
    preferences/
      domain/
      data/
      presentation/
    debug_tools/                   # enabled only in debug builds
      domain/
      data/
      presentation/
assets/
  data/notices.json
  translations/en.json
  translations/bn.json
  fonts/
test/                              # mirrors meaningful source boundaries
integration_test/
docs/
  requirements.md
  decisions.md
  ai-prompts.md
  verification.md
  screenshots/
  demo/
.github/
  workflows/ci.yml
  pull_request_template.md
  ISSUE_TEMPLATE/
```

Dependencies mandated by the brief: `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed_annotation`, `easy_localization`. Development: `riverpod_generator`, `freezed`, `json_serializable`, `build_runner`, and suitable lints/tests. Supporting packages: `shared_preferences` using an async API for a versioned serialized map, `connectivity_plus`, and `url_launcher`. Use Flutter's native animation widgets for skeletons and expansion unless a package earns its complexity.

Select mutually compatible current package versions with the chosen stable SDK; commit `pubspec.lock`. Do not put arbitrary `latest` versions in CI. Domain types/interfaces have no Dio, plugin, or widget imports. DTOs and serialization belong in data. Screens import domain and presentation; implementation wiring stays in `app/providers.dart`. Avoid extra use-case classes that merely forward a single repository call.

Repository interface: load notices (support optional unread query for the contract), set one read flag, and mark all read. UI filtering uses the full canonical dataset so counters remain correct. The mock transport implements both GET variants even though normal chip switching needs no fetch. Mock responses are shaped exactly as specified, including `server_time` and `updated`.

## 6. Data consistency: implementation contract

### Ownership

- Bundled JSON provides seed content and initial flags only.
- Confirmed read flags hydrate the mock API from local storage before the first GET. Merge by ID; unknown stored IDs are ignored. New seed IDs retain their defaults.
- Mock API memory is the session's confirmed server state. Persist a versioned complete flags map, including `false` values for the unread bonus.
- Riverpod owns displayed notices, optimistic changes, pending IDs, expansion, refresh status, and failure/undo events. Derive counts and visible lists; do not maintain separate mutable counters.
- Reads and writes to storage are serialized. Catch malformed data and storage failures explicitly. A damaged store falls back to seed with a friendly recovery notice; do not crash or silently claim old data was retained.

### Single mark-read transaction

1. Expand the card immediately. If already read or pending, do not issue another save.
2. Capture only the affected ID's previous value and an operation token. Apply the optimistic value synchronously and update the derived badge.
3. Execute the mock request. The one-shot save failure is consumed by exactly this request; an injected failure changes neither confirmed memory nor storage.
4. On success, persist the next flags map before committing mock memory and returning success. Since this server is local, define the mock save as atomic: storage failure fails the save and leaves confirmed memory unchanged.
5. On failure, restore that operation's prior value, clear its pending state, leave the body expanded, and emit a localized retry event. Do not replace the whole list with a stale snapshot.
6. Retry re-enters the same command with a fresh token and checks that the action is still relevant. A stale snackbar must not undo a newer user action.

### Batch, refresh, and concurrency

- Allow saves on different IDs, but serialize repository commits to prevent one persisted map overwriting another. Same-ID saves are locked until completion.
- Disable batch action while any item save is pending. During a batch, lock read mutations; expansion, reading, and filter changes still work.
- Batch captures affected IDs, applies optimistic read values at once, and uses one atomic save. Failure restores only those IDs. No partial batch success in this mock.
- Give refresh requests generation IDs; only the latest applicable result can replace the dataset. Merge pending optimistic values over returned confirmed flags. If a confirmed mutation happened after a GET started, discard/reissue that stale GET or merge using a mutation revision. Test both paths explicitly.
- Repeated pulls join the existing refresh. Do not start parallel five-second requests for the same data.
- Cancel/disregard completed requests after disposal; do not update disposed providers or use invalid widget contexts.
- Do not silently auto-retry initialization: configure notice loading to require the visible Retry action. Current Riverpod supports automatic retries that could otherwise consume a fail-once switch and hide the error state.
- Persist confirmed state only. Killing the app during an unacknowledged save may discard the optimistic value; reopening shows confirmed state. Document and test this boundary.

### Swipe and Undo

Implement read/unread using the same command pipeline and pending guards. Use a swipe action that reveals the action rather than permanently dismissing the card. Retain the affected item in the filtered view while the action/undo opportunity is active. The default Undo window is five seconds and pauses as appropriate for accessible interaction. Capture previous value and operation revision; Undo is valid only while that revision is current. If save is pending, record the inverse intent and run it after success; if the original save fails, rollback already restores the prior value. Undo failure rolls back the inverse operation with Retry. Only the latest gesture needs an Undo snackbar; do not build an unbounded action history.

## 7. Reproducible debug scenarios

Provide a small debug-only sheet, accessible from the overflow menu, with:

1. Fail next load once.
2. Fail next save once (works for single, batch, and unread saves).
3. Return empty dataset; toggling it prompts/executes a fresh load.
4. Simulate offline for repeatable tests, separate from actual device connectivity.
5. Reset fictional data and confirmed read flags, guarded by an explicit reset action.

Keep normal load delay fixed at five seconds. Display active scenario flags and clear them predictably; no random failures. Debug controls are absent from release builds. Document a debug build/demo setup so reviewers can reproduce rollback without editing application logic. Release screenshots show normal UI; clearly identify debug controls when used in the demo.

## 8. Implementation sequence and Git milestones

Estimate: about 28-38 focused hours plus an explicit buffer for SDK/emulator setup. This is a planning estimate, not a deadline commitment. Finish mandatory acceptance gates before the bonus milestone.

| Milestone | Work | Exit criterion | Suggested meaningful commit |
| --- | --- | --- | --- |
| 0: Environment and evidence baseline, 1-2 h | Confirm stable SDK and Android toolchain; initialize Git on `main`; add `.gitignore`, plan, requirements, chronological prompt log | Target emulator runs minimal app; version selection recorded | `chore: bootstrap Flutter app and delivery checklist` |
| 1: Foundation, 3-4 h | Dependencies/codegen, `/notices`, DI, theme tokens, EN/BN keys, fonts, settings | Route works in both locales/themes; boundaries established | `feat: add localized themed application shell` |
| 2: Data, 4-5 h | 12-item fixture, Dio adapter/endpoints, delay, storage hydration, connectivity, deterministic faults | Contract, persistence, and fail-once tests pass | `feat: implement persistent mock notice repository` |
| 3: Core UI, 4-5 h | Skeleton/list/empty/error, chips, count, pull refresh, inline expansion | All initial states visually verified; text stays readable in Unread | `feat: build notice board and complete loading states` |
| 4: Transactions, 5-7 h | Optimistic single/batch, granular rollback/retry, concurrency guards | Failure and race tests pass; restart confirmed | `feat: add optimistic read actions with safe rollback` |
| 5: Required bonuses, 4-5 h | Category filters, swipe read/unread, Undo, attachment chips | Bonus edge cases pass without weakening core | `feat: add category filters swipe undo and attachments` |
| 6: Submission quality, 7-10 h | Accessibility, real-device/offline checks, CI, screenshots, 30-second demo, reviewer README | Fresh-clone checks green and evidence complete | `docs: add verified submission guide and demo evidence` |

Do not compress unfinished work into fabricated historical commits. Commit actual working increments; keep fixes in descriptive commits. Each milestone ends with a runnable application or clearly documented foundation.

## 9. Verification strategy

### Meaningful automated tests

- Fixture: 12 unique IDs, valid categories, bilingual nonempty fields, valid times and optional URLs; no real credentials or personal information.
- Mock contracts: both GET paths, 5-second delayed response, exact save shapes, next GET reflects a successful save, fail-once consumption, reset behavior.
- Persistence: successful read and unread survive a new repository/mock instance; failed save does not persist; corrupted JSON and failed writes are handled.
- Controller: instant read/count updates before save completion; failed single/batch restoration; no duplicate requests from rapid taps; independent item saves; batch exclusion; stale refresh cannot overwrite newer state; stale Retry/Undo is ignored.
- Widget: skeleton still present before five seconds; empty and error states; Retry recovery; filter intersection and correct global badge; expanded item retention; attachment interaction; theme/locale changes; long Bangla and large text layout.
- Integration: open and read -> terminate/relaunch -> remains read; fail-save rollback -> Retry -> persisted success; airplane mode -> error -> reconnect -> Retry; swipe/Undo across save completion.

Use fake clocks/delays for unit/widget tests rather than waiting five real seconds in every test. Device evidence must still show the actual five-second delay. Use targeted visual/golden tests only for stable, high-value states; do not create tests that merely mirror private implementation details.

### Manual acceptance matrix

Use one named Android phone/emulator with a fixed resolution for the entire evidence gallery. Exercise initial skeleton, All, Unread, expanded, single rollback, batch rollback, generic empty, caught up, category-empty, initial error, refresh failure, settings, attachment, swipe/Undo, Bangla, and dark mode. Record device/OS, SDK/build version, test date, and observed result in `docs/verification.md`. Separate verified facts from remaining limitations. Do not claim iOS testing unless it was actually performed; this Windows workspace needs a macOS runner/device for iOS build verification.

## 10. GitHub delivery practices

- Initialize the actual repo locally; use `main` plus short-lived feature branches and small, reviewable PRs if working through GitHub. Do not create fake reviewers or claim approvals that did not happen.
- Keep issue/task checklists tied to the requirement matrix. PR descriptions explain the behavior, key tradeoff, and validation with screenshots when visual behavior changes.
- Require CI status before merging where repository settings permit. Prefer squash merges for noisy feature branches while preserving at least three meaningful final commits across milestones.
- Commit `pubspec.lock`, `.fvmrc`, generated Freezed/JSON/Riverpod files, translations, font licenses, tests, and useful docs. Ignore build outputs, `.dart_tool`, local SDK paths, IDE state, signing files, and secrets.
- CI runs on PRs and pushes to `main`: resolve locked dependencies, regenerate code, fail on generation diff, verify formatting, analyze, run unit/widget tests, check architectural imports and translation parity, and build an Android debug APK. Run integration tests on an Android emulator in a dedicated job with practical timeout and concurrency cancellation.
- Use `permissions: contents: read`; pin third-party Actions to verified full commit SHAs, annotate their versions, and use Dependabot for action updates. Do not expose secrets to fork PRs or use `pull_request_target` to execute contributor code.
- Upload CI test results/coverage and a debug APK with clear artifact retention. Coverage is diagnostic; prioritize transaction/state coverage over a vanity percentage.
- Include a PR template and concise bug-report template. Add a repository license only after choosing a suitable license and confirming the assessment's sharing rules. Keep the assessment PDF out of a public repo unless sharing it is allowed.
- Before creating a public repository, check the invitation for confidentiality/publication instructions. Deliver locally until visibility is known; publishing is a separate action from this planning task.

Planned local/CI commands (using the pinned SDK, for example via `fvm flutter`/`fvm dart`):

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
git diff --exit-code -- lib
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test -d <device-id>
flutter build apk --debug
```

Create the referenced directories/scripts before using these commands. Integration tests need a device; keep them out of a device-free job. A release APK can be added as a convenience after a verified release build, with its signing/testing limitations documented.

## 11. README, AI disclosure, and evidence package

README order:

1. One-sentence app purpose, actual CI badge, screenshot, quick demo link, and optional verified APK link.
2. Exact SDK/prerequisites, clone/install/codegen/run commands, tested device, and platform limitations.
3. Quick evaluator path: load for five seconds, open unread, simulate failure, Retry, Mark all read, restart.
4. Requirement checklist linked to code/tests/evidence, including all three bonuses.
5. Architecture, data ownership, transaction/rollback rules, endpoint table and unread extension.
6. Debug controls, offline verification, reset instructions, theme/language controls.
7. Decisions resolving delay, seed count, timestamps, and expanded Unread behavior.
8. Test commands/results, known limitations, deliberately omitted features, and what more time would improve.
9. AI usage disclosure with link to `docs/ai-prompts.md`.

Log every actual AI prompt chronologically, one entry at a time, beginning with the user's original request and any subsequent implementation prompts. Record date, tool/model if known, exact prompt text, affected work, and how suggestions were checked. Include agent/subtask prompts if agents are used. Never invent prompts or claim model-generated code was independently authored. Redact sensitive values transparently if any appear. The candidate should rehearse explaining every submitted file and dependency, the rollback algorithm, filters/counts, and why the mock offline gate exists.

Screenshot names should be self-explanatory, for example `01-loading.png`, `02-all.png`, `03-expanded.png`, `04-save-rollback.png`, `05-empty.png`, `06-caught-up.png`, `07-load-error.png`, `08-batch-rollback.png`, `09-bangla.png`, `10-dark.png`, plus the remaining UI states/settings/bonus evidence. Capture actual running UI on the same phone, not fabricated renders. Record screenshots for every distinct screen/sheet added.

Thirty-second recording storyboard, with fictional data reset beforehand:

| Time | Demonstration |
| --- | --- |
| 0-5 s | Cold load showing the full skeleton delay |
| 5-10 s | Open unread item; inline body and badge update; switch to Unread |
| 10-17 s | Set fail-next-save in debug controls, open a different unread item, show rollback and Retry |
| 17-22 s | Retry success; demonstrate Mark all read and caught-up view |
| 22-26 s | Return to All, swipe an item and Undo |
| 26-30 s | Show Bangla and dark mode |

Rehearse the recording so gestures and snackbars are legible; if timing is tight, move optional gesture/settings proof into screenshots and keep the required flow clear. Restart persistence and offline recovery have separate documented verification because they need more time than the 30-second demo.

## 12. Scope and submission gate

Included: every must-have, all three assessment bonuses, accessible interaction alternatives, deterministic demo controls, practical tests, and reproducible CI/evidence.

Deliberately omit authentication, real backend integration, notifications, search, analytics, rich-text editing, custom navigation, and background sync. They dilute the one-screen assessment and add failure surface. With more time: verify iOS on macOS, expand assistive-technology testing, and strengthen storage/migration handling if the product grows.

Submit only when all requirement rows have actual evidence, analyzer/format/build/tests are clean, 12 bilingual notices ship, the release has no debug controls, rollback and restart are verified, all requested media exists, and a fresh-clone reviewer can follow the README without guessing. Resolve or clearly disclose any remaining gap; never replace missing evidence with a checked box.

## 13. Current workspace observations and references

At planning time the workspace contained only the assessment PDF, with no Git repository or app code. `flutter --version` confirmed Flutter 3.35.3 stable with Dart 3.9.2 and reported that a newer Flutter version is available. Bootstrap therefore needs a project-isolated current stable SDK, pinned consistently for local work and CI. Do not upgrade the shared SDK in place without checking its other consumers.

Official references consulted for choices that can change:

- Flutter SDK selection and stable channel: https://docs.flutter.dev/install/archive
- Riverpod automatic retry behavior and configuration: https://riverpod.dev/docs/concepts2/retry
- GitHub Actions token permissions and immutable action pinning: https://docs.github.com/en/actions/reference/security/secure-use

These references guide implementation; no dependency version or unrun validation is represented as verified here.

# Assessment requirement evidence

Read alongside [verification.md](verification.md). The application source is the implementation; checked behavior is backed by tests and device evidence, not by this list alone.

| Requirement | Implementation / evidence |
| --- | --- |
| Flutter stable, Dart 3, mandated packages | `.fvmrc`, `pubspec.yaml`, `pubspec.lock` |
| Repository, mock API, five-second GET | `lib/features/notices/data/notice_mock_adapter.dart`, `notice_repository_impl.dart`; repository/UI tests |
| Feature separation; no screen data imports | `features/notices`, `features/preferences`; `tool/check_project.dart` |
| All / Unread, badge, refresh | `notices_page.dart`, `notices_state.dart`; controller/UI tests |
| Inline expand and immediate read/count | `notice_card.dart`, `notices_controller.dart`; optimistic/retention tests |
| Single and batch rollback + Retry | Controller and atomic mock save; controller/repository tests |
| Duplicate tap protection | Per-ID pending set and batch exclusion; controller tests |
| Restart persistence | Async preferences store and API hydration; fresh-instance repository tests plus device verification |
| Loading / empty / error / Retry | `board_states.dart`; five-second and recovery widget tests |
| Friendly caught-up state | Distinct Unread empty state; UI test |
| Twelve bilingual records | `assets/data/notices.json`; fixture contract test |
| Deterministic fail-next-load/save | `DemoControls`, debug preferences sheet; fail-once test |
| English / Bangla, localized UI | `easy_localization`, EN/BN assets, localized content; translation parity and Bangla layout test |
| Theme colors/spacing, light/dark | `lib/app/theme.dart`; generated device gallery |
| Category filter bonus | Combined filters; controller test |
| Swipe / unread / Undo bonus | Dismissible + read/unread command and revision receipt; swipe widget test |
| Attachment chip bonus | Optional HTTPS fixture links, external launcher, friendly failure handling |
| Git history | Actual meaningful bootstrap, implementation, test/CI, and delivery commits |
| Analyzer / format | Required CI commands and verification record |
| README decisions / cuts / more time | Root README |
| AI prompts one by one | `docs/ai-prompts.md`, linked from README |
| All screen/state screenshots and 30-second recording | Final device gallery and demo, recorded in verification.md |

The private assessment PDF is intentionally excluded from Git. Five-second loads take priority over the conflicting half-second note. Missing sample records are supplemented with fictional notices, and time-only records are shown without invented dates.

# Device state gallery

Regenerated on 13 December 2026 after the screenshot-matching redesign. Tap the sliders icon beside the filter chips to open the preferences shown in the last image.

All images in this gallery are actual running Flutter UI captured on the same RMX3750 Android 15 phone at 1080 x 2400. Each capture waits for the relevant transition to settle; the initial skeleton intentionally remains animated.

| State | Screenshot |
| --- | --- |
| Five-second loading skeleton | [01-loading.png](01-loading.png) |
| All notices, New labels and global count | [02-all.png](02-all.png) |
| Expanded in place, optimistic read acknowledged | [03-expanded.png](03-expanded.png) |
| Unread filter with remaining unread notices | [03b-unread.png](03b-unread.png) |
| Failed single save: unread restored, body retained, Retry | [04-save-rollback.png](04-save-rollback.png) |
| Failed Mark all read: batch restored, Retry | [05-batch-rollback.png](05-batch-rollback.png) |
| Unread empty: You're all caught up | [06-caught-up.png](06-caught-up.png) |
| Entire dataset empty | [07-empty.png](07-empty.png) |
| Offline load error and Retry | [08-offline-error.png](08-offline-error.png) |
| Swipe action with Undo | [08b-swipe-undo.png](08b-swipe-undo.png) |
| Exams category with an expanded attachment | [08c-attachment-category.png](08c-attachment-category.png) |
| Bangla, light mode | [09-bangla.png](09-bangla.png) |
| Bangla, dark mode | [10-dark-bangla.png](10-dark-bangla.png) |
| English, dark mode | [11-dark.png](11-dark.png) |
| Appearance/language settings and debug controls | [12-preferences.png](12-preferences.png) |

The offline phone image uses the deterministic debug gate. Actual airplane-mode failure and reconnect/Retry were separately verified on the isolated emulator without changing the physical phone's network settings.

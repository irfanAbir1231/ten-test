import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_101/main.dart' as app;
import 'package:notice_101/app/providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/preferences/presentation/preferences_controller.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const screenshots = bool.fromEnvironment('SCREENSHOTS');
  testWidgets(
    'complete bilingual notice flow with deterministic rollback and persistence',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      await preferences.remove('notice101.flags.v1');
      await preferences.setString('appearance', 'light');
      await app.main();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (screenshots) {
        await binding.convertFlutterSurfaceToImage();
        await tester.pump();
        await binding.takeScreenshot('01-loading');
      }
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      final context = tester.element(find.byKey(const Key('settings')));
      final container = ProviderScope.containerOf(context);
      final controller = container.read(noticesControllerProvider.notifier);
      expect(container.read(noticesControllerProvider).notices, hasLength(12));
      if (screenshots) await binding.takeScreenshot('02-all');
      await tester.tap(find.byKey(const Key('card-n_001')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        container.read(noticesControllerProvider).unreadCount,
        lessThanOrEqualTo(6),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isTrue,
      );
      if (screenshots) await binding.takeScreenshot('03-expanded');

      // A new repository instance must hydrate the successful flag from disk.
      container.invalidate(noticeRepositoryProvider);
      await container
          .read(noticeRepositoryProvider)
          .load()
          .then((items) => expect(items.first.isRead, isTrue));

      await controller.setRead('n_001', false);
      container.read(demoControlsProvider).failNextSave = true;
      controller.toggleExpanded('n_001');
      controller.toggleExpanded('n_001');
      await tester.pump(const Duration(seconds: 1));
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isFalse,
      );
      expect(
        container.read(noticesControllerProvider).event?.message,
        'read_failed',
      );
      if (screenshots) await binding.takeScreenshot('04-save-rollback');
      await container.read(noticesControllerProvider).event!.retry!();
      await tester.pump(const Duration(seconds: 1));
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isTrue,
      );

      container.read(demoControlsProvider).failNextSave = true;
      await controller.markAllRead();
      await tester.pump();
      expect(
        container.read(noticesControllerProvider).unreadCount,
        greaterThan(0),
      );
      if (screenshots) await binding.takeScreenshot('05-batch-rollback');
      await controller.markAllRead();
      controller.filterUnread(true);
      await tester.pump();
      expect(find.text("You're all caught up"), findsOneWidget);
      if (screenshots) await binding.takeScreenshot('06-caught-up');
      controller.filterUnread(false);

      container.read(demoControlsProvider).empty = true;
      await controller.load();
      await tester.pump();
      expect(find.text('No notices yet'), findsOneWidget);
      if (screenshots) await binding.takeScreenshot('07-empty');
      container.read(demoControlsProvider).offline = true;
      await controller.load();
      await tester.pump();
      expect(find.byKey(const Key('load-error')), findsOneWidget);
      if (screenshots) await binding.takeScreenshot('08-offline-error');
      container.read(demoControlsProvider).offline = false;
      container.read(demoControlsProvider).empty = false;
      await controller.load();
      await tester.pump();
      expect(find.byKey(const Key('card-n_001')), findsOneWidget);

      await context.setLocale(const Locale('bn'));
      await tester.pump(const Duration(seconds: 1));
      if (screenshots) await binding.takeScreenshot('09-bangla');
      await container.read(appearanceProvider.notifier).select(ThemeMode.dark);
      await tester.pump(const Duration(seconds: 1));
      if (screenshots) await binding.takeScreenshot('10-dark-bangla');
      await context.setLocale(const Locale('en'));
      await tester.pump(const Duration(seconds: 1));
      if (screenshots) await binding.takeScreenshot('11-dark');
      await tester.tap(find.byKey(const Key('settings')));
      await tester.pump(const Duration(seconds: 1));
      if (screenshots) await binding.takeScreenshot('12-preferences');
      expect(tester.takeException(), isNull);
    },
  );
}

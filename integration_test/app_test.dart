import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_101/main.dart' as app;
import 'package:notice_101/app/providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const screenshots = bool.fromEnvironment('SCREENSHOTS');
  testWidgets(
    'complete bilingual notice flow with rollback persistence and bonuses',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      await preferences.remove('notice101.flags.v1');
      await preferences.setString('appearance', 'light');
      // Reset only this application's test preferences, never device settings.
      final legacy = await SharedPreferences.getInstance();
      await legacy.setString('locale', 'en');
      Future<void> capture(String name) async {
        await tester.pump();
        if (name != '01-loading') await tester.pumpAndSettle();
        await binding.takeScreenshot(name);
      }

      await app.main();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (screenshots) {
        await binding.convertFlutterSurfaceToImage();
        await tester.pump();
        await capture('01-loading');
      }
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(const Key('notices-app-bar')));
      final container = ProviderScope.containerOf(context);
      final controller = container.read(noticesControllerProvider.notifier);
      expect(container.read(noticesControllerProvider).notices, hasLength(12));
      if (screenshots) await capture('02-all');
      final appBar = find.byKey(const Key('notices-app-bar'));
      final barPosition = tester.getTopLeft(appBar);
      final scroll = find.byType(CustomScrollView);
      await tester.drag(scroll, const Offset(0, -330));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(appBar), barPosition);
      expect(find.byKey(const Key('mark-all')).hitTestable(), findsOneWidget);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.pixels, greaterThan(0));
      position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('card-n_001')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(container.read(noticesControllerProvider).unreadCount, 6);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isTrue,
      );
      if (screenshots) await capture('03-expanded');
      controller.filterUnread(true);
      await tester.pumpAndSettle();
      if (screenshots) await capture('03b-unread');
      controller.filterUnread(false);
      controller.toggleExpanded('n_001');
      await tester.pumpAndSettle();

      container.invalidate(noticeRepositoryProvider);
      final restored = await container.read(noticeRepositoryProvider).load();
      expect(restored.first.isRead, isTrue);
      await controller.setRead('n_001', false);
      container.read(demoControlsProvider).failNextSave = true;
      controller.toggleExpanded('n_001');
      controller.toggleExpanded('n_001');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isFalse,
      );
      expect(
        container.read(noticesControllerProvider).event?.message,
        'read_failed',
      );
      expect(find.text('RETRY'), findsOneWidget);
      if (screenshots) await capture('04-save-rollback');
      await tester.tap(find.text('RETRY'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isTrue,
      );

      container.read(demoControlsProvider).failNextSave = true;
      await controller.markAllRead();
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).unreadCount,
        greaterThan(0),
      );
      if (screenshots) await capture('05-batch-rollback');
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await controller.markAllRead();
      controller.filterUnread(true);
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up"), findsOneWidget);
      if (screenshots) await capture('06-caught-up');
      controller.filterUnread(false);
      container.read(demoControlsProvider).empty = true;
      await controller.load();
      await tester.pumpAndSettle();
      expect(find.text('No notices yet'), findsOneWidget);
      expect(find.byKey(const Key('settings')), findsNothing);
      if (screenshots) await capture('07-empty');
      container.read(demoControlsProvider).offline = true;
      await controller.load();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('load-error')), findsOneWidget);
      expect(find.byKey(const Key('settings')), findsNothing);
      if (screenshots) await capture('08-offline-error');
      await tester.longPress(find.text('Notices'));
      await tester.pumpAndSettle();
      expect(find.text('Preferences'), findsOneWidget);
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      container.read(demoControlsProvider).offline = false;
      container.read(demoControlsProvider).empty = false;
      await tester.tap(find.text('Retry'));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('card-n_001')), findsOneWidget);

      await tester.drag(
        find.byKey(const Key('card-n_001')),
        const Offset(-280, 0),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isFalse,
      );
      if (screenshots) await capture('08b-swipe-undo');
      await tester.tap(find.text('UNDO'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        container.read(noticesControllerProvider).notices.first.isRead,
        isTrue,
      );
      controller.filterCategory('exams');
      controller.toggleExpanded('n_006');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Open attachment'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      if (screenshots) await capture('08c-attachment-category');
      controller.filterCategory('all');
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      Future<void> openPreferences() async {
        await tester.tap(find.byKey(const Key('settings')));
        await tester.pumpAndSettle();
      }

      Future<void> closePreferences() async {
        Navigator.of(context).pop();
        await tester.pumpAndSettle();
      }

      final firstCard = find.byKey(const Key('card-n_001'));
      final exams = find.byKey(const Key('category-exams'));
      final englishCard = tester.getRect(firstCard);
      final englishExams = tester.getRect(exams);
      expect(
        tester.getRect(find.text('Mark all read')).right,
        closeTo(englishCard.right, .5),
      );
      await openPreferences();
      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();
      expect(find.text('পছন্দসমূহ'), findsOneWidget);
      await closePreferences();
      expect(find.text('নোটিশ'), findsOneWidget);
      final banglaCard = tester.getRect(firstCard);
      expect(banglaCard.top, closeTo(englishCard.top, .5));
      expect(banglaCard.height, closeTo(englishCard.height, .5));
      expect(tester.getRect(exams), englishExams);
      expect(
        tester.getRect(find.text('সব পঠিত করুন')).right,
        closeTo(banglaCard.right, .5),
      );
      if (screenshots) await capture('09-bangla');
      await openPreferences();
      await tester.tap(find.text('গাঢ়'));
      await tester.pumpAndSettle();
      expect(Theme.of(context).brightness, Brightness.dark);
      await closePreferences();
      if (screenshots) await capture('10-dark-bangla');
      await openPreferences();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await closePreferences();
      expect(find.text('Notices'), findsOneWidget);
      if (screenshots) await capture('11-dark');
      await openPreferences();
      if (screenshots) await capture('12-preferences');
      expect(tester.takeException(), isNull);
    },
  );
}

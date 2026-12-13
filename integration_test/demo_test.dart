import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_101/app/providers.dart';
import 'package:notice_101/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('30-second real application demonstration', (tester) async {
    final preferences = SharedPreferencesAsync();
    await preferences.remove('notice101.flags.v1');
    await preferences.setString('appearance', 'light');
    await (await SharedPreferences.getInstance()).setString('locale', 'en');
    Future<void> frames(int milliseconds) async {
      for (var elapsed = 0; elapsed < milliseconds; elapsed += 100) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await app.main();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    debugPrint('NOTICE101_DEMO_READY');
    final started = DateTime.now();
    await frames(6000);
    await frames(400);
    final context = tester.element(find.byKey(const Key('notices-app-bar')));
    final container = ProviderScope.containerOf(context);
    await tester.tap(find.byKey(const Key('card-n_001')));
    await frames(1000);
    await frames(400);
    container.read(demoControlsProvider).failNextSave = true;
    await tester.tap(find.text('Unread'));
    await frames(400);
    await tester.tap(find.byKey(const Key('card-n_003')));
    await frames(1000);
    await frames(400);
    expect(find.text('RETRY'), findsOneWidget);
    await tester.tap(find.text('RETRY'));
    await frames(1000);
    await frames(400);
    await tester.tap(find.text('All'));
    await tester.tap(find.byKey(const Key('mark-all')));
    await frames(1000);
    await frames(400);
    await tester.tap(find.text('Unread'));
    await frames(400);
    expect(find.text("You're all caught up"), findsOneWidget);
    await frames(1000);
    await tester.tap(find.text('All'));
    await frames(400);
    await tester.drag(
      find.byKey(const Key('card-n_001')),
      const Offset(-280, 0),
    );
    await frames(1000);
    await frames(400);
    await tester.tap(find.text('UNDO'));
    await frames(1000);
    await frames(400);

    await tester.tap(find.byKey(const Key('settings')));
    await frames(600);
    await tester.tap(find.text('বাংলা'));
    await frames(700);
    await tester.tap(find.text('গাঢ়'));
    await frames(700);
    expect(Theme.of(context).brightness, Brightness.dark);
    Navigator.of(context).pop();
    await frames(600);
    expect(find.text('নোটিশ'), findsOneWidget);

    final remaining =
        const Duration(seconds: 32) - DateTime.now().difference(started);
    if (remaining > Duration.zero) await frames(remaining.inMilliseconds);
    expect(tester.takeException(), isNull);
  });
}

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
    void step(String name) => debugPrint('NOTICE101_DEMO_STEP $name');
    await frames(6000);
    await frames(400);
    final context = tester.element(find.byKey(const Key('notices-app-bar')));
    final container = ProviderScope.containerOf(context);
    step('OPEN');
    await tester.tap(find.byKey(const Key('card-n_001')));
    await frames(2400);
    expect(
      find.text('Tomorrow’s Math class moves from 4 PM to 5 PM.'),
      findsOneWidget,
    );
    step('FAIL');
    container.read(demoControlsProvider).failNextSave = true;
    await tester.tap(find.text('Unread'));
    await frames(400);
    await tester.tap(find.byKey(const Key('card-n_003')));
    await frames(2600);
    expect(find.text('RETRY'), findsOneWidget);
    step('RETRY');
    await tester.tap(find.text('RETRY'));
    await frames(2100);
    expect(find.text('RETRY'), findsNothing);
    step('ALL');
    await tester.tap(find.text('All'));
    await frames(400);
    await tester.tap(find.byKey(const Key('mark-all')));
    await frames(1000);
    await frames(400);
    await tester.tap(find.text('Unread'));
    await frames(400);
    expect(find.text("You're all caught up"), findsOneWidget);
    await frames(1900);
    step('SWIPE');
    await tester.tap(find.text('All'));
    await frames(400);
    final card = find.byKey(const Key('card-n_001'));
    final gesture = await tester.startGesture(tester.getCenter(card));
    for (var i = 0; i < 7; i++) {
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 80));
    }
    await gesture.up();
    await frames(1500);
    expect(find.text('UNDO'), findsOneWidget);
    step('UNDO');
    await tester.tap(find.text('UNDO'));
    await frames(1300);
    expect(find.text('UNDO'), findsNothing);

    step('BILINGUAL');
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
    step('END');

    final remaining =
        const Duration(seconds: 42) - DateTime.now().difference(started);
    if (remaining > Duration.zero) await frames(remaining.inMilliseconds);
    expect(tester.takeException(), isNull);
  });
}

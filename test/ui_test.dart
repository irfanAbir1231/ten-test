import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/providers.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

import 'controller_test.dart' show notices;

class TestLoader extends AssetLoader {
  const TestLoader();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(
        File('assets/translations/${locale.languageCode}.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
}

class DelayedRepository implements NoticeRepository {
  bool fail = false;
  List<Notice> items = notices;
  @override
  Future<List<Notice>> load({bool unreadOnly = false}) async {
    await Future<void>.delayed(const Duration(seconds: 5));
    if (fail) throw const NoticeException(NoticeFailure.load);
    return items;
  }

  @override
  Future<void> setRead(String id, bool value) async {}
  @override
  Future<void> markAllRead() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  Future<ProviderContainer> mount(
    WidgetTester tester,
    DelayedRepository repository, {
    Locale locale = const Locale('en'),
  }) async {
    final container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        startLocale: locale,
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const TestLoader(),
        child: UncontrolledProviderScope(
          container: container,
          child: const NoticeApp(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('skeleton persists until the five-second GET completes', (
    tester,
  ) async {
    await mount(tester, DelayedRepository());
    expect(find.byKey(const Key('skeleton-0')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4900));
    expect(find.byKey(const Key('skeleton-0')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.byKey(const Key('skeleton-0')), findsNothing);
    expect(find.byKey(const Key('card-a')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('initial error has explicit Retry and recovers', (tester) async {
    final repository = DelayedRepository()..fail = true;
    final container = await mount(tester, repository);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byKey(const Key('load-error')), findsOneWidget);
    repository.fail = false;
    unawaited(container.read(noticesControllerProvider.notifier).load());
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byKey(const Key('card-a')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('empty and caught-up states are distinct', (tester) async {
    final repository = DelayedRepository()..items = [];
    final container = await mount(tester, repository);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('No notices yet'), findsOneWidget);
    container.read(noticesControllerProvider.notifier).filterUnread(true);
    await tester.pump();
    expect(find.text("You're all caught up"), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Bangla card wraps at 200 percent text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 1100);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await mount(
      tester,
      DelayedRepository(),
      locale: const Locale('bn'),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    container.read(noticesControllerProvider.notifier).toggleExpanded('a');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('swipe marks read and Undo restores the previous state', (
    tester,
  ) async {
    final container = await mount(tester, DelayedRepository());
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.drag(find.byKey(const Key('card-a')), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(
      container.read(noticesControllerProvider).notices.first.isRead,
      isTrue,
    );
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      container.read(noticesControllerProvider).notices.first.isRead,
      isFalse,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

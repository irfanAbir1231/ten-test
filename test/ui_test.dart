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
  bool failSave = false;
  List<Notice> items = notices;
  @override
  Future<List<Notice>> load({bool unreadOnly = false}) async {
    await Future<void>.delayed(const Duration(seconds: 5));
    if (fail) throw const NoticeException(NoticeFailure.load);
    return items;
  }

  @override
  Future<void> setRead(String id, bool value) async {
    if (failSave) throw const NoticeException(NoticeFailure.save);
  }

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
    final firstCard = find.byKey(const Key('card-a'));
    expect(firstCard, findsOneWidget);
    final fade = find.ancestor(
      of: firstCard,
      matching: find.byType(SliverFadeTransition),
    );
    await tester.pump(const Duration(milliseconds: 80));
    final opacity = tester.widget<SliverFadeTransition>(fade).opacity;
    expect(opacity.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(opacity.value, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('initial error has explicit Retry and recovers', (tester) async {
    final repository = DelayedRepository()..fail = true;
    final container = await mount(tester, repository);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byKey(const Key('load-error')), findsOneWidget);
    expect(find.byKey(const Key('settings')), findsNothing);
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
    expect(find.byKey(const Key('settings')), findsNothing);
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
    final controller = container.read(noticesControllerProvider.notifier);
    expect(find.byType(SelectableText), findsNothing);
    controller.toggleExpanded('a');
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(tester.takeException(), isNull);
    controller.toggleExpanded('a');
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsNothing);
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
    await tester.tap(find.text('UNDO'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      container.read(noticesControllerProvider).notices.first.isRead,
      isFalse,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'reference layout has one heading, four chips and a trailing New tag',
    (tester) async {
      await mount(tester, DelayedRepository());
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('notice / 101'), findsNothing);
      expect(find.text('A little clarity for your school day.'), findsNothing);
      expect(find.text('ALL NOTICES'), findsNothing);
      for (final label in ['All', 'Unread', 'Exams', 'Classes']) {
        expect(find.text(label), findsOneWidget);
      }
      final title = tester.getRect(find.text('Class'));
      final tag = tester.getRect(find.text('New').first);
      expect(tag.left, greaterThan(title.right));
      final action = tester.widget<Text>(find.text('Mark all read'));
      expect(action.style?.color, const Color(0xff0891b2));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('rollback uses the custom navy toast and orange RETRY action', (
    tester,
  ) async {
    final repository = DelayedRepository()..failSave = true;
    final container = await mount(tester, repository);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    container.read(noticesControllerProvider.notifier).toggleExpanded('a');
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    final panel = tester.widget<Container>(
      find.byKey(const Key('notice-toast')),
    );
    expect((panel.decoration as BoxDecoration).color, const Color(0xff252b3b));
    final button = tester.widget<TextButton>(
      find.ancestor(of: find.text('RETRY'), matching: find.byType(TextButton)),
    );
    expect(button.style?.foregroundColor?.resolve({}), const Color(0xffffb45c));
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

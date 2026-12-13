import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/providers.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

const notices = [
  Notice(
    id: 'a',
    category: 'classes',
    titleEn: 'Class',
    titleBn: 'ক্লাস',
    bodyEn: 'Body',
    bodyBn: 'খবর',
    publishedAt: '09:00:00',
    isRead: false,
  ),
  Notice(
    id: 'b',
    category: 'exams',
    titleEn: 'Exam',
    titleBn: 'পরীক্ষা',
    bodyEn: 'Body',
    bodyBn: 'খবর',
    publishedAt: '10:00:00',
    isRead: false,
  ),
];

class ControlledRepository implements NoticeRepository {
  List<Notice> saved = notices;
  Completer<void>? save;
  Completer<List<Notice>>? fetch;
  bool fail = false;
  int saves = 0;
  @override
  Future<List<Notice>> load({bool unreadOnly = false}) async =>
      fetch?.future ?? Future.value(saved);
  @override
  Future<void> setRead(String id, bool value) async {
    saves++;
    await save?.future;
    if (fail) throw const NoticeException(NoticeFailure.save);
    saved = saved
        .map((n) => n.id == id ? n.copyWith(isRead: value) : n)
        .toList();
  }

  @override
  Future<void> markAllRead() async {
    saves++;
    await save?.future;
    if (fail) throw const NoticeException(NoticeFailure.save);
    saved = saved.map((n) => n.copyWith(isRead: true)).toList();
  }
}

void main() {
  late ControlledRepository repository;
  late ProviderContainer container;
  late NoticesController controller;
  setUp(() async {
    repository = ControlledRepository();
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    controller = container.read(noticesControllerProvider.notifier);
    await Future<void>.delayed(Duration.zero);
  });
  test('optimistic open is immediate, duplicate save is ignored, expansion remains in Unread', () async {
    repository.save = Completer();
    controller.filterUnread(true);
    controller.toggleExpanded('a');
    expect(container.read(noticesControllerProvider).unreadCount, 1);
    expect(
      container.read(noticesControllerProvider).visible.map((n) => n.id),
      contains('a'),
    );
    await controller.setRead('a', true);
    expect(repository.saves, 1);
    repository.save!.complete();
    await Future<void>.delayed(Duration.zero);
    controller.toggleExpanded('a');
    expect(
      container.read(noticesControllerProvider).visible.map((n) => n.id),
      isNot(contains('a')),
    );
  });
  test(
    'single rollback restores count and retains body; explicit Retry succeeds',
    () async {
      repository.fail = true;
      controller.toggleExpanded('a');
      await Future<void>.delayed(Duration.zero);
      final failed = container.read(noticesControllerProvider);
      expect(failed.unreadCount, 2);
      expect(failed.expandedId, 'a');
      expect(failed.event?.message, 'read_failed');
      repository.fail = false;
      await failed.event!.retry!();
      expect(container.read(noticesControllerProvider).unreadCount, 1);
    },
  );
  test(
    'batch rollback is atomic and pending batch prevents overlapping saves',
    () async {
      repository.save = Completer();
      repository.fail = true;
      final batch = controller.markAllRead();
      expect(container.read(noticesControllerProvider).unreadCount, 0);
      await controller.setRead('a', false);
      await controller.markAllRead();
      expect(repository.saves, 1);
      repository.save!.complete();
      await batch;
      expect(container.read(noticesControllerProvider).unreadCount, 2);
      expect(
        container.read(noticesControllerProvider).event?.message,
        'batch_failed',
      );
    },
  );
  test('old refresh response cannot overwrite a completed mutation', () async {
    repository.fetch = Completer();
    final refresh = controller.load();
    await controller.setRead('a', true);
    repository.fetch!.complete(notices);
    await refresh;
    expect(
      container.read(noticesControllerProvider).notices.first.isRead,
      isTrue,
    );
    expect(container.read(noticesControllerProvider).unreadCount, 1);
  });
  test(
    'independent operations rollback without reverting another successful save',
    () async {
      await controller.setRead('b', true);
      repository.fail = true;
      await controller.setRead('a', true);
      final state = container.read(noticesControllerProvider);
      expect(state.notices.first.isRead, isFalse);
      expect(state.notices.last.isRead, isTrue);
      expect(state.unreadCount, 1);
    },
  );
  test('category and unread filters intersect; global count stays global', () {
    controller.filterCategory('classes');
    controller.filterUnread(true);
    expect(container.read(noticesControllerProvider).visible, hasLength(1));
    expect(container.read(noticesControllerProvider).unreadCount, 2);
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/notice_mock_adapter.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_state_store.dart';
import 'package:notice_101/features/notices/domain/demo_controls.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class MemoryStore implements ReadStateStore {
  Map<String, bool> flags = {};
  bool failWrite = false;
  @override
  Future<Map<String, bool>> read() async => Map.of(flags);
  @override
  Future<void> write(Map<String, bool> value) async {
    if (failWrite) throw const NoticeException(NoticeFailure.storage);
    flags = Map.of(value);
  }
}

void main() {
  final seed = File('assets/data/notices.json').readAsStringSync();
  late MemoryStore store;
  late DemoControls controls;
  late Dio dio;
  late NoticeRepositoryImpl repository;
  late bool online;

  NoticeRepositoryImpl makeRepository() {
    dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'));
    dio.httpClientAdapter = NoticeMockAdapter(
      seed: () async => seed,
      store: store,
      controls: controls,
      isOnline: () async => online,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    addTearDown(() => dio.close(force: true));
    return NoticeRepositoryImpl(dio);
  }

  setUp(() {
    store = MemoryStore();
    controls = DemoControls();
    online = true;
    addTearDown(controls.dispose);
    repository = makeRepository();
  });

  test('fixture has 12 valid bilingual notices and seven unread', () async {
    final notices = await repository.load();
    expect(notices, hasLength(12));
    expect(notices.map((n) => n.id).toSet(), hasLength(12));
    expect(notices.where((n) => !n.isRead), hasLength(7));
    for (final n in notices) {
      expect(
        n.titleEn.isNotEmpty &&
            n.titleBn.isNotEmpty &&
            n.bodyEn.isNotEmpty &&
            n.bodyBn.isNotEmpty,
        isTrue,
      );
      expect(['classes', 'exams', 'general'], contains(n.category));
      expect(RegExp(r'^\d{2}:\d{2}:\d{2}$').hasMatch(n.publishedAt), isTrue);
    }
  });
  test('read and unread survive a new API instance', () async {
    await repository.load();
    await repository.setRead('n_001', true);
    expect((await makeRepository().load()).first.isRead, isTrue);
    await repository.setRead('n_001', false);
    expect((await makeRepository().load()).first.isRead, isFalse);
  });
  test('unread GET and specified response shapes', () async {
    final unread = await repository.load(unreadOnly: true);
    expect(unread, hasLength(7));
    expect(unread.every((n) => !n.isRead), isTrue);
    final response = await dio.post<Map<String, dynamic>>(
      '/notices/n_001/read',
    );
    expect(response.data, {'id': 'n_001', 'is_read': true});
    final batch = await dio.post<Map<String, dynamic>>('/notices/read-all');
    expect(batch.data, {'updated': 6});
    expect(await repository.load(unreadOnly: true), isEmpty);
  });
  test('failure switches fail once and never persist failed writes', () async {
    controls.failNextLoad = true;
    await expectLater(repository.load(), throwsA(isA<NoticeException>()));
    expect(await repository.load(), hasLength(12));
    controls.failNextSave = true;
    await expectLater(
      repository.setRead('n_001', true),
      throwsA(isA<NoticeException>()),
    );
    expect(store.flags, isEmpty);
    expect((await repository.load()).first.isRead, isFalse);
    await repository.setRead('n_001', true);
    expect(store.flags['n_001'], isTrue);
  });
  test(
    'failed batch and failed storage writes leave confirmed state intact',
    () async {
      await repository.load();
      controls.failNextSave = true;
      await expectLater(
        repository.markAllRead(),
        throwsA(isA<NoticeException>()),
      );
      expect(await repository.load(unreadOnly: true), hasLength(7));
      store.failWrite = true;
      await expectLater(
        repository.markAllRead(),
        throwsA(isA<NoticeException>()),
      );
      expect(await repository.load(unreadOnly: true), hasLength(7));
      store.failWrite = false;
      await repository.markAllRead();
      expect(await repository.load(unreadOnly: true), isEmpty);
    },
  );
  test(
    'concurrent saves do not overwrite each other in persistent storage',
    () async {
      await repository.load();
      await Future.wait([
        repository.setRead('n_001', true),
        repository.setRead('n_003', true),
      ]);
      expect(store.flags['n_001'], isTrue);
      expect(store.flags['n_003'], isTrue);
    },
  );
  test('offline recovery and empty controls are deterministic', () async {
    online = false;
    await expectLater(
      repository.load(),
      throwsA(
        isA<NoticeException>().having(
          (e) => e.failure,
          'failure',
          NoticeFailure.offline,
        ),
      ),
    );
    online = true;
    expect(await repository.load(), hasLength(12));
    controls.empty = true;
    expect(await repository.load(), isEmpty);
    controls.empty = false;
    expect(await repository.load(), hasLength(12));
  });
  test('missing notices array returns an empty board', () async {
    dio.httpClientAdapter = NoticeMockAdapter(
      seed: () async => jsonEncode({}),
      store: store,
      controls: controls,
      isOnline: () async => true,
      loadDelay: Duration.zero,
    );
    expect(await repository.load(), isEmpty);
  });
}

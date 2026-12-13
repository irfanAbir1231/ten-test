import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../app/demo_controls.dart';
import '../domain/notice_repository.dart';
import 'read_state_store.dart';

/// An in-process server with an atomic, serialized commit boundary.
class NoticeMockAdapter implements HttpClientAdapter {
  NoticeMockAdapter({
    required this.seed,
    required this.store,
    required this.controls,
    required this.isOnline,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  final Future<String> Function() seed;
  final ReadStateStore store;
  final DemoControls controls;
  final Future<bool> Function() isOnline;
  final Duration loadDelay;
  final Duration saveDelay;
  List<Map<String, dynamic>>? _notices;
  Future<void>? _hydrating;
  Future<void> _commitTail = Future.value();

  Future<void> _hydrate() => _hydrating ??= () async {
    final content = jsonDecode(await seed()) as Map<String, dynamic>;
    final stored = await store.read();
    _notices = (content['notices'] as List? ?? []).map((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      item['is_read'] = stored[item['id']] ?? item['is_read'];
      return item;
    }).toList();
  }();

  Future<void> _commit(Set<String> ids, bool value) async {
    final previous = _commitTail;
    final done = Completer<void>();
    _commitTail = done.future;
    await previous;
    try {
      final flags = {
        for (final n in _notices!) n['id'] as String: n['is_read'] as bool,
      };
      for (final id in ids) {
        flags[id] = value;
      }
      await store.write(flags);
      for (final n in _notices!) {
        if (ids.contains(n['id'])) n['is_read'] = value;
      }
    } finally {
      done.complete();
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final loading = options.method == 'GET';
    final shouldFail = loading ? controls.failNextLoad : controls.failNextSave;
    // Consume before awaiting so simultaneous requests cannot share a failure.
    if (loading) {
      controls.change(() => controls.failNextLoad = false);
    } else {
      controls.change(() => controls.failNextSave = false);
    }
    await Future<void>.delayed(loading ? loadDelay : saveDelay);
    if (controls.offline || !await isOnline()) {
      throw const NoticeException(NoticeFailure.offline);
    }
    if (shouldFail) {
      throw NoticeException(loading ? NoticeFailure.load : NoticeFailure.save);
    }
    await _hydrate();
    Map<String, dynamic> result;
    if (loading && options.path == '/notices') {
      final unread = options.queryParameters['filter'] == 'unread';
      result = {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': controls.empty
            ? []
            : _notices!
                  .where((n) => !unread || n['is_read'] == false)
                  .map((n) => Map<String, dynamic>.from(n))
                  .toList(),
      };
    } else if (options.path == '/notices/read-all' &&
        options.method == 'POST') {
      final ids = _notices!
          .where((n) => n['is_read'] == false)
          .map((n) => n['id'] as String)
          .toSet();
      await _commit(ids, true);
      result = {'updated': ids.length};
    } else if (RegExp(r'^/notices/[^/]+/(read|unread)$')
            .hasMatch(options.path) &&
        options.method == 'POST') {
      final parts = options.path.split('/');
      final id = parts[2];
      if (!_notices!.any((n) => n['id'] == id)) {
        return ResponseBody.fromString('{}', 404);
      }
      final value = parts.last == 'read';
      await _commit({id}, value);
      result = {'id': id, 'is_read': value};
    } else {
      return ResponseBody.fromString('{}', 404);
    }
    return ResponseBody.fromString(
      jsonEncode(result),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

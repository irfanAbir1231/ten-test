import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../app/providers.dart';
import '../../domain/notice_repository.dart';
import 'notices_state.dart';
part 'notices_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  int _loadGeneration = 0;
  int _revision = 0;
  int _eventSequence = 0;
  final Map<String, int> _itemRevision = {};
  Future<void>? _refresh;
  Timer? _retentionTimer;
  @override
  NoticesState build() {
    ref.onDispose(() => _retentionTimer?.cancel());
    Future.microtask(load);
    return const NoticesState();
  }

  int revisionFor(String id) => _itemRevision[id] ?? 0;
  Future<void> load() {
    if (_refresh != null) return _refresh!;
    final future = _load();
    _refresh = future;
    return future.whenComplete(() => _refresh = null);
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    final revisionAtStart = _revision;
    final initial = state.notices.isEmpty;
    state = state.copyWith(loading: initial, refreshing: !initial, error: null);
    try {
      final notices = await ref.read(noticeRepositoryProvider).load();
      if (!ref.mounted || generation != _loadGeneration) return;
      final current = {for (final n in state.notices) n.id: n};
      final merged = notices.map((n) {
        final newer = revisionFor(n.id) > revisionAtStart;
        return (newer || state.pending.contains(n.id)) &&
                current.containsKey(n.id)
            ? n.copyWith(isRead: current[n.id]!.isRead)
            : n;
      }).toList();
      state = state.copyWith(
        notices: merged,
        loading: false,
        refreshing: false,
        expandedId: merged.any((n) => n.id == state.expandedId)
            ? state.expandedId
            : null,
      );
    } on Object catch (error) {
      if (!ref.mounted || generation != _loadGeneration) return;
      final failure = error is NoticeException
          ? error.failure
          : NoticeFailure.load;
      state = state.copyWith(
        loading: false,
        refreshing: false,
        error: initial ? failure : null,
      );
      if (!initial) {
        _emit(
          failure == NoticeFailure.offline ? 'offline' : 'refresh_failed',
          load,
        );
      }
    }
  }

  void selectFilter({String category = 'all', bool unreadOnly = false}) {
    if (state.category == category && state.unreadOnly == unreadOnly) return;
    state = state.copyWith(
      category: category,
      unreadOnly: unreadOnly,
      expandedId: null,
      retainedId: null,
    );
  }

  void filterUnread(bool value) => state = state.copyWith(
    unreadOnly: value,
    expandedId: null,
    retainedId: null,
  );
  void filterCategory(String value) => state = state.copyWith(
    category: value,
    expandedId: null,
    retainedId: null,
  );
  void retainForUndo(
    String id, {
    Duration duration = const Duration(seconds: 5),
  }) {
    _retentionTimer?.cancel();
    state = state.copyWith(retainedId: id);
    _retentionTimer = Timer(duration, () {
      if (ref.mounted) state = state.copyWith(retainedId: null);
    });
  }

  void toggleExpanded(String id) {
    final opening = state.expandedId != id;
    state = state.copyWith(expandedId: opening ? id : null);
    if (opening) unawaited(setRead(id, true));
  }

  Future<bool> setRead(String id, bool value) async {
    if (state.batchPending || state.pending.contains(id)) return false;
    final matches = state.notices.where((n) => n.id == id);
    if (matches.isEmpty || matches.first.isRead == value) return false;
    final previous = matches.first.isRead;
    _itemRevision[id] = ++_revision;
    state = state.copyWith(
      notices: state.notices
          .map((n) => n.id == id ? n.copyWith(isRead: value) : n)
          .toList(),
      pending: {...state.pending, id},
    );
    try {
      await ref.read(noticeRepositoryProvider).setRead(id, value);
      if (!ref.mounted) return true;
      _itemRevision[id] = ++_revision;
      state = state.copyWith(pending: {...state.pending}..remove(id));
      return true;
    } on Object {
      if (!ref.mounted) return false;
      _itemRevision[id] = ++_revision;
      state = state.copyWith(
        notices: state.notices
            .map((n) => n.id == id ? n.copyWith(isRead: previous) : n)
            .toList(),
        pending: {...state.pending}..remove(id),
      );
      final failedRevision = revisionFor(id);
      _emit(value ? 'read_failed' : 'unread_failed', () async {
        if (revisionFor(id) == failedRevision) await setRead(id, value);
      });
      return false;
    }
  }

  Future<void> markAllRead() async {
    if (state.pending.isNotEmpty ||
        state.batchPending ||
        state.unreadCount == 0) {
      return;
    }
    final ids = state.notices.where((n) => !n.isRead).map((n) => n.id).toSet();
    for (final id in ids) {
      _itemRevision[id] = ++_revision;
    }
    state = state.copyWith(
      notices: state.notices.map((n) => n.copyWith(isRead: true)).toList(),
      pending: ids,
      batchPending: true,
    );
    try {
      await ref.read(noticeRepositoryProvider).markAllRead();
      if (!ref.mounted) return;
      for (final id in ids) {
        _itemRevision[id] = ++_revision;
      }
      state = state.copyWith(pending: {}, batchPending: false);
    } on Object {
      if (!ref.mounted) return;
      for (final id in ids) {
        _itemRevision[id] = ++_revision;
      }
      state = state.copyWith(
        notices: state.notices
            .map((n) => ids.contains(n.id) ? n.copyWith(isRead: false) : n)
            .toList(),
        pending: {},
        batchPending: false,
      );
      final failedRevision = _revision;
      _emit('batch_failed', () async {
        if (_revision == failedRevision) await markAllRead();
      });
    }
  }

  void _emit(String key, Future<void> Function() retry) {
    state = state.copyWith(
      event: NoticeEvent(key, retry: retry, sequence: ++_eventSequence),
    );
  }
}

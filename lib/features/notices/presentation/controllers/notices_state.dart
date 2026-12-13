import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';
part 'notices_state.freezed.dart';

class NoticeEvent {
  const NoticeEvent(this.message, {this.retry, required this.sequence});
  final String message;
  final Future<void> Function()? retry;
  final int sequence;
}

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();
  const factory NoticesState({
    @Default([]) List<Notice> notices,
    @Default(true) bool loading,
    @Default(false) bool refreshing,
    @Default(false) bool unreadOnly,
    @Default('all') String category,
    @Default({}) Set<String> pending,
    @Default(false) bool batchPending,
    String? expandedId,
    String? retainedId,
    NoticeFailure? error,
    NoticeEvent? event,
  }) = _NoticesState;
  int get unreadCount => notices.where((n) => !n.isRead).length;
  List<Notice> get visible => notices
      .where(
        (n) =>
            (category == 'all' || n.category == category) &&
            (!unreadOnly ||
                !n.isRead ||
                n.id == expandedId ||
                n.id == retainedId),
      )
      .toList();
}

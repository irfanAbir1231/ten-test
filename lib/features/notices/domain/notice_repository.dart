import 'notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> load({bool unreadOnly = false});
  Future<void> setRead(String id, bool value);
  Future<void> markAllRead();
}

enum NoticeFailure { offline, load, save, storage }

class NoticeException implements Exception {
  const NoticeException(this.failure);
  final NoticeFailure failure;
}

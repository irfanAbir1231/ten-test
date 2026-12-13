import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'notice_dto.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this.dio);
  final Dio dio;

  Future<T> _guard<T>(
    Future<T> Function() action,
    NoticeFailure fallback,
  ) async {
    try {
      return await action();
    } on DioException catch (error) {
      if (error.error case final NoticeException failure) {
        throw failure;
      }
      throw NoticeException(fallback);
    }
  }

  @override
  Future<List<Notice>> load({bool unreadOnly = false}) => _guard(() async {
    final response = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return (response.data?['notices'] as List? ?? [])
        .map(
          (raw) =>
              NoticeDto.fromJson(Map<String, dynamic>.from(raw as Map))
                  .toDomain(),
        )
        .toList();
  }, NoticeFailure.load);

  @override
  Future<void> setRead(String id, bool value) => _guard(() async {
    await dio.post<Map<String, dynamic>>(
      '/notices/$id/${value ? 'read' : 'unread'}',
    );
  }, NoticeFailure.save);

  @override
  Future<void> markAllRead() => _guard(() async {
    await dio.post<Map<String, dynamic>>('/notices/read-all');
  }, NoticeFailure.save);
}

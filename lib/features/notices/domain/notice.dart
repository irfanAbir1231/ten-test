import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const Notice._();
  const factory Notice({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachment,
  }) = _Notice;

  String title(String language) => language == 'bn' ? titleBn : titleEn;
  String body(String language) => language == 'bn' ? bodyBn : bodyEn;
}

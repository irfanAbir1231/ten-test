import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice_repository.dart';

abstract interface class ReadStateStore {
  Future<Map<String, bool>> read();
  Future<void> write(Map<String, bool> flags);
}

class PreferencesReadStateStore implements ReadStateStore {
  PreferencesReadStateStore(this.preferences);
  final SharedPreferencesAsync preferences;
  static const key = 'notice101.flags.v1';
  bool recoveredCorruptData = false;

  @override
  Future<Map<String, bool>> read() async {
    final raw = await preferences.getString(key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as bool));
    } on Object {
      recoveredCorruptData = true;
      await preferences.remove(key);
      return {};
    }
  }

  @override
  Future<void> write(Map<String, bool> flags) async {
    try {
      await preferences.setString(key, jsonEncode(flags));
    } on Object {
      throw const NoticeException(NoticeFailure.storage);
    }
  }
}

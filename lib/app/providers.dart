import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notices/data/notice_mock_adapter.dart';
import '../features/notices/data/notice_repository_impl.dart';
import '../features/notices/data/read_state_store.dart';
import '../features/notices/domain/demo_controls.dart';
import '../features/notices/domain/notice_repository.dart';
import '../features/preferences/domain/appearance_repository.dart';
import '../features/preferences/data/appearance_repository_impl.dart';

final demoControlsProvider = Provider<DemoControls>((ref) {
  final controls = DemoControls();
  ref.onDispose(controls.dispose);
  return controls;
});
final preferencesProvider = Provider((ref) => SharedPreferencesAsync());
final appearanceRepositoryProvider = Provider<AppearanceRepository>(
  (ref) => AppearanceRepositoryImpl(ref.watch(preferencesProvider)),
);
final resetNoticesProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref.read(preferencesProvider).remove(PreferencesReadStateStore.key);
    ref.invalidate(noticeRepositoryProvider);
  },
);
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'));
  dio.httpClientAdapter = NoticeMockAdapter(
    seed: () => rootBundle.loadString('assets/data/notices.json'),
    store: PreferencesReadStateStore(ref.watch(preferencesProvider)),
    controls: ref.watch(demoControlsProvider),
    isOnline: () async {
      final connections = await Connectivity().checkConnectivity();
      return connections.any((c) => c != ConnectivityResult.none);
    },
  );
  ref.onDispose(() => dio.close(force: true));
  return NoticeRepositoryImpl(dio);
});

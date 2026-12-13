import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/notices/presentation/pages/notices_page.dart';
import '../features/preferences/presentation/preferences_controller.dart';
import 'theme.dart';

final routerProvider = Provider((ref) {
  final router = GoRouter(
    initialLocation: '/notices',
    routes: [
      GoRoute(
        path: '/notices',
        builder: (context, state) => const NoticesPage(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

final _lightTheme = boardTheme(Brightness.light);
final _darkTheme = boardTheme(Brightness.dark);

class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => 'app_name'.tr(context: context),
    debugShowCheckedModeBanner: false,
    theme: _lightTheme,
    darkTheme: _darkTheme,
    themeAnimationDuration: Duration.zero,
    themeMode: ref.watch(appearanceProvider),
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: [
      ...GlobalMaterialLocalizations.delegates,
      ...context.localizationDelegates,
    ],
    routerConfig: ref.watch(routerProvider),
  );
}

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

const _locales = [Locale('en'), Locale('bn')];
const _translationsPath = 'assets/translations';

class _BundledTranslations extends AssetLoader {
  const _BundledTranslations(this.translations);

  final Map<Locale, Map<String, dynamic>> translations;

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      translations[locale]!;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const loader = RootBundleAssetLoader();
  final translations = await Future.wait(
    _locales.map((locale) async {
      final data = await loader.load(_translationsPath, locale);
      if (data == null) throw StateError('Missing translations for $locale');
      return data;
    }),
  );
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: _locales,
      path: _translationsPath,
      assetLoader: _BundledTranslations(
        Map.fromIterables(_locales, translations),
      ),
      fallbackLocale: const Locale('en'),
      child: const ProviderScope(child: NoticeApp()),
    ),
  );
}

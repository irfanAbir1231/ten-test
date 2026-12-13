import 'package:shared_preferences/shared_preferences.dart';

import '../domain/appearance_repository.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl(this.preferences);
  final SharedPreferencesAsync preferences;
  @override
  Future<String?> load() => preferences.getString('appearance');
  @override
  Future<void> save(String mode) => preferences.setString('appearance', mode);
}

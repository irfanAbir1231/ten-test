abstract interface class AppearanceRepository {
  Future<String?> load();
  Future<void> save(String mode);
}

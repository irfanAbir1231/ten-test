import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../app/providers.dart';
part 'preferences_controller.g.dart';

@Riverpod(keepAlive: true)
class Appearance extends _$Appearance {
  @override
  ThemeMode build() {
    Future.microtask(() async {
      try {
        final value = await ref
            .read(preferencesProvider)
            .getString('appearance');
        if (ref.mounted) {
          state = ThemeMode.values.firstWhere(
            (m) => m.name == value,
            orElse: () => ThemeMode.system,
          );
        }
      } on Object {
        // A device without working preferences still has a usable system theme.
      }
    });
    return ThemeMode.system;
  }

  Future<void> select(ThemeMode value) async {
    final previous = state;
    state = value;
    try {
      await ref.read(preferencesProvider).setString('appearance', value.name);
    } on Object {
      if (ref.mounted) state = previous;
    }
  }
}

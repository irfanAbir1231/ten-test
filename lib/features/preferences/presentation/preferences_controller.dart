import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/providers.dart';
part 'preferences_controller.g.dart';

@Riverpod(keepAlive: true)
class Appearance extends _$Appearance {
  int _selectionRevision = 0;
  @override
  ThemeMode build() {
    Future.microtask(() async {
      try {
        final value = await ref.read(appearanceRepositoryProvider).load();
        if (ref.mounted && _selectionRevision == 0) {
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
    final revision = ++_selectionRevision;
    final previous = state;
    state = value;
    try {
      await ref.read(appearanceRepositoryProvider).save(value.name);
    } on Object {
      if (ref.mounted && revision == _selectionRevision) state = previous;
    }
  }
}

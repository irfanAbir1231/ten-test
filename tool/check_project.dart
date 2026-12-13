import 'dart:convert';
import 'dart:io';

void main() {
  final english =
      jsonDecode(File('assets/translations/en.json').readAsStringSync()) as Map;
  final bangla =
      jsonDecode(File('assets/translations/bn.json').readAsStringSync()) as Map;
  final missing = english.keys.toSet().difference(bangla.keys.toSet());
  final extra = bangla.keys.toSet().difference(english.keys.toSet());
  final errors = <String>[];
  if (missing.isNotEmpty || extra.isNotEmpty) {
    errors.add('Translation key mismatch: $missing / $extra');
  }
  for (final file in Directory(
    'lib/features',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart') ||
        file.path.endsWith('.g.dart') ||
        file.path.endsWith('.freezed.dart')) {
      continue;
    }
    if (file.path.replaceAll('\\', '/').contains('/presentation/')) {
      if (RegExp(
        r'''import\s+['"][^'"]*/data/''',
      ).hasMatch(file.readAsStringSync())) {
        errors.add('Presentation imports data: ${file.path}');
      }
    }
    for (final match in RegExp(
      r"'([a-z_]+)'\.tr\(",
    ).allMatches(file.readAsStringSync())) {
      if (!english.containsKey(match[1])) {
        errors.add('Missing translation ${match[1]} in ${file.path}');
      }
    }
  }
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
  } else {
    stdout.writeln('Translation parity and presentation boundaries passed.');
  }
}

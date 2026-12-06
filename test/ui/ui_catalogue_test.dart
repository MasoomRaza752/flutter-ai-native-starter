import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the design-system rules in CLAUDE.md so they cannot drift:
///  1. every file in lib/ui/ is exported from lib/ui/ui.dart,
///  2. every public widget/function in lib/ui/ has a row in docs/ui-components.md,
///  3. code outside lib/ui and lib/branding never uses a raw Flutter widget
///     that has a project version.
void main() {
  final uiFiles = Directory('lib/ui')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('ui.dart'))
      .toList();

  test('every lib/ui file is exported from ui.dart', () {
    final barrel = File('lib/ui/ui.dart').readAsStringSync();
    final missing = [
      for (final f in uiFiles)
        if (!barrel.contains("export '${f.path.replaceFirst(RegExp(r'^lib/ui/'), '')}';")) f.path,
    ];
    expect(missing, isEmpty, reason: 'Add these to lib/ui/ui.dart');
  });

  test('every public ui component is documented in docs/ui-components.md', () {
    final doc = File('docs/ui-components.md').readAsStringSync();
    final decl = RegExp(r'^(?:class ([A-Z]\w*)|(?:Future<\w+>|void) ([a-z]\w*)\()', multiLine: true);
    final missing = <String>[];
    for (final f in uiFiles) {
      for (final m in decl.allMatches(f.readAsStringSync())) {
        final name = m.group(1) ?? m.group(2)!;
        if (!doc.contains('`$name`')) missing.add('$name (${f.path})');
      }
    }
    expect(missing, isEmpty, reason: 'Add a row for each to docs/ui-components.md');
  });

  test('features use project widgets, not raw Flutter ones', () {
    const banned = {
      r'\bText\(': 'AppText',
      r'\bText\.rich\(': 'AppText.rich',
      r'\bElevatedButton\b': 'AppFilledButton',
      r'\bFilledButton\b': 'AppFilledButton',
      r'\bOutlinedButton\b': 'AppOutlinedButton',
      r'\bTextButton\b': 'AppTextButton',
      r'\bTextField\(': 'AppTextField',
      r'\bTextFormField\(': 'AppTextFormField',
      r'\bImage\.network\(': 'a cached image widget in lib/ui',
    };
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        // The design system and the theme are where raw widgets belong.
        .where((f) => f.path.endsWith('.dart') && !f.path.startsWith('lib/ui/') && !f.path.startsWith('lib/branding/'));
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        banned.forEach((pattern, use) {
          if (RegExp(pattern).hasMatch(line)) offenders.add('${f.path}:${i + 1} use $use');
        });
      }
    }
    expect(offenders, isEmpty);
  });
}

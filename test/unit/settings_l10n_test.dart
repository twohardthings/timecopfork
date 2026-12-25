import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timecop/l10n.dart';

// The settings that the fork added are translated in every language in l10n/.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final languages =
      Directory('l10n')
          .listSync()
          .map((f) => f.uri.pathSegments.last)
          .where((name) => name.endsWith('.flt'))
          .map((name) => name.substring(0, name.length - 4))
          .toList()
        ..sort();

  test('every language file is checked', () {
    expect(languages, contains('en'));
    expect(languages.length, greaterThan(1));
  });

  for (final language in languages) {
    test('the added settings in $language', () async {
      final parts = language.split('-');
      final locale = Locale(parts[0], parts.length > 1 ? parts[1] : null);
      final l10n = await L10N.load(locale);
      final texts = {
        'blockScreenshots': l10n.tr.blockScreenshots,
        'blockScreenshotsDescription': l10n.tr.blockScreenshotsDescription,
        'preselectLastProject': l10n.tr.preselectLastProject,
      };
      texts.forEach((key, text) {
        expect(text, isNotEmpty, reason: key);
        // a missing translation shows its key
        expect(text, isNot(key));
      });
      if (language == 'en') {
        expect(texts['blockScreenshots'], 'Block Screenshots');
        expect(texts['preselectLastProject'], 'Preselect Last Used Project');
      }
    });
  }
}

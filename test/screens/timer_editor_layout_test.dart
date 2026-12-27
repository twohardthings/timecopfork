import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timecop/l10n.dart';
import 'package:timecop/models/timer_entry.dart';
import 'package:timecop/screens/timer/TimerEditor.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

// The start and end times of the timer editor in every language, with the
// app's own fonts, on a phone that is 412 px wide.
void main() {
  setUpAll(loadAppFonts);

  final languages = [
    for (final file in Directory('l10n').listSync())
      if (file.path.endsWith('.flt'))
        file.uri.pathSegments.last.replaceFirst('.flt', ''),
  ]..sort();

  for (final language in languages) {
    for (final textScale in [1.0, 1.5]) {
      testWidgets('no word is broken in $language at $textScale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final parts = language.split('-');
        final app = await pumpApp(
          tester,
          settings: InMemorySettingsProvider(
            locale: Locale(parts[0], parts.length > 1 ? parts[1] : null),
          ),
        );
        // a long weekday, month and time
        final timer = TimerEntry.clone(
          app.timers.state.timers.first,
          startTime: DateTime(2026, 9, 30, 22),
          endTime: DateTime(2026, 9, 30, 23),
        );
        await app.push(TimerEditor(timer: timer));
        expect(tester.takeException(), isNull);

        final tr = L10N.of(tester.element(find.byType(TimerEditor))).tr;
        for (final label in [tr.startTime, tr.endTime, tr.duration]) {
          final texts = find.descendant(
            of: find.widgetWithText(ListTile, label),
            matching: find.byType(RichText),
          );
          expect(texts, findsAtLeast(2));
          for (final text in tester.renderObjectList<RenderParagraph>(texts)) {
            expect(
              text.constraints.maxWidth,
              // the width of the longest word
              greaterThanOrEqualTo(text.getMinIntrinsicWidth(double.infinity)),
              reason: text.text.toPlainText(),
            );
          }
        }
      });
    }
  }
}

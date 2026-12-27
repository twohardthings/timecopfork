import 'dart:convert';
import 'dart:io';

import 'package:fluent/fluent.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timecop/data_providers/l10n/fluent_l10n_provider.dart';
import 'package:timecop/l10n.dart';

final _placeholder = RegExp(r'\{\s*\$(\w+)\s*\}');

/// The keys of [file] with the placeholders that each text uses.
Map<String, Set<String>> _parse(File file) {
  final source = file.readAsStringSync();
  final keys = <String, Set<String>>{};
  for (final match in RegExp(
    r'^(\w+) *= *(.*)$',
    multiLine: true,
  ).allMatches(source)) {
    final key = match.group(1)!;
    expect(keys, isNot(contains(key)), reason: '$key is there twice');
    expect(match.group(2)!.trim(), isNotEmpty, reason: key);
    keys[key] = {
      for (final p in _placeholder.allMatches(match.group(2)!)) p.group(1)!,
    };
  }
  // the app's parser finds the same texts
  final bundle = FluentBundle('en')..addMessages(source);
  expect(bundle.messages.keys.toSet(), keys.keys.toSet());
  return keys;
}

Locale _locale(String language) {
  final parts = language.split('-');
  return Locale(parts[0], parts.length > 1 ? parts[1] : null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = {
    for (final file in Directory('l10n').listSync().whereType<File>())
      if (file.path.endsWith('.flt'))
        file.uri.pathSegments.last.replaceFirst('.flt', ''): file,
  };

  test('en.flt has every text that the app uses', () {
    final provider = File('lib/data_providers/l10n/fluent_l10n_provider.dart')
        .readAsStringSync();
    final used = {
      for (final match in RegExp(
        r'_bundle\.format\(\s*"(\w+)"',
      ).allMatches(provider))
        match.group(1)!,
    };
    expect(used, isNotEmpty);
    expect(_parse(files['en']!).keys, containsAll(used));
  });

  for (final MapEntry(key: language, value: file) in files.entries) {
    test('$language.flt has the same texts as en.flt', () {
      final english = _parse(files['en']!);
      final texts = _parse(file);
      expect(
        english.keys.where((key) => !texts.containsKey(key)),
        isEmpty,
        reason: 'missing in $language.flt',
      );
      expect(
        texts.keys.where((key) => !english.containsKey(key)),
        isEmpty,
        reason: 'not in en.flt',
      );
      english.forEach((key, placeholders) {
        expect(texts[key], placeholders, reason: 'placeholders of $key');
      });
    });

    test('$language can be used', () async {
      final locale = _locale(language);
      expect(L10N.delegate.isSupported(locale), isTrue);
      final l10n = await L10N.load(locale);
      expect(l10n.tr.langName(locale), isNot('<lang name>'));
    });
  }

  test("Android's language settings list every language", () {
    final config = File('android/app/src/main/res/xml/locale_config.xml')
        .readAsStringSync();
    expect({
      for (final match in RegExp('android:name="([^"]+)"').allMatches(config))
        match.group(1)!,
    }, files.keys.toSet());
  });

  test('a missing text is shown in English', () async {
    const assets = {
      'l10n/en.flt': 'startTime = Start Time\nendTime = End Time\n',
      'l10n/de.flt': 'startTime = Startzeit\n',
    };
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    rootBundle.clear();
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final name = utf8.decode(Uint8List.sublistView(message!));
      return ByteData.sublistView(utf8.encode(assets[name]!));
    });
    addTearDown(() {
      messenger.setMockMessageHandler('flutter/assets', null);
      rootBundle.clear();
    });

    final german = await FluentL10NProvider.load(const Locale('de'));
    expect(german.startTime, 'Startzeit');
    expect(german.endTime, 'End Time');
  });
}

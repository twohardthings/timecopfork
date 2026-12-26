import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:timecop/models/timer_entry.dart';
import 'package:timecop/utils/export_file_names.dart';

void main() {
  final now = DateTime(2026, 12, 7, 13, 5);

  group('exportFileName', () {
    String name({
      DateTime? start,
      DateTime? end,
      List<(DateTime, DateTime)> timers = const [],
    }) => exportFileName(
      start: start,
      end: end,
      timers: [
        for (final (i, (start, end)) in timers.indexed)
          TimerEntry(
            id: i,
            description: null,
            projectID: null,
            startTime: start,
            endTime: end,
          ),
      ],
      extension: 'csv',
      now: now,
    );
    // like the date picker: the end is the last moment of the day
    DateTime endOf(int month, int day) =>
        DateTime(2026, month, day, 23, 59, 59, 999);

    test('start and end', () {
      expect(
        name(start: DateTime(2026, 7, 1), end: endOf(7, 31)),
        'timecop_2026-07-01_to_2026-07-31.csv',
      );
    });

    test('a single day', () {
      expect(
        name(start: DateTime(2026, 7, 1), end: endOf(7, 1)),
        'timecop_2026-07-01.csv',
      );
      expect(name(start: DateTime(2026, 12, 7)), 'timecop_2026-12-07.csv');
    });

    test('no end, or one in the future, is today', () {
      const expected = 'timecop_2026-12-01_to_2026-12-07.csv';
      expect(name(start: DateTime(2026, 12, 1)), expected);
      expect(name(start: DateTime(2026, 12, 1), end: endOf(12, 31)), expected);
    });

    test('no start is the oldest exported timer', () {
      final timers = [
        (DateTime(2026, 7, 6, 9), DateTime(2026, 7, 6, 10)),
        (DateTime(2025, 2, 3, 9), DateTime(2025, 2, 3, 10)),
      ];
      expect(name(timers: timers), 'timecop_2025-02-03_to_2026-12-07.csv');
      expect(
        name(timers: timers, end: endOf(7, 31)),
        'timecop_2025-02-03_to_2026-07-31.csv',
      );
      // a chosen start date wins
      expect(
        name(timers: timers.take(1).toList(), start: DateTime(2026, 7, 1)),
        'timecop_2026-07-01_to_2026-12-07.csv',
      );
    });

    test('a timer in the future extends the period', () {
      final timers = [(DateTime(2026, 12, 20, 9), DateTime(2026, 12, 20, 10))];
      const expected = 'timecop_2026-12-01_to_2026-12-20.csv';
      expect(name(start: DateTime(2026, 12, 1), timers: timers), expected);
      expect(
        name(start: DateTime(2026, 12, 1), end: endOf(12, 31), timers: timers),
        expected,
      );
    });

    test('a timer counts for the day it starts on', () {
      // grouped timers can seem to end on the next day
      final timers = [(DateTime(2026, 12, 7, 12), DateTime(2026, 12, 8, 1))];
      expect(name(timers: timers), 'timecop_2026-12-07.csv');
    });

    test('no start and no timers', () {
      expect(name(), 'timecop_2026-12-07.csv');
      expect(name(end: endOf(7, 31)), 'timecop_2026-07-31.csv');
      expect(name(end: endOf(12, 31)), 'timecop_2026-12-07.csv');
    });
  });

  test('databaseExportFileName has the date and time', () {
    expect(databaseExportFileName(now), 'timecop_2026-12-07_1305.db');
  });

  group('deleteOldDatabaseCopies', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('timecop'));
    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test('only deletes older database copies', () async {
      final current = databaseExportFileName(now);
      final kept = {
        current,
        'timecop_2026-12-07.csv',
        'timecop_mine.db',
        'other.db',
      };
      for (final name in [
        'timecop.db',
        'timecop_2026-12-06_0900.db',
        ...kept,
      ]) {
        await File(p.join(dir.path, name)).writeAsString('x');
      }
      await deleteOldDatabaseCopies(dir, keep: current);
      expect(dir.listSync().map((f) => p.basename(f.path)).toSet(), kept);
    });

    test('ignores a directory that cannot be listed', () async {
      await dir.delete();
      await deleteOldDatabaseCopies(dir, keep: 'timecop.db');
    });
  });
}

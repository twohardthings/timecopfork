import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:timecop/utils/export_file_names.dart';

void main() {
  final now = DateTime(2026, 12, 7, 13, 5);

  group('exportFileName', () {
    String name({DateTime? start, DateTime? end, DateTime? oldest}) =>
        exportFileName(
          start: start,
          end: end,
          oldest: oldest,
          extension: 'csv',
          now: now,
        );
    // like the date picker: the end is the last moment of the day
    DateTime endOf(int month, int day) =>
        DateTime(2026, month, day, 23, 59, 59, 999);

    test('start and end', () {
      expect(
        name(
          start: DateTime(2026, 7, 1),
          end: endOf(7, 31),
          oldest: DateTime(2026, 7, 6, 9),
        ),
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
      final oldest = DateTime(2025, 2, 3, 9, 30);
      expect(name(oldest: oldest), 'timecop_2025-02-03_to_2026-12-07.csv');
      expect(
        name(oldest: oldest, end: endOf(7, 31)),
        'timecop_2025-02-03_to_2026-07-31.csv',
      );
    });

    test('no start and no timers', () {
      expect(name(), 'timecop_2026-12-07.csv');
      expect(name(end: endOf(7, 31)), 'timecop_2026-07-31.csv');
    });
  });

  test('databaseExportFileName has the date and time', () {
    expect(databaseExportFileName(now), 'timecop_2026-12-07_1305.db');
  });

  test('deleteDatabaseCopies only deletes database copies', () async {
    final dir = await Directory.systemTemp.createTemp('timecop_test');
    addTearDown(() => dir.delete(recursive: true));
    const kept = ['timecop_2026-12-07.csv', 'timecop_mine.db', 'other.db'];
    for (final name in ['timecop.db', databaseExportFileName(now), ...kept]) {
      await File(p.join(dir.path, name)).writeAsString('x');
    }
    await deleteDatabaseCopies(dir);
    final left = dir.listSync().map((f) => p.basename(f.path)).toSet();
    expect(left, kept.toSet());
  });
}

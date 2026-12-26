import 'dart:io';

import 'package:path/path.dart' as p;

/// `2026-07-01`, in every language. The time zone is the one of [date].
String _day(DateTime date) => date.toIso8601String().split('T').first;

/// The file name for an export of the timers from [start] to [end], such as
/// `timecop_2026-07-01_to_2026-07-31.csv`, or `timecop_2026-07-01.csv` for a
/// single day.
///
/// Without a chosen start date, [start] is that of the oldest exported timer, or
/// `null` if there is none. Without an [end], or with one in the future, the
/// period ends today.
String exportFileName({
  required DateTime? start,
  required DateTime? end,
  required String extension,
  required DateTime now,
}) {
  final last = _day(end == null || end.isAfter(now) ? now : end);
  final first = start == null ? last : _day(start);
  final period = first.compareTo(last) < 0 ? '${first}_to_$last' : first;
  return 'timecop_$period.$extension';
}

/// The file name for a copy of the database made at [now], such as
/// `timecop_2026-12-07_1313.db`.
String databaseExportFileName(DateTime now) {
  final time = now.toIso8601String().split('T').last.substring(0, 5);
  return 'timecop_${_day(now)}_${time.replaceAll(':', '')}.db';
}

/// Deletes the database copies that earlier exports left in [directory], so
/// that they don't pile up. Never call it with the live database's directory.
Future<void> deleteDatabaseCopies(Directory directory) async {
  final copy = RegExp(r'^timecop(_\d{4}-\d\d-\d\d_\d{4})?\.db$');
  await for (final file in directory.list(followLinks: false)) {
    if (file is! File || !copy.hasMatch(p.basename(file.path))) continue;
    try {
      await file.delete();
    } on FileSystemException {
      // It only takes up space. The new export matters more.
    }
  }
}

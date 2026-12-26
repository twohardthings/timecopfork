import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:timecop/models/timer_entry.dart';

/// `2026-07-01`, in every language. The time zone is the one of [date].
String _day(DateTime date) => date.toIso8601String().split('T').first;

/// The file name for an export of [timers] with the chosen [start] and [end],
/// such as `timecop_2026-07-01_to_2026-07-31.csv`, or `timecop_2026-07-01.csv`
/// for a single day.
///
/// Without a [start], the period starts at the oldest timer. Without an [end],
/// or with one in the future, it ends today, or on the day of the newest timer
/// if that's later. A timer counts for the day it starts on, as in the export's
/// date column; the end of grouped timers isn't a real time.
String exportFileName({
  required DateTime? start,
  required DateTime? end,
  required Iterable<TimerEntry> timers,
  required String extension,
  required DateTime now,
}) {
  var last = end == null || end.isAfter(now) ? now : end;
  DateTime? oldest;
  for (final timer in timers) {
    if (oldest == null || timer.startTime.isBefore(oldest)) {
      oldest = timer.startTime;
    }
    if (timer.startTime.isAfter(last)) last = timer.startTime;
  }
  final from = _day(start ?? oldest ?? last);
  final to = _day(last);
  final period = from.compareTo(to) < 0 ? '${from}_to_$to' : from;
  return 'timecop_$period.$extension';
}

/// The file name for a copy of the database made at [now], such as
/// `timecop_2026-12-07_1313.db`.
String databaseExportFileName(DateTime now) {
  final time = now.toIso8601String().split('T').last.substring(0, 5);
  return 'timecop_${_day(now)}_${time.replaceAll(':', '')}.db';
}

/// Deletes the database copies that earlier exports left in [directory], so
/// that they don't pile up, but not the new one called [keep]. Never call it
/// with the live database's directory.
///
/// Copies that can't be deleted only take up space, so errors are ignored: the
/// export matters more.
Future<void> deleteOldDatabaseCopies(
  Directory directory, {
  required String keep,
}) async {
  final copy = RegExp(r'^timecop(_\d{4}-\d\d-\d\d_\d{4})?\.db$');
  try {
    await for (final file in directory.list(followLinks: false)) {
      final name = p.basename(file.path);
      if (file is! File || name == keep || !copy.hasMatch(name)) continue;
      try {
        await file.delete();
      } on FileSystemException {
        // continue with the next one
      }
    }
  } on FileSystemException {
    // the directory can't be listed
  }
}

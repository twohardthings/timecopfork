// Copyright 2020 Kenton Hamaluik
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:collection';

import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' as mat;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:timecop/blocs/projects/projects_bloc.dart';
import 'package:timecop/blocs/settings/bloc.dart';
import 'package:timecop/blocs/timers/timers_bloc.dart';
import 'package:timecop/data_providers/l10n/fluent_l10n_provider.dart';
import 'package:timecop/data_providers/l10n/l10n_provider.dart';
import 'package:timecop/l10n.dart';
import 'package:timecop/models/project.dart';
import 'package:timecop/models/project_description_pair.dart';
import 'package:timecop/models/timer_entry.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

enum _DurationFormat { decimal, time, both }

/// The texts of an export, and the locale of its dates and times.
typedef ExportLanguage = ({L10NProvider tr, String locale});

class ExportUtils {
  //TODO add percentage of total as a possible column
  /// The timers to export with these filters, oldest first, and grouped if
  /// that's turned on.
  static List<TimerEntry> getFilteredTimers(mat.BuildContext context,
      DateTime? startDate, DateTime? endDate, List<Project?> selectedProjects) {
    final timers = BlocProvider.of<TimersBloc>(context);
    final settingsBloc = BlocProvider.of<SettingsBloc>(context);
    final projects = BlocProvider.of<ProjectsBloc>(context);

    List<TimerEntry> filteredTimers = timers.state.timers
        .where((t) => t.endTime != null)
        .where((t) => selectedProjects.any((p) => p?.id == t.projectID))
        .where((t) => startDate == null ? true : t.startTime.isAfter(startDate))
        .where((t) => endDate == null ? true : t.endTime!.isBefore(endDate))
        .where((t) => !(projects.getProjectByID(t.projectID)?.archived == true))
        .toList();
    filteredTimers.sort((a, b) => a.startTime.compareTo(b.startTime));
    // group similar timers if that's what you're in to
    if (settingsBloc.state.exportGroupTimers &&
        !(settingsBloc.state.exportIncludeStartTime ||
            settingsBloc.state.exportIncludeEndTime)) {
      filteredTimers = timers.state.timers
          .where((t) => t.endTime != null)
          .where((t) => selectedProjects.any((p) => p?.id == t.projectID))
          .where(
              (t) => startDate == null ? true : t.startTime.isAfter(startDate))
          .where((t) => endDate == null ? true : t.endTime!.isBefore(endDate))
          .where(
              (t) => !(projects.getProjectByID(t.projectID)?.archived == true))
          .toList();
      filteredTimers.sort((a, b) => a.startTime.compareTo(b.startTime));

      // now start grouping those suckers
      final LinkedHashMap<String,
              LinkedHashMap<ProjectDescriptionPair, List<TimerEntry>>> derp =
          LinkedHashMap();
      for (TimerEntry timer in filteredTimers) {
        String date = DateFormat.yMd().format(timer.startTime);
        LinkedHashMap<ProjectDescriptionPair, List<TimerEntry>> pairedEntries =
            derp.putIfAbsent(date, () => LinkedHashMap());
        List<TimerEntry> pairedList = pairedEntries.putIfAbsent(
            ProjectDescriptionPair(timer.projectID, timer.description),
            () => <TimerEntry>[]);
        pairedList.add(timer);
      }

      // ok, now they're grouped based on date, then combined project + description pairs
      // time to get them back into a flat list
      filteredTimers = derp.values.expand(
          (LinkedHashMap<ProjectDescriptionPair, List<TimerEntry>>
              pairedEntries) {
        return pairedEntries.values.map((List<TimerEntry> groupedEntries) {
          assert(groupedEntries.isNotEmpty);

          // not a grouped entry
          if (groupedEntries.length == 1) return groupedEntries[0];

          // yes a group entry, build a dummy timer entry
          return TimerEntry.clone(groupedEntries[0],
              endTime: groupedEntries[0]
                  .startTime
                  .add(_getTotalTime(groupedEntries)));
        });
      }).toList();
    }
    return filteredTimers;
  }

  static _getTotalTime(List<TimerEntry> entries) => entries.fold<Duration>(
      const Duration(),
      (previousValue, timerEntry) =>
          previousValue + timerEntry.endTime!.difference(timerEntry.startTime));

  static List<List<String>> _preprocessData(
      ProjectsBloc projects,
      SettingsState settings,
      ExportLanguage language,
      List<TimerEntry> filteredTimers,
      _DurationFormat durationFormat,
      bool compactStartEndTimes) {
    final (:tr, :locale) = language;

    List<String> headers = [];
    if (settings.exportIncludeDate) {
      headers.add(tr.date);
    }
    if (settings.exportIncludeProject) {
      headers.add(tr.project);
    }
    if (settings.exportIncludeDescription) {
      headers.add(tr.description);
    }
    if (settings.exportIncludeProjectDescription) {
      headers.add(tr.combinedProjectDescription);
    }
    if (settings.exportIncludeStartTime) {
      headers.add(tr.startTime);
    }
    if (settings.exportIncludeEndTime) {
      headers.add(tr.endTime);
    }
    if (settings.exportIncludeDurationHours) {
      headers.add(tr.timeH);
    }
    if (settings.exportIncludeNotes) {
      headers.add(tr.notes);
    }

    return <List<String>>[headers].followedBy(filteredTimers.map((timer) {
      List<String> row = [];
      if (settings.exportIncludeDate) {
        row.add(DateFormat.yMd(locale).format(timer.startTime));
      }
      if (settings.exportIncludeProject) {
        row.add(projects.getProjectByID(timer.projectID)?.name ?? "");
      }
      if (settings.exportIncludeDescription) {
        row.add(timer.description ?? "");
      }
      if (settings.exportIncludeProjectDescription) {
        row.add(
            "${projects.getProjectByID(timer.projectID)?.name ?? ""}: ${timer.description ?? ""}");
      }
      if (settings.exportIncludeStartTime) {
        if (compactStartEndTimes) {
          row.add(DateFormat.jm(locale).format(timer.startTime));
        } else {
          row.add(timer.startTime.toUtc().toIso8601String());
        }
      }
      if (settings.exportIncludeEndTime) {
        if (compactStartEndTimes) {
          final duration = timer.endTime!.difference(timer.startTime);
          final dayIndicator = duration.inDays > 0
              ? " ${tr.plusXDays(duration.inDays)}"
              : "";
          row.add(DateFormat.jm(locale).format(timer.endTime!) + dayIndicator);
        } else {
          row.add(timer.endTime!.toUtc().toIso8601String());
        }
      }
      if (settings.exportIncludeDurationHours) {
        final duration = timer.endTime!.difference(timer.startTime);
        row.add(_formatDuration(duration, durationFormat));
      }
      if (settings.exportIncludeNotes) {
        row.add(timer.notes?.trim() ?? "");
      }
      return row;
    })).toList();
  }

  static String _formatDuration(Duration duration, _DurationFormat format) {
    switch (format) {
      case _DurationFormat.decimal:
        return (duration.inSeconds.toDouble() / 3600.0).toStringAsFixed(4);
      case _DurationFormat.time:
        return duration.toString().split('.').first;
      case _DurationFormat.both:
        return "${duration.toString().split('.').first} (${(duration.inSeconds.toDouble() / 3600.0).toStringAsFixed(4)} h.)";
    }
  }

  static String toCSVString(
      mat.BuildContext context, List<TimerEntry> filteredTimers) {
    return const CsvEncoder(quoteMode: QuoteMode.always).convert(
        _preprocessData(
            BlocProvider.of<ProjectsBloc>(context),
            BlocProvider.of<SettingsBloc>(context).state,
            _appLanguage(L10N.of(context)),
            filteredTimers,
            _DurationFormat.decimal,
            false));
  }

  static ExportLanguage _appLanguage(L10N l10n) =>
      (tr: l10n.tr, locale: l10n.locale.languageCode);

  /// The language of a PDF's labels and dates: the app's, or English if the
  /// PDF's [font] lacks its letters (it only has Latin ones).
  @visibleForTesting
  static Future<ExportLanguage> pdfLanguage(L10N l10n, ByteData font) async {
    final glyphs = TtfParser(font).charToGlyphIndexMap;
    final tr = l10n.tr;
    final labels =
        tr.summaryReport + tr.dateRange + tr.totalHours + tr.timetable;
    if (labels.runes.every(glyphs.containsKey)) return _appLanguage(l10n);
    return (
      tr: await FluentL10NProvider.load(const mat.Locale('en')),
      locale: 'en',
    );
  }

  /// The rows of a PDF's table, starting with the headers.
  @visibleForTesting
  static List<List<String>> pdfRows(
          ProjectsBloc projects,
          SettingsState settings,
          ExportLanguage language,
          List<TimerEntry> filteredTimers) =>
      _preprocessData(projects, settings, language, filteredTimers,
          _DurationFormat.time, true);

  static Future<Document> toPDF(mat.BuildContext context, DateTime? startDate,
      DateTime endDate, List<TimerEntry> filteredTimers) async {
    final projects = BlocProvider.of<ProjectsBloc>(context);
    // the settings from before the fonts load, which [filteredTimers] fit
    final settings = BlocProvider.of<SettingsBloc>(context).state;
    final l10n = L10N.of(context);

    final regularFontData =
        await rootBundle.load('fonts/PublicSans-Regular.ttf');
    final language = await pdfLanguage(l10n, regularFontData);
    final (:tr, :locale) = language;

    final data = pdfRows(projects, settings, language, filteredTimers);
    final total = _getTotalTime(filteredTimers);

    final regularFont = Font.ttf(regularFontData);
    final boldFont =
        Font.ttf(await rootBundle.load('fonts/PublicSans-Bold.ttf'));

    const textStyleBody =
        TextStyle(fontWeight: FontWeight.normal, fontSize: 11); //12
    final textStyleBodyBold =
        textStyleBody.copyWith(fontWeight: FontWeight.bold);
    final textStyleBodySubtleBold = textStyleBody.copyWith(fontSize: 9); //10
    final textStyleBodySubtle =
        textStyleBodySubtleBold.copyWith(color: PdfColor.fromHex("#666666"));

    final textStyleH1 = textStyleBody.copyWith(fontSize: 18); //24
    final textStyleH2 = textStyleBodyBold.copyWith(fontSize: 14); //16

    final pdf = Document();
    pdf.addPage(MultiPage(
        pageFormat: PdfPageFormat.a4, //TODO allow as setting
        orientation: PageOrientation.portrait, //TODO allow as setting
        theme: ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (Context context) {
          return [
            Text(tr.summaryReport, style: textStyleH1),
            SizedBox(height: 2),
            Row(children: [
              if (startDate != null)
                Text(tr.dateRange, style: textStyleBodySubtle),
              if (startDate != null)
                Text(
                    " ${DateFormat.yMMMd(locale).format(startDate)}–${DateFormat.yMMMd(locale).format(endDate)}",
                    style: textStyleBodySubtleBold),
              if (startDate != null) SizedBox(width: 24),
              Text(tr.totalHours, style: textStyleBodySubtle),
              Text(" ${_formatDuration(total, _DurationFormat.both)}",
                  style: textStyleBodySubtleBold),
            ]),
            SizedBox(height: 18),
            Text(tr.timetable, style: textStyleH2),
            SizedBox(height: 6),
            TableHelper.fromTextArray(
                data: data,
                headerStyle: textStyleBodyBold,
                headerAlignment: AlignmentDirectional.bottomStart,
                cellAlignment: AlignmentDirectional.topStart,
                border: TableBorder.all(style: BorderStyle.none),
                cellPadding: const EdgeInsetsDirectional.only(end: 8)),
          ];
        }));
    return pdf;
  }
}

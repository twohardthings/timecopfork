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

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timecop/blocs/projects/bloc.dart';
import 'package:timecop/blocs/settings/settings_bloc.dart';
import 'package:timecop/blocs/timers/bloc.dart';
import 'package:timecop/models/project.dart';
import 'package:timecop/models/timer_entry.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final ProjectsBloc projectsBloc;
  final SettingsBloc settingsBloc;
  final TimersBloc timersBloc;
  late final List<StreamSubscription<Object>> _subscriptions;

  /// Whether the user picked the project for the next timer. The default
  /// project never replaces their choice.
  bool _projectPicked = false;

  DashboardBloc(this.projectsBloc, this.settingsBloc, this.timersBloc)
      : super(DashboardState(
            "",
            _defaultProject(projectsBloc, settingsBloc, timersBloc),
            false,
            settingsBloc.getFilterStartDate(),
            null,
            const <int>[],
            null)) {
    on<DescriptionChangedEvent>((event, emit) {
      emit(DashboardState(
          event.description!,
          state.newProject,
          false,
          state.filterStart,
          state.filterEnd,
          state.hiddenProjects,
          state.searchString));
    });

    on<ProjectChangedEvent>((event, emit) {
      _projectPicked = true;
      emit(DashboardState(
          state.newDescription,
          event.project,
          false,
          state.filterStart,
          state.filterEnd,
          state.hiddenProjects,
          state.searchString));
    });

    on<DefaultProjectChangedEvent>((event, emit) {
      if (_projectPicked) return;
      _emitProject(emit);
    });

    on<ProjectRemovedEvent>((event, emit) {
      _projectPicked = false;
      _emitProject(emit);
    });

    on<TimerWasStartedEvent>((event, emit) {
      _projectPicked = false;
      emit(DashboardState("", _projectAfterStart, true, state.filterStart,
          state.filterEnd, state.hiddenProjects, state.searchString));
    });

    on<ResetEvent>((event, emit) {
      emit(DashboardState("", _projectAfterStart, false, state.filterStart,
          state.filterEnd, state.hiddenProjects, state.searchString));
    });

    on<FilterStartChangedEvent>((event, emit) {
      final filterStart = event.filterStart;
      DateTime? end = state.filterEnd;
      if (end != null && filterStart != null && filterStart.isAfter(end)) {
        end = filterStart.add(const Duration(
            hours: 23, minutes: 59, seconds: 59, milliseconds: 999));
      }

      emit(DashboardState(state.newDescription, state.newProject, false,
          event.filterStart, end, state.hiddenProjects, state.searchString));
    });

    on<FilterEndChangedEvent>((event, emit) {
      emit(DashboardState(
          state.newDescription,
          state.newProject,
          false,
          state.filterStart,
          event.filterEnd,
          state.hiddenProjects,
          state.searchString));
    });

    on<FilterProjectsChangedEvent>((event, emit) {
      emit(DashboardState(
          state.newDescription,
          state.newProject,
          false,
          state.filterStart,
          state.filterEnd,
          event.projects,
          state.searchString));
    });

    on<SearchChangedEvent>((event, emit) {
      emit(DashboardState(
          state.newDescription,
          state.newProject,
          false,
          state.filterStart,
          state.filterEnd,
          state.hiddenProjects,
          event.search));
    });

    var timers = timersBloc.state.timers;
    var newest = _newestTimer(timersBloc);
    _subscriptions = [
      projectsBloc.stream.listen((_) => _updateDefaultProject()),
      settingsBloc.stream.listen((_) => _updateDefaultProject()),
      timersBloc.stream.listen((state) {
        // The timers bloc emits every second to update the clock, with the
        // same list. Don't search a long history each time.
        if (identical(state.timers, timers)) return;
        timers = state.timers;

        // It also emits before it has a timer that was just started. The
        // default is only new with a new last timer or project.
        final previous = newest;
        newest = _newestTimer(timersBloc);
        if (newest?.id != previous?.id ||
            newest?.projectID != previous?.projectID) {
          _updateDefaultProject();
        }
      }),
    ];
  }

  @override
  Future<void> close() async {
    await Future.wait(_subscriptions.map((s) => s.cancel()));
    return super.close();
  }

  /// The timer that was created last, even if start times were edited.
  static TimerEntry? _newestTimer(TimersBloc timersBloc) {
    TimerEntry? newest;
    for (final timer in timersBloc.state.timers) {
      if (newest == null || timer.id > newest.id) newest = timer;
    }
    return newest;
  }

  /// The project of the newest timer if the user wants it preselected,
  /// otherwise no project.
  static Project? _defaultProject(ProjectsBloc projectsBloc,
      SettingsBloc settingsBloc, TimersBloc timersBloc) {
    if (!settingsBloc.state.preselectLastProject) return null;
    final project =
        projectsBloc.getProjectByID(_newestTimer(timersBloc)?.projectID);
    return project?.archived == true ? null : project;
  }

  /// The timer that was just started had this project, so it's the new default.
  Project? get _projectAfterStart =>
      settingsBloc.state.preselectLastProject ? state.newProject : null;

  void _emitProject(Emitter<DashboardState> emit) {
    emit(DashboardState(
        state.newDescription,
        _defaultProject(projectsBloc, settingsBloc, timersBloc),
        state.timerWasStarted,
        state.filterStart,
        state.filterEnd,
        state.hiddenProjects,
        state.searchString));
  }

  void _updateDefaultProject() {
    if (!_projectPicked) add(const DefaultProjectChangedEvent());
  }
}

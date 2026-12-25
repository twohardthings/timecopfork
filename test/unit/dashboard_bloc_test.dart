import 'package:flutter_test/flutter_test.dart';
import 'package:timecop/blocs/projects/bloc.dart';
import 'package:timecop/blocs/settings/bloc.dart';
import 'package:timecop/blocs/timers/bloc.dart';
import 'package:timecop/models/timer_entry.dart';
import 'package:timecop/screens/dashboard/bloc/dashboard_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late ProjectsBloc projects;
  late SettingsBloc settings;
  late TimersBloc timers;
  late DashboardBloc bloc;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 10));

  setUp(() async {
    final data = await sampleData(withRunningTimer: true);
    final provider = InMemorySettingsProvider()
      ..values['preselectLastProject'] = true;
    projects = ProjectsBloc(data);
    settings = SettingsBloc(provider, data);
    timers = TimersBloc(data, provider, RecordingNotificationsProvider());
    // like in the app, the dashboard exists before anything is loaded
    bloc = DashboardBloc(projects, settings, timers);
    settings.add(LoadSettingsFromRepository());
    timers.add(LoadTimers());
    projects.add(LoadProjects());
    await settle();
  });

  tearDown(() async {
    await bloc.close();
    await timers.close();
    await settings.close();
    await projects.close();
  });

  test('the last project is selected once everything is loaded', () {
    expect(bloc.state.newProject?.name, 'Time Cop');
  });

  test('starting with "one timer at a time" does not bring back the previous '
      'project', () async {
    final admin = projects.state.projects.firstWhere(
      (p) => p.name == 'Administration',
    );
    bloc.add(ProjectChangedEvent(admin));
    await settle();

    final selected = <String?>[];
    final subscription = bloc.stream.listen(
      (s) => selected.add(s.newProject?.name),
    );
    // stopping the other timers emits before the new timer exists
    bloc.add(const TimerWasStartedEvent());
    timers.add(const StopAllTimers());
    await settle();
    timers.add(CreateTimer(description: 'New', project: admin));
    await settle();
    await subscription.cancel();
    expect(selected.toSet(), {'Administration'});
  });

  test(
    'correcting the project of the last timer changes the default',
    () async {
      final last = timers.state.timers.last;
      final admin = projects.state.projects.firstWhere(
        (p) => p.name == 'Administration',
      );
      timers.add(EditTimer(TimerEntry.clone(last, projectID: admin.id)));
      await settle();
      expect(bloc.state.newProject, admin);
    },
  );
}

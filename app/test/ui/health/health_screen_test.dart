import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pms/data/models/health_status.dart';
import 'package:pms/data/repositories/health_repository.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/health/health_screen.dart';

class _MockHealthRepository extends Mock implements HealthRepository;

const _allOk = HealthStatus(databaseOk: true, postgisOk: true);

Widget _screenWith(HealthRepository repository) {
  return ProviderScope(
    overrides: [healthRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HealthScreen(),
    ),
  );
}

void main() {
  late _MockHealthRepository repository;

  setUp(() => repository = _MockHealthRepository());

  testWidgets('shows a spinner while loading, then every check', (
    tester,
  ) async {
    final pending = Completer<HealthStatus>();
    when(() => repository.fetch()).thenAnswer((_) => pending.future);

    await tester.pumpWidget(_screenWith(repository));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(_allOk);
    await tester.pumpAndSettle();

    expect(find.text('Database'), findsOneWidget);
    expect(find.text('PostGIS'), findsOneWidget);
    expect(find.text('OK'), findsNWidgets(3));
  });

  testWidgets('marks the database unavailable when the API says so', (
    tester,
  ) async {
    when(() => repository.fetch()).thenAnswer(
      (_) async => const HealthStatus(databaseOk: false, postgisOk: false),
    );

    await tester.pumpWidget(_screenWith(repository));
    await tester.pumpAndSettle();

    expect(find.text('Unavailable'), findsNWidgets(2));
  });

  testWidgets('shows an error and recovers after Retry', (tester) async {
    var calls = 0;
    when(() => repository.fetch()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw Exception('server unreachable');
      return _allOk;
    });

    await tester.pumpWidget(_screenWith(repository));
    await tester.pumpAndSettle();
    expect(find.text("Can't reach the server."), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('OK'), findsNWidgets(3));
    expect(calls, 2);
  });
}

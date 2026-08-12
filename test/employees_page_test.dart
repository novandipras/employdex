import 'dart:async';

import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/core/theme/theme_controller.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employees_page/employees_page.dart';
import 'package:employ_dex/features/employee/presentation/widgets/favorite_button/favorite_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'helpers/fake_employee_repository.dart';

void main() {
  testWidgets('menampilkan AppBar, daftar, dan menyimpan favorit', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository();
    await _pumpEmployeesPage(tester, repository);

    expect(find.text('Daftar Karyawan'), findsOneWidget);
    expect(find.text('Ayu Putri'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.byType(FavoriteButton), findsNWidgets(3));

    await tester.tap(find.byType(FavoriteButton).first);
    await _pumpFrames(tester);
    expect(repository.favoriteIds, {1});
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('tombol matahari dan bulan menyimpan pilihan dark mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final themeController = ThemeController(preferences);
    addTearDown(themeController.dispose);

    final repository = FakeEmployeeRepository();
    final bloc = EmployeeBloc(repository)..add(const EmployeesRequested());
    addTearDown(() => unawaited(bloc.close()));

    await tester.pumpWidget(
      ThemeControllerScope(
        controller: themeController,
        child: AnimatedBuilder(
          animation: themeController,
          builder: (context, child) => MaterialApp(
            themeMode: themeController.themeMode,
            home: BlocProvider.value(value: bloc, child: const EmployeesPage()),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pump();

    expect(preferences.getBool('is_dark_mode'), isTrue);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });

  testWidgets('menampilkan skeleton saat daftar masih dimuat', (tester) async {
    final completer = Completer<EmployeePage>();
    final repository = FakeEmployeeRepository(
      employeesHandler: (skip, limit, query) => completer.future,
    );
    final bloc = EmployeeBloc(repository)..add(const EmployeesRequested());
    addTearDown(() => unawaited(bloc.close()));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: const EmployeesPage()),
      ),
    );
    await tester.pump();
    expect(
      find.byWidgetPredicate((widget) => widget is Skeletonizer),
      findsWidgets,
    );

    completer.complete(
      const EmployeePage(employees: sampleEmployees, total: 3),
    );
    await _pumpFrames(tester);
    expect(find.text('Ayu Putri'), findsOneWidget);
  });

  testWidgets('menampilkan empty state', (tester) async {
    final repository = FakeEmployeeRepository(
      employeesHandler: (skip, limit, query) async =>
          const EmployeePage(employees: [], total: 0),
    );
    await _pumpEmployeesPage(tester, repository);

    expect(find.text('Karyawan tidak ditemukan'), findsOneWidget);
  });

  testWidgets('menampilkan no internet lalu dapat mencoba lagi', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository()
      ..listError = const NetworkException();
    await _pumpEmployeesPage(tester, repository);

    expect(find.text('Koneksi terputus'), findsOneWidget);
    repository.listError = null;
    await tester.tap(find.text('Coba lagi'));
    await _pumpFrames(tester);
    expect(find.text('Ayu Putri'), findsOneWidget);
  });

  testWidgets('menampilkan server error', (tester) async {
    final repository = FakeEmployeeRepository()
      ..listError = const ServerException();
    await _pumpEmployeesPage(tester, repository);

    expect(find.text('Terjadi kesalahan'), findsOneWidget);
    expect(find.textContaining('Silakan coba lagi'), findsOneWidget);
  });

  testWidgets('search menunggu debounce lalu memanggil API', (tester) async {
    final repository = FakeEmployeeRepository();
    await _pumpEmployeesPage(tester, repository);

    await tester.enterText(find.byType(TextField), 'Ayu');
    await tester.pump(const Duration(milliseconds: 399));
    expect(repository.requests, hasLength(1));

    await tester.pump(const Duration(milliseconds: 1));
    await _pumpFrames(tester);
    expect(repository.requests, hasLength(2));
    expect(repository.requests.last.query, 'Ayu');
  });

  testWidgets('pull-to-refresh tetap aktif saat list pendek', (tester) async {
    final repository = FakeEmployeeRepository(
      employees: sampleEmployees.take(1).toList(),
    );
    await _pumpEmployeesPage(tester, repository);

    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.physics, isA<AlwaysScrollableScrollPhysics>());

    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await _pumpFrames(tester);
    expect(repository.requests, hasLength(2));
  });

  testWidgets('error saat data sudah tampil menampilkan tombol retry', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository(
      employeesHandler: (skip, limit, query) async => EmployeePage(
        employees: sampleEmployees.skip(skip).take(2).toList(),
        total: sampleEmployees.length,
      ),
    );
    final bloc = await _pumpEmployeesPage(tester, repository);

    repository.listError = const NetworkException();
    bloc.add(const MoreEmployeesRequested());
    await _pumpFrames(tester);

    expect(find.text('Coba lagi'), findsOneWidget);

    repository.listError = null;
    tester.widget<SnackBarAction>(find.byType(SnackBarAction)).onPressed();
    await _pumpFrames(tester);

    expect(repository.requests, hasLength(3));
  });
}

Future<EmployeeBloc> _pumpEmployeesPage(
  WidgetTester tester,
  FakeEmployeeRepository repository,
) async {
  final bloc = EmployeeBloc(repository)..add(const EmployeesRequested());
  addTearDown(() => unawaited(bloc.close()));
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(value: bloc, child: const EmployeesPage()),
    ),
  );
  await _pumpFrames(tester);
  return bloc;
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

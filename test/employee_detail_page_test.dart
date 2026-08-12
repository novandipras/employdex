import 'dart:async';

import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_detail_bloc/employee_detail_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employee_detail_page/employee_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'helpers/fake_employee_repository.dart';

void main() {
  tearDown(() => getIt.reset());

  testWidgets('menampilkan informasi, favorit, dan pull-to-refresh', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository(
      detailEmployee: sampleEmployees.first,
    );
    await _pumpEmployeeDetailPage(tester, repository);

    expect(find.text('Detail Karyawan'), findsOneWidget);
    expect(find.text('Ayu Putri'), findsOneWidget);
    expect(find.text('ayu@example.com'), findsOneWidget);
    expect(find.text('Jakarta, Indonesia'), findsOneWidget);
    expect(find.text('1995-08-17'), findsOneWidget);
    expect(find.text('EmployDex'), findsOneWidget);

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(repository.favoriteIds, {1});

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(repository.detailCalls, 2);
  });

  testWidgets('menampilkan skeleton saat detail masih dimuat', (tester) async {
    final completer = Completer<void>();
    final repository = FakeEmployeeRepository()
      ..detailEmployee = sampleEmployees.first;
    repository.detailError = null;
    final delayedRepository = DelayedDetailRepository(repository, completer);

    await getIt.reset();
    getIt.registerFactory(() => EmployeeDetailBloc(delayedRepository));
    await tester.pumpWidget(
      const MaterialApp(home: EmployeeDetailPage(employeeId: 1)),
    );
    await tester.pump();

    expect(
      find.byWidgetPredicate((widget) => widget is Skeletonizer),
      findsOneWidget,
    );
    completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ayu Putri'), findsOneWidget);
  });

  testWidgets('menampilkan no internet lalu dapat mencoba lagi', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository()
      ..detailError = const NetworkException();
    await _pumpEmployeeDetailPage(tester, repository);

    expect(find.text('Koneksi terputus'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    repository.detailError = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Ayu Putri'), findsOneWidget);
  });

  testWidgets('menampilkan error server', (tester) async {
    final repository = FakeEmployeeRepository()
      ..detailError = const ServerException();
    await _pumpEmployeeDetailPage(tester, repository);

    expect(find.text('Terjadi kesalahan'), findsOneWidget);
    expect(find.text('Detail karyawan tidak dapat dimuat.'), findsOneWidget);
  });

  testWidgets('error refresh saat data tampil menampilkan tombol retry', (
    tester,
  ) async {
    final repository = FakeEmployeeRepository(
      detailEmployee: sampleEmployees.first,
    );
    await _pumpEmployeeDetailPage(tester, repository);

    repository.detailError = const NetworkException();
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.text('Coba lagi'), findsOneWidget);

    repository.detailError = null;
    tester.widget<SnackBarAction>(find.byType(SnackBarAction)).onPressed();
    await tester.pumpAndSettle();

    expect(repository.detailCalls, 3);
  });
}

Future<void> _pumpEmployeeDetailPage(
  WidgetTester tester,
  FakeEmployeeRepository repository,
) async {
  await getIt.reset();
  getIt.registerFactory(() => EmployeeDetailBloc(repository));
  await tester.pumpWidget(
    const MaterialApp(home: EmployeeDetailPage(employeeId: 1)),
  );
  await tester.pumpAndSettle();
}

class DelayedDetailRepository extends FakeEmployeeRepository {
  DelayedDetailRepository(this.delegate, this.completer);

  final FakeEmployeeRepository delegate;
  final Completer<void> completer;

  @override
  Future<Employee> getEmployee(int employeeId) async {
    await completer.future;
    return delegate.getEmployee(employeeId);
  }
}

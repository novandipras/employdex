import 'package:employ_dex/core/navigation/app_router.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employee_detail_page/employee_detail_page.dart';
import 'package:employ_dex/features/employee/presentation/pages/employees_page/employees_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('membuat route daftar karyawan dengan EmployeeBloc', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final route =
        AppRouter.generateRoute(
              const RouteSettings(name: EmployeesPage.routeName),
            )
            as MaterialPageRoute<void>;

    final page = route.builder(context);

    expect(page, isA<BlocProvider<EmployeeBloc>>());
  });

  testWidgets('membuat route detail dengan employee ID', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final route =
        AppRouter.generateRoute(
              const RouteSettings(
                name: EmployeeDetailPage.routeName,
                arguments: 7,
              ),
            )
            as MaterialPageRoute<void>;

    final page = route.builder(context) as EmployeeDetailPage;

    expect(page.employeeId, 7);
  });

  testWidgets('menampilkan fallback untuk route tidak valid', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final route =
        AppRouter.generateRoute(
              const RouteSettings(
                name: EmployeeDetailPage.routeName,
                arguments: '7',
              ),
            )
            as MaterialPageRoute<void>;

    await tester.pumpWidget(MaterialApp(home: route.builder(context)));

    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
  });
}

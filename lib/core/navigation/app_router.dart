import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employee_detail_page/employee_detail_page.dart';
import 'package:employ_dex/features/employee/presentation/pages/employees_page/employees_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    if (settings.name == EmployeesPage.routeName) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (context) => BlocProvider(
          create: (context) =>
              getIt<EmployeeBloc>()..add(const EmployeesRequested()),
          child: const EmployeesPage(),
        ),
      );
    } else if (settings.name == EmployeeDetailPage.routeName &&
        settings.arguments is int) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (context) =>
            EmployeeDetailPage(employeeId: settings.arguments! as int),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) =>
          const Scaffold(body: Center(child: Text('Halaman tidak ditemukan'))),
    );
  }
}

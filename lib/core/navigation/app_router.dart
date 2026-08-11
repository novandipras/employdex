import 'package:employ_dex/features/employee/presentation/pages/employee_detail_page/employee_detail_page.dart';
import 'package:flutter/material.dart';

abstract final class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    if (settings.name == EmployeeDetailPage.routeName &&
        settings.arguments is int) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            EmployeeDetailPage(employeeId: settings.arguments! as int),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Halaman tidak ditemukan'))),
    );
  }
}

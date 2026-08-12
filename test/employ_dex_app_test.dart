import 'package:employ_dex/core/app/employ_dex_app.dart';
import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_employee_repository.dart';

void main() {
  tearDown(() => getIt.reset());

  testWidgets('EmployDexApp membuka daftar karyawan sebagai initial route', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _registerAppDependencies();

    await tester.pumpWidget(const EmployDexApp());
    await _pumpFrames(tester);

    expect(find.text('Daftar Karyawan'), findsOneWidget);
    expect(find.text('Ayu Putri'), findsOneWidget);
  });

  testWidgets('EmployDexApp membaca dark mode dari SharedPreferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'is_dark_mode': true});
    await _registerAppDependencies();

    await tester.pumpWidget(const EmployDexApp());
    await _pumpFrames(tester);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });
}

Future<void> _registerAppDependencies() async {
  await getIt.reset();
  final preferences = await SharedPreferences.getInstance();
  final repository = FakeEmployeeRepository();

  getIt
    ..registerSingleton(preferences)
    ..registerFactory(() => EmployeeBloc(repository));
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/core/navigation/app_router.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employees_page/employees_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const EmployDexApp());
}

class EmployDexApp extends StatelessWidget {
  const EmployDexApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF3157D5);

    return MaterialApp(
      title: 'EmployDex',
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppRouter.generateRoute,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: BlocProvider(
        create: (_) => getIt<EmployeeBloc>()..add(const EmployeesRequested()),
        child: const EmployeesPage(),
      ),
    );
  }
}

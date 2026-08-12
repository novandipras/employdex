import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/core/navigation/app_router.dart';
import 'package:employ_dex/core/theme/theme_controller.dart';
import 'package:employ_dex/features/employee/presentation/pages/employees_page/employees_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const EmployDexApp());
}

class EmployDexApp extends StatefulWidget {
  const EmployDexApp({super.key});

  @override
  State<EmployDexApp> createState() => _EmployDexAppState();
}

class _EmployDexAppState extends State<EmployDexApp> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController = ThemeController(getIt<SharedPreferences>());
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF3157D5);

    return ThemeControllerScope(
      controller: _themeController,
      child: AnimatedBuilder(
        animation: _themeController,
        builder: (context, child) => MaterialApp(
          title: 'EmployDex',
          debugShowCheckedModeBanner: false,
          initialRoute: EmployeesPage.routeName,
          onGenerateRoute: AppRouter.generateRoute,
          themeMode: _themeController.themeMode,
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
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: brand,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF101216),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1C1F26),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

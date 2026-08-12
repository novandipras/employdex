import 'package:employ_dex/core/app/employ_dex_app.dart';
import 'package:employ_dex/core/di/injection.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const EmployDexApp());
}

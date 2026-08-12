import 'package:employ_dex/core/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeController', () {
    test('membaca dark mode dari SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({'is_dark_mode': true});
      final preferences = await SharedPreferences.getInstance();
      final controller = ThemeController(preferences);
      addTearDown(controller.dispose);

      expect(controller.themeMode, ThemeMode.dark);
      expect(controller.isDarkMode, isTrue);
    });

    test('toggleTheme menyimpan pilihan theme', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final controller = ThemeController(preferences);
      addTearDown(controller.dispose);

      await controller.toggleTheme();

      expect(controller.themeMode, ThemeMode.dark);
      expect(preferences.getBool('is_dark_mode'), isTrue);

      await controller.toggleTheme();

      expect(controller.themeMode, ThemeMode.light);
      expect(preferences.getBool('is_dark_mode'), isFalse);
    });
  });
}

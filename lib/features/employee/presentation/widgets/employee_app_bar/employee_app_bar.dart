import 'package:employ_dex/core/theme/theme_controller.dart';
import 'package:flutter/material.dart';

class EmployeeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EmployeeAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showThemeToggle = false,
  });

  final String title;
  final List<Widget>? actions;
  final bool showThemeToggle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final controller = ThemeControllerScope.maybeOf(context);
    final themeActions = [
      if (showThemeToggle && controller != null)
        IconButton(
          tooltip: controller.isDarkMode ? 'Mode terang' : 'Mode gelap',
          icon: Icon(
            controller.isDarkMode
                ? Icons.dark_mode_rounded
                : Icons.light_mode_rounded,
          ),
          onPressed: controller.toggleTheme,
        ),
      ...?actions,
    ];

    return AppBar(
      titleSpacing: 20,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: themeActions.isEmpty ? null : themeActions,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
    );
  }
}

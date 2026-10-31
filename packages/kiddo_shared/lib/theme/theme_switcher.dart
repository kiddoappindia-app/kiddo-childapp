import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/theme_manager.dart';

class ThemeSwitcher extends StatelessWidget {
  final String? themeName;
  final IconData icon;

  const ThemeSwitcher({this.themeName, required this.icon, super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      onPressed: () {
        final theme = themeName != null
            ? themeForChildThemeId(themeName!)
            : KidDoTheme.cosmicExplorer;
        context.read<ThemeManager>().switchTheme(theme);
      },
    );
  }
}

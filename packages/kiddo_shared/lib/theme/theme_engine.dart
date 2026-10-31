import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/quest_atlas_theme.dart';

class ThemeEngine extends ChangeNotifier {
  late ThemeData _themeData;

  ThemeEngine() {
    _themeData = _buildBaseTheme();
  }

  ThemeData get themeData => _themeData;

  Future<void> toggle({String? name}) async {
    // Placeholder for runtime theme switching
    // In the future, this can switch between Light/Dark or different palettes
    notifyListeners();
  }

  ThemeData _buildBaseTheme() {
    // The child app keeps a single light Quest Atlas theme for now; the
    // activity-theme switcher continues to drive feature widgets through
    // ThemeManager/ThemeTokens independently.
    return QuestAtlasTheme.lightTheme;
  }
}

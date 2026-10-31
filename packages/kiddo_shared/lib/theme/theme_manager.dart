// Theme manager with theme meta wiring and performance presets
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';
import 'package:kiddo_shared/theme/themes/cosmic_explorer.dart';
import 'package:kiddo_shared/theme/themes/jungle_adventure.dart';
import 'package:kiddo_shared/theme/themes/ocean_discovery.dart';
import 'package:kiddo_shared/theme/themes/dreamland_fantasy.dart';
import 'package:kiddo_shared/theme/themes/future_ai_city.dart';

enum KidDoTheme {
  cosmicExplorer,
  jungleAdventure,
  oceanDiscovery,
  dreamlandFantasy,
  futureAiCity,
}

class KidDoThemeOption {
  final KidDoTheme theme;
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  const KidDoThemeOption({
    required this.theme,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

const List<KidDoThemeOption> kidDoThemeOptions = [
  KidDoThemeOption(
    theme: KidDoTheme.cosmicExplorer,
    id: 'space',
    title: 'Space Explorer',
    subtitle: 'Galactic quests and glowing skies',
    icon: Icons.rocket_launch_rounded,
  ),
  KidDoThemeOption(
    theme: KidDoTheme.jungleAdventure,
    id: 'jungle',
    title: 'Jungle Adventure',
    subtitle: 'Green trails and wild discoveries',
    icon: Icons.park_rounded,
  ),
  KidDoThemeOption(
    theme: KidDoTheme.oceanDiscovery,
    id: 'ocean',
    title: 'Ocean Discovery',
    subtitle: 'Deep-sea mysteries and bright reefs',
    icon: Icons.water_rounded,
  ),
  KidDoThemeOption(
    theme: KidDoTheme.dreamlandFantasy,
    id: 'dreamland',
    title: 'Dreamland Fantasy',
    subtitle: 'Starry nights and magical dreams',
    icon: Icons.cloud_rounded,
  ),
  KidDoThemeOption(
    theme: KidDoTheme.futureAiCity,
    id: 'ai_city',
    title: 'Future AI City',
    subtitle: 'Tech towers and neon neighborhoods',
    icon: Icons.location_city_rounded,
  ),
];

KidDoTheme themeForChildThemeId(String id) {
  return {
        'space': KidDoTheme.cosmicExplorer,
        'jungle': KidDoTheme.jungleAdventure,
        'ocean': KidDoTheme.oceanDiscovery,
        'ocean_discovery': KidDoTheme.oceanDiscovery,
        'dreamland': KidDoTheme.dreamlandFantasy,
        'winter': KidDoTheme.dreamlandFantasy,
        'ai_city': KidDoTheme.futureAiCity,
        'future_ai_city': KidDoTheme.futureAiCity,
      }[id] ??
      KidDoTheme.cosmicExplorer;
}

String themeIdOf(KidDoTheme theme) {
  return kidDoThemeOptions
      .firstWhere(
        (option) => option.theme == theme,
        orElse: () => kidDoThemeOptions.first,
      )
      .id;
}

KidDoThemeOption themeOptionFor(KidDoTheme theme) {
  return kidDoThemeOptions.firstWhere(
    (option) => option.theme == theme,
    orElse: () => kidDoThemeOptions.first,
  );
}

enum PerformancePreset { high, medium, low }

class ThemeManager extends ChangeNotifier {
  KidDoTheme _active = KidDoTheme.cosmicExplorer;
  KidDoTheme get active => _active;

  late ThemeTokens tokens;

  PerformancePreset _preset = PerformancePreset.high;
  double _particleDensity = 0.5;

  // internal maps
  final Map<KidDoTheme, ThemeTokens> _tokens = {
    KidDoTheme.cosmicExplorer: cosmicExplorerTokens,
    KidDoTheme.jungleAdventure: jungleAdventureTokens,
    KidDoTheme.oceanDiscovery: oceanDiscoveryTokens,
    KidDoTheme.dreamlandFantasy: dreamlandFantasyTokens,
    KidDoTheme.futureAiCity: futureAICityTokens,
  };

  ThemeManager() {
    _apply(_active);
    _applyPreset(_preset);
  }

  void switchTheme(KidDoTheme t) {
    _active = t;
    _apply(t);
    notifyListeners();
  }

  void _apply(KidDoTheme t) {
    tokens = _tokens[t] ?? cosmicExplorerTokens;
  }

  void setPerformancePreset(PerformancePreset preset) {
    _preset = preset;
    _applyPreset(preset);
    notifyListeners();
  }

  void _applyPreset(PerformancePreset p) {
    switch (p) {
      case PerformancePreset.high:
        _particleDensity = 0.6;
        break;
      case PerformancePreset.medium:
        _particleDensity = 0.35;
        break;
      case PerformancePreset.low:
        _particleDensity = 0.08;
        break;
    }
  }

  double get particleDensity => _particleDensity;
}

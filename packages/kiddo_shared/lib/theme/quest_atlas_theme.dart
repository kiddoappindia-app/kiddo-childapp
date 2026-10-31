import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// The Quest Atlas theme for the child app.
///
/// Every color, radius, and type value comes from the generated token file.
/// Bricolage Grotesque carries display/headline/title styles and Nunito Sans
/// carries body/label styles; no Material default (Roboto) family is left.
class QuestAtlasTheme {
  QuestAtlasTheme._();

  static final ThemeData _lightTheme = _build(_lightColorScheme);
  static final ThemeData _darkTheme = _build(_darkColorScheme);

  static ThemeData get lightTheme => _lightTheme;

  static ThemeData get darkTheme => _darkTheme;

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: KidTokens.primary,
    onPrimary: KidTokens.primaryForeground,
    primaryContainer: KidTokens.surfaceSky,
    onPrimaryContainer: KidTokens.foreground,
    secondary: KidTokens.secondary,
    onSecondary: KidTokens.secondaryForeground,
    secondaryContainer: KidTokens.muted,
    onSecondaryContainer: KidTokens.secondaryForeground,
    tertiary: KidTokens.accent,
    onTertiary: KidTokens.accentForeground,
    tertiaryContainer: KidTokens.surfaceMarigold,
    onTertiaryContainer: KidTokens.accentForeground,
    error: KidTokens.danger,
    onError: KidTokens.dangerForeground,
    errorContainer: KidTokens.surfaceCoral,
    onErrorContainer: KidTokens.foreground,
    surface: KidTokens.background,
    onSurface: KidTokens.foreground,
    surfaceDim: KidTokens.muted,
    surfaceBright: KidTokens.card,
    surfaceContainerLowest: KidTokens.card,
    surfaceContainerLow: KidTokens.card,
    surfaceContainer: KidTokens.background,
    surfaceContainerHigh: KidTokens.muted,
    surfaceContainerHighest: KidTokens.secondary,
    onSurfaceVariant: KidTokens.mutedForeground,
    outline: KidTokens.border,
    outlineVariant: KidTokens.border,
    shadow: KidTokens.foreground,
    scrim: KidTokens.foreground,
    inverseSurface: KidTokens.foreground,
    onInverseSurface: KidTokens.background,
    inversePrimary: KidTokens.info,
    surfaceTint: KidTokens.primary,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: KidDarkTokens.primary,
    onPrimary: KidDarkTokens.primaryForeground,
    primaryContainer: KidDarkTokens.surfaceSky,
    onPrimaryContainer: KidDarkTokens.foreground,
    secondary: KidDarkTokens.secondary,
    onSecondary: KidDarkTokens.secondaryForeground,
    secondaryContainer: KidDarkTokens.muted,
    onSecondaryContainer: KidDarkTokens.secondaryForeground,
    tertiary: KidDarkTokens.accent,
    onTertiary: KidDarkTokens.accentForeground,
    tertiaryContainer: KidDarkTokens.surfaceMarigold,
    onTertiaryContainer: KidDarkTokens.accentForeground,
    error: KidDarkTokens.danger,
    onError: KidDarkTokens.dangerForeground,
    errorContainer: KidDarkTokens.surfaceCoral,
    onErrorContainer: KidDarkTokens.foreground,
    surface: KidDarkTokens.background,
    onSurface: KidDarkTokens.foreground,
    surfaceDim: KidDarkTokens.background,
    surfaceBright: KidDarkTokens.card,
    surfaceContainerLowest: KidDarkTokens.background,
    surfaceContainerLow: KidDarkTokens.card,
    surfaceContainer: KidDarkTokens.card,
    surfaceContainerHigh: KidDarkTokens.popover,
    surfaceContainerHighest: KidDarkTokens.secondary,
    onSurfaceVariant: KidDarkTokens.mutedForeground,
    outline: KidDarkTokens.border,
    outlineVariant: KidDarkTokens.border,
    shadow: KidDarkTokens.background,
    scrim: KidDarkTokens.background,
    inverseSurface: KidDarkTokens.foreground,
    onInverseSurface: KidDarkTokens.background,
    inversePrimary: KidDarkTokens.info,
    surfaceTint: KidDarkTokens.primary,
  );

  static ThemeData _build(ColorScheme scheme) {
    final textTheme = _buildTextTheme(scheme);
    final cardColor = scheme.surfaceContainerLowest;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: KidTokens.fontBody,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: scheme.onPrimary,
        displayColor: scheme.onPrimary,
      ),
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: KidTokens.space6,
      ),
      primaryIconTheme: IconThemeData(
        color: scheme.onPrimary,
        size: KidTokens.space6,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: scheme.shadow,
        surfaceTintColor: cardColor,
        toolbarHeight: KidTokens.space16,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(
          color: scheme.onSurface,
          size: KidTokens.space6,
        ),
        actionsIconTheme: IconThemeData(
          color: scheme.onSurface,
          size: KidTokens.space6,
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        color: cardColor,
        shadowColor: scheme.shadow,
        surfaceTintColor: cardColor,
        elevation: 0,
        margin: const EdgeInsets.all(KidTokens.space1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KidTokens.space4,
          vertical: KidTokens.space3,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: _inputBorder(scheme.outlineVariant),
        enabledBorder: _inputBorder(scheme.outlineVariant),
        disabledBorder: _inputBorder(scheme.outlineVariant),
        focusedBorder: _inputBorder(scheme.primary, width: 2),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _filledButtonStyle(scheme, textTheme),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _filledButtonStyle(scheme, textTheme),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _outlinedButtonStyle(scheme, textTheme),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _textButtonStyle(scheme, textTheme),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        disabledColor: scheme.surfaceContainerHighest,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSecondaryContainer,
        ),
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: KidTokens.space2,
          vertical: KidTokens.space1,
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.onSurface,
        selectedTileColor: scheme.primaryContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KidTokens.space4,
          vertical: KidTokens.space2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: cardColor,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedLabelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: textTheme.labelMedium,
        elevation: 0,
        showUnselectedLabels: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: KidTokens.space16,
        backgroundColor: cardColor,
        elevation: 0,
        shadowColor: scheme.shadow,
        surfaceTintColor: cardColor,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            size: KidTokens.space6,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        actionTextColor: scheme.inversePrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: cardColor,
        shadowColor: scheme.shadow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        modalBackgroundColor: cardColor,
        surfaceTintColor: cardColor,
        elevation: 0,
        modalElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KidTokens.radiusXl),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        linearMinHeight: KidTokens.space2,
        circularTrackColor: scheme.surfaceContainerHigh,
        refreshBackgroundColor: cardColor,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return cardColor;
        }),
        checkColor: WidgetStatePropertyAll<Color>(scheme.onPrimary),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusSm),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStatePropertyAll<Color>(scheme.outline),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.onSurfaceVariant;
        }),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primaryContainer,
        selectionHandleColor: scheme.primary,
      ),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    // Give GoogleFonts the intended weight up front so it registers the
    // matching font file instead of synthetically emboldening the regular one.
    final material = ThemeData.light().textTheme;
    final displayBase = material.copyWith(
      displayLarge: material.displayLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      displayMedium: material.displayMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      displaySmall: material.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      headlineLarge: material.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: material.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: material.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleLarge: material.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: material.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: material.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
    final bodyBase = material.copyWith(
      bodyLarge: material.bodyLarge?.copyWith(fontWeight: FontWeight.w400),
      bodyMedium: material.bodyMedium?.copyWith(fontWeight: FontWeight.w400),
      bodySmall: material.bodySmall?.copyWith(fontWeight: FontWeight.w400),
      labelLarge: material.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      labelMedium: material.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: material.labelSmall?.copyWith(fontWeight: FontWeight.w600),
    );

    final displayTheme = GoogleFonts.bricolageGrotesqueTextTheme(displayBase);
    final bodyTheme = GoogleFonts.nunitoSansTextTheme(bodyBase);

    final merged = displayTheme
        .copyWith(
          bodyLarge: bodyTheme.bodyLarge,
          bodyMedium: bodyTheme.bodyMedium,
          bodySmall: bodyTheme.bodySmall,
          labelLarge: bodyTheme.labelLarge,
          labelMedium: bodyTheme.labelMedium,
          labelSmall: bodyTheme.labelSmall,
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return merged.copyWith(
      displayLarge: _style(
        merged.displayLarge,
        fontSize: KidTokens.fontSize5xl,
        fontWeight: FontWeight.w800,
        height: KidTokens.lineHeightTight,
        letterSpacing: KidTokens.fontSize5xl * KidTokens.trackingTight,
      ),
      displayMedium: _style(
        merged.displayMedium,
        fontSize: KidTokens.fontSize4xl,
        fontWeight: FontWeight.w800,
        height: KidTokens.lineHeightTight,
        letterSpacing: KidTokens.fontSize4xl * KidTokens.trackingTight,
      ),
      displaySmall: _style(
        merged.displaySmall,
        fontSize: KidTokens.fontSize3xl,
        fontWeight: FontWeight.w800,
        height: KidTokens.lineHeightTight,
        letterSpacing: KidTokens.fontSize3xl * KidTokens.trackingTight,
      ),
      headlineLarge: _style(
        merged.headlineLarge,
        fontSize: KidTokens.fontSize2xl,
        fontWeight: FontWeight.w700,
        height: KidTokens.lineHeightSnug,
        letterSpacing: KidTokens.fontSize2xl * KidTokens.trackingTight,
      ),
      headlineMedium: _style(
        merged.headlineMedium,
        fontSize: KidTokens.fontSizeXl,
        fontWeight: FontWeight.w700,
        height: KidTokens.lineHeightSnug,
        letterSpacing: KidTokens.fontSizeXl * KidTokens.trackingTight,
      ),
      headlineSmall: _style(
        merged.headlineSmall,
        fontSize: KidTokens.fontSizeLg,
        fontWeight: FontWeight.w700,
        height: KidTokens.lineHeightSnug,
      ),
      titleLarge: _style(
        merged.titleLarge,
        fontSize: KidTokens.fontSizeLg,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
      ),
      titleMedium: _style(
        merged.titleMedium,
        fontSize: KidTokens.fontSizeBase,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
      ),
      titleSmall: _style(
        merged.titleSmall,
        fontSize: KidTokens.fontSizeSm,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
      ),
      bodyLarge: _style(
        merged.bodyLarge,
        fontSize: KidTokens.fontSizeBase,
        fontWeight: FontWeight.w400,
        height: KidTokens.lineHeightNormal,
      ),
      bodyMedium: _style(
        merged.bodyMedium,
        fontSize: KidTokens.fontSizeSm,
        fontWeight: FontWeight.w400,
        height: KidTokens.lineHeightNormal,
      ),
      bodySmall: _style(
        merged.bodySmall,
        fontSize: KidTokens.fontSizeXs,
        fontWeight: FontWeight.w400,
        height: KidTokens.lineHeightNormal,
      ),
      labelLarge: _style(
        merged.labelLarge,
        fontSize: KidTokens.fontSizeSm,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
      ),
      labelMedium: _style(
        merged.labelMedium,
        fontSize: KidTokens.fontSizeXs,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
      ),
      labelSmall: _style(
        merged.labelSmall,
        fontSize: KidTokens.fontSizeXs,
        fontWeight: FontWeight.w600,
        height: KidTokens.lineHeightSnug,
        letterSpacing: KidTokens.fontSizeXs * KidTokens.trackingWide,
      ),
    );
  }

  static TextStyle? _style(
    TextStyle? base, {
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double? letterSpacing,
  }) {
    return base?.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing ?? KidTokens.trackingNormal,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static ButtonStyle _filledButtonStyle(
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.surfaceContainerHighest;
        }
        return scheme.primary;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurfaceVariant;
        }
        return scheme.onPrimary;
      }),
      elevation: const WidgetStatePropertyAll<double>(0),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(
          horizontal: KidTokens.space6,
          vertical: KidTokens.space3,
        ),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, KidTokens.space12),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        ),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  static ButtonStyle _outlinedButtonStyle(
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurfaceVariant;
        }
        return scheme.primary;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: scheme.outlineVariant);
        }
        return BorderSide(color: scheme.outline);
      }),
      elevation: const WidgetStatePropertyAll<double>(0),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(
          horizontal: KidTokens.space6,
          vertical: KidTokens.space3,
        ),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, KidTokens.space12),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        ),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  static ButtonStyle _textButtonStyle(ColorScheme scheme, TextTheme textTheme) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurfaceVariant;
        }
        return scheme.primary;
      }),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(
          horizontal: KidTokens.space4,
          vertical: KidTokens.space2,
        ),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, KidTokens.space12),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        ),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

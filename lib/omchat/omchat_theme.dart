// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// The omchat look: a terminal-flavoured dark theme (near-black panels with
// hairlines, sparse neon accents, a monospace face) laid over the upstream
// theme. Everything visual that differs from upstream is in this file; the
// upstream widgets call into it through one-line hooks.
//
// There is no light variant: the theme is dark on purpose and ignores the
// system light/dark switch. Set BRAND_THEME=material for the upstream look.
//
// Rendering cost: no blur layers larger than a badge, no shaders, and no
// animation of its own (the composer cursor blinks only while focused).

import 'package:fluffychat/config/brand.dart';
import 'package:material_ui/material_ui.dart';

import 'desktop_config.dart';
import 'omarchy_theme.dart';
import 'omchat_palette.dart';

abstract class OmchatTheme {
  static const String fontFamily = 'JetBrainsMono';
  static const BorderRadius radius = BorderRadius.all(Radius.circular(2));

  /// Rebuilds the app when the palette changes (Omarchy theme switch).
  static Listenable get changes => OmarchyTheme.current;

  static String? _mode;

  /// "material", "cyberpunk", "omarchy" or "auto" (Omarchy when present).
  static String get mode {
    final cached = _mode;
    if (cached != null) return cached;
    if (Brand.theme == 'material') return _mode = 'material';
    final configured = DesktopConfig.file['theme'];
    final mode = switch (configured) {
      'omarchy' || 'auto' || 'cyberpunk' => configured!,
      _ => Brand.theme,
    };
    if (mode == 'omarchy' || mode == 'auto') OmarchyTheme.start();
    return _mode = mode;
  }

  /// The palette in effect; null for the upstream Material look.
  static OmchatPalette? get palette => switch (mode) {
    'material' => null,
    'omarchy' || 'auto' => OmarchyTheme.current.value ?? Brand.palette,
    _ => Brand.palette,
  };

  static bool get active => palette != null;

  static bool get scanlines =>
      active && (Brand.scanlines || DesktopConfig.file['scanlines'] == 'true');

  /// [seed] is the colour picked in Settings > Style, if any.
  static OmchatPalette? paletteFor(Color? seed) {
    final palette = OmchatTheme.palette;
    return seed == null ? palette : palette?.withAccent(seed);
  }

  /// Applies the terminal style to the upstream [theme].
  static ThemeData decorate(ThemeData theme, OmchatPalette? palette) {
    if (palette == null) return theme;
    final scheme = theme.colorScheme;
    final hairline = BorderSide(color: palette.hairline);
    const shape = RoundedRectangleBorder(borderRadius: radius);
    final panel = RoundedRectangleBorder(borderRadius: radius, side: hairline);
    final panelColor = scheme.surfaceContainerLow;
    const label = TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    );
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color),
    );

    return theme.copyWith(
      textTheme: theme.textTheme.apply(fontFamily: fontFamily),
      primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: fontFamily),
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      dividerColor: palette.hairline,
      // Ripples only; the default sparkle effect is a fragment shader.
      splashFactory: InkRipple.splashFactory,
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: theme.appBarTheme.copyWith(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: palette.foreground,
        shape: Border(bottom: hairline),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: palette.foreground,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: panelColor,
        shape: panel,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: panelColor,
        shape: panel,
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        color: panelColor,
        shape: panel,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(panelColor),
          shape: WidgetStatePropertyAll(panel),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        backgroundColor: panelColor,
        modalBackgroundColor: panelColor,
        shape: panel,
      ),
      snackBarTheme: theme.snackBarTheme.copyWith(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerHighest,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: palette.foreground,
        ),
        actionTextColor: palette.secondary,
        closeIconColor: palette.dim,
        shape: panel,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: radius,
          border: Border.fromBorderSide(hairline),
        ),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          color: palette.foreground,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: inputBorder(palette.hairline),
        enabledBorder: inputBorder(palette.mix(0.22)),
        focusedBorder: inputBorder(palette.secondary),
        errorBorder: inputBorder(palette.error),
        focusedErrorBorder: inputBorder(palette.error),
        contentPadding: const EdgeInsets.all(12),
        hintStyle: TextStyle(color: palette.dim),
        labelStyle: label.copyWith(color: palette.dim),
        floatingLabelStyle: label.copyWith(color: palette.secondary),
        prefixIconColor: palette.dim,
        suffixIconColor: palette.dim,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.secondary,
        selectionColor: palette.secondary.withAlpha(70),
        selectionHandleColor: palette.secondary,
      ),
      chipTheme: theme.chipTheme.copyWith(
        backgroundColor: panelColor,
        side: hairline,
        shape: shape,
        labelStyle: label.copyWith(fontSize: 12, color: palette.foreground),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.secondaryContainer,
          foregroundColor: palette.secondary,
          elevation: 0,
          padding: const EdgeInsets.all(16),
          textStyle: label.copyWith(fontSize: 14),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: palette.secondary.withAlpha(150)),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          textStyle: label.copyWith(fontSize: 14),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accent,
          textStyle: label.copyWith(fontSize: 14),
          side: BorderSide(color: palette.accent.withAlpha(170)),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.secondary,
          textStyle: label.copyWith(fontSize: 14),
          shape: shape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: shape),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: palette.accent,
        extendedTextStyle: label.copyWith(fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.accent.withAlpha(170)),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: shape,
          side: hairline,
          iconColor: palette.foreground,
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: palette.foreground,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: shape,
        iconColor: palette.dim,
        selectedColor: palette.foreground,
        selectedTileColor: scheme.primaryContainer,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: palette.background,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: shape,
        labelTextStyle: WidgetStatePropertyAll(
          label.copyWith(fontSize: 11, color: palette.foreground),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: palette.background,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: shape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.secondary,
        linearTrackColor: palette.hairline,
        refreshBackgroundColor: panelColor,
        strokeCap: StrokeCap.butt,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: palette.accent,
        textColor: OmchatPalette.on(palette.accent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.secondary
              : palette.dim,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.secondaryContainer
              : palette.background,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.secondary.withAlpha(150)
              : palette.mix(0.3),
        ),
      ),
    );
  }

  // ---- Hooks used by upstream widgets -----------------------------------

  /// Soft outer glow for small neon elements (unread badges).
  static List<BoxShadow>? glow(Color color) => active
      ? [BoxShadow(color: color.withAlpha(150), blurRadius: 8, spreadRadius: 0)]
      : null;

  /// Headers and timestamps are upper-case, letter-spaced labels.
  static String label(String text) => active ? text.toUpperCase() : text;

  static TextStyle labelStyle(TextStyle style) =>
      active ? style.copyWith(letterSpacing: 1.1, color: palette!.dim) : style;

  /// Room state events read like source comments.
  static String comment(String text) => active ? '// $text' : text;

  /// Hairline around message panels; own messages get the cyan edge.
  static BoxBorder? bubbleBorder({required bool ownMessage}) {
    final palette = OmchatTheme.palette;
    if (palette == null) return null;
    final side = BorderSide(color: palette.hairline);
    return Border(
      top: side,
      bottom: side,
      left: ownMessage ? side : BorderSide(color: palette.mix(0.3), width: 2),
      right: ownMessage ? BorderSide(color: palette.secondary, width: 2) : side,
    );
  }

  /// Own text messages start with a prompt chevron.
  static Widget prompt({required bool show, required Widget child}) {
    final palette = OmchatTheme.palette;
    if (palette == null || !show) return child;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, top: 8),
          child: Text(
            '❯',
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.w700,
              color: palette.secondary,
            ),
          ),
        ),
        Flexible(child: child),
      ],
    );
  }

  /// Per-user hue for sender names and avatar placeholders.
  static ColorScheme? senderScheme(String name) {
    final palette = OmchatTheme.palette;
    if (palette == null) return null;
    final hue = palette.sender(name);
    return palette.colorScheme.copyWith(
      primary: hue,
      onPrimary: OmchatPalette.on(hue),
      primaryContainer: hue,
      onPrimaryContainer: OmchatPalette.on(hue),
    );
  }

  /// The composer is a command line: prompt and a block cursor.
  static Widget? composerPrompt() {
    final palette = OmchatTheme.palette;
    if (palette == null) return null;
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Text(
        '❯',
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: palette.secondary,
        ),
      ),
    );
  }

  /// Square, hairline-framed composer instead of the upstream pill.
  static ShapeBorder? get composerShape {
    final palette = OmchatTheme.palette;
    if (palette == null) return null;
    return RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: palette.hairline),
    );
  }

  static double? get cursorWidth => active ? 9 : null;
  static Radius? get cursorRadius => active ? Radius.zero : null;
  static Color? get cursorColor => palette?.secondary.withAlpha(200);
}

/// Faint static scanlines over the whole app. Off unless enabled; painted
/// once and kept as a layer, nothing animates.
class OmchatScanlines extends StatelessWidget {
  final Widget child;
  const OmchatScanlines({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    if (!OmchatTheme.scanlines) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ScanlinePainter()),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x16000000)
      ..strokeWidth = 1;
    for (var y = 0.5; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter oldDelegate) => false;
}

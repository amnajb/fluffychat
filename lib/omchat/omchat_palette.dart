// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

export 'dart:ui' show Color;

/// The handful of colours a terminal-style theme is built from. The omchat
/// terminal client has the same set (`src/theme.rs`), see COMPAT.md.
@immutable
class OmchatPalette {
  /// Primary neon: selection, unread badges, primary actions.
  final Color accent;

  /// Secondary neon: prompt chevron, focus, links.
  final Color secondary;

  /// Warnings and invitations.
  final Color warning;
  final Color error;
  final Color background;
  final Color foreground;

  /// Hues for sender names.
  final List<Color> senders;

  const OmchatPalette({
    required this.accent,
    required this.secondary,
    required this.warning,
    required this.error,
    required this.background,
    required this.foreground,
    required this.senders,
  });

  /// "Neon rain": near-black with a cool tint, hot magenta, electric cyan and
  /// sodium amber. The default omchat look. Body text is 13:1 on the
  /// background, dimmed text 5:1 (WCAG AA).
  static const cyberpunk = OmchatPalette(
    accent: Color(0xFFFF2E88),
    secondary: Color(0xFF22E0FF),
    warning: Color(0xFFFFAE1A),
    error: Color(0xFFFF4F64),
    background: Color(0xFF0A0C11),
    foreground: Color(0xFFCDD6E8),
    senders: [
      Color(0xFF22E0FF),
      Color(0xFFFF5FA2),
      Color(0xFFFFAE1A),
      Color(0xFF3DFFA2),
      Color(0xFFA78BFA),
      Color(0xFFFF7A59),
    ],
  );

  OmchatPalette withAccent(Color accent) => OmchatPalette(
    accent: accent,
    secondary: secondary,
    warning: warning,
    error: error,
    background: background,
    foreground: foreground,
    senders: senders,
  );

  Brightness get brightness => ThemeData.estimateBrightnessForColor(background);

  Color mix(double t) => Color.lerp(background, foreground, t)!;

  /// 1px separators between panels.
  Color get hairline => mix(0.13);

  /// Timestamps, comments, secondary text.
  Color get dim => mix(0.56);

  static Color on(Color color) =>
      color.computeLuminance() > 0.2 ? Colors.black : Colors.white;

  /// Same hash as the terminal client, so a palette of the same length
  /// gives the same hue for the same string.
  Color sender(String id) {
    var h = 5381;
    for (final byte in utf8.encode(id)) {
      h = ((h * 33) & 0xFFFFFFFF) ^ byte;
    }
    return senders[h % senders.length];
  }

  /// Material colour scheme whose surfaces are the theme's own background
  /// and foreground rather than tones derived from the accent.
  ColorScheme get colorScheme {
    final base = ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: accent,
      dynamicSchemeVariant: DynamicSchemeVariant.rainbow,
    );
    Color tint(Color color, double t) => Color.lerp(background, color, t)!;
    return base.copyWith(
      primary: accent,
      onPrimary: on(accent),
      primaryContainer: tint(accent, 0.22),
      onPrimaryContainer: foreground,
      secondary: secondary,
      onSecondary: on(secondary),
      secondaryContainer: tint(secondary, 0.16),
      onSecondaryContainer: foreground,
      tertiary: warning,
      onTertiary: on(warning),
      tertiaryContainer: tint(warning, 0.18),
      onTertiaryContainer: foreground,
      error: error,
      onError: on(error),
      errorContainer: tint(error, 0.22),
      onErrorContainer: foreground,
      surface: background,
      onSurface: foreground,
      onSurfaceVariant: mix(0.72),
      surfaceDim: background,
      surfaceBright: mix(0.10),
      surfaceContainerLowest: Color.lerp(background, Colors.black, 0.35),
      surfaceContainerLow: mix(0.025),
      surfaceContainer: mix(0.045),
      surfaceContainerHigh: mix(0.07),
      surfaceContainerHighest: mix(0.10),
      outline: mix(0.40),
      outlineVariant: hairline,
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: foreground,
      onInverseSurface: background,
      inversePrimary: accent,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OmchatPalette &&
      other.accent == accent &&
      other.secondary == secondary &&
      other.warning == warning &&
      other.error == error &&
      other.background == background &&
      other.foreground == foreground &&
      listEquals(other.senders, senders);

  @override
  int get hashCode =>
      Object.hash(accent, secondary, warning, error, background, foreground);
}

// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Reads the current Omarchy theme (`colors.toml`), like the omchat terminal
// client does, and re-reads it when the theme is switched. Linux only.

import 'dart:async';

import 'package:fluffychat/config/brand.dart';
import 'package:flutter/foundation.dart';

import 'desktop_config.dart';
import 'omchat_palette.dart';
import 'platform_stub.dart' if (dart.library.io) 'platform_io.dart';

abstract class OmarchyTheme {
  /// The Omarchy theme currently in effect; null when there is none.
  static final ValueNotifier<OmchatPalette?> current = ValueNotifier(null);

  static Timer? _timer;

  static String? get _colorsPath {
    final dir = DesktopConfig.configHome;
    return dir == null ? null : '$dir/omarchy/current/theme/colors.toml';
  }

  static OmchatPalette? _read() {
    final path = _colorsPath;
    final text = path == null ? null : readTextFile(path);
    if (text == null) return null;
    return parse(text);
  }

  /// Omarchy themes define accent/background/foreground plus the 16 ANSI
  /// colours (`color0`..`color15`); older ones use colour names.
  static OmchatPalette? parse(String text) {
    final colors = DesktopConfig.parseFlatToml(text);
    Color? get(List<String> keys) {
      for (final key in keys) {
        final color = Brand.parseHexColor(colors[key]);
        if (color != null) return color;
      }
      return null;
    }

    final background = get(['background']);
    final foreground = get(['foreground']);
    if (background == null || foreground == null) return null;
    final accent = get(['accent', 'color4', 'blue']) ?? Brand.accent;
    final senders = [
      get(['color6', 'cyan']),
      get(['color2', 'green']),
      get(['color3', 'yellow']),
      get(['color5', 'magenta', 'purple']),
      get(['color4', 'blue']),
      get(['color1', 'red']),
    ].whereType<Color>().toList();
    return OmchatPalette(
      accent: accent,
      secondary: get(['color6', 'cyan']) ?? accent,
      warning: get(['color3', 'yellow', 'orange']) ?? accent,
      error: get(['color1', 'red']) ?? const Color(0xFFFF4F64),
      background: background,
      foreground: foreground,
      senders: senders.length >= 3 ? senders : [accent, foreground],
    );
  }

  /// Loads the theme and keeps watching it. No-op off Linux.
  static void start() {
    if (_timer != null || _colorsPath == null) return;
    current.value = _read();
    // `current/theme` is a symlink that is swapped on theme change, so
    // re-reading the small file is more reliable than watching it.
    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => current.value = _read(),
    );
  }
}

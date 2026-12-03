// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Linux only: shares `~/.config/omchat/config.toml` and the `OMCHAT_*`
// environment variables with the omchat terminal client.

import 'package:fluffychat/config/brand.dart';

import 'platform_stub.dart' if (dart.library.io) 'platform_io.dart';

abstract class DesktopConfig {
  /// `$XDG_CONFIG_HOME` or `~/.config`; null when not on Linux.
  static String? get configHome {
    if (!isLinuxDesktop) return null;
    final xdg = environmentVariable('XDG_CONFIG_HOME');
    if (xdg != null) return xdg;
    final home = environmentVariable('HOME');
    return home == null ? null : '$home/.config';
  }

  static String get _envPrefix =>
      Brand.configDir.toUpperCase().replaceAll('-', '_');

  static Map<String, String>? _file;

  /// Top-level keys of the terminal client's config file.
  static Map<String, String> get file {
    final cached = _file;
    if (cached != null) return cached;
    final dir = configHome;
    final text = dir == null
        ? null
        : readTextFile('$dir/${Brand.configDir}/config.toml');
    return _file = text == null ? const {} : parseFlatToml(text);
  }

  static String? get homeserver {
    if (!isLinuxDesktop) return null;
    final value =
        environmentVariable('${_envPrefix}_HOMESERVER') ?? file['homeserver'];
    return value == null || value.isEmpty ? null : value;
  }

  /// "auto" (follow the Omarchy theme) or anything else (brand colours).
  static String get theme => file['theme'] ?? 'auto';

  /// Reads the `key = value` lines before the first `[table]`. That is all
  /// the config file and Omarchy's `colors.toml` use.
  static Map<String, String> parseFlatToml(String text) {
    final result = <String, String>{};
    final line = RegExp(r'^\s*([A-Za-z0-9_-]+)\s*=\s*(.*?)\s*$');
    for (final raw in text.split('\n')) {
      final trimmed = raw.trim();
      if (trimmed.startsWith('[')) break;
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final match = line.firstMatch(raw);
      if (match == null) continue;
      var value = match.group(2)!;
      final quote = value.isEmpty ? '' : value[0];
      if (quote == '"' || quote == "'") {
        final end = value.indexOf(quote, 1);
        if (end < 0) continue;
        value = value.substring(1, end);
      } else {
        final comment = value.indexOf('#');
        if (comment >= 0) value = value.substring(0, comment).trim();
      }
      result[match.group(1)!] = value;
    }
    return result;
  }
}

// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Everything product-specific lives here (and in /brand.json, which feeds
// these constants through `--dart-define-from-file` and is also read by the
// Android Gradle and Linux CMake builds). It mirrors `src/brand.rs` of the
// omchat terminal client, see COMPAT.md.
//
// Build with `scripts/omchat-build.sh`, which passes brand.json and, when
// present, the git-ignored brand.local.json (deployment values such as the
// homeserver). The defaults below only apply to a plain `flutter run`.

import 'package:fluffychat/omchat/desktop_config.dart';
import 'package:fluffychat/omchat/omchat_palette.dart';

abstract class Brand {
  /// Product name (window title, device name, notifications).
  static const String name = String.fromEnvironment(
    'BRAND_NAME',
    defaultValue: 'omchat',
  );

  /// Android applicationId / Linux application id.
  static const String appId = String.fromEnvironment(
    'BRAND_APP_ID',
    defaultValue: 'io.github.amnajb.omchat',
  );

  /// Directory name of the terminal client's config
  /// (`~/.config/<dir>/config.toml`); also the env-var prefix
  /// (`OMCHAT_HOMESERVER`).
  static const String configDir = String.fromEnvironment(
    'BRAND_CONFIG_DIR',
    defaultValue: 'omchat',
  );

  /// Homeserver URL the build is made for. Empty: the user chooses.
  static const String homeserver = String.fromEnvironment('BRAND_HOMESERVER');

  /// Skip the homeserver picker and sign in to [homeserver] directly.
  static const bool lockHomeserver = bool.fromEnvironment(
    'BRAND_LOCK_HOMESERVER',
    defaultValue: true,
  );

  /// Offer "create account" with a registration token on the homeserver.
  static const bool tokenRegistration = bool.fromEnvironment(
    'BRAND_TOKEN_REGISTRATION',
    defaultValue: true,
  );

  /// Use the system (wallpaper) colour instead of the brand accent.
  static const bool followSystemColor = bool.fromEnvironment(
    'BRAND_FOLLOW_SYSTEM_COLOR',
  );

  /// Look of the app: "cyberpunk" (the omchat terminal style, default) or
  /// "material" (unchanged upstream theme). On Linux the `theme` key of the
  /// config file selects between "cyberpunk", "omarchy" and "auto".
  static const String theme = String.fromEnvironment(
    'BRAND_THEME',
    defaultValue: 'cyberpunk',
  );

  /// Static scanline overlay; `scanlines = true` in the config file also
  /// turns it on.
  static const bool scanlines = bool.fromEnvironment('BRAND_SCANLINES');

  /// Overrides for single colours of the built-in palette (`#rrggbb`).
  static const String _accent = String.fromEnvironment('BRAND_COLOR_ACCENT');
  static const String _secondary = String.fromEnvironment(
    'BRAND_COLOR_SECONDARY',
  );
  static const String _warning = String.fromEnvironment('BRAND_COLOR_WARNING');
  static const String _background = String.fromEnvironment(
    'BRAND_COLOR_BACKGROUND',
  );
  static const String _foreground = String.fromEnvironment(
    'BRAND_COLOR_FOREGROUND',
  );

  static const String sourceUrl = String.fromEnvironment(
    'BRAND_SOURCE_URL',
    defaultValue: 'https://github.com/amnajb/fluffychat',
  );
  static const String website = String.fromEnvironment(
    'BRAND_WEBSITE',
    defaultValue: sourceUrl,
  );
  static const String privacyUrl = String.fromEnvironment(
    'BRAND_PRIVACY_URL',
    defaultValue: '$sourceUrl/blob/omchat/PRIVACY.md',
  );

  /// The brand palette: the built-in one with the overrides applied.
  static final OmchatPalette palette = OmchatPalette(
    accent: parseHexColor(_accent) ?? OmchatPalette.cyberpunk.accent,
    secondary: parseHexColor(_secondary) ?? OmchatPalette.cyberpunk.secondary,
    warning: parseHexColor(_warning) ?? OmchatPalette.cyberpunk.warning,
    error: OmchatPalette.cyberpunk.error,
    background:
        parseHexColor(_background) ?? OmchatPalette.cyberpunk.background,
    foreground:
        parseHexColor(_foreground) ?? OmchatPalette.cyberpunk.foreground,
    senders: OmchatPalette.cyberpunk.senders,
  );

  static Color get accent => palette.accent;

  /// `#rrggbb` -> opaque colour.
  static Color? parseHexColor(String? value) {
    if (value == null) return null;
    final hex = value.trim().replaceFirst('#', '');
    if (hex.length != 6) return null;
    final rgb = int.tryParse(hex, radix: 16);
    return rgb == null ? null : Color(0xFF000000 | rgb);
  }

  /// The homeserver to sign in to. Same precedence as the terminal client:
  /// `OMCHAT_HOMESERVER`, `~/.config/omchat/config.toml`, build-time value.
  static String get effectiveHomeserver =>
      DesktopConfig.homeserver ?? homeserver;

  /// Defaults for [AppSettings], keyed by the enum value name. Applied below
  /// MDM / config.json, above the upstream defaults.
  static Map<String, Object?> settingsDefaults() {
    final homeserver = effectiveHomeserver;
    return {
      'applicationName': name,
      if (homeserver.isNotEmpty) 'defaultHomeserver': homeserver,
      if (homeserver.isNotEmpty && lockHomeserver)
        'presetHomeserver': homeserver,
      'colorSchemeSeedInt': accent.toARGB32(),
      'website': website,
      'privacyPolicy': privacyUrl,
      'tos': website,
      // Must be https (OIDC client registration rejects anything else).
      'logoUrl': '$sourceUrl/raw/omchat/assets/omchat/icon.png',
      // Password sign-in, as in the terminal client and the token sign-up
      // page; the homeserver's own OAuth login stays available upstream's
      // way by turning this back on.
      'enableMatrixNativeOIDC': false,
      // The upstream update check points at upstream's releases.
      'checkForUpdates': false,
    };
  }
}

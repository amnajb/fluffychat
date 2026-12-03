# omchat (GUI)

This branch (`omchat`) is a fork of [FluffyChat](https://github.com/krille-chan/fluffychat)
that pairs with the omchat terminal client: same homeserver, same config
file, same look. Android, iOS, Windows, Linux and macOS from one code base.
Licence: AGPL-3.0-or-later, like upstream. What the two clients share is
described in [COMPAT.md](COMPAT.md).

## What differs from upstream

Everything product-specific is in a small layer; upstream files only carry
one-line hooks into it, so `git merge upstream/main` stays cheap.

| Where | What |
|---|---|
| `brand.json` | product name, application id, colours, links. Read by Dart (`--dart-define-from-file`), Gradle and CMake |
| `brand.local.json` (git-ignored) | deployment values, in practice `BRAND_HOMESERVER`. Copy `brand.local.json.example` |
| `lib/config/brand.dart` | the same values as Dart constants, plus the defaults pushed into upstream's `AppSettings` |
| `lib/omchat/omchat_theme.dart`, `omchat_palette.dart` | the terminal-style theme and its palette |
| `lib/omchat/omarchy_theme.dart`, `desktop_config.dart` | Linux: `~/.config/omchat/config.toml` and the live Omarchy theme |
| `lib/omchat/token_register_page.dart` | account creation with a registration token |
| `assets/omchat/*.svg`, `scripts/omchat-icons.sh` | icon sources and the script that renders every raster icon |
| `assets/fonts/jetbrains_mono/` | JetBrains Mono (SIL OFL 1.1, licence text next to the files) |
| `scripts/omchat-build.sh` | `flutter build` with the brand files applied |

Hooks in upstream files: `lib/config/{app_config,routes,setting_keys,themes}.dart`,
`lib/widgets/{fluffy_chat_app,theme_builder}.dart`, `lib/utils/string_color.dart`,
`lib/pages/{intro/intro_page,login/login}.dart`,
`lib/pages/chat/{chat_input_row,chat_view,input_bar}.dart`,
`lib/widgets/layouts/login_scaffold.dart`, `lib/utils/sign_in_flows/check_homeserver.dart`,
`lib/pages/chat/events/{message,state_message}.dart`,
`lib/pages/chat_list/unread_bubble.dart`, `linux/CMakeLists.txt`,
`linux/my_application.cc`, `android/app/build.gradle.kts`, `AndroidManifest.xml`,
`pubspec.yaml` (font).

### Behaviour

- **Homeserver.** With `BRAND_HOMESERVER` set and `BRAND_LOCK_HOMESERVER`
  true, the start page offers *Sign in* (straight to user name and password)
  and *Create new account* (user name, password, registration token); the
  server picker is gone. Without a homeserver the upstream flow is used.
  Sign-in is user name and password, like the terminal client; the
  homeserver's OAuth (OIDC) login is turned off by default
  (`enableMatrixNativeOIDC`).
  On Linux `OMCHAT_HOMESERVER` and `~/.config/omchat/config.toml` take
  precedence over the build-time value, as in the terminal client.
- **Theme.** Dark only; the system light/dark switch is ignored. Colours come
  from the built-in palette, or on Linux from the current Omarchy theme when
  `theme = "omarchy"` (or `"auto"`) is set in the config file; the theme is
  re-read every two seconds so a theme switch shows up live. A colour picked
  in Settings > Style replaces the accent. `scanlines = true` in the config
  file (or `BRAND_SCANLINES`) adds a static scanline overlay; off by default.
  `BRAND_THEME=material` restores the upstream look.
- **Not phoning upstream.** The update check is off, the source/issue links
  point at this repository, error reports stay opt-in as upstream.
- **Push.** Builds without `google-services.json` have no FCM; UnifiedPush
  works as upstream. The default push gateway is still upstream's.

## Building

```sh
flutter --version          # must match .fvmrc
cp brand.local.json.example brand.local.json   # set BRAND_HOMESERVER
scripts/omchat-build.sh linux      # build/linux/x64/release/bundle/omchat-desktop
scripts/omchat-build.sh apk        # build/app/outputs/flutter-apk/app-release.apk (arm64)
scripts/omchat-build.sh windows    # on Windows: build\windows\x64\runner\Release
scripts/omchat-build.sh ios        # on macOS with Xcode
scripts/omchat-build.sh macos
```

Rust (rustup) is needed on every platform for the encryption library; for
Android add `rustup target add aarch64-linux-android`.

- **Linux** needs clang, cmake, ninja, pkg-config, lld and the development
  packages of GTK 3, libsecret, jsoncpp, lzma, mpv, WebKitGTK 4.1 and
  libhandy. At run time: GTK 3, libsecret, jsoncpp, libhandy, libmpv.
- **Android** signs with `android/key.properties` (git-ignored):
  `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Keep the keystore
  outside the repository; whoever holds it can publish updates.
- **Windows** needs a Windows machine (Visual Studio with the C++ desktop
  workload) or the `omchat builds` GitHub workflow, which is manual-only.
  Not yet branded there: the window title and executable name
  (`windows/runner/main.cpp`, `Runner.rc`, `windows/CMakeLists.txt`).
- **iOS / macOS** need a Mac with Xcode and, for devices and distribution,
  an Apple developer account. Before the first build set the bundle
  identifier and team in Xcode (`ios/Runner.xcworkspace`, also the share and
  notification extensions) and the display name in `Info.plist`; they still
  carry upstream's identifiers. Then
  `scripts/omchat-build.sh ios --no-codesign` to check it compiles, and
  `scripts/omchat-build.sh ipa` for a distributable build.

## Staying current with upstream

```sh
git fetch upstream --tags
git merge v<new release>        # or upstream/main
flutter pub get && flutter analyze
```

Conflicts can only appear in the hook lines listed above.

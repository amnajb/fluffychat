# omchat: terminal client and GUI client

Two clients, one product:

| | omchat (terminal) | omchat (GUI) |
|---|---|---|
| Code | Rust, matrix-sdk, ratatui | Flutter, fork of FluffyChat (branch `omchat`), Dart matrix SDK + vodozemac |
| Platforms | Linux incl. Omarchy and Omdroid (static aarch64) | Android, iOS, Windows, Linux, macOS |
| Binary | `omchat` | `omchat-desktop` on Linux, app id `io.github.amnajb.omchat` |
| Licence | not chosen | AGPL-3.0-or-later (inherited) |

Both speak the Matrix client-server API to the same homeserver. Each is its
own device with its own encryption keys; they do not share a session or a
local store. This file is kept identical in both repositories.

## Shared brand values

| Value | Terminal (`src/brand.rs`, `Cargo.toml`) | GUI (`brand.json`, `lib/config/brand.dart`) |
|---|---|---|
| Product name | `DISPLAY_NAME`, package `name` | `BRAND_NAME` = `omchat` |
| Config directory, env prefix | package `name` -> `~/.config/omchat`, `OMCHAT_` | `BRAND_CONFIG_DIR` = `omchat` |
| Build-time homeserver | `OMCHAT_DEFAULT_HOMESERVER=... cargo build` | `BRAND_HOMESERVER` in the git-ignored `brand.local.json` |
| Application id | n/a | `BRAND_APP_ID` (Android applicationId, Linux application id) |
| Icon | `assets/omchat.svg` | `assets/omchat/icon.svg` (same drawing) |
| Palette | `Theme::cyberpunk()` in `src/theme.rs` | `OmchatPalette.cyberpunk`, overridable with `BRAND_COLOR_*` |

The deployment's homeserver URL is not in either repository's committed
defaults.

## Shared configuration

`~/.config/omchat/config.toml` (honours `XDG_CONFIG_HOME`). The GUI reads it
on Linux only; on other platforms the build-time values apply.

| Key | Terminal | GUI (Linux) |
|---|---|---|
| `homeserver` | pre-filled in the sign-in form | homeserver the app signs in to; replaces the build-time value |
| `theme` | `auto` (default): Omarchy theme if present, else terminal colours. `omarchy`: same. `terminal`. `cyberpunk`: built-in palette | absent or `cyberpunk`: built-in palette (default). `omarchy` / `auto`: follow the Omarchy theme, built-in palette if there is none. `terminal` is treated as `cyberpunk` |
| `scanlines` | ignored | `true`: static scanline overlay |
| `notifications`, `notification_preview`, `read_receipts`, `page_size`, `room_list_width` | used | ignored; the GUI has its own settings screen |

Environment: `OMCHAT_HOMESERVER` overrides the file in both clients.
Precedence in both: environment, config file, build-time value.

The Omarchy theme is `~/.config/omarchy/current/theme/colors.toml`
(`accent`, `background`, `foreground`, `color0`..`color15`). Both clients
re-read it while running.

To make the two look the same: `theme = "cyberpunk"` (terminal default is
still `auto`), or `theme = "omarchy"` on an Omarchy machine.

### Palette ("cyberpunk")

| Role | Colour |
|---|---|
| Background | `#0a0c11` (GUI panels; the terminal keeps its own background) |
| Foreground | `#cdd6e8` |
| Dimmed text | `#777d89` |
| Accent (selection, unread, primary actions) | `#ff2e88` |
| Secondary (prompt, focus, links) | `#22e0ff` |
| Warning | `#ffae1a` |
| Error | `#ff4f64` |
| Success | `#3dffa2` |
| Sender hues, in order | `#22e0ff` `#ff5fa2` `#ffae1a` `#3dffa2` `#a78bfa` `#ff7a59` |

Sender hue = `senders[h % len]` with `h = 5381; h = (h * 33) ^ byte` (32-bit
wrapping). The terminal hashes the user id, the GUI the display name, so a
person's hue matches only where those are equal.

## Feature matrix

| Feature | Terminal | GUI |
|---|---|---|
| Sign in with user name + password | yes | yes (OAuth login of the homeserver off by default) |
| Create account with registration token | `server/register.py` | in the app |
| End-to-end encryption (Olm/Megolm) | yes, on by default | yes, on by default |
| Create encrypted DM (`m.direct`) | `:dm` | yes |
| Create encrypted room, invite, join, leave | yes | yes |
| Send text, Markdown, emotes | yes (`:me`) | yes (`/me`) |
| Edits | shown; cannot send | send and show |
| Deletions (redactions) | shown; cannot send | send and show |
| Read receipts | sent; not displayed per message | sent and displayed |
| Unread counts | yes | yes |
| Replies | shown as plain messages | send and show |
| Reactions | ignored | send and show |
| Attachments | download and open; cannot send | send and show inline |
| Voice messages, stickers, polls, location | no | yes |
| Typing indicators, presence | no | yes |
| Threads | no | yes |
| Spaces | no | yes |
| Device verification, cross-signing, key backup | experimental `:recover` | yes |
| Calls | no | experimental (needs server-side LiveKit) |
| Push notifications | only while running | UnifiedPush; FCM needs an own Firebase project |
| Multiple accounts | `--data-dir` | yes |

## Interoperability check

Run on 2026-12-03 against the pilot homeserver (continuwuity) with two
throwaway accounts created with a registration token and deactivated
afterwards: account A in the terminal client, account B in the Linux GUI
build. Room: encrypted DM created by A with `:dm`.

| Check | Result |
|---|---|
| Account creation with registration token in the GUI | works |
| Password sign-in in the GUI (homeserver from `~/.config/omchat/config.toml`) | works |
| A -> B, encrypted | shown in the GUI |
| B -> A, encrypted | shown in the terminal |
| B edits a message | terminal shows the new text with `(edited)` |
| B deletes a message | terminal shows `[deleted]` |
| A's read receipt | shown on the message in the GUI |
| B's read receipt | sent (`m.read` on A's latest event, checked through the API) |
| Messages sent before B signed in again on a new device | not decryptable in the GUI, as expected without key backup or verification |

Things to know: the GUI marks messages read only while its window is
active, and a fresh GUI device cannot read history until key backup or
device verification is set up (the terminal's `:recover` is experimental).

## What the terminal client should adopt next

In order of how much a mixed conversation suffers without it:

1. **Replies**: render the quoted message above the reply (the GUI sends
   `m.in_reply_to`; today the terminal shows the bare text) and add a reply
   key.
2. **Reactions**: aggregate `m.reaction` under the message; a key to react.
3. **Sending edits and deletions** (`m.replace`, redaction) for own messages.
4. **Sending attachments**, then inline images (kitty/sixel).
5. **Device verification (SAS) and key backup**, so the GUI stops flagging
   the terminal device as unverified and history survives a reinstall.
6. **Per-message read markers** and typing indicators.
7. **Shared palette as default** once the look is settled (`theme` default
   `cyberpunk` instead of `auto`).

What the GUI still lacks relative to the terminal: reading `notifications`
and `read_receipts` from the config file, and Omdroid packaging (the GUI on
the tablet is the normal Android app).

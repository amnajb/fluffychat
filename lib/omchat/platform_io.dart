// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';

bool get isLinuxDesktop => Platform.isLinux;

String? environmentVariable(String name) {
  final value = Platform.environment[name];
  return value == null || value.isEmpty ? null : value;
}

String? readTextFile(String path) {
  try {
    return File(path).readAsStringSync();
  } catch (_) {
    return null;
  }
}

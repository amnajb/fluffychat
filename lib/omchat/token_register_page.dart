// SPDX-FileCopyrightText: 2026 omchat contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Account creation on a homeserver that hands out registration tokens
// (`m.login.registration_token`), which is how omchat servers are set up.

import 'package:fluffychat/config/brand.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/localized_exception_extension.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/layouts/login_scaffold.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

class TokenRegisterPage extends StatefulWidget {
  const TokenRegisterPage({super.key});

  @override
  State<TokenRegisterPage> createState() => _TokenRegisterPageState();
}

class _TokenRegisterPageState extends State<TokenRegisterPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _token = TextEditingController();
  bool _loading = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final username = _username.text.trim();
    final password = _password.text;
    final token = _token.text.trim();
    final l10n = L10n.of(context);
    if (username.isEmpty) {
      return setState(() => _error = l10n.pleaseEnterYourUsername);
    }
    if (password.isEmpty) {
      return setState(() => _error = l10n.pleaseEnterYourPassword);
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = await Matrix.of(context).getLoginClient();
      var homeserver = Uri.parse(Brand.effectiveHomeserver);
      if (homeserver.scheme.isEmpty) {
        homeserver = Uri.https(Brand.effectiveHomeserver, '');
      }
      await client.checkHomeserver(homeserver);

      // First request without auth to open a user-interactive auth session.
      String? session;
      try {
        await client.register(
          username: username,
          password: password,
          initialDeviceDisplayName: PlatformInfos.appDisplayName,
        );
      } on MatrixException catch (e) {
        session = e.session;
        if (session == null) rethrow;
        await client.register(
          username: username,
          password: password,
          initialDeviceDisplayName: PlatformInfos.appDisplayName,
          auth: AuthenticationData(
            type: 'm.login.registration_token',
            session: session,
            additionalFields: {'token': token},
          ),
        );
      }
      if (mounted) context.go('/backup');
    } on MatrixException catch (e) {
      if (mounted) setState(() => _error = e.errorMessage);
    } catch (e) {
      if (mounted) setState(() => _error = e.toLocalizedString(context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final host = Uri.tryParse(Brand.effectiveHomeserver)?.host ?? '';
    return LoginScaffold(
      appBar: AppBar(
        leading: _loading ? null : const Center(child: BackButton()),
        automaticallyImplyLeading: !_loading,
        title: Text(l10n.createNewAccount),
      ),
      body: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          children: [
            if (host.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(host, textAlign: TextAlign.center),
              ),
            TextField(
              controller: _username,
              readOnly: _loading,
              autofocus: true,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autofillHints: _loading ? null : [AutofillHints.newUsername],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.account_box_outlined),
                labelText: 'Username',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              readOnly: _loading,
              autocorrect: false,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.next,
              autofillHints: _loading ? null : [AutofillHints.newPassword],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outlined),
                labelText: l10n.password,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _token,
              readOnly: _loading,
              autocorrect: false,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _register(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.vpn_key_outlined),
                // Not in the upstream translations; kept out of the .arb
                // files so they merge cleanly.
                labelText: 'Registration token',
                errorText: _error,
                errorMaxLines: 4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const LinearProgressIndicator()
                  : Text(l10n.createNewAccount),
            ),
          ],
        ),
      ),
    );
  }
}

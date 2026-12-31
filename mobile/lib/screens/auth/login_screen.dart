import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.initialNumber,
    required this.recover,
    required this.onRecovery,
    required this.onCreateAccount,
  });
  final String initialNumber;
  final bool recover;
  final ValueChanged<bool> onRecovery;
  final VoidCallback onCreateAccount;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: widget.initialNumber);
  final _password = TextEditingController();
  bool _hidden = true;
  bool _preview = false;
  String? _error;
  @override
  void didUpdateWidget(LoginScreen old) {
    super.didUpdateWidget(old);
    if (old.recover != widget.recover) {
      _error = null;
      _preview = false;
      _hidden = true;
      _password.clear();
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (widget.recover) {
      setState(() => _preview = true);
      return;
    }
    final error = context.read<AuthProvider>().login(
      contactNumber: _phone.text,
      password: _password.text,
    );
    if (error != null) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    final recover = widget.recover;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            recover
                ? (_preview ? 'Recovery preview' : 'Forgot password?')
                : 'Welcome back',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              recover
                  ? (_preview
                        ? 'A matching account would receive reset instructions by SMS. This demo sent no message and your password is unchanged.'
                        : 'Enter your registered mobile number to preview recovery. No SMS will be sent.')
                  : 'Log in to your FishCon account.',
              style: TextStyle(color: c.textSecondary, height: 1.45),
            ),
          ),
          const SizedBox(height: 22),
          if (!_preview) ...[
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              textInputAction: recover
                  ? TextInputAction.done
                  : TextInputAction.next,
              onFieldSubmitted: recover ? (_) => _submit() : null,
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Contact number',
                hintText: '09123456789',
                prefixIcon: Icon(Icons.phone_outlined),
                errorMaxLines: 2,
              ),
              validator: (v) => AuthProvider.isValidContactNumber(v ?? '')
                  ? null
                  : 'Enter a valid mobile number.',
            ),
            const SizedBox(height: 18),
            if (!recover) ...[
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                onChanged: (_) => setState(() => _error = null),
                validator: (v) =>
                    (v ?? '').isEmpty ? 'Enter your password.' : null,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => widget.onRecovery(true),
                  child: const Text('Forgot password?'),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_error!, style: TextStyle(color: c.error)),
                  ),
                ),
            ],
            ElevatedButton(
              onPressed: _submit,
              child: Text(recover ? 'Preview recovery' : 'Log In'),
            ),
          ],
          const SizedBox(height: 10),
          TextButton(
            onPressed: recover
                ? () => widget.onRecovery(false)
                : widget.onCreateAccount,
            child: Text(recover ? 'Back to login' : 'Create an account'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';

/// Login content for the shared authentication dialog.
///
/// The parent supplies the same AuthProvider used by registration and handles
/// closing the dialog or switching to the registration form.
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.authProvider,
    required this.onLoginSuccess,
    required this.onRegisterPressed,
    this.initialIdentifier = '',
  });

  final AuthProvider authProvider;
  final VoidCallback onLoginSuccess;
  final VoidCallback onRegisterPressed;
  final String initialIdentifier;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  late final TextEditingController _identifierController;

  bool _recovering = false;
  bool _preview = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _identifierController = TextEditingController(
      text: widget.initialIdentifier,
    );
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final identifier = (value ?? '').trim();

    if (identifier.isEmpty) {
      return 'Enter your email address or contact number.';
    }

    final isValid = identifier.contains('@')
        ? AuthProvider.isValidEmail(identifier)
        : AuthProvider.isValidContactNumber(identifier);

    return isValid ? null : 'Enter a valid email address or mobile number.';
  }

  void _clearError(String _) {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final error = widget.authProvider.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    widget.onLoginSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final error = _errorMessage;

    if (_recovering) {
      void preview() {
        if (_formKey.currentState!.validate()) setState(() => _preview = true);
      }

      return Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.lock_reset,
                size: 36,
                color: context.landing.aqua,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _preview ? 'Recovery preview' : 'Forgot password?',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (!_preview) ...[
              Text(
                'Enter the email or mobile number you registered with. This demo will not send a message.',
                style: TextStyle(color: context.landing.textSecondary),
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _identifierController,
                autofocus: true,
                validator: _validateIdentifier,
                onFieldSubmitted: (_) => preview(),
                decoration: const InputDecoration(
                  labelText: 'Email or contact number',
                  prefixIcon: Icon(Icons.person_outline),
                  errorMaxLines: 3,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: preview,
                child: const Text('Preview recovery'),
              ),
            ] else
              Semantics(
                liveRegion: true,
                child: Text(
                  _identifierController.text.contains('@')
                      ? 'A matching account would receive reset instructions by email. No email was sent and your password is unchanged.'
                      : 'A matching account would receive reset instructions by SMS. No SMS was sent and your password is unchanged.',
                ),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() {
                _recovering = false;
                _preview = false;
              }),
              child: const Text('Back to login'),
            ),
          ],
        ),
      );
    }
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome back',
            style: textTheme.headlineSmall?.copyWith(
              color: context.landing.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Log in to your FishCon account.',
            style: textTheme.bodyMedium?.copyWith(
              color: context.landing.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          TextFormField(
            controller: _identifierController,
            autofocus: true,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.username],
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
              labelText: 'Email or contact number',
              helperText: 'Use the mobile number or email you registered with.',
              helperMaxLines: 2,
              errorMaxLines: 2,
            ),
            validator: _validateIdentifier,
            onChanged: _clearError,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline),
              labelText: 'Password',
              errorMaxLines: 2,
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: context.landing.textSecondary,
                  size: 20,
                ),
              ),
            ),
            validator: (value) {
              return value == null || value.isEmpty
                  ? 'Enter your password.'
                  : null;
            },
            onChanged: _clearError,
            onFieldSubmitted: (_) => _submit(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() {
                _recovering = true;
                _passwordController.clear();
                _errorMessage = null;
                _obscurePassword = true;
              }),
              child: const Text('Forgot password?'),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.landing.error,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          FilledButton(onPressed: _submit, child: const Text('Log In')),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'New to FishCon?',
                style: textTheme.bodyMedium?.copyWith(
                  color: context.landing.textSecondary,
                ),
              ),
              TextButton(
                onPressed: widget.onRegisterPressed,
                child: const Text('Create an account'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

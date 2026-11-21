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
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Log in to your FishCon account.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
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
                  color: AppColors.textSecondary,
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
          if (error != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submit,
            child: const Text('Log In'),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'New to FishCon?',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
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
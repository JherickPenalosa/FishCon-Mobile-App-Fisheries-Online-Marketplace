import 'package:flutter/material.dart';

import 'package:mobile/constants/app_colors.dart';

import '../providers/auth_provider.dart';

/// Changes the password of the account that opened this screen.
/// AuthProvider owns credential validation and storage; the parent owns navigation.
class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({
    super.key,
    required this.authProvider,
    required this.onBack,
    required this.onSaved,
  });

  final AuthProvider authProvider;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final AuthProvider _provider;
  late final String? _accountId;
  bool _sessionInvalid = false;
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _provider = widget.authProvider;
    _accountId = _provider.currentUser?.id;
    _provider.addListener(_onAccountChanged);
  }

  bool get _canEdit =>
      !_sessionInvalid &&
      identical(widget.authProvider, _provider) &&
      _accountId != null &&
      _provider.currentUser?.id == _accountId;

  void _onAccountChanged() {
    if (!mounted) {
      return;
    }
    if (_provider.currentUser?.id != _accountId) {
      _sessionInvalid = true;
      _clearPasswords();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant AccountSecurityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.authProvider, _provider)) {
      _sessionInvalid = true;
    }
  }

  void _clearPasswords() {
    _currentPassword.clear();
    _newPassword.clear();
    _confirmPassword.clear();
  }

  @override
  void dispose() {
    _provider.removeListener(_onAccountChanged);
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _cancel() {
    FocusScope.of(context).unfocus();
    _clearPasswords();
    widget.onBack();
  }

  void _save() {
    final accountId = _accountId;
    if (!_canEdit || accountId == null) {
      setState(
        () => _error = 'Your account has changed. Reopen account security.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final error = _provider.changePassword(
      expectedUserId: accountId,
      currentPassword: _currentPassword.text,
      newPassword: _newPassword.text,
      confirmPassword: _confirmPassword.text,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    _clearPasswords();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text('Password updated successfully.')),
    );
    widget.onSaved();
  }

  String? _validateNewPassword(String? value) {
    final password = value ?? '';
    final error = AuthProvider.validatePassword(password);
    if (error != null) {
      return error;
    }
    if (password == _currentPassword.text) {
      return 'Choose a password different from your current password.';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your new password.';
    }
    return value == _newPassword.text ? null : 'New passwords do not match.';
  }

  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    bool last = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          tooltip: obscure ? 'Show password' : 'Hide password',
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: validator,
      onChanged: (_) => setState(() => _error = null),
      onFieldSubmitted: last ? (_) => _save() : null,
    );
  }

  Widget _requirement(String label, bool satisfied) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            satisfied
                ? Icons.check_circle_outline
                : Icons.radio_button_unchecked,
            size: 18,
            color: satisfied
                ? context.fishColors.primary
                : context.fishColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: context.fishColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordRequirements() {
    final newPassword = _newPassword.text;
    final currentPassword = _currentPassword.text;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.fishColors.primary.withValues(alpha: 0.08),
        border: Border.all(color: context.fishColors.divider),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password requirements',
            style: TextStyle(
              color: context.fishColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _requirement(
            'At least 8 characters and not blank',
            AuthProvider.validatePassword(newPassword) == null,
          ),
          _requirement(
            'Different from your entered current password',
            currentPassword.isNotEmpty &&
                newPassword.isNotEmpty &&
                newPassword != currentPassword,
          ),
          _requirement(
            'New password and confirmation match',
            newPassword.isNotEmpty && newPassword == _confirmPassword.text,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canEdit) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your account has changed. Reopen account security.'),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: _cancel, child: const Text('Back')),
            ],
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(constraints.maxWidth < 600 ? 16 : 32),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (MediaQuery.sizeOf(context).width < 900) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _cancel,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back to profile'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Account Security',
                      style: TextStyle(
                        color: context.fishColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    'Manage your password and protect your FishCon account.',
                    style: TextStyle(
                      color: context.fishColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.fishColors.surface,
                      border: Border.all(color: context.fishColors.divider),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              color: context.fishColors.primary,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Change password',
                                style: TextStyle(
                                  color: context.fishColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Enter your current password before creating a new one.',
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _passwordField(
                          label: 'Current password *',
                          controller: _currentPassword,
                          obscure: _hideCurrent,
                          onToggle: () =>
                              setState(() => _hideCurrent = !_hideCurrent),
                          validator: (value) => (value ?? '').isEmpty
                              ? 'Enter your current password.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _passwordField(
                          label: 'New password *',
                          controller: _newPassword,
                          obscure: _hideNew,
                          onToggle: () => setState(() => _hideNew = !_hideNew),
                          validator: _validateNewPassword,
                        ),
                        const SizedBox(height: 16),
                        _passwordField(
                          label: 'Confirm new password *',
                          controller: _confirmPassword,
                          obscure: _hideConfirm,
                          onToggle: () =>
                              setState(() => _hideConfirm = !_hideConfirm),
                          validator: _validateConfirmation,
                          last: true,
                        ),
                        const SizedBox(height: 20),
                        _passwordRequirements(),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(color: context.fishColors.error),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton(
                              onPressed: _cancel,
                              child: const Text('Cancel'),
                            ),
                            FilledButton.icon(
                              onPressed: _save,
                              icon: const Icon(Icons.lock_outline),
                              label: const Text('Update password'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your new password will be required the next time you log in during this prototype session.',
                    style: TextStyle(
                      color: context.fishColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

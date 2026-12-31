import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/harbor_banner.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.accountId});
  final String accountId;
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  final _visible = <TextEditingController>{};
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final error = context.read<AuthProvider>().changePassword(
      expectedUserId: widget.accountId,
      currentPassword: _current.text,
      newPassword: _next.text,
      confirmPassword: _confirm.text,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password updated for this session.')),
    );
    Navigator.of(context).pop();
  }

  Widget _field(String label, TextEditingController controller) {
    final shown = _visible.contains(controller);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: !shown,
        enableSuggestions: false,
        autocorrect: false,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: controller == _confirm
            ? TextInputAction.done
            : TextInputAction.next,
        onFieldSubmitted: controller == _confirm ? (_) => _submit() : null,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(
          labelText: label,
          errorMaxLines: 3,
          suffixIcon: IconButton(
            tooltip: shown ? 'Hide password' : 'Show password',
            onPressed: () => setState(() {
              if (shown) {
                _visible.remove(controller);
              } else {
                _visible.add(controller);
              }
            }),
            icon: Icon(
              shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Enter your ${label.toLowerCase()}.';
          }
          if (controller == _confirm && value != _next.text) {
            return 'New passwords do not match.';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fishColors;
    return Scaffold(
      appBar: FishConAppBar(
        title: 'Change Password',
        showBackButton: true,
        onSettingsPressed: () => AccountShell.openSettings(context),
        onNotificationsPressed: () => AccountShell.openNotifications(context),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  const HarborBanner(
                    heading: 'Account security',
                    description:
                        'Use a different password with at least 8 characters.',
                    symbol: Icons.lock_outline,
                    actions: [],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.border),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _field('Current password', _current),
                          _field('New password', _next),
                          _field('Confirm new password', _confirm),
                          if (_error != null)
                            Semantics(
                              liveRegion: true,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  _error!,
                                  style: TextStyle(color: colors.error),
                                ),
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: _submit,
                            icon: const Icon(Icons.lock_reset),
                            label: const Text('Update password'),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Changes last until the prototype restarts. Use a test password.',
                            style: TextStyle(
                              color: colors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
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

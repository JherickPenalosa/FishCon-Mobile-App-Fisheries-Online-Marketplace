import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onLogin,
    required this.step,
    required this.onStep,
    required this.onCreated,
  });

  final VoidCallback onLogin;
  final int step;
  final ValueChanged<int> onStep;
  final ValueChanged<String> onCreated;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _forms = List.generate(4, (_) => GlobalKey<FormState>());

  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _suffixController = TextEditingController();
  final _contactController = TextEditingController();
  final _cityController = TextEditingController();
  final _barangayController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole? _selectedRole;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _submitting = false;
  String? _registrationError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _suffixController.dispose();
    _contactController.dispose();
    _cityController.dispose();
    _barangayController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_registrationError != null) {
      setState(() {
        _registrationError = null;
      });
    }
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? helperText,
    bool requiredField = true,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        textInputAction: TextInputAction.next,
        onChanged: (_) => _clearError(),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          helperMaxLines: 2,
        ),
        validator:
            validator ??
            (value) {
              if (requiredField && (value == null || value.trim().isEmpty)) {
                return 'Enter your ${label.toLowerCase()}.';
              }

              return null;
            },
      ),
    );
  }

  Widget _roleSelector() => FormField<UserRole>(
    initialValue: _selectedRole,
    validator: (v) => v == null ? 'Choose Fisherman or Buyer.' : null,
    builder: (field) {
      final c = context.fishColors;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final role in UserRole.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                selected: field.value == role,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: field.value == role
                        ? c.selectedBackground
                        : c.surface,
                    side: BorderSide(
                      color: field.value == role ? c.primary : c.border,
                    ),
                  ),
                  onPressed: () {
                    _selectedRole = role;
                    field.didChange(role);
                  },
                  child: Row(
                    children: [
                      Icon(
                        role == UserRole.fisherman
                            ? Icons.sailing_outlined
                            : Icons.shopping_basket_outlined,
                        color: c.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              role.label,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              role == UserRole.fisherman
                                  ? 'List my catch and manage orders.'
                                  : 'Find local fish and request pickup.',
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        field.value == role
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: c.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (field.hasError)
            Text(field.errorText!, style: TextStyle(color: c.error)),
        ],
      );
    },
  );

  Future<void> _register() async {
    if (_submitting) {
      return;
    }

    _clearError();

    if (!_forms[widget.step].currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (widget.step < 3) {
      widget.onStep(widget.step + 1);
      return;
    }
    setState(() {
      _submitting = true;
    });

    final error = context.read<AuthProvider>().register(
      role: _selectedRole!,
      firstName: _firstNameController.text,
      middleName: _middleNameController.text,
      lastName: _lastNameController.text,
      suffix: _suffixController.text,
      contactNumber: _contactController.text,
      city: _cityController.text,
      barangay: _barangayController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (error != null) {
      setState(() {
        _submitting = false;
        _registrationError = error;
      });
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Account created successfully'),
            content: const Text(
              'You can now log in using your contact number and password.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Go to Login'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _submitting = false;
    });

    widget.onCreated(_contactController.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    final step = widget.step;
    const titles = [
      'Choose your role',
      'Your name',
      'Your location',
      'Login details',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Join FishCon',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: c.textPrimary,
              ),
            ),
            Text(
              'Step ${step + 1} of 4',
              style: TextStyle(color: c.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (int i = 0; i < 4; i++)
              Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: i <= step ? c.primary : c.divider,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        TweenAnimationBuilder<double>(
          key: ValueKey(step),
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220,
          ),
          tween: Tween(begin: 0, end: 1),
          builder: (_, v, child) => Transform.translate(
            offset: Offset(18 * (1 - v), 0),
            child: Opacity(opacity: v, child: child),
          ),
          child: Form(
            key: _forms[step],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    titles[step],
                    style: TextStyle(
                      color: c.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (step == 0) _roleSelector(),
                if (step == 1) ...[
                  _textField(
                    controller: _firstNameController,
                    label: 'First name',
                    capitalization: TextCapitalization.words,
                  ),
                  _textField(
                    controller: _lastNameController,
                    label: 'Last name',
                    capitalization: TextCapitalization.words,
                  ),
                  _textField(
                    controller: _middleNameController,
                    label: 'Middle name (optional)',
                    helperText:
                        'Your middle initial is generated automatically.',
                    requiredField: false,
                    capitalization: TextCapitalization.words,
                  ),
                  _textField(
                    controller: _suffixController,
                    label: 'Suffix (optional)',
                    hint: 'Jr., Sr., III',
                    requiredField: false,
                    capitalization: TextCapitalization.words,
                  ),
                ],
                if (step == 2) ...[
                  _textField(
                    controller: _cityController,
                    label: 'City / Municipality',
                    hint: 'Cabadbaran City',
                    capitalization: TextCapitalization.words,
                  ),
                  _textField(
                    controller: _barangayController,
                    label: 'Barangay',
                    hint: 'Barangay 9',
                    capitalization: TextCapitalization.words,
                  ),
                ],
                if (step == 3) ...[
                  _textField(
                    controller: _contactController,
                    label: 'Contact number',
                    hint: '09123456789',
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null ||
                          !AuthProvider.isValidContactNumber(value)) {
                        return 'Enter a valid mobile number.';
                      }

                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _hidePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      _clearError();
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'Use at least 8 characters.',
                      suffixIcon: IconButton(
                        tooltip: _hidePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () {
                          setState(() {
                            _hidePassword = !_hidePassword;
                          });
                        },
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty ||
                          value.length < 8) {
                        return 'Use at least 8 characters.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _hideConfirmPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => _clearError(),
                    onFieldSubmitted: (_) => _register(),
                    decoration: InputDecoration(
                      labelText: 'Confirm password',
                      suffixIcon: IconButton(
                        tooltip: _hideConfirmPassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () {
                          setState(() {
                            _hideConfirmPassword = !_hideConfirmPassword;
                          });
                        },
                        icon: Icon(
                          _hideConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Confirm your password.';
                      }

                      if (value != _passwordController.text) {
                        return 'Passwords do not match.';
                      }

                      return null;
                    },
                  ),

                  if (_registrationError != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _registrationError!,
                        style: TextStyle(color: c.error),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _submitting ? null : _register,
          iconAlignment: IconAlignment.end,
          icon: Icon(
            step == 3 ? Icons.check : Icons.arrow_forward_rounded,
            size: 18,
          ),
          label: Text(step == 3 ? 'Create Account' : 'Next'),
        ),
        if (step > 0)
          TextButton(
            onPressed: () => widget.onStep(step - 1),
            child: const Text('Back'),
          )
        else
          TextButton(
            onPressed: widget.onLogin,
            child: const Text('Already have an account? Log In'),
          ),
      ],
    );
  }
}

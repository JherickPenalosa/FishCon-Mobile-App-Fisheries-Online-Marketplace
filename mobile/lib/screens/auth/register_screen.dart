import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/fishcon_brand.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onLogin,
  });

  final VoidCallback onLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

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
      padding: const EdgeInsets.only(bottom: 20),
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
        validator: validator ??
            (value) {
              if (requiredField &&
                  (value == null || value.trim().isEmpty)) {
                return 'Enter your ${label.toLowerCase()}.';
              }

              return null;
            },
      ),
    );
  }

  Widget _roleSelector() {
    return FormField<UserRole>(
      validator: (value) {
        if (value == null) {
          return 'Choose Fisherman or Buyer.';
        }

        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'I am a…',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final role in UserRole.values) ...[
                  if (role == UserRole.buyer)
                    const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      selected: field.value == role,
                      child: OutlinedButton(
                        onPressed: () {
                          _selectedRole = role;
                          field.didChange(role);
                          _clearError();
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: field.value == role
                              ? AppColors.selectedBackground
                              : AppColors.surface,
                          foregroundColor: field.value == role
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          side: BorderSide(
                            color: field.value == role
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(role.label),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Fishermen publish catches. Buyers browse and order fish.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            if (field.hasError) ...[
              const SizedBox(height: 8),
              Text(
                field.errorText!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _register() async {
    if (_submitting) {
      return;
    }

    _clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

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

    widget.onLogin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Login',
          onPressed: _submitting ? null : widget.onLogin,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 488),
            child: SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FishConBrand(fontSize: 34),
                    const SizedBox(height: 28),
                    const Text(
                      'Join your local fish market.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _roleSelector(),
                    const SizedBox(height: 24),
                    _textField(
                      controller: _firstNameController,
                      label: 'First name',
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
                      controller: _lastNameController,
                      label: 'Last name',
                      capitalization: TextCapitalization.words,
                    ),
                    _textField(
                      controller: _suffixController,
                      label: 'Suffix (optional)',
                      hint: 'Jr., Sr., III',
                      requiredField: false,
                      capitalization: TextCapitalization.words,
                    ),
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
                              _hideConfirmPassword =
                                  !_hideConfirmPassword;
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
                    if (_registrationError != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _registrationError!,
                          style: const TextStyle(
                            color: AppColors.error,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: _submitting ? null : _register,
                      child: const Text('Create Account'),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        const Text(
                          'Already have an account?',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed:
                              _submitting ? null : widget.onLogin,
                          child: const Text('Log In'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
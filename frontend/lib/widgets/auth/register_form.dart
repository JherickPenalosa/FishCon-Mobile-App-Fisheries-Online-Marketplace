import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

/// Registration content. The parent dialog provides scrolling and dismissal.
class RegisterForm extends StatefulWidget {
  const RegisterForm({
    super.key,
    required this.authProvider,
    required this.onRegistrationSuccess,
    required this.onStepChanged,
    required this.onLoginPressed,
  });

  final AuthProvider authProvider;

  /// Supplies the registered mobile number so login can be prefilled.
  final ValueChanged<String> onRegistrationSuccess;
  final VoidCallback onLoginPressed;
  final VoidCallback onStepChanged;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  static const _steps = [
    'Role and name',
    'Personal details',
    'Location',
    'Login details',
  ];
  int _step = 0;
  bool _forward = true;
  bool get _last => _step == _steps.length - 1;
  final _formKey = GlobalKey<FormState>();
  void _move(int delta) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step += delta;
      _forward = delta > 0;
      _hidePassword = _hideConfirmation = true;
      _errorMessage = null;
    });
    widget.onStepChanged();
  }

  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _suffix = TextEditingController();
  final _birthDateText = TextEditingController();
  final _city = TextEditingController();
  final _barangay = TextEditingController();
  final _addressLine = TextEditingController();
  final _contactNumber = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  UserRole? _role;
  DateTime? _birthDate;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  String? _errorMessage;

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _middleName,
      _lastName,
      _suffix,
      _birthDateText,
      _city,
      _barangay,
      _addressLine,
      _contactNumber,
      _email,
      _password,
      _confirmPassword,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  int? get _age {
    final birth = _birthDate;
    if (birth == null) return null;

    final today = DateTime.now();
    var years = today.year - birth.year;
    if (today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day)) {
      years--;
    }
    return years;
  }

  void _clearError(String _) {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(today.year - 25, 1, 1),
      firstDate: DateTime(1900),
      lastDate: today,
      initialEntryMode: DatePickerEntryMode.input,
      helpText: 'Select your birthdate',
    );

    if (!mounted || picked == null) return;

    setState(() {
      _birthDate = picked;
      _birthDateText.text = MaterialLocalizations.of(context)
          .formatMediumDate(picked);
      _errorMessage = null;
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_last) {
      _move(1);
      return;
    }
    final role = _role;
    final birthDate = _birthDate;
    if (role == null || birthDate == null) return;

    FocusScope.of(context).unfocus();
    final error = widget.authProvider.register(
      role: role,
      firstName: _firstName.text,
      middleName: _middleName.text,
      lastName: _lastName.text,
      suffix: _suffix.text,
      birthDate: birthDate,
      city: _city.text,
      barangay: _barangay.text,
      addressLine: _addressLine.text,
      contactNumber: _contactNumber.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirmPassword.text,
    );

    if (!mounted) return;
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    widget.onRegistrationSuccess(
      AuthProvider.normalizeContactNumber(_contactNumber.text),
    );
  }

  Widget _pair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 540 * textScale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 16), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? requiredMessage,
    String? helperText,
    FormFieldValidator<String>? validator,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
  }) {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.next,
      autofillHints: autofillHints,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        helperMaxLines: 2,
        errorMaxLines: 2,
      ),
      validator: (value) {
        if (validator != null) return validator(value);
        return (value ?? '').trim().isEmpty ? requiredMessage : null;
      },
      onChanged: _clearError,
    );
  }

  Widget _passwordField({bool confirmation = false}) {
    final hidden = confirmation ? _hideConfirmation : _hidePassword;
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: confirmation ? _confirmPassword : _password,
      obscureText: hidden,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: confirmation
          ? TextInputAction.done
          : TextInputAction.next,
      autofillHints: const [AutofillHints.newPassword],
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: confirmation ? 'Confirm password' : 'Password',
        helperText: confirmation ? null : 'Use at least 8 characters.',
        errorMaxLines: 2,
        suffixIcon: IconButton(
          tooltip: hidden ? 'Show password' : 'Hide password',
          onPressed: () {
            setState(() {
              if (confirmation) {
                _hideConfirmation = !_hideConfirmation;
              } else {
                _hidePassword = !_hidePassword;
              }
            });
          },
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: context.landing.textSecondary,
          ),
        ),
      ),
      validator: (value) {
        final password = value ?? '';
        if (!confirmation) return AuthProvider.validatePassword(password);
        if (password.isEmpty) return 'Confirm your password.';
        return password == _password.text ? null : 'Passwords do not match.';
      },
      onChanged: _clearError,
      onFieldSubmitted: confirmation ? (_) => _submit() : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.landing;
    final age = _age;
    final error = _errorMessage;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 6,
          children: [
            Text(
              'Join FishCon',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                'Step ${_step + 1} of ${_steps.length}',
                style: textTheme.labelLarge?.copyWith(color: colors.aqua),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (int i = 0; i < _steps.length; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: reduceMotion ? 0 : 200),
                  height: 5,
                  margin: EdgeInsets.only(
                    right: i == _steps.length - 1 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: i <= _step ? colors.aqua : colors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        TweenAnimationBuilder<double>(
          key: ValueKey(_step),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: reduceMotion ? 0 : 230),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Transform.translate(
            offset: Offset((_forward ? 1 : -1) * 24 * (1 - t), 0),
            child: Opacity(opacity: t, child: child),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    _steps[_step],
                    style: textTheme.titleMedium?.copyWith(color: colors.aqua),
                  ),
                ),
                const SizedBox(height: 16),
                if (_step == 0) ...[
                  FormField<UserRole>(
                    initialValue: _role,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                        value == null ? 'Choose your role.' : null,
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            for (final role in UserRole.values)
                              ChoiceChip(
                                avatar: Icon(
                                  role == UserRole.fisherman
                                      ? Icons.sailing_outlined
                                      : Icons.shopping_basket_outlined,
                                  color: context.landing.aqua,
                                  size: 19,
                                ),
                                backgroundColor:
                                    context.landing.inputBackground,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                label: Text(role.label),
                                selected: field.value == role,
                                showCheckmark: false,
                                selectedColor:
                                    context.landing.selectedBackground,
                                labelStyle: TextStyle(
                                  color: field.value == role
                                      ? context.landing.primary
                                      : context.landing.textPrimary,
                                ),
                                onSelected: (_) {
                                  field.didChange(role);
                                  setState(() {
                                    _role = role;
                                    _errorMessage = null;
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          switch (_role) {
                            UserRole.fisherman =>
                              'Share your catch with local buyers.',
                            UserRole.buyer =>
                              'Find fresh catch from local fishermen.',
                            null => 'Choose Fisherman to sell or Buyer to buy.',
                          },
                          style: textTheme.bodySmall?.copyWith(
                            color: context.landing.textSecondary,
                          ),
                        ),
                        if (field.errorText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              field.errorText!,
                              style: textTheme.bodySmall?.copyWith(
                                color: context.landing.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _pair(
                    _field(
                      _firstName,
                      'First name',
                      requiredMessage: 'Enter your first name.',
                      capitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.givenName],
                    ),
                    _field(
                      _lastName,
                      'Last name',
                      requiredMessage: 'Enter your last name.',
                      capitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.familyName],
                    ),
                  ),
                ],
                if (_step == 1) ...[
                  _pair(
                    _field(
                      _middleName,
                      'Middle name (optional)',
                      capitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.middleName],
                    ),
                    _field(
                      _suffix,
                      'Suffix (optional)',
                      helperText: 'For example, Jr. or III.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _pair(
                    TextFormField(
                      controller: _birthDateText,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      readOnly: true,
                      onTap: _pickBirthDate,
                      decoration: const InputDecoration(
                        labelText: 'Birthdate',
                        hintText: 'Select your birthdate',
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 20,
                        ),
                      ),
                      validator: (_) =>
                          AuthProvider.validateBirthDate(_birthDate),
                    ),
                    InputDecorator(
                      decoration: const InputDecoration(labelText: 'Age'),
                      child: Text(
                        age == null
                            ? 'Calculated from birthdate'
                            : '$age years old',
                        style: textTheme.bodyLarge?.copyWith(
                          color: age == null
                              ? context.landing.textMuted
                              : context.landing.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
                if (_step == 2) ...[
                  _pair(
                    _field(
                      _city,
                      'City or municipality',
                      requiredMessage: 'Enter your city or municipality.',
                      capitalization: TextCapitalization.words,
                    ),
                    _field(
                      _barangay,
                      'Barangay',
                      requiredMessage: 'Enter your barangay.',
                      capitalization: TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _field(
                    _addressLine,
                    'Street, purok or sitio (optional)',
                    capitalization: TextCapitalization.words,
                  ),
                ],
                if (_last) ...[
                  _pair(
                    _field(
                      _contactNumber,
                      'Contact number',
                      helperText: 'For example, 09123456789.',
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      validator: (value) =>
                          AuthProvider.validateContactNumber(value ?? ''),
                    ),
                    _field(
                      _email,
                      'Email (optional)',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: (value) =>
                          AuthProvider.validateEmail(value ?? ''),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _pair(_passwordField(), _passwordField(confirmation: true)),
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
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 12,
          runSpacing: 8,
          children: [
            if (_step > 0)
              OutlinedButton(
                onPressed: () => _move(-1),
                child: const Text('Back'),
              ),
            FilledButton.icon(
              onPressed: _submit,
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _last ? Icons.check : Icons.arrow_forward_rounded,
                size: 18,
              ),
              label: Text(_last ? 'Create Account' : 'Next'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Already have an account?'),
            TextButton(
              onPressed: widget.onLoginPressed,
              child: const Text('Log In'),
            ),
          ],
        ),
      ],
    );
  }
}

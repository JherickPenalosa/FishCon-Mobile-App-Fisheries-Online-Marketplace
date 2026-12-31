import 'package:flutter/material.dart';

import 'package:mobile/constants/app_colors.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';

/// Edits the authenticated account captured when the editor is opened.
/// The parent owns navigation; AuthProvider owns validation and storage.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.authProvider,
    required this.onBack,
    required this.onSaved,
  });

  final AuthProvider authProvider;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AuthProvider _provider;
  late final AppUser? _original;
  late final TextEditingController _firstName;
  late final TextEditingController _middleName;
  late final TextEditingController _lastName;
  late final TextEditingController _suffix;
  late final TextEditingController _city;
  late final TextEditingController _barangay;
  late final TextEditingController _addressLine;
  late final TextEditingController _contact;
  late final TextEditingController _email;
  final _password = TextEditingController();
  DateTime? _birthDate;
  String? _error;
  bool _obscurePassword = true;
  bool _sessionInvalid = false;

  @override
  void initState() {
    super.initState();
    _provider = widget.authProvider;
    final user = _original = _provider.currentUser;
    _firstName = TextEditingController(text: user?.firstName ?? '');
    _middleName = TextEditingController(text: user?.middleName ?? '');
    _lastName = TextEditingController(text: user?.lastName ?? '');
    _suffix = TextEditingController(text: user?.suffix ?? '');
    _city = TextEditingController(text: user?.city ?? '');
    _barangay = TextEditingController(text: user?.barangay ?? '');
    _addressLine = TextEditingController(text: user?.addressLine ?? '');
    _contact = TextEditingController(text: user?.contactNumber ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _birthDate = user?.birthDate;
    _provider.addListener(_onAccountChanged);
  }

  void _onAccountChanged() {
    if (_provider.currentUser?.id != _original?.id) {
      _sessionInvalid = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool get _canEdit =>
      !_sessionInvalid &&
      identical(widget.authProvider, _provider) &&
      _original != null &&
      _provider.currentUser?.id == _original.id;

  bool get _credentialsChanged {
    final current = _provider.currentUser;
    if (current == null || !_canEdit) {
      return false;
    }
    return AuthProvider.normalizeContactNumber(_contact.text) !=
            AuthProvider.normalizeContactNumber(current.contactNumber) ||
        AuthProvider.normalizeEmail(_email.text) !=
            AuthProvider.normalizeEmail(current.email);
  }

  void _onChanged(String value) {
    if (!_credentialsChanged) {
      _password.clear();
    }
    setState(() => _error = null);
  }

  @override
  void dispose() {
    _provider.removeListener(_onAccountChanged);
    for (final controller in [
      _firstName,
      _middleName,
      _lastName,
      _suffix,
      _city,
      _barangay,
      _addressLine,
      _contact,
      _email,
      _password,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _requiredText(String? value, String label) {
    return (value ?? '').trim().isEmpty ? 'Enter your $label.' : null;
  }

  Future<void> _chooseBirthDate(FormFieldState<DateTime> field) async {
    if (!_canEdit) {
      return;
    }
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _birthDate ?? DateTime(today.year - 18, 1, 1);
    final first = DateTime(initial.year < 1900 ? initial.year : 1900);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: first,
      lastDate: today,
      helpText: 'Select your birthdate',
    );
    if (!mounted || !_canEdit || !field.mounted || selected == null) {
      return;
    }
    field.didChange(selected);
    setState(() {
      _birthDate = selected;
      _error = null;
    });
  }

  void _cancel() {
    FocusScope.of(context).unfocus();
    _password.clear();
    widget.onBack();
  }

  void _save() {
    final original = _original;
    if (!_canEdit || original == null) {
      setState(() => _error = 'Your account has changed. Reopen your profile.');
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final birthDate = _birthDate;
    if (birthDate == null) {
      return;
    }
    final error = _provider.updateProfile(
      expectedUserId: original.id,
      firstName: _firstName.text,
      middleName: _middleName.text,
      lastName: _lastName.text,
      suffix: _suffix.text,
      birthDate: birthDate,
      city: _city.text,
      barangay: _barangay.text,
      addressLine: _addressLine.text,
      contactNumber: _contact.text,
      email: _email.text,
      currentPassword: _password.text,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    _password.clear();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );
    widget.onSaved();
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    bool capitalized = false,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textCapitalization: capitalized
          ? TextCapitalization.words
          : TextCapitalization.none,
      textInputAction: TextInputAction.next,
      validator: validator,
      onChanged: _onChanged,
    );
  }

  Widget _birthDateField() {
    return FormField<DateTime>(
      initialValue: _birthDate,
      validator: AuthProvider.validateBirthDate,
      builder: (field) {
        final date = field.value;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _chooseBirthDate(field),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Birthdate *',
              errorText: field.errorText,
              suffixIcon: const Icon(Icons.calendar_today_outlined),
            ),
            isEmpty: date == null,
            child: Text(
              date == null
                  ? 'Select your birthdate'
                  : MaterialLocalizations.of(context).formatMediumDate(date),
            ),
          ),
        );
      },
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> fields,
    Widget? footer,
  }) {
    return Container(
      width: double.infinity,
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
              Icon(icon, color: context.fishColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: context.fishColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 16.0;
              final width = constraints.maxWidth >= 520
                  ? (constraints.maxWidth - spacing) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final field in fields)
                    SizedBox(width: width, child: field),
                ],
              );
            },
          ),
          if (footer != null) ...[const SizedBox(height: 16), footer],
        ],
      ),
    );
  }

  Widget _credentialConfirmation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Changing your login contact number or email requires your current password.',
          style: TextStyle(
            color: context.fishColors.textSecondary,
            height: 1.5,
          ),
        ),
        if (_credentialsChanged) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: _obscurePassword,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Current password *',
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () => setState(() {
                  _obscurePassword = !_obscurePassword;
                }),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) =>
                (value ?? '').isEmpty ? 'Enter your current password.' : null,
            onChanged: (value) {
              if (_error != null) {
                setState(() => _error = null);
              }
            },
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    if (!_canEdit || original == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your account has changed. Reopen your profile.'),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: _cancel, child: const Text('Back')),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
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
                        'Edit profile',
                        style: TextStyle(
                          color: context.fishColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      'Keep your personal, contact and address information up to date. Fields marked * are required.',
                      style: TextStyle(
                        color: context.fishColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _section(
                      title: 'Personal information',
                      icon: Icons.person_outline,
                      fields: [
                        _textField(
                          label: 'First name *',
                          controller: _firstName,
                          capitalized: true,
                          autofillHints: const [AutofillHints.givenName],
                          validator: (value) =>
                              _requiredText(value, 'first name'),
                        ),
                        _textField(
                          label: 'Middle name (optional)',
                          controller: _middleName,
                          capitalized: true,
                        ),
                        _textField(
                          label: 'Last name *',
                          controller: _lastName,
                          capitalized: true,
                          autofillHints: const [AutofillHints.familyName],
                          validator: (value) =>
                              _requiredText(value, 'last name'),
                        ),
                        _textField(
                          label: 'Suffix (optional)',
                          controller: _suffix,
                        ),
                        _birthDateField(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _section(
                      title: 'Address information',
                      icon: Icons.location_on_outlined,
                      fields: [
                        _textField(
                          label: 'City or municipality *',
                          controller: _city,
                          capitalized: true,
                          validator: (value) =>
                              _requiredText(value, 'city or municipality'),
                        ),
                        _textField(
                          label: 'Barangay *',
                          controller: _barangay,
                          capitalized: true,
                          validator: (value) =>
                              _requiredText(value, 'barangay'),
                        ),
                        _textField(
                          label: 'Street or purok (optional)',
                          controller: _addressLine,
                          capitalized: true,
                        ),
                      ],
                      footer: Text(
                        'Your city and barangay are used to match future nearby catch notifications.',
                        style: TextStyle(
                          color: context.fishColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _section(
                      title: 'Contact information',
                      icon: Icons.contact_phone_outlined,
                      fields: [
                        _textField(
                          label: 'Mobile number *',
                          controller: _contact,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          validator: (value) =>
                              AuthProvider.validateContactNumber(value ?? ''),
                        ),
                        _textField(
                          label: 'Email address (optional)',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: (value) =>
                              AuthProvider.validateEmail(value ?? ''),
                        ),
                      ],
                      footer: _credentialConfirmation(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Account role: ${original.role.label} · Account ID: ${original.id}\nThese values cannot be changed.',
                      style: TextStyle(
                        color: context.fishColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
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
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save changes'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

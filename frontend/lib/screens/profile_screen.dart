import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';

/// Displays the currently authenticated account's profile.
/// The application root owns navigation and the authentication provider.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authProvider,
    required this.onEditProfile,
    this.onOpenAccountSecurity,
  });

  final AuthProvider authProvider;
  final VoidCallback onEditProfile;

  /// Optional until account security navigation is wired by the parent.
  final VoidCallback? onOpenAccountSecurity;

  String _displayValue(String value) {
    final cleaned = value.trim();
    return cleaned.isEmpty ? 'Not provided' : cleaned;
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _profileHeader(AppUser user) {
    final initials = user.initials.trim();
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  foregroundColor: AppColors.primary,
                  child: initials.isEmpty
                      ? const Icon(Icons.person_outline, size: 30)
                      : Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.role.label,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _displayValue(user.location),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () {
                // Do not open an editor for a stale account after logout.
                if (authProvider.currentUser?.id == user.id) {
                  onEditProfile();
                }
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        SelectableText(
          _displayValue(value),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required Map<String, String> fields,
  }) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 24.0;
              final columns = constraints.maxWidth >= 520 ? 2 : 1;
              final fieldWidth = columns == 2
                  ? (constraints.maxWidth - spacing) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: spacing,
                runSpacing: 22,
                children: [
                  for (final entry in fields.entries)
                    SizedBox(
                      width: fieldWidth,
                      child: _field(entry.key, entry.value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _securitySection(AppUser user, VoidCallback onOpen) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.security, color: AppColors.primary, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Account security',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          const Text(
            'Change your account password. Your current password is required before you can set a new one.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                if (authProvider.currentUser?.id == user.id) {
                  onOpen();
                }
              },
              icon: const Icon(Icons.lock_outline),
              label: const Text('Change password'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read from the provider, not a cached copy of the user. This keeps the
    // profile current after editing and prevents display of a logged-out user.
    return ListenableBuilder(
      listenable: authProvider,
      builder: (context, child) {
        final user = authProvider.currentUser;
        if (user == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Log in to view your profile.'),
            ),
          );
        }

        final birthdate = MaterialLocalizations.of(context)
            .formatMediumDate(user.birthDate);
        final age = user.age;
        final openSecurity = onOpenAccountSecurity;
        return LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 16.0 : 32.0;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: SingleChildScrollView(
                  key: ValueKey('profile_${user.id}'),
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Your profile',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'View and manage your personal, contact and address information.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _profileHeader(user),
                      const SizedBox(height: 16),
                      _section(
                        title: 'Personal information',
                        icon: Icons.person_outline,
                        fields: {
                          'First name': user.firstName,
                          'Middle name': user.middleName,
                          'Last name': user.lastName,
                          'Suffix': user.suffix,
                          'Birthdate': birthdate,
                          'Age': age == null ? 'Not available' : '$age years old',
                        },
                      ),
                      const SizedBox(height: 16),
                      _section(
                        title: 'Contact information',
                        icon: Icons.contact_phone_outlined,
                        fields: {
                          'Mobile number': user.contactNumber,
                          'Email address': user.email,
                        },
                      ),
                      const SizedBox(height: 16),
                      _section(
                        title: 'Address information',
                        icon: Icons.location_on_outlined,
                        fields: {
                          'City or municipality': user.city,
                          'Barangay': user.barangay,
                          'Street or purok': user.addressLine,
                          'Full address': user.address,
                        },
                      ),
                      const SizedBox(height: 16),
                      _section(
                        title: 'Account information',
                        icon: Icons.account_circle_outlined,
                        fields: {
                          'Account role': user.role.label,
                          'Account ID': user.id,
                        },
                      ),
                      if (openSecurity != null) ...[
                        const SizedBox(height: 16),
                        _securitySection(user, openSecurity),
                      ],
                      const SizedBox(height: 12),
                      const Text(
                        'Your account ID and role cannot be changed. Changes to your login contact number or email require your current password.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

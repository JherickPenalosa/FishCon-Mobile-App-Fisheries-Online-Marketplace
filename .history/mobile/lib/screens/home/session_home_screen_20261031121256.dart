import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

/// Temporary destination for checking authentication and shared navigation.
///
/// The marketplace will replace this screen later.
class SessionHomeScreen extends StatelessWidget {
  const SessionHomeScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text(
            'You can log back in using your contact number and password.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || shouldLogout != true) {
      return;
    }

    context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: FishConAppBar(
        onSettingsPressed: () {
          AccountShell.openSettings(context);
        },
        onNotificationsPressed: () {
          AccountShell.openNotifications(context);
        },
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 488),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: AppColors.selectedBackground,
                      foregroundColor: AppColors.primary,
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome, ${user.fullName}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user.role.label} account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AccountDetail(
                          label: 'Full name',
                          value: user.fullName,
                        ),
                        const SizedBox(height: 20),
                        _AccountDetail(
                          label: 'Contact number',
                          value: user.contactNumber,
                        ),
                        const SizedBox(height: 20),
                        _AccountDetail(
                          label: 'Location',
                          value: user.locationLabel,
                        ),
                        if (user.isFisherman &&
                            user.usualPickupLocation.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _AccountDetail(
                            label: 'Usual pickup location',
                            value: user.usualPickupLocation,
                          ),
                        ],
                        if (user.isBuyer &&
                            user.businessName.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _AccountDetail(
                            label: 'Business name',
                            value: user.businessName,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    onPressed: () => _confirmLogout(context),
                    child: const Text('Log Out'),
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

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
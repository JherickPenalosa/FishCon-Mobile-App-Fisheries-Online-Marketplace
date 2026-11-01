import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onEditProfile,
    this.onBuyerRequestsPressed,
  });

  final VoidCallback onEditProfile;
  final VoidCallback? onBuyerRequestsPressed;

  Future<void> _confirmLogout(BuildContext context) async {
    final userId = context.read<AuthProvider>().currentUser?.id;

    if (userId == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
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

    if (!context.mounted || confirmed != true) {
      return;
    }

    final auth = context.read<AuthProvider>();

    if (auth.currentUser?.id == userId) {
      auth.logout();
    }
  }

  Widget _detail({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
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
            value.trim().isEmpty ? 'Not added' : value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat({
    required String label,
    required int count,
  }) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buyerRequestsShortcut() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          title: const Text(
            'My Buyer Requests',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Post what you need and view replies from fishermen.',
              style: TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: AppColors.primary,
          ),
          onTap: onBuyerRequestsPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final catchesProvider = context.watch<CatchesProvider>();

    final records = user.isFisherman
        ? catchesProvider.listingsFor(user.id)
        : null;

    final availablePosts =
        records?.where((listing) => listing.canOrder).length ?? 0;

    return Scaffold(
      appBar: FishConAppBar(
        title: 'My Profile',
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
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 8),
                Center(
                  child: user.photoPath.trim().isEmpty
                      ? CircleAvatar(
                          radius: 44,
                          backgroundColor:
                              AppColors.selectedBackground,
                          foregroundColor: AppColors.primary,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : ClipOval(
                          child: SizedBox(
                            width: 88,
                            height: 88,
                            child: CatchPhoto(
                              path: user.photoPath,
                              semanticLabel:
                                  '${user.fullName} profile photo',
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 18),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.role.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.locationLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onEditProfile,
                  child: const Text('Edit Profile'),
                ),
                if (user.isBuyer &&
                    onBuyerRequestsPressed != null)
                  _buyerRequestsShortcut(),
                _section(
                  title: 'Contact Information',
                  children: [
                    _detail(
                      label: 'Contact number',
                      value: user.contactNumber,
                    ),
                    _detail(
                      label: 'Email',
                      value: user.email,
                    ),
                  ],
                ),
                _section(
                  title: user.isFisherman
                      ? 'Fishing / Pickup Details'
                      : 'Buyer Details',
                  children: [
                    if (user.isFisherman)
                      _detail(
                        label: 'Usual pickup / landing location',
                        value: user.usualPickupLocation,
                      ),
                    if (user.isBuyer)
                      _detail(
                        label: 'Business name',
                        value: user.businessName,
                      ),
                    _detail(
                      label: 'Introduction',
                      value: user.introduction,
                    ),
                  ],
                ),
                if (records != null) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Activity Summary',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _stat(
                        label: 'Catch posts',
                        count: records.length,
                      ),
                      _stat(
                        label: 'Available listings',
                        count: availablePosts,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                OutlinedButton(
                  onPressed: () => _confirmLogout(context),
                  child: const Text('Log Out'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
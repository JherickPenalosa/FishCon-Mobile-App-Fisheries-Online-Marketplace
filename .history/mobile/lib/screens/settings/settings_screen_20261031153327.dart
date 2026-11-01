import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onNotificationsPressed,
    this.onBackPressed,
  });

  final VoidCallback onNotificationsPressed;
  final VoidCallback? onBackPressed;

  Future<void> _chooseLocation(
    BuildContext context, {
    required String userId,
    required String currentLocation,
    required String profileCity,
  }) async {
    final locations = <String>{
      '',
      'Cabadbaran City',
      if (profileCity.trim().isNotEmpty) profileCity.trim(),
      if (currentLocation.isNotEmpty) currentLocation,
    };

    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Default marketplace location'),
          children: [
            for (final location in locations)
              SimpleDialogOption(
                onPressed: () {
                  Navigator.of(dialogContext).pop(location);
                },
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        location.isEmpty ? 'All locations' : location,
                      ),
                    ),
                    if (location == currentLocation)
                      const Icon(
                        Icons.check,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );

    if (!context.mounted || selected == null) {
      return;
    }

    if (context.read<AuthProvider>().currentUser?.id != userId) {
      return;
    }

    context.read<SettingsProvider>().updateSettings(
          userId: userId,
          marketplaceLocation: selected,
        );
  }

  Widget _guideSection(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }

  void _showGuide(
    BuildContext context,
    UserRole role,
  ) {
    final isFisherman = role == UserRole.fisherman;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isFisherman
                ? 'FishCon for Fishermen'
                : 'FishCon for Buyers',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isFisherman) ...[
                  _guideSection(
                    'Publish a catch',
                    'Open My Records and choose Add New Catch. '
                        'Enter the fish name, quantity, price, pickup '
                        'location, and arrival details. You can attach '
                        'up to three photos before publishing.',
                  ),
                  _guideSection(
                    'Manage your listings',
                    'Open one of your catch posts to edit it or '
                        'manage its orders. Use the three-dot menu '
                        'to mark it unavailable or restore it. '
                        'Listings with transaction records cannot '
                        'be deleted.',
                  ),
                  _guideSection(
                    'Find buyers',
                    'Open Buyers to browse public requests. '
                        'Comment, reply, or attach one of your '
                        'available catches. Use Message Buyer '
                        'for a private conversation.',
                  ),
                  _guideSection(
                    'Handle order requests',
                    'Open My Records → Order Requests. Accepting '
                        'a pending request reserves its quantity. '
                        'Declining a pending request does not change stock.',
                  ),
                  _guideSection(
                    'Complete a transaction',
                    'Arrange pickup and payment directly with '
                        'the buyer. Mark the confirmed order completed '
                        'only after pickup and payment. Cancelling '
                        'a confirmed order releases its reservation.',
                  ),
                ] else ...[
                  _guideSection(
                    'Browse available catches',
                    'Use Home to browse catch listings. Search by '
                        'fish name and use your location preference '
                        'to filter the marketplace. Open a card '
                        'to see its full details.',
                  ),
                  _guideSection(
                    'Place an order',
                    'Choose Order Now, enter the kilograms needed, '
                        'and review the total and pickup location. '
                        'Submit the request for the fisherman '
                        'to accept or decline.',
                  ),
                  _guideSection(
                    'Track your orders',
                    'Open My Orders to view pending, confirmed, '
                        'completed, declined, and cancelled orders. '
                        'Pending requests do not reserve stock. '
                        'You can cancel pending or confirmed orders.',
                  ),
                  _guideSection(
                    'Post what you need',
                    'Open Profile → My Buyer Requests to create '
                        'a public request. View fishermen’s replies '
                        'and any attached catches. You can edit, '
                        'close, reopen, or delete your own requests.',
                  ),
                  _guideSection(
                    'Arrange pickup',
                    'Use Message Fisherman to coordinate privately. '
                        'Payment is settled directly at pickup. '
                        'FishCon does not process payments.',
                  ),
                ],
                _guideSection(
                  'Public replies and private messages',
                  'Comments and replies are public. Private '
                      'conversations are available through the '
                      'Messages shortcut on Home. A public reply '
                      'does not create an order.',
                ),
                _guideSection(
                  'Notifications',
                  'The bell shows your account’s updates. '
                      'Tap an alert to open its related content. '
                      'Deleting an alert does not delete the '
                      'order, post, or message.',
                ),
                _guideSection(
                  'Profile and account',
                  'Update your information through Profile → '
                      'Edit Profile. If you change your contact '
                      'number, use the updated number when '
                      'logging in again.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Got It'),
            ),
          ],
        );
      },
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('About FishCon'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fresh Catch, Better Market',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'FishCon connects local fishermen and buyers '
                  'through catch listings, buyer requests, '
                  'direct ordering, and private conversations.',
                  style: TextStyle(height: 1.5),
                ),
                SizedBox(height: 16),
                Text(
                  'This interactive prototype uses sample data. '
                  'Changes remain during the current session '
                  'and reset when the app fully restarts.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _section({
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (int index = 0; index < children.length; index++) ...[
                  if (index > 0) const Divider(),
                  children[index],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final settings = context
        .watch<SettingsProvider>()
        .settingsFor(user.id);

    final settingsProvider = context.read<SettingsProvider>();

    return Scaffold(
      appBar: FishConAppBar(
        title: 'Settings',
        showBackButton: true,
        onBackPressed: onBackPressed,
        isSettingsPage: true,
        onSettingsPressed: () {},
        onNotificationsPressed: onNotificationsPressed,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _section(
                  title: 'Notifications',
                  children: [
                    SwitchListTile(
                      title: const Text('Message alerts'),
                      subtitle: const Text(
                        'Show in-app banners for new private messages.',
                      ),
                      value: settings.messageAlertsEnabled,
                      onChanged: (value) {
                        settingsProvider.updateSettings(
                          userId: user.id,
                          messageAlertsEnabled: value,
                        );
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Comment and reply alerts'),
                      subtitle: const Text(
                        'Show in-app banners for questions and replies.',
                      ),
                      value: settings.replyAlertsEnabled,
                      onChanged: (value) {
                        settingsProvider.updateSettings(
                          userId: user.id,
                          replyAlertsEnabled: value,
                        );
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Text(
                        'Order alerts stay enabled. Notification '
                        'history remains available when banners '
                        'are turned off.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                _section(
                  title: 'Preferences',
                  children: [
                    ListTile(
                      title: const Text(
                        'Default marketplace location',
                      ),
                      subtitle: Text(
                        settings.marketplaceLocation.isEmpty
                            ? 'All locations'
                            : settings.marketplaceLocation,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _chooseLocation(
                          context,
                          userId: user.id,
                          currentLocation: settings.marketplaceLocation,
                          profileCity: user.city,
                        );
                      },
                    ),
                    SwitchListTile(
                      title: const Text(
                        'Confirm before discarding changes',
                      ),
                      subtitle: const Text(
                        'Ask before leaving unfinished catch, '
                        'buyer-request, or profile forms.',
                      ),
                      value: settings.confirmBeforeDiscarding,
                      onChanged: (value) {
                        settingsProvider.updateSettings(
                          userId: user.id,
                          confirmBeforeDiscarding: value,
                        );
                      },
                    ),
                  ],
                ),
                _section(
                  title: 'Help & About',
                  children: [
                    ListTile(
                      title: const Text('How FishCon Works'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showGuide(context, user.role);
                      },
                    ),
                    ListTile(
                      title: const Text('About FishCon'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showAbout(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
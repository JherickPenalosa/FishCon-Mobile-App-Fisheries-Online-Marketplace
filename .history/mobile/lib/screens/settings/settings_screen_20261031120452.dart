import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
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
  }) async {
    final locations = <String>{
      '',
      'Cabadbaran City',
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

  void _showGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('How FishCon Works'),
          content: const SingleChildScrollView(
            child: Text(
              'Publish a catch\n'
              'Open My Records and choose Add New Catch. Enter the '
              'fish details, price, quantity, and pickup location, '
              'then publish your listing.\n\n'
              'Find buyers\n'
              'Open Buyers to browse requests. Comment on a post '
              'or message the buyer to discuss your available catch.\n\n'
              'Handle orders\n'
              'Buyers order through catch listings. Open Order '
              'Requests in My Records to accept or decline. '
              'Accepting an order reserves its quantity.\n\n'
              'Complete a sale\n'
              'Arrange pickup and payment directly with the buyer. '
              'Mark the order completed after pickup and payment.',
              style: TextStyle(height: 1.5),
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
                  'and direct ordering.',
                  style: TextStyle(height: 1.5),
                ),
                SizedBox(height: 16),
                Text(
                  'Interactive prototype · Version 1.0.0',
                  style: TextStyle(
                    color: AppColors.textSecondary,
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
                        'Order alerts stay enabled. Notification history '
                        'remains available when banners are turned off.',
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
                      title: const Text('Default marketplace location'),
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
                        );
                      },
                    ),
                    SwitchListTile(
                      title: const Text(
                        'Confirm before discarding changes',
                      ),
                      subtitle: const Text(
                        'Ask before leaving an unfinished catch '
                        'form or profile edit.',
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
                      onTap: () => _showGuide(context),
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
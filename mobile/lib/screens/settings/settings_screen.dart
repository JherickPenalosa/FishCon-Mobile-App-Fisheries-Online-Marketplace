import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_columns.dart';
import '../../app/workspace_sidebar.dart';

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

  Future<void> _restoreDefaults(BuildContext context, String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 490),
        icon: const Icon(Icons.restore_rounded),
        title: const Text('Restore default settings?'),
        scrollable: true,
        content: const Text(
          'This account will use dark mode and Cabadbaran City. Message alerts, reply alerts and discard confirmations will be turned on.\n\nYour profile, catches and orders will stay the same.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Restore settings'),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !context.mounted ||
        context.read<AuthProvider>().currentUser?.id != userId) {
      return;
    }
    context.read<SettingsProvider>().restoreDefaults(userId);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Default settings restored.')));
  }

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
                      Icon(
                        Icons.check,
                        color: context.fishColors.primary,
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

  Widget _guideSection(BuildContext context, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.fishColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }

  void _showGuide(BuildContext context, UserRole role) {
    final isFisherman = role == UserRole.fisherman;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isFisherman ? 'FishCon for Fishermen' : 'FishCon for Buyers',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isFisherman) ...[
                  _guideSection(
                    context,
                    'Publish a catch',
                    'Open My Records and choose Add New Catch. '
                        'Enter the fish name, quantity, price, pickup '
                        'location, and arrival details. You can attach '
                        'up to three photos before publishing.',
                  ),
                  _guideSection(
                    context,
                    'Manage your listings',
                    'Open one of your catch posts to edit it or '
                        'manage its orders. Use the three-dot menu '
                        'to mark it unavailable or restore it. '
                        'Listings with transaction records cannot '
                        'be deleted.',
                  ),
                  _guideSection(
                    context,
                    'Find buyers',
                    'Open Buyers to browse public requests. '
                        'Comment, reply, or attach one of your '
                        'available catches. Use Message Buyer '
                        'for a private conversation.',
                  ),
                  _guideSection(
                    context,
                    'Handle order requests',
                    'Open My Records → Order Requests. Accepting '
                        'a pending request reserves its quantity. '
                        'Declining a pending request does not change stock.',
                  ),
                  _guideSection(
                    context,
                    'Complete a transaction',
                    'Arrange pickup and payment directly with '
                        'the buyer. Mark the confirmed order completed '
                        'only after pickup and payment. Cancelling '
                        'a confirmed order releases its reservation.',
                  ),
                ] else ...[
                  _guideSection(
                    context,
                    'Browse available catches',
                    'Use Home to browse catch listings. Search by '
                        'fish name and use your location preference '
                        'to filter the marketplace. Open a card '
                        'to see its full details.',
                  ),
                  _guideSection(
                    context,
                    'Place an order',
                    'Choose Order Now, enter the kilograms needed, '
                        'and review the total and pickup location. '
                        'Submit the request for the fisherman '
                        'to accept or decline.',
                  ),
                  _guideSection(
                    context,
                    'Track your orders',
                    'Open My Orders to view pending, confirmed, '
                        'completed, declined, and cancelled orders. '
                        'Pending requests do not reserve stock. '
                        'You can cancel pending or confirmed orders.',
                  ),
                  _guideSection(
                    context,
                    'Post what you need',
                    'Open Profile → My Buyer Requests to create '
                        'a public request. View fishermen’s replies '
                        'and any attached catches. You can edit, '
                        'close, reopen, or delete your own requests.',
                  ),
                  _guideSection(
                    context,
                    'Arrange pickup',
                    'Use Message Fisherman to coordinate privately. '
                        'Payment is settled directly at pickup. '
                        'FishCon does not process payments.',
                  ),
                ],
                _guideSection(
                  context,
                  'Public replies and private messages',
                  'Comments and replies are public. Private '
                      'conversations are available through the '
                      'Messages shortcut on Home. A public reply '
                      'does not create an order.',
                ),
                _guideSection(
                  context,
                  'Notifications',
                  'The bell shows your account’s updates. '
                      'Tap an alert to open its related content. '
                      'Deleting an alert does not delete the '
                      'order, post, or message.',
                ),
                _guideSection(
                  context,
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
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fresh Catch, Better Market',
                  style: TextStyle(
                    color: context.fishColors.primary,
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
                    color: context.fishColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: context.fishColors.textMuted,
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

  Widget _section(
    BuildContext context,
    bool light, {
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
              style: TextStyle(
                color: light ? const Color(0xff00597a) : AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Material(
            clipBehavior: Clip.antiAlias,
            color: context.fishColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: light
                    ? const Color(0xffcadde7)
                    : context.fishColors.border,
              ),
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

    final settings = context.watch<SettingsProvider>().settingsFor(user.id);

    final settingsProvider = context.read<SettingsProvider>();

    final appearance = context.watch<WorkspaceAppearance?>();
    final light = settings.lightWorkspace;
    final page = Scaffold(
      backgroundColor: appearance == null ? null : Colors.transparent,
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
            constraints: BoxConstraints(
              maxWidth: WorkspaceColumns.desktop(context) ? 1180 : 600,
            ),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                HarborBanner(
                  heading: 'Make FishCon your own',
                  description: [
                    settings.marketplaceLocation.isEmpty
                        ? 'All locations'
                        : settings.marketplaceLocation,
                    light ? 'Light mode' : 'Dark mode',
                    settings.confirmBeforeDiscarding
                        ? 'Discard confirmation on'
                        : 'Discard confirmation off',
                  ].join('  /  '),
                  symbol: Icons.tune_rounded,
                  actions: [
                    FilledButton.icon(
                      onPressed: () => _showGuide(context, user.role),
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('View guide'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _restoreDefaults(context, user.id),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: Text(
                        WorkspaceColumns.desktop(context)
                            ? 'Restore defaults'
                            : 'Reset',
                      ),
                    ),
                  ],
                ),
                WorkspaceColumns(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _section(
                          context,
                          light,
                          title: 'Appearance',
                          children: [
                            SwitchListTile(
                              title: const Text('Light workspace'),
                              subtitle: const Text(
                                'Use light colors across your account.',
                              ),
                              value: light,
                              onChanged: (value) =>
                                  settingsProvider.updateSettings(
                                    userId: user.id,
                                    lightWorkspace: value,
                                  ),
                            ),
                          ],
                        ),
                        _section(
                          context,
                          light,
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
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                16,
                              ),
                              child: Text(
                                'Order alerts stay enabled. Notification '
                                'history remains available when banners '
                                'are turned off.',
                                style: TextStyle(
                                  color: light
                                      ? Colors.blueGrey.shade800
                                      : context.fishColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _section(
                          context,
                          light,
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
                          context,
                          light,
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
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (appearance == null) return page;
    return DecoratedBox(
      decoration: WorkspaceAppearance.background(light),
      child: page,
    );
  }
}

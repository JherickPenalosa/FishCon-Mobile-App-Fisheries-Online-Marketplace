import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

/// Account-scoped application preferences. The root owns both providers.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.authProvider,
    required this.settingsProvider,
  });

  final AuthProvider authProvider;
  final SettingsProvider settingsProvider;

  IconData _preferenceIcon(NotificationPreference preference) =>
      switch (preference) {
        NotificationPreference.newCatches => Icons.set_meal_outlined,
        NotificationPreference.reservations => Icons.assignment_outlined,
        NotificationPreference.messages => Icons.chat_bubble_outline,
        NotificationPreference.discussions => Icons.forum_outlined,
      };

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _setPreference(
    BuildContext context, {
    required String userId,
    required NotificationPreference preference,
    required bool enabled,
  }) {
    final error = settingsProvider.setNotificationPreference(
      expectedUserId: userId,
      preference: preference,
      enabled: enabled,
    );
    if (error != null) {
      _showMessage(context, error);
    }
  }

  Future<void> _confirmReset(BuildContext context, String userId) async {
    if (authProvider.currentUser?.id != userId) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset notification preferences?'),
        content: const Text(
          'All four notification categories will be enabled again for this '
          'account. Existing notifications will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset preferences'),
          ),
        ],
      ),
    );

    // A dialog may outlive the screen or the account that opened it.
    if (!context.mounted || confirmed != true) return;
    if (authProvider.currentUser?.id != userId) return;

    final error = settingsProvider.resetToDefaults(expectedUserId: userId);
    _showMessage(context, error ?? 'Notification preferences restored.');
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

  Widget _sectionHeading(IconData icon, String title) {
    return Row(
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
    );
  }

  Widget _notificationPanel(
    BuildContext context,
    String userId,
    AccountSettings settings,
  ) {
    final preferences = NotificationPreference.values;
    final enabledCount = preferences.where(settings.isEnabled).length;

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.notifications_outlined,
            'Notification preferences',
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose which future in-app alerts you want to receive. '
            'Changes are saved automatically for your account.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            '$enabledCount of ${preferences.length} notification categories enabled',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < preferences.length; index++) ...[
            const Divider(height: 1, color: AppColors.divider),
            _preferenceTile(context, userId, settings, preferences[index]),
          ],
          const SizedBox(height: 8),
          const Text(
            'New catch alerts currently apply to buyers with matching city '
            'and barangay. Other notification categories follow the '
            'existing event and recipient rules.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _preferenceTile(
    BuildContext context,
    String userId,
    AccountSettings settings,
    NotificationPreference preference,
  ) {
    return SwitchListTile(
      key: ValueKey('${userId}_${preference.name}'),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      secondary: Icon(_preferenceIcon(preference), color: AppColors.primary),
      title: Text(
        preference.label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          preference.description,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
      ),
      value: settings.isEnabled(preference),
      onChanged: (enabled) => _setPreference(
        context,
        userId: userId,
        preference: preference,
        enabled: enabled,
      ),
    );
  }

  Widget _resetPanel(
    BuildContext context,
    String userId,
    AccountSettings settings,
  ) {
    final allEnabled = NotificationPreference.values.every(settings.isEnabled);

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(Icons.restore, 'Reset preferences'),
          const SizedBox(height: 12),
          const Text(
            'Restore all notification preferences to their default values. '
            'This only affects your current account.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: allEnabled
                  ? null
                  : () => _confirmReset(context, userId),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset to defaults'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // SettingsProvider forwards auth changes, so a single listener is enough.
    return ListenableBuilder(
      listenable: settingsProvider,
      builder: (context, child) {
        final user = authProvider.currentUser;
        final settings = settingsProvider.currentSettings;
        if (user == null || settings == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Log in to manage your settings.'),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 16.0 : 32.0;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: SingleChildScrollView(
                  key: ValueKey('settings_${user.id}'),
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Settings',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Manage your FishCon application preferences.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _notificationPanel(context, user.id, settings),
                      const SizedBox(height: 16),
                      _resetPanel(context, user.id, settings),
                      const SizedBox(height: 16),
                      const Text(
                        'Turning off alerts does not disable catches, '
                        'reservations, messaging or public discussions. '
                        'Existing notification history is preserved. '
                        'Preferences are retained during this prototype '
                        'session and reset when the app restarts.',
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

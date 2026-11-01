import 'package:flutter/foundation.dart';

/// Preferences belonging to one FishCon account.
class AccountSettings {
  const AccountSettings({
    this.messageAlertsEnabled = true,
    this.replyAlertsEnabled = true,
    this.confirmBeforeDiscarding = true,
    this.marketplaceLocation = 'Cabadbaran City',
  });

  // Controls in-app banners, not notification history.
  final bool messageAlertsEnabled;
  final bool replyAlertsEnabled;

  final bool confirmBeforeDiscarding;
  final String marketplaceLocation;

  AccountSettings copyWith({
    bool? messageAlertsEnabled,
    bool? replyAlertsEnabled,
    bool? confirmBeforeDiscarding,
    String? marketplaceLocation,
  }) {
    return AccountSettings(
      messageAlertsEnabled:
          messageAlertsEnabled ?? this.messageAlertsEnabled,
      replyAlertsEnabled:
          replyAlertsEnabled ?? this.replyAlertsEnabled,
      confirmBeforeDiscarding:
          confirmBeforeDiscarding ?? this.confirmBeforeDiscarding,
      marketplaceLocation:
          marketplaceLocation ?? this.marketplaceLocation,
    );
  }
}

/// Holds separate preferences for each account during the session.
///
/// Keep this provider above authentication navigation so logging out
/// does not remove the account's preferences.
class SettingsProvider extends ChangeNotifier {
  final Map<String, AccountSettings> _settingsByUserId = {};

  /// Accounts without saved preferences receive these defaults.
  static const AccountSettings defaults = AccountSettings();

  AccountSettings settingsFor(String userId) {
    return _settingsByUserId[userId] ?? defaults;
  }

  /// Changes only the supplied preferences for the selected account.
  void updateSettings({
    required String userId,
    bool? messageAlertsEnabled,
    bool? replyAlertsEnabled,
    bool? confirmBeforeDiscarding,
    String? marketplaceLocation,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(
        userId,
        'userId',
        'An account ID is required.',
      );
    }

    final current = settingsFor(userId);

    // An empty location represents all locations.
    final updated = current.copyWith(
      messageAlertsEnabled: messageAlertsEnabled,
      replyAlertsEnabled: replyAlertsEnabled,
      confirmBeforeDiscarding: confirmBeforeDiscarding,
      marketplaceLocation: marketplaceLocation?.trim(),
    );

    final unchanged =
        current.messageAlertsEnabled == updated.messageAlertsEnabled &&
        current.replyAlertsEnabled == updated.replyAlertsEnabled &&
        current.confirmBeforeDiscarding ==
            updated.confirmBeforeDiscarding &&
        current.marketplaceLocation == updated.marketplaceLocation;

    if (unchanged) {
      return;
    }

    _settingsByUserId[userId] = updated;
    notifyListeners();
  }
}
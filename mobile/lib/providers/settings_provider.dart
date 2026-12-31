import 'package:flutter/foundation.dart';

import '../models/account_settings.dart';
import '../repositories/settings_repository.dart';

export '../models/account_settings.dart';

/// Holds separate preferences for each account during the session.
///
/// Keep this provider above authentication navigation so logging out
/// does not remove the account's preferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._settings);
  final SettingsRepository _settings;

  /// Accounts without saved preferences receive these defaults.
  static const AccountSettings defaults = AccountSettings();

  AccountSettings settingsFor(String userId) {
    return _settings.find(userId) ?? defaults;
  }

  void restoreDefaults(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'An account ID is required.');
    }
    _settings.save(userId, defaults);
    notifyListeners();
  }

  /// Changes only the supplied preferences for the selected account.
  void updateSettings({
    required String userId,
    bool? lightWorkspace,
    bool? messageAlertsEnabled,
    bool? replyAlertsEnabled,
    bool? confirmBeforeDiscarding,
    String? marketplaceLocation,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'An account ID is required.');
    }

    final current = settingsFor(userId);

    // An empty location represents all locations.
    final updated = current.copyWith(
      lightWorkspace: lightWorkspace,
      messageAlertsEnabled: messageAlertsEnabled,
      replyAlertsEnabled: replyAlertsEnabled,
      confirmBeforeDiscarding: confirmBeforeDiscarding,
      marketplaceLocation: marketplaceLocation?.trim(),
    );

    final unchanged =
        current.lightWorkspace == updated.lightWorkspace &&
        current.messageAlertsEnabled == updated.messageAlertsEnabled &&
        current.replyAlertsEnabled == updated.replyAlertsEnabled &&
        current.confirmBeforeDiscarding == updated.confirmBeforeDiscarding &&
        current.marketplaceLocation == updated.marketplaceLocation;

    if (unchanged) {
      return;
    }

    _settings.save(userId, updated);
    notifyListeners();
  }
}

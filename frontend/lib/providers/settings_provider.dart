import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import 'auth_provider.dart';

/// User-facing categories for the existing in-app notification types.
enum NotificationPreference {
  newCatches,
  reservations,
  messages,
  discussions,
}

extension NotificationPreferenceInfo on NotificationPreference {
  String get label => switch (this) {
    NotificationPreference.newCatches => 'New catch alerts',
    NotificationPreference.reservations => 'Reservation updates',
    NotificationPreference.messages => 'Private messages',
    NotificationPreference.discussions => 'Questions & comments',
  };

  String get description => switch (this) {
    NotificationPreference.newCatches =>
      'Notifications for new catches in your city and barangay.',
    NotificationPreference.reservations =>
      'Reservation requests, confirmations and other status updates.',
    NotificationPreference.messages =>
      'Notifications when someone sends you a private message.',
    NotificationPreference.discussions =>
      'Notifications for comments on your catches and replies to your comments.',
  };
}

/// Immutable preferences for one account. All alerts are enabled by default.
@immutable
class AccountSettings {
  const AccountSettings({
    this.newCatchAlerts = true,
    this.reservationAlerts = true,
    this.messageAlerts = true,
    this.discussionAlerts = true,
  });

  final bool newCatchAlerts;
  final bool reservationAlerts;
  final bool messageAlerts;
  final bool discussionAlerts;

  bool isEnabled(NotificationPreference preference) => switch (preference) {
    NotificationPreference.newCatches => newCatchAlerts,
    NotificationPreference.reservations => reservationAlerts,
    NotificationPreference.messages => messageAlerts,
    NotificationPreference.discussions => discussionAlerts,
  };

  AccountSettings copyWith({
    bool? newCatchAlerts,
    bool? reservationAlerts,
    bool? messageAlerts,
    bool? discussionAlerts,
  }) {
    return AccountSettings(
      newCatchAlerts: newCatchAlerts ?? this.newCatchAlerts,
      reservationAlerts: reservationAlerts ?? this.reservationAlerts,
      messageAlerts: messageAlerts ?? this.messageAlerts,
      discussionAlerts: discussionAlerts ?? this.discussionAlerts,
    );
  }

  AccountSettings withPreference(
    NotificationPreference preference,
    bool enabled,
  ) => switch (preference) {
    NotificationPreference.newCatches => copyWith(newCatchAlerts: enabled),
    NotificationPreference.reservations => copyWith(reservationAlerts: enabled),
    NotificationPreference.messages => copyWith(messageAlerts: enabled),
    NotificationPreference.discussions => copyWith(discussionAlerts: enabled),
  };
}

/// Shared, account-scoped application preferences for the web prototype.
///
/// Own one instance at the application root. Logout keeps each account's
/// preferences; a browser refresh or app restart restores the defaults.
/// This is a session-only simulation, not backend access control.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({required this._authProvider}) {
    _authProvider.addListener(_onAccountChanged);
  }

  final AuthProvider _authProvider;
  final Map<String, AccountSettings> _settingsByUser = {};

  void _onAccountChanged() {
    notifyListeners();
  }

  /// Only exposes the signed-in account's settings to the settings screen.
  /// A null result means no account is signed in.
  AccountSettings? get currentSettings {
    final user = _authProvider.currentUser;
    if (user == null) return null;
    return _settingsByUser[user.id] ?? const AccountSettings();
  }

  /// Immediately saves one switch for the authenticated account.
  /// Returns null on success or an error message if the account changed.
  String? setNotificationPreference({
    required String expectedUserId,
    required NotificationPreference preference,
    required bool enabled,
  }) {
    final user = _authProvider.currentUser;
    if (user == null) return 'Log in before changing your settings.';
    if (user.id != expectedUserId) {
      return 'Your account has changed. Reopen Settings and try again.';
    }

    final settings = _settingsByUser[user.id] ?? const AccountSettings();
    if (settings.isEnabled(preference) == enabled) return null;

    _settingsByUser[user.id] = settings.withPreference(preference, enabled);
    notifyListeners();
    return null;
  }

  /// Restores the defaults for the authenticated account only.
  /// Existing notifications and underlying domain records are not affected.
  String? resetToDefaults({required String expectedUserId}) {
    final user = _authProvider.currentUser;
    if (user == null) return 'Log in before resetting your settings.';
    if (user.id != expectedUserId) {
      return 'Your account has changed. Reopen Settings and try again.';
    }

    if (_settingsByUser.remove(user.id) != null) {
      notifyListeners();
    }
    return null;
  }

  /// Checks the intended recipient's preference, not the sender's.
  ///
  /// Intended for the NotificationsProvider before creating a new alert.
  /// This does not authorize an event or make another account's settings
  /// editable. Event producers must still validate roles and recipients.
  bool allowsNotification({
    required String recipientId,
    required AppNotificationType type,
  }) {
    final recipient = _authProvider.userById(recipientId.trim());
    if (recipient == null) return false;

    final settings =
        _settingsByUser[recipient.id] ?? const AccountSettings();
    final preference = switch (type) {
      AppNotificationType.newCatch => NotificationPreference.newCatches,
      AppNotificationType.reservationRequested ||
      AppNotificationType.reservationConfirmed ||
      AppNotificationType.reservationDeclined ||
      AppNotificationType.reservationCancelled ||
      AppNotificationType.reservationCompleted =>
        NotificationPreference.reservations,
      AppNotificationType.newMessage => NotificationPreference.messages,
      AppNotificationType.catchComment || AppNotificationType.commentReply =>
        NotificationPreference.discussions,
    };

    return settings.isEnabled(preference);
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAccountChanged);
    super.dispose();
  }
}

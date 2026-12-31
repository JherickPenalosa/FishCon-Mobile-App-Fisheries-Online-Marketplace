/// Preferences belonging to one FishCon account.
class AccountSettings {
  const AccountSettings({
    this.lightWorkspace = false,
    this.messageAlertsEnabled = true,
    this.replyAlertsEnabled = true,
    this.confirmBeforeDiscarding = true,
    this.marketplaceLocation = 'Cabadbaran City',
  });

  final bool lightWorkspace;

  // These preferences control banners. Notification history is independent.
  final bool messageAlertsEnabled;
  final bool replyAlertsEnabled;

  final bool confirmBeforeDiscarding;
  final String marketplaceLocation;

  AccountSettings copyWith({
    bool? lightWorkspace,
    bool? messageAlertsEnabled,
    bool? replyAlertsEnabled,
    bool? confirmBeforeDiscarding,
    String? marketplaceLocation,
  }) {
    return AccountSettings(
      lightWorkspace: lightWorkspace ?? this.lightWorkspace,
      messageAlertsEnabled: messageAlertsEnabled ?? this.messageAlertsEnabled,
      replyAlertsEnabled: replyAlertsEnabled ?? this.replyAlertsEnabled,
      confirmBeforeDiscarding:
          confirmBeforeDiscarding ?? this.confirmBeforeDiscarding,
      marketplaceLocation: marketplaceLocation ?? this.marketplaceLocation,
    );
  }
}

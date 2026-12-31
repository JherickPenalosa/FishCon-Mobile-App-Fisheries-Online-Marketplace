import 'package:flutter/foundation.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/providers/settings_provider.dart';

abstract class AppearancePreference extends ValueNotifier<bool> {
  AppearancePreference(this._auth, this._settings, bool light) : super(light) {
    _auth.addListener(_syncLogin);
    _settings.addListener(_syncSettings);
  }

  final AuthProvider _auth;
  final SettingsProvider _settings;
  String? _accountId;

  // Apply the device choice before the first dashboard frame.
  void _syncLogin() {
    final id = _auth.currentUser?.id;
    if (id == _accountId) return;
    _accountId = id;
    if (id != null) {
      _settings.updateSettings(userId: id, lightWorkspace: value);
    }
  }

  void _syncSettings() {
    final id = _accountId;
    if (id != null) _save(_settings.settingsFor(id).lightWorkspace);
  }

  void toggle() => _save(!value);

  void _save(bool light) {
    if (light == value) return;
    value = light;
    persist(light);
  }

  void persist(bool light);

  @override
  void dispose() {
    _auth.removeListener(_syncLogin);
    _settings.removeListener(_syncSettings);
    super.dispose();
  }
}

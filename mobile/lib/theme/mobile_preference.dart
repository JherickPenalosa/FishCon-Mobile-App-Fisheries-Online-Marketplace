import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import 'appearance_preference.dart';

class MobilePreference extends AppearancePreference {
  MobilePreference(AuthProvider auth, SettingsProvider settings)
    : super(auth, settings, false) {
    _restore(auth);
  }
  static const _key = 'fishcon.light';
  bool _changed = false;
  Future<void> _restore(AuthProvider auth) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_changed && !auth.isLoggedIn) value = prefs.getBool(_key) ?? false;
    } catch (_) {
      // Storage can be unavailable. Keep the session preference.
    }
  }

  @override
  Future<void> persist(bool light) async {
    _changed = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, light);
    } catch (_) {
      // Continue in memory if device storage is unavailable.
    }
  }

  @override
  void dispose() {
    _changed = true;
    super.dispose();
  }
}

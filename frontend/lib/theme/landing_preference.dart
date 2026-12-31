import 'package:mobile/theme/appearance_preference.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/providers/settings_provider.dart';

import 'preference_stub.dart'
    if (dart.library.js_interop) 'preference_web.dart';

class LandingPreference extends AppearancePreference {
  LandingPreference(AuthProvider auth, SettingsProvider settings)
    : super(auth, settings, readLightMode());
  @override
  void persist(bool light) => saveLightMode(light);
}

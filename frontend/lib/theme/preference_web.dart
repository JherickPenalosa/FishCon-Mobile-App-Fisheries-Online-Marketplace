import 'package:web/web.dart' as web;

const _key = 'fishcon.landing.light';
bool readLightMode() {
  try {
    return web.window.localStorage.getItem(_key) == 'true';
  } catch (_) {
    return false;
  }
}

void saveLightMode(bool light) {
  try {
    web.window.localStorage.setItem(_key, light.toString());
  } catch (_) {
    // Blocked storage still allows switching for this session.
  }
}

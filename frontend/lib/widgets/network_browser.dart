import 'dart:js_interop';

@JS('navigator.onLine')
external bool get _online;
@JS('window.addEventListener')
external void _listen(String name, JSFunction listener);
@JS('window.removeEventListener')
external void _remove(String name, JSFunction listener);

void Function() observeOffline(void Function(bool) update) {
  final listener = ((JSAny? event) => update(!_online)).toJS;
  _listen('online', listener);
  _listen('offline', listener);
  update(!_online);
  return () {
    _remove('online', listener);
    _remove('offline', listener);
  };
}

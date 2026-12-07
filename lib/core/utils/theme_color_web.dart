import 'dart:js_interop';

@JS('__setThemeColor')
external void _setThemeColor(JSString hex);

/// Web: mengubah <meta name="theme-color"> (fungsinya didefinisikan di web/index.html).
void setThemeColor(String hex) {
  try {
    _setThemeColor(hex.toJS);
  } catch (_) {}
}

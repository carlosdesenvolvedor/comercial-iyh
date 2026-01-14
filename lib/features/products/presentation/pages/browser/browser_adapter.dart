// This file exports the correct implementation based on the platform.

export 'browser_stub.dart'
  if (dart.library.io) 'browser_windows_shim.dart'
  if (dart.library.html) 'browser_standard.dart';

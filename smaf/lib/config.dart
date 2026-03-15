// Cross-platform base URL provider.
// Uses a conditional import so web builds don't import `dart:io`.
import 'config_mobile.dart' if (dart.library.html) 'config_web.dart';

/// Returns the default backend base URL for the current platform.
/// - Android emulator -> 10.0.2.2
/// - iOS simulator / desktop -> localhost
/// - Web -> localhost
String getBaseUrl() => getPlatformBaseUrl();

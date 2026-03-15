// Mobile / native implementation (imports dart:io)
import 'dart:io' show Platform;

String getPlatformBaseUrl() {
  // Android emulator must use 10.0.2.2 to reach host localhost.
  try {
    if (Platform.isAndroid) return 'http://10.0.2.2:8080';
  } catch (_) {}
  // Default for other native platforms
  return 'http://localhost:8080';
}

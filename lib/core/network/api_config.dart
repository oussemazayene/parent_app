import 'package:flutter/foundation.dart';

/// Where the NestJS backend lives.
///
/// Override at build time, e.g. for a real phone on the same Wi-Fi:
///   flutter run --dart-define=API_URL=http://192.168.1.20:3000/api
class ApiConfig {
  static const String _fromEnvironment = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_fromEnvironment.isNotEmpty) return _fromEnvironment;
    // The Android emulator reaches the host computer through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }
}

import 'package:flutter/material.dart';

import 'app.dart';

/// Entry point.
///
/// `API_BASE_URL` can be overridden at build/run time:
///   flutter run --dart-define=API_BASE_URL=https://api.example.com
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.tuition.local',
  );

  runApp(const TuitionApp(apiBaseUrl: apiBaseUrl));
}

abstract class AppConfig {
  /// Override per build: flutter run --dart-define=API_URL=https://sos-api.vercel.app
  /// Android emulator → http://10.0.2.2:3100 (localhost there is the emulator itself).
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3100',
  );

  static const String childHelpline = '108';
  static const String policeHelpline = '102';
}

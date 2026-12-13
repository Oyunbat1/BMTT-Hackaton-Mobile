abstract class AppConfig {
  /// Override per build: flutter run --dart-define=API_URL=https://sos-api.vercel.app
  /// Android emulator → http://10.0.2.2:3100 (localhost there is the emulator itself).
  static const String apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3100');

  /// Prototype's "try it" buttons (seeded demo accounts). Turn off with --dart-define=DEMO_LOGIN=false.
  static const bool demoLogin = bool.fromEnvironment('DEMO_LOGIN', defaultValue: true);
  static const String demoPassword = 'demo1234'; // same value as back-end/db/seed.sql

  /// The illustrated user guide, served by the back-end (back-end/public/heybro-guide.pdf).
  static const String guideUrl = '$apiUrl/heybro-guide.pdf';

  static const String childHelpline = '108';
  static const String policeHelpline = '102';
}

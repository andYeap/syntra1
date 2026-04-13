class AppConfig {
  static const String appName = 'ERP Toko';

  /// URL backend API.
  /// Development : http://127.0.0.1:8080/api/v1  (default)
  /// Production  : set via --dart-define=API_BASE_URL=https://your-app.railway.app/api/v1
  static const String backendBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api/v1',
  );

  /// Google OAuth Desktop Client ID (Windows).
  static const String googleDesktopClientId = String.fromEnvironment(
    'GOOGLE_OAUTH_DESKTOP_CLIENT_ID',
    defaultValue: '',
  );

  /// Google OAuth Desktop Client Secret (Windows).
  static const String googleDesktopClientSecret = String.fromEnvironment(
    'GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET',
    defaultValue: '',
  );

  /// true jika credentials Google OAuth Desktop sudah diisi via --dart-define.
  static bool get isGoogleOAuthConfigured =>
      googleDesktopClientId.isNotEmpty && googleDesktopClientSecret.isNotEmpty;

  /// true jika app berjalan di production (bukan localhost).
  static bool get isProduction =>
      !backendBaseUrl.contains('127.0.0.1') &&
      !backendBaseUrl.contains('localhost') &&
      !backendBaseUrl.contains('10.0.2.2');

  /// Nama environment untuk ditampilkan di UI debug.
  static String get environmentLabel =>
      isProduction ? 'Production' : 'Development';
}

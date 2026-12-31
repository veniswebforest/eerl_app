class AppConstants {
  AppConstants._();

  static const assetImage = 'assets/images/';
  static const assetIcon = 'assets/icons/';
  static const assetSvg = 'assets/svg/';
  static const assetLottie = 'assets/lottie/';
  static const assetRoot = 'assets/';

  static const String appName = 'EERL App';

  static const String apiBaseUrl = 'https://api.eco-vision.in/api/v1';
  static const String sendOtpPath = '/mobile/auth/send-otp';
  static const String verifyOtpPath = '/mobile/auth/verify-otp';
  static const String logoutPath = '/mobile/auth/logout';

  /// Sign-in by email, for a Source (customer) login (4 Dec 2026).
  static const String sendEmailCodePath = '/mobile/auth/send-email-code';
  static const String verifyEmailCodePath = '/mobile/auth/verify-email-code';
  static const String bootstrapPath = '/mobile/bootstrap';

  // SharedPreferences Keys
  static const String themeKey = 'app_theme_mode';
  static const String localeKey = 'app_locale';
  static const String accessTokenKey = 'auth_access_token';
  static const String sessionExpiresAtKey = 'auth_session_expires_at';

  // Default Values
  static const String defaultLocale = 'en';

  // Supported Locales
  static const List<String> supportedLocaleCodes = ['en', 'gu', 'hi'];
}

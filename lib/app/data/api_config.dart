/// Central place for the backend base URL.
///
/// The PHP backend lives at:  http://<host>/LifestyleBackend/api
/// Clean URLs are enabled via .htaccess, so endpoints look like
///   {baseUrl}/auth/send-otp , {baseUrl}/services , {baseUrl}/shops/5 ...
///
/// Pick the host that matches how you run the app:
///   • Android emulator      -> 10.0.2.2  (maps to the PC's localhost)
///   • iOS simulator         -> 127.0.0.1
///   • Real phone (same WiFi) -> your PC's LAN IP, e.g. 192.168.1.5
class ApiConfig {
  // 👉 change only this line for your environment
  static const String host = 'dev.variaindia.com';

  static const String baseUrl = 'https://$host';

  /// Uploaded files (profile images) are served from the app root.
  static const String rootUrl = 'https://$host';

  /// Current build number of THIS app, per platform. Bump on every release
  /// so the update dialog fires when the server has a higher build_number.
  static const int androidBuildNumber = 24;
  static const int iosBuildNumber = 24;

  /// Store identifiers used by the "Update Now" button.
  static const String androidPackage = 'com.varia.lifestyle'; // Play Store id
  static const String iosAppStoreId = '6810941305';           // App Store Connect "Apple ID" of Life Style Exposure

  /// Legal pages (GitHub Pages, repo vaibhavghugase/lifestyle-policies).
  static const String privacyUrl = 'https://vaibhavghugase.github.io/lifestyle-policies/privacy.html';
  static const String termsUrl = 'https://vaibhavghugase.github.io/lifestyle-policies/terms.html';

  /// App Review demo login. Apple's reviewers cannot receive WhatsApp OTPs, so
  /// this number signs in with a fixed code to the "App Review" demo account.
  /// 5555500001 cannot be a real Indian mobile number (those start with 6-9),
  /// so no real person's account is reachable this way. Give both values to
  /// Apple in App Store Connect → App Review Information → Sign-in required.
  static const String reviewMobile = '5555500001';
  static const String reviewOtp = '246810';
}


import Flutter
import UIKit
import UserNotifications

// UIScene lifecycle (required on iOS 27: apps without it are stopped at launch
// by UIKit's "NoSceneLifecycleAdoption" check — App Review rejection of build 18).
// Plugins are registered when the implicit engine is created by the scene,
// not in didFinishLaunching. The scene itself is FlutterSceneDelegate, set in
// Info.plist → UIApplicationSceneManifest.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Route notification callbacks through FlutterAppDelegate, which passes
    // them to every plugin (firebase_messaging and flutter_local_notifications).
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

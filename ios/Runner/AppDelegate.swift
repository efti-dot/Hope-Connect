import Flutter
import UIKit
import FirebaseCore
import GoogleMaps  // ← Add this import

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // Initialize Google Maps for iOS
    GMSServices.provideAPIKey("AIzaSyDh_bLhAAE1Pfg8AIPDlsC5qgSYJXZHGYA")

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Required on iOS (Android uses AndroidManifest meta-data). Map crashes without this.
    // Enable "Maps SDK for iOS" for this key in Google Cloud Console; bundle id must match restrictions.
    GMSServices.provideAPIKey("AIzaSyCK6Qi-03sumx8A9TcjykuSSMb4HM8bw5Y")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

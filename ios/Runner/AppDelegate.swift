import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    guard let controller = window?.rootViewController as? FlutterViewController else {
      GeneratedPluginRegistrant.register(with: self)
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    let accessibilityChannel = FlutterMethodChannel(name: "autoclicker/accessibility",
                                              binaryMessenger: controller.binaryMessenger)
    
    accessibilityChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      
      switch call.method {
      case "isAccessibilityEnabled":
        // iOS doesn't have the same accessibility service model as Android
        // We can check if VoiceOver is enabled, but it's not the same thing
        result(false)
        
      case "requestAccessibilityPermission":
        // iOS doesn't allow apps to request accessibility permissions programmatically
        // Users must enable it manually in Settings > Accessibility
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        result(nil)
        
      case "isOverlayPermissionGranted":
        // iOS doesn't have overlay permission like Android
        // Apps can show overlays within their own window
        result(true)
        
      case "requestOverlayPermission":
        // iOS doesn't need overlay permission
        result(nil)
        
      case "performTap":
        // iOS doesn't support programmatic taps for security reasons
        // This is a fundamental iOS security restriction
        result(false)
        
      case "performSwipe":
        // iOS doesn't support programmatic swipes for security reasons
        result(false)
        
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

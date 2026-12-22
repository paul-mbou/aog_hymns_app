import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Match Springboard icon to preferred language before Flutter boots.
    Self.syncAppIcon(languageCode: nil)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BrandIconSync")
    let messenger = registrar?.messenger()
    guard let messenger else { return }

    let channel = FlutterMethodChannel(
      name: "ag_hymns/brand_icon",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "setLanguage":
        Self.syncAppIcon(languageCode: call.arguments as? String)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// `nil` language uses the device preferred language.
  /// French → alternate `AppIconFR`; otherwise primary `AppIcon`.
  private static func syncAppIcon(languageCode: String?) {
    guard UIApplication.shared.supportsAlternateIcons else { return }

    let code: String
    if let languageCode, !languageCode.isEmpty {
      code = languageCode.lowercased()
    } else if let preferred = Locale.preferredLanguages.first {
      code = String(preferred.prefix(2)).lowercased()
    } else {
      code = "en"
    }

    let desiredName: String? = (code == "fr") ? "AppIconFR" : nil
    if UIApplication.shared.alternateIconName == desiredName {
      return
    }
    UIApplication.shared.setAlternateIconName(desiredName) { error in
      if let error {
        NSLog("Brand icon switch failed: \(error.localizedDescription)")
      }
    }
  }
}

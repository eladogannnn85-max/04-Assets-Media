import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.applicationRegistrar
    let channel = FlutterMethodChannel(
      name: "ars_vision/native_assets",
      binaryMessenger: registrar.messenger()
    )

    channel.setMethodCallHandler { call, result in
      guard call.method == "inspectAsset" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let args = call.arguments as? [String: Any]
      let assetPath = (args?["assetPath"] as? String) ?? "assets/data/museum_manifest.json"
      let key = registrar.lookupKey(forAsset: assetPath)
      if let path = Bundle.main.path(forResource: key, ofType: nil),
         let attrs = try? FileManager.default.attributesOfItem(atPath: path),
         let fileSize = attrs[.size] as? NSNumber {
        result([
          "platform": "iOS (NSBundle.main)",
          "lookupKey": key,
          "bytes": fileSize.intValue,
        ])
      } else {
        result(
          FlutterError(
            code: "ASSET_ERROR",
            message: "NSBundle varlığı bulunamadı: \(key)",
            details: nil
          )
        )
      }
    }
  }
}

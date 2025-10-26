import Flutter
import UIKit

/// Plugin for retrieving storage information on iOS.
public class StorageInfoPlugin: NSObject, FlutterPlugin {
  /// Registers the plugin with the Flutter registrar.
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "storage_info_plugin", binaryMessenger: registrar.messenger())
    let instance = StorageInfoPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  /// Handles incoming method calls from Flutter.
  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      /// Returns the current iOS version.
      result("iOS " + UIDevice.current.systemVersion)
    case "getStorageInfo":
      /// Returns FlutterMethodNotImplemented for getStorageInfo.
      result(FlutterMethodNotImplemented)
    default:
      /// Returns FlutterMethodNotImplemented for any unimplemented method.
      result(FlutterMethodNotImplemented)
    }
  }
}

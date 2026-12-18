import WidgetKit
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: bildirimler uygulama açıkken de sunulabilsin.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    installWidgetChannel(engineBridge)
  }

  private var widgetChannel: FlutterMethodChannel?

  @objc private func widgetPending(_ note: Notification) {
    widgetChannel?.invokeMethod("pending", arguments: nil)
  }

  private func installWidgetChannel(_ bridge: FlutterImplicitEngineBridge) {
    guard #available(iOS 17.0, *),
          let registrar = bridge.pluginRegistry.registrar(forPlugin: "HydroWidgetBridge") else { return }
    let channel = FlutterMethodChannel(name: "com.rectus.hydrosen/widget", binaryMessenger: registrar.messenger())
    widgetChannel = channel
    NotificationCenter.default.addObserver(self, selector: #selector(widgetPending(_:)),
                                           name: WidgetStore.pending, object: nil)
    channel.setMethodCallHandler { call, reply in
      switch call.method {
      case "take":
        let defaults = UserDefaults(suiteName: WidgetStore.group)
        let stamp = defaults?.object(forKey: "widgetTap") as? Date
        defaults?.removeObject(forKey: "widgetTap")
        reply(stamp.map { (0.0...120.0).contains(Date().timeIntervalSince($0)) } ?? false)
      case "publish":
        guard let url = WidgetStore.snapshot, var data = call.arguments as? [String: Any] else {
          reply(FlutterError(code: "widget", message: "App Group unavailable", details: nil))
          return
        }
        for key in ["small", "wide", "emptysmall", "emptywide"] {
          data[key] = (data[key] as? FlutterStandardTypedData)?.data
        }
        do {
          let bytes = try PropertyListSerialization.data(fromPropertyList: data, format: .binary, options: 0)
          try bytes.write(to: url, options: .atomic)
          WidgetCenter.shared.reloadTimelines(ofKind: "HydroWidget")
          reply(nil)
        } catch {
          reply(FlutterError(code: "widget", message: error.localizedDescription, details: nil))
        }
      default: reply(FlutterMethodNotImplemented)
      }
    }
  }
}

import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UNUserNotificationCenterDelegate {
  private var stageAlarmChannel: FlutterMethodChannel?
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(name: "poker_bank/stage_alarm", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      StageAlarmBridge.handle(call: call, result: result)
    }
    stageAlarmChannel = channel
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound, .list])
  }
}

enum StageAlarmBridge {
  static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
        result(nil)
      }
    case "schedule":
      guard let args = call.arguments as? [String: Any],
            let id = args["id"] as? String,
            let whenMillis = args["whenMillis"] as? NSNumber else {
        result(FlutterError(code: "bad_args", message: "Missing schedule args", details: nil))
        return
      }
      let title = args["title"] as? String ?? "Poker Bank"
      let body = args["body"] as? String ?? ""
      schedule(id: id, whenMillis: whenMillis.doubleValue, title: title, body: body)
      result(nil)
    case "cancel":
      let id = (call.arguments as? [String: Any])?["id"] as? String ?? ""
      UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
      result(nil)
    case "showNow":
      let args = call.arguments as? [String: Any]
      let id = args?["id"] as? String ?? "stage"
      let title = args?["title"] as? String ?? "Poker Bank"
      let body = args?["body"] as? String ?? ""
      showNow(id: id, title: title, body: body)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func content(title: String, body: String) -> UNMutableNotificationContent {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.sound = UNNotificationSound.default
    if #available(iOS 15.0, *) {
      content.interruptionLevel = .timeSensitive
    }
    return content
  }

  static func schedule(id: String, whenMillis: Double, title: String, body: String) {
    let interval = max(1, (whenMillis / 1000.0) - Date().timeIntervalSince1970)
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
    let request = UNNotificationRequest(identifier: id, content: content(title: title, body: body), trigger: trigger)
    UNUserNotificationCenter.current().add(request)
  }

  static func showNow(id: String, title: String, body: String) {
    let request = UNNotificationRequest(identifier: id, content: content(title: title, body: body), trigger: nil)
    UNUserNotificationCenter.current().add(request)
  }
}

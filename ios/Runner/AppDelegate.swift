import AppIntents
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
    SosTrigger.attach(engineBridge.applicationRegistrar.messenger())
  }
}

/// A system SOS trigger (Shortcuts, Back Tap, Action Button, Siri) waits here until the student home takes it.
enum SosTrigger {
  private static var pending = false
  private static var channel: FlutterMethodChannel?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "heybro/sos", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
      result(pending)
      pending = false
    }
    self.channel = channel
  }

  static func fire() {
    pending = true
    channel?.invokeMethod("trigger", arguments: nil)
  }
}

/// Opens the app, which shows the cancel countdown and then sends the alert.
// ponytail: opens the app, so a locked phone asks for unlock first. Send from the intent itself
// (token from Keychain) if it must work on the lock screen.
@available(iOS 16.0, *)
struct SendSosIntent: AppIntent {
  static var title: LocalizedStringResource = "SOS илгээх"
  static var description = IntentDescription("Сургуульд яаралтай дохио илгээнэ.")
  static var openAppWhenRun = true

  @MainActor
  func perform() async throws -> some IntentResult {
    SosTrigger.fire()
    return .result()
  }
}

/// Puts the shortcut in the Shortcuts app with no setup, so Back Tap and the Action Button can pick it.
@available(iOS 16.4, *)
struct HeyBroShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: SendSosIntent(),
      phrases: ["\(.applicationName) SOS"],
      shortTitle: "SOS илгээх",
      systemImageName: "exclamationmark.shield.fill"
    )
  }
}

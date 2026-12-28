import Flutter
import UIKit
import WidgetKit

/// Nhận dữ liệu từ app (home_widget_sync.dart) rồi đưa sang widget.
final class HomeWidgetBridge {
  static let shared = HomeWidgetBridge()

  private var channel: FlutterMethodChannel?
  private var action: String?

  /// Vùng nhớ chung giữa app và widget, nil nếu app chưa được cấp App Group.
  private var directory: URL? {
    guard let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String,
      let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
    else { return nil }
    return root.appendingPathComponent("home_widget", isDirectory: true)
  }

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "word_mate/home_widget", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      do {
        switch call.method {
        case "directory":
          guard let directory = self.directory else { return result(nil) }
          try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
          result(directory.path)
        case "update":
          if let directory = self.directory, let json = call.arguments as? String {
            // Widget còn phải đọc được khi máy đang khoá
            try Data(json.utf8).write(
              to: directory.appendingPathComponent("data.json"),
              options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            WidgetCenter.shared.reloadAllTimelines()
          }
          result(nil)
        case "takeAction":
          result(self.action)
          self.action = nil
        case "canPin":
          result(false)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(FlutterError(code: "home_widget", message: error.localizedDescription, details: nil))
      }
    }
    self.channel = channel
  }

  /// Người dùng vừa chạm vào widget, ví dụ `wordmate:word:12`.
  func open(_ contexts: Set<UIOpenURLContext>) {
    guard let url = contexts.first(where: { $0.url.scheme == "wordmate" })?.url else { return }
    action = String(url.absoluteString.dropFirst("wordmate:".count))
    channel?.invokeMethod("onAction", arguments: nil)
  }
}

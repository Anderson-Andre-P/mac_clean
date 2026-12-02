import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.minSize = NSSize(width: 1080, height: 700)

    RegisterGeneratedPlugins(registry: flutterViewController)
    SystemChannel.register(with: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Native side of `SystemGateway` (lib/features/cleanup/data/datasources).
/// Only what Dart cannot do: the Trash and the list of open apps.
enum SystemChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "mac_clean/system", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "moveToTrash":
        guard let path = call.arguments as? String else {
          result(FlutterError(code: "bad_args", message: nil, details: nil))
          return
        }
        DispatchQueue.global(qos: .userInitiated).async {
          let outcome = moveToTrash(path)
          DispatchQueue.main.async { result(outcome) }
        }
      case "isAnyRunning":
        guard let ids = call.arguments as? [String] else {
          result(FlutterError(code: "bad_args", message: nil, details: nil))
          return
        }
        result(ids.contains { !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty })
      case "diskSpace":
        let home = FileManager.default.homeDirectoryForCurrentUser
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let values = try? home.resourceValues(forKeys: keys),
          let total = values.volumeTotalCapacity,
          let free = values.volumeAvailableCapacityForImportantUsage
        else {
          result(FlutterError(code: "failed", message: nil, details: nil))
          return
        }
        result(["total": total, "free": Int(free)])
      case "openTrash":
        let trash = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".Trash")
        if NSWorkspace.shared.open(trash) {
          result(nil)
        } else {
          result(FlutterError(code: "failed", message: nil, details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Second lock, independent of Dart: strictly inside the home, never a link,
  /// and always the Trash — there is no permanent removal here.
  private static func moveToTrash(_ path: String) -> Any? {
    let home = FileManager.default.homeDirectoryForCurrentUser.resolvingSymlinksInPath().path
    let url = URL(fileURLWithPath: path)
    let parent = url.deletingLastPathComponent().resolvingSymlinksInPath().path
    let isLink = (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) ?? true
    guard parent.hasPrefix(home + "/"), !isLink else {
      return FlutterError(code: "refused", message: nil, details: nil)
    }
    do {
      try FileManager.default.trashItem(at: url, resultingItemURL: nil)
      return nil
    } catch {
      return FlutterError(code: "failed", message: nil, details: nil)
    }
  }
}

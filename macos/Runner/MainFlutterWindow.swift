import Cocoa
import FlutterMacOS
import Quartz

class MainFlutterWindow: NSWindow, QLPreviewPanelDataSource {
  private var previewURL: URL?

  /// Quick Look on one file, without opening it.
  func preview(_ url: URL) {
    previewURL = url
    guard let panel = QLPreviewPanel.shared() else { return }
    panel.makeKeyAndOrderFront(nil)
    if panel.dataSource === self { panel.reloadData() }
  }

  override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool { true }

  override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = self
  }

  override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {
    panel.dataSource = nil
  }

  func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int {
    previewURL == nil ? 0 : 1
  }

  func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
    previewURL as NSURL?
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    // Dart lays out down to this size (test/helpers/desktop_screen.dart).
    self.contentMinSize = NSSize(width: 640, height: 480)
    self.setContentSize(NSSize(width: 1180, height: 760))
    self.center()
    // After the default size: restores the one the user last chose.
    self.setFrameAutosaveName("MainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)
    SystemChannel.register(with: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Native side of `SystemGateway` (lib/core/system). Only what Dart cannot do:
/// the Trash, open and installed apps, and disk capacity.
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
      case "installedApps":
        DispatchQueue.global(qos: .userInitiated).async {
          let apps = installedApps()
          DispatchQueue.main.async { result(apps) }
        }
      case "revealInFinder":
        guard let path = call.arguments as? String, FileManager.default.fileExists(atPath: path) else {
          result(FlutterError(code: "bad_args", message: nil, details: nil))
          return
        }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
        result(nil)
      case "quickLook":
        guard let path = call.arguments as? String, FileManager.default.fileExists(atPath: path),
          let window = NSApp.windows.first(where: { $0 is MainFlutterWindow }) as? MainFlutterWindow
        else {
          result(FlutterError(code: "bad_args", message: nil, details: nil))
          return
        }
        window.preview(URL(fileURLWithPath: path))
        result(nil)
      case "pickFolder":
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.begin { response in
          result(response == .OK ? panel.url?.path : nil)
        }
      case "hasFullDiskAccess":
        // Only readable with Full Disk Access; the content is never read.
        let probe = FileManager.default.homeDirectoryForCurrentUser
          .appendingPathComponent("Library/Application Support/com.apple.TCC/TCC.db")
        result(FileManager.default.isReadableFile(atPath: probe.path))
      case "openPrivacySettings":
        let link = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        if let url = URL(string: link), NSWorkspace.shared.open(url) {
          result(nil)
        } else {
          result(FlutterError(code: "failed", message: nil, details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Bundles directly inside the applications folders. Links are skipped:
  /// that is how macOS exposes Safari.
  private static func installedApps() -> [[String: Any]] {
    let manager = FileManager.default
    let folders = [
      URL(fileURLWithPath: "/Applications"),
      manager.homeDirectoryForCurrentUser.appendingPathComponent("Applications"),
    ]
    var apps: [[String: Any]] = []
    for folder in folders {
      let names = (try? manager.contentsOfDirectory(atPath: folder.path)) ?? []
      for name in names where name.hasSuffix(".app") {
        let url = folder.appendingPathComponent(name)
        let isLink = (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) ?? true
        guard !isLink, let id = Bundle(url: url)?.bundleIdentifier else { continue }
        var app: [String: Any] = [
          "path": url.path,
          "bundleId": id,
          "name": String(name.dropLast(4)),
        ]
        if let item = MDItemCreateWithURL(kCFAllocatorDefault, url as CFURL),
          let date = MDItemCopyAttribute(item, kMDItemLastUsedDate) as? Date
        {
          app["lastUsedMs"] = Int(date.timeIntervalSince1970 * 1000)
        }
        apps.append(app)
      }
    }
    return apps
  }

  /// Same policy as `PathGuard.isRemovableBundle`, kept on both sides.
  private static func isUninstallable(_ url: URL) -> Bool {
    guard url.pathExtension == "app", let id = Bundle(url: url)?.bundleIdentifier?.lowercased()
    else { return false }
    if id == Bundle.main.bundleIdentifier?.lowercased() { return false }
    return id == "com.apple.dt.xcode" || !id.hasPrefix("com.apple.")
  }

  /// Second lock, independent of Dart: strictly inside the home or an app the
  /// user installed, never a link, and always the Trash — there is no permanent removal here.
  private static func moveToTrash(_ path: String) -> Any? {
    let home = FileManager.default.homeDirectoryForCurrentUser.resolvingSymlinksInPath().path
    let url = URL(fileURLWithPath: path)
    let parent = url.deletingLastPathComponent().resolvingSymlinksInPath().path
    let isLink = (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) ?? true
    let isAllowed = parent == "/Applications" ? isUninstallable(url) : parent.hasPrefix(home + "/")
    // Never this app, nor a folder that holds it.
    let own = Bundle.main.bundleURL.resolvingSymlinksInPath().path.lowercased() + "/"
    let target = URL(fileURLWithPath: parent).appendingPathComponent(url.lastPathComponent).path.lowercased() + "/"
    let isOwn = own.hasPrefix(target) || target.hasPrefix(own)
    guard isAllowed, !isLink, !isOwn else {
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

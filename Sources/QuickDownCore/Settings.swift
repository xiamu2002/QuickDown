import Foundation

// MARK: - 应用设置

// Equatable：SettingsView 用 onChange(of: settings) 监听任意字段变化，实现「改了立即生效」。
// （此前只在设置窗口 onDisappear 时写回，而 macOS 的 Settings 场景窗口关闭时
//  onDisappear 并不可靠 —— 窗口被缓存隐藏而非销毁，导致设置从未写回 Store/Manager）
public struct AppSettings: Codable, Sendable, Equatable {
    public var downloadDirectory: String
    /// 可选下载目录列表；第一项始终是新任务使用的默认目录。
    public var downloadDirectories: [String]
    public var maxConcurrent: Int       // 同时下载数
    public var maxSegments: Int         // 分段数
    public var minSegmentSize: Int64    // 小于该大小不分段
    public var launchAtLogin: Bool
    public var notifyOnComplete: Bool
    public var autoRemoveCompleted: Bool // 下载完成后自动从队列移除记录
    public var autoRemoveDelaySeconds: Int // 完成后等待秒数，0 为立即移除
    public var serverPort: UInt16
    public var speedLimitBps: Int64     // 0 = 不限速
    public var popWindowOnCapture: Bool // 扩展接管下载时弹出主窗口
    public var confirmOnCapture: Bool  // 扩展接管下载后先弹确认窗口（可重命名/选位置）
    public var sniffEnabled: Bool      // 网页视频嗅探总开关（同步给浏览器扩展）
    public var sortIntoCategories: Bool // 按中文分类保存到子文件夹
    public var menuBarIconStyle: String // "color" 品牌彩色 / "mono" 黑白跟随系统
    public var appearance: String       // "auto" 跟随系统 / "light" 浅色 / "dark" 深色

    // 代理
    public var proxyEnabled: Bool
    public var proxyHost: String
    public var proxyPort: Int
    public var proxyUsername: String?
    public var proxyPassword: String?

    public init(
        downloadDirectory: String = AppSettings.defaultDownloadDirectory,
        downloadDirectories: [String]? = nil,
        maxConcurrent: Int = 3,
        maxSegments: Int = 8,
        minSegmentSize: Int64 = 1024 * 1024, // 1MB 以下不分段
        launchAtLogin: Bool = false,
        notifyOnComplete: Bool = true,
        autoRemoveCompleted: Bool = false,
        autoRemoveDelaySeconds: Int = 0,
        serverPort: UInt16 = 10007,
        speedLimitBps: Int64 = 0,
        popWindowOnCapture: Bool = true,
        confirmOnCapture: Bool = true,
        sniffEnabled: Bool = true,
        sortIntoCategories: Bool = true,
        menuBarIconStyle: String = "color",
        appearance: String = "auto",
        proxyEnabled: Bool = false,
        proxyHost: String = "127.0.0.1",
        proxyPort: Int = 7890,
        proxyUsername: String? = nil,
        proxyPassword: String? = nil
    ) {
        var directories: [String] = []
        for path in (downloadDirectories ?? [downloadDirectory]) where !path.isEmpty && !directories.contains(path) {
            directories.append(path)
        }
        if directories.isEmpty { directories = [downloadDirectory] }
        self.downloadDirectories = directories
        self.downloadDirectory = directories[0]
        self.maxConcurrent = maxConcurrent
        self.maxSegments = maxSegments
        self.minSegmentSize = minSegmentSize
        self.launchAtLogin = launchAtLogin
        self.notifyOnComplete = notifyOnComplete
        self.autoRemoveCompleted = autoRemoveCompleted
        self.autoRemoveDelaySeconds = autoRemoveDelaySeconds
        self.serverPort = serverPort
        self.speedLimitBps = speedLimitBps
        self.popWindowOnCapture = popWindowOnCapture
        self.confirmOnCapture = confirmOnCapture
        self.sniffEnabled = sniffEnabled
        self.sortIntoCategories = sortIntoCategories
        self.menuBarIconStyle = menuBarIconStyle
        self.appearance = appearance
        self.proxyEnabled = proxyEnabled
        self.proxyHost = proxyHost
        self.proxyPort = proxyPort
        self.proxyUsername = proxyUsername
        self.proxyPassword = proxyPassword
    }

    /// 兼容旧配置文件：缺失字段使用默认值
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let legacyDownloadDirectory = try c.decodeIfPresent(String.self, forKey: .downloadDirectory) ?? AppSettings.defaultDownloadDirectory
        let storedDirectories = try c.decodeIfPresent([String].self, forKey: .downloadDirectories) ?? [legacyDownloadDirectory]
        var normalizedDirectories: [String] = []
        for path in storedDirectories where !path.isEmpty && !normalizedDirectories.contains(path) {
            normalizedDirectories.append(path)
        }
        downloadDirectories = normalizedDirectories.isEmpty ? [legacyDownloadDirectory] : normalizedDirectories
        downloadDirectory = downloadDirectories[0]
        maxConcurrent = try c.decodeIfPresent(Int.self, forKey: .maxConcurrent) ?? 3
        maxSegments = try c.decodeIfPresent(Int.self, forKey: .maxSegments) ?? 8
        minSegmentSize = try c.decodeIfPresent(Int64.self, forKey: .minSegmentSize) ?? 1024 * 1024
        launchAtLogin = try c.decodeIfPresent(Bool.self, forKey: .launchAtLogin) ?? false
        notifyOnComplete = try c.decodeIfPresent(Bool.self, forKey: .notifyOnComplete) ?? true
        autoRemoveCompleted = try c.decodeIfPresent(Bool.self, forKey: .autoRemoveCompleted) ?? false
        autoRemoveDelaySeconds = max(0, try c.decodeIfPresent(Int.self, forKey: .autoRemoveDelaySeconds) ?? 0)
        serverPort = try c.decodeIfPresent(UInt16.self, forKey: .serverPort) ?? 10007
        speedLimitBps = try c.decodeIfPresent(Int64.self, forKey: .speedLimitBps) ?? 0
        popWindowOnCapture = try c.decodeIfPresent(Bool.self, forKey: .popWindowOnCapture) ?? true
        confirmOnCapture = try c.decodeIfPresent(Bool.self, forKey: .confirmOnCapture) ?? true
        sniffEnabled = try c.decodeIfPresent(Bool.self, forKey: .sniffEnabled) ?? true
        sortIntoCategories = try c.decodeIfPresent(Bool.self, forKey: .sortIntoCategories) ?? true
        menuBarIconStyle = try c.decodeIfPresent(String.self, forKey: .menuBarIconStyle) ?? "color"
        appearance = try c.decodeIfPresent(String.self, forKey: .appearance) ?? "auto"
        proxyEnabled = try c.decodeIfPresent(Bool.self, forKey: .proxyEnabled) ?? false
        proxyHost = try c.decodeIfPresent(String.self, forKey: .proxyHost) ?? "127.0.0.1"
        proxyPort = try c.decodeIfPresent(Int.self, forKey: .proxyPort) ?? 7890
        proxyUsername = try c.decodeIfPresent(String.self, forKey: .proxyUsername)
        proxyPassword = try c.decodeIfPresent(String.self, forKey: .proxyPassword)
    }

    public static var defaultDownloadDirectory: String {
        let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
        return downloads?.path ?? NSHomeDirectory() + "/Downloads"
    }

    public var proxyURL: URL? {
        guard proxyEnabled, !proxyHost.isEmpty, proxyPort > 0 else { return nil }
        return URL(string: "http://\(proxyHost):\(proxyPort)")
    }
}

// MARK: - 设置存储

public final class SettingsStore {
    public static let shared = SettingsStore()
    private let fileURL: URL
    private let lock = NSLock()

    public private(set) var settings: AppSettings {
        get {
            lock.lock(); defer { lock.unlock() }
            return _settings
        }
        set {
            lock.lock(); _settings = newValue; lock.unlock()
            save()
        }
    }
    private var _settings: AppSettings

    private init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("QuickDown", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("settings.json")
        if let data = try? Data(contentsOf: fileURL),
           let s = try? JSONDecoder().decode(AppSettings.self, from: data) {
            _settings = s
        } else {
            _settings = AppSettings()
        }
    }

    public func update(_ mutate: (inout AppSettings) -> Void) {
        var s = settings
        mutate(&s)
        settings = s
    }

    private func save() {
        if let data = try? JSONEncoder().encode(settings) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

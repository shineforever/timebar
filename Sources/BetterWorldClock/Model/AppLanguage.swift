import Foundation

/// User-selectable interface language; defaults to following macOS system language.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case zhHans = "zh-Hans"
    case en

    var id: String { rawValue }

    enum Resolved {
        case zhHans
        case en
    }

    var resolved: Resolved {
        switch self {
        case .zhHans:
            return .zhHans
        case .en:
            return .en
        case .system:
            return Self.systemResolved()
        }
    }

    static func systemResolved(preferredLanguages: [String] = Locale.preferredLanguages) -> Resolved {
        if let first = preferredLanguages.first?.lowercased(), first.hasPrefix("zh") {
            return .zhHans
        }
        return .en
    }

    var isChinese: Bool { resolved == .zhHans }

    var locale: Locale {
        switch resolved {
        case .zhHans: return Locale(identifier: "zh_Hans")
        case .en: return Locale(identifier: "en_US")
        }
    }

    func optionLabel(in displayLanguage: AppLanguage) -> String {
        switch self {
        case .system:
            return displayLanguage.isChinese ? "跟随系统" : "Follow System"
        case .zhHans:
            return "简体中文"
        case .en:
            return "English"
        }
    }
}

/// Lightweight, live-switching bilingual strings (Simplified Chinese & English) with zero external bundle dependencies.
struct L10n {
    let language: AppLanguage
    private var zh: Bool { language.isChinese }

    func text(_ en: String, zhHans: String) -> String {
        zh ? zhHans : en
    }

    // MARK: - Common / Actions
    var settingsEllipsis: String { text("Settings…", zhHans: "设置…") }
    var quit: String { text("Quit", zhHans: "退出") }
    var quitApp: String { text("Quit Time Bar", zhHans: "退出 Time Bar") }
    var refresh: String { text("Refresh", zhHans: "刷新") }
    var refreshWeather: String { text("Refresh Weather", zhHans: "刷新天气") }
    var add: String { text("Add", zhHans: "添加") }
    var remove: String { text("Remove", zhHans: "移除") }
    var openSettings: String { text("Open Settings", zhHans: "打开系统设置") }
    var update: String { text("Update", zhHans: "更新") }
    var download: String { text("Download", zhHans: "下载") }
    var checkNow: String { text("Check Now", zhHans: "立即检查") }
    var checkForUpdatesEllipsis: String { text("Check for Updates…", zhHans: "检查更新…") }

    // MARK: - Dynamic Island
    var pinIsland: String { text("Keep Island Open", zhHans: "固定灵动岛") }
    var unpinIsland: String { text("Unpin Island", zhHans: "取消固定") }
    func moreOpenApps(_ count: Int) -> String {
        zh ? "更多运行中应用（\(count)）" : "More Open Apps (\(count))"
    }
    var weatherOff: String { text("Weather off", zhHans: "天气已关闭") }
    var weatherOffline: String { text("Open-Meteo · Offline", zhHans: "Open-Meteo · 离线") }
    var weatherSyncing: String { text("Open-Meteo · Syncing…", zhHans: "Open-Meteo · 同步中…") }
    var weatherJustNow: String { text("Open-Meteo · Just now", zhHans: "Open-Meteo · 刚刚") }
    func weatherMinutesAgo(_ m: Int) -> String {
        zh ? "Open-Meteo · \(m) 分钟前" : "Open-Meteo · \(m)m ago"
    }
    func weatherHoursAgo(_ h: Int) -> String {
        zh ? "Open-Meteo · \(h) 小时前" : "Open-Meteo · \(h)h ago"
    }

    // MARK: - Clock Row
    var localLabel: String { text("Local", zhHans: "本地") }
    var dstBadge: String { text("DST", zhHans: "夏令时") }
    var inPrefix: String { text("in", zhHans: "还有") }
    var polarDay: String { text("polar day", zhHans: "极昼") }
    var polarNight: String { text("polar night", zhHans: "极夜") }

    // MARK: - Quick Actions & Display
    var showInDynamicIsland: String { text("Show in Dynamic Island", zhHans: "在灵动岛显示") }
    var showRunningApps: String { text("Show Running Apps", zhHans: "显示运行中应用") }
    var showRunningAppsInIsland: String { text("Show running apps in Dynamic Island", zhHans: "在灵动岛显示运行中应用") }
    var showWeather: String { text("Show Weather", zhHans: "显示天气") }
    var showWeatherSetting: String { text("Show weather", zhHans: "显示天气") }
    var showSun: String { text("Show Sunrise & Sunset", zhHans: "显示日出与日落") }
    var showSunSetting: String { text("Show sunrise and sunset", zhHans: "显示日出与日落") }
    var timeFormat: String { text("Time Format", zhHans: "时间格式") }
    var timeFormatSetting: String { text("Time format", zhHans: "时间格式") }
    var temperature: String { text("Temperature", zhHans: "温度单位") }
    var languageTitle: String { text("Language", zhHans: "界面语言") }
    var launchAtLogin: String { text("Launch at login", zhHans: "开机自动启动") }
    func timeFormatLabel(_ format: TimeFormat) -> String {
        switch format {
        case .h24: return text("24-hour", zhHans: "24 小时制")
        case .h12: return text("12-hour", zhHans: "12 小时制")
        }
    }

    // MARK: - Settings Sections
    func citiesHeader(count: Int, max: Int) -> String {
        zh ? "城市列表（\(count) / \(max)）" : "Cities (\(count) of \(max))"
    }
    func keepAtLeastCities(_ min: Int) -> String {
        zh ? "至少保留 \(min) 个城市" : "Keep at least \(min) cities"
    }
    func citiesFooter(min: Int, max: Int) -> String {
        zh
            ? "可保留 \(min)–\(max) 个城市，按 UTC 偏移从西向东自动排序。若未包含 UTC+0 城市，将自动补入 UTC 时钟。"
            : "Keep \(min)–\(max) cities. Clocks are sorted by UTC offset, west to east. A UTC clock is added when none of your cities is on UTC+0."
    }
    var addCitySection: String { text("Add a City", zhHans: "添加城市") }
    var searchLabel: String { text("Search", zhHans: "搜索") }
    var searchPrompt: String { text("Tokyo, Paris, Taipei…", zhHans: "输入城市名，如 Tokyo、Paris、上海…") }
    var searchFailed: String {
        text("Couldn't reach the city search. Check your connection.", zhHans: "无法连接城市搜索服务，请检查网络。")
    }
    func maxCitiesReached(_ max: Int) -> String {
        zh ? "已达上限（最多 \(max) 个城市），请先移除一个城市再添加。" : "Remove a city to add another (max \(max))."
    }
    var displaySection: String { text("Display", zhHans: "显示与外观") }
    var loginItemApproval: String {
        text("Allow Time Bar in Login Items to finish turning this on.", zhHans: "请在系统设置的「登录项」中允许 Time Bar 以启用。")
    }
    var updatesSection: String { text("Updates", zhHans: "软件更新") }
    var checkAutomatically: String { text("Check for updates automatically", zhHans: "自动检查更新") }
    var checking: String { text("Checking…", zhHans: "正在检查…") }
    var upToDate: String { text("You're up to date.", zhHans: "已是最新版本。") }
    func versionAvailable(_ v: String) -> String {
        zh ? "发现新版本 \(v)。" : "Version \(v) is available."
    }
    var whatsNew: String { text("What's new", zhHans: "查看更新说明") }
    var installAndRelaunch: String { text("Install and Relaunch", zhHans: "安装并重启") }
    var cantSelfUpdate: String {
        text("Time Bar can't install this update itself, so Download opens the release page.", zhHans: "当前构建不支持自动安装更新，点击「下载」将打开发布页面。")
    }
    func downloadingVersion(_ v: String) -> String {
        zh ? "正在下载并安装版本 \(v)…" : "Downloading and installing version \(v)…"
    }
    func updatingTo(_ v: String) -> String {
        zh ? "正在更新至 \(v)…" : "Updating to \(v)…"
    }
    func updateTo(_ v: String) -> String {
        zh ? "更新至 \(v)" : "Update to \(v)"
    }
    func downloadVersion(_ v: String) -> String {
        zh ? "下载版本 \(v)" : "Download Version \(v)"
    }
    var weatherTurnedOff: String { text("Weather is turned off.", zhHans: "天气显示已关闭。") }
    func weatherUnavailable(_ error: String) -> String {
        zh ? "天气不可用：\(error)" : "Weather unavailable: \(error)"
    }
    var weatherLoading: String { text("Weather: loading…", zhHans: "天气：加载中…") }
    func weatherUpdated(at date: Date) -> String {
        let rel = date.formatted(.relative(presentation: .named).locale(language.locale))
        return zh ? "天气数据来自 Open-Meteo，更新于 \(rel)" : "Weather from Open-Meteo, updated \(rel)"
    }
    var usageHint: String {
        text(
            "Hover the notch at the top of your screen to expand the Dynamic Island, or click the globe in the menu bar anytime. Right-click either one for quick options.",
            zhHans: "将鼠标移至屏幕顶部刘海即可展开灵动岛，或随时点击菜单栏地球图标。右键点击两者均可打开快捷菜单。"
        )
    }
    var resetToDefaultsEllipsis: String { text("Reset to Default Cities…", zhHans: "恢复默认城市…") }
    var resetDialogTitle: String { text("Replace your cities with the defaults?", zhHans: "确定恢复为默认城市列表吗？") }
    var resetCitiesButton: String { text("Reset Cities", zhHans: "恢复默认") }
}

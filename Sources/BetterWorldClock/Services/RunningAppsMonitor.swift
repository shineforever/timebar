import AppKit
import Foundation

/// A GUI application currently running on this Mac.
struct RunningApp: Identifiable, Equatable {
    let id: pid_t
    let name: String
    let bundleIdentifier: String?
    let icon: NSImage
    let isActive: Bool
    let isHidden: Bool

    static func == (lhs: RunningApp, rhs: RunningApp) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.bundleIdentifier == rhs.bundleIdentifier
            && lhs.isActive == rhs.isActive
            && lhs.isHidden == rhs.isHidden
    }
}

/// Tracks all open user-facing (regular) applications in real time for the Dynamic Island app bar.
@MainActor
final class RunningAppsMonitor: ObservableObject {
    @Published private(set) var apps: [RunningApp] = []

    private var observers: [NSObjectProtocol] = []

    init() {
        refresh()
        let center = NSWorkspace.shared.notificationCenter
        let names: [Notification.Name] = [
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didDeactivateApplicationNotification,
            NSWorkspace.didHideApplicationNotification,
            NSWorkspace.didUnhideApplicationNotification,
        ]
        for name in names {
            let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
            observers.append(token)
        }
    }

    deinit {
        let center = NSWorkspace.shared.notificationCenter
        for token in observers {
            center.removeObserver(token)
        }
    }

    func refresh() {
        let ownBundleID = Bundle.main.bundleIdentifier
        let raw = NSWorkspace.shared.runningApplications.filter { app in
            app.activationPolicy == .regular
                && !app.isTerminated
                && app.bundleIdentifier != ownBundleID
        }

        // Keep Finder first like the macOS Dock, then order stably by launch time so icons never jump.
        let sorted = raw.sorted { a, b in
            let aFinder = a.bundleIdentifier == "com.apple.finder"
            let bFinder = b.bundleIdentifier == "com.apple.finder"
            if aFinder != bFinder { return aFinder }
            let aDate = a.launchDate ?? .distantPast
            let bDate = b.launchDate ?? .distantPast
            if aDate != bDate { return aDate < bDate }
            return (a.localizedName ?? "") < (b.localizedName ?? "")
        }

        let fallbackIcon = NSWorkspace.shared.icon(for: .applicationBundle)
        let mapped = sorted.map { app in
            RunningApp(
                id: app.processIdentifier,
                name: app.localizedName ?? app.bundleIdentifier ?? "App",
                bundleIdentifier: app.bundleIdentifier,
                icon: app.icon ?? fallbackIcon,
                isActive: app.isActive,
                isHidden: app.isHidden
            )
        }

        if mapped != apps {
            apps = mapped
        }
    }

    func activate(_ app: RunningApp) {
        guard let target = NSRunningApplication(processIdentifier: app.id) else {
            refresh()
            return
        }
        if target.isHidden {
            target.unhide()
        }
        target.activate()
    }
}

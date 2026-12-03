import AppKit
import SwiftUI

/// Shared state driving the Dynamic Island window and its SwiftUI content.
@MainActor
final class NotchIslandState: ObservableObject {
    @Published var isExpanded: Bool = false
    @Published var isPinned: Bool = false
    @Published var notchWidth: CGFloat = 180
    @Published var notchHeight: CGFloat = 32
    @Published var hasHardwareNotch: Bool = false
    /// The actual rendered size of the visible island pill/panel.
    var visibleSize: CGSize = CGSize(width: 340, height: 32)
}

/// The Dynamic Island UI anchored at the top center of the screen (MacBook notch).
struct NotchIslandView: View {
    @ObservedObject var store: Store
    @ObservedObject var appsMonitor: RunningAppsMonitor
    @ObservedObject var state: NotchIslandState
    var openSettings: () -> Void
    var onVisibleSizeChange: (CGSize) -> Void

    private static let cyanAccent = Color(red: 0.48, green: 0.82, blue: 1.0)
    private static let emeraldAccent = Color(red: 0.34, green: 0.90, blue: 0.66)
    private static let amberAccent = Color(red: 1.0, green: 0.76, blue: 0.45)

    var body: some View {
        TimelineView(.everyMinute) { context in
            islandShell(now: context.date)
        }
        .environment(\.colorScheme, .dark)
        .contextMenu { QuickActions(store: store, openSettings: openSettings) }
    }

    private func islandShell(now: Date) -> some View {
        let shape = NotchShape(
            topCornerRadius: state.isExpanded ? 14 : 8,
            bottomCornerRadius: state.isExpanded ? 26 : 13
        )

        return Group {
            if state.isExpanded {
                expandedContent(now: now)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            } else {
                collapsedContent(now: now)
                    .transition(.opacity)
            }
        }
        .background {
            shape
                .fill(Color.black)
                .overlay {
                    shape.stroke(Color.white.opacity(state.isExpanded ? 0.14 : 0.09), lineWidth: 1)
                }
                .shadow(color: .black.opacity(state.isExpanded ? 0.6 : 0.25), radius: state.isExpanded ? 24 : 6, y: state.isExpanded ? 10 : 2)
        }
        .clipShape(shape)
        .fixedSize()
        .onGeometryChange(for: CGSize.self, of: { $0.size }) { size in
            state.visibleSize = size
            onVisibleSizeChange(size)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.84), value: state.isExpanded)
    }

    // MARK: - Collapsed Notch Pill

    private func collapsedContent(now: Date) -> some View {
        let clocks = Clock.visible(store.cities, at: now)
        let leftClock = pickLeftClock(from: clocks)
        let rightClock = pickRightClock(from: clocks, excluding: leftClock)
        let centerGap = state.hasHardwareNotch ? max(state.notchWidth, 160) : 20

        return HStack(spacing: 0) {
            // Left wing
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.white.opacity(0.82))
                if let leftClock {
                    wingTimeLabel(for: leftClock, at: now)
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 10)

            // Hardware notch camera clearance
            Color.clear
                .frame(width: centerGap, height: 1)

            // Right wing
            HStack(spacing: 6) {
                if let rightClock {
                    let sun = rightClock.nextSunEvent(after: now)
                    Image(systemName: sun.isNight ? "moon.fill" : "sun.max.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(sun.isNight ? Self.cyanAccent : Self.amberAccent)
                    wingTimeLabel(for: rightClock, at: now)
                }
                if store.showRunningApps && !appsMonitor.apps.isEmpty {
                    HStack(spacing: 3) {
                        Circle().fill(Self.cyanAccent).frame(width: 4.5, height: 4.5)
                        Circle().fill(Self.emeraldAccent).frame(width: 4.5, height: 4.5)
                        Circle().fill(Self.amberAccent).frame(width: 4.5, height: 4.5)
                    }
                    .padding(.leading, 2)
                }
            }
            .padding(.leading, 10)
            .padding(.trailing, 16)
        }
        .frame(height: max(state.notchHeight, 32))
        .contentShape(Rectangle())
    }

    private func wingTimeLabel(for clock: Clock, at now: Date) -> some View {
        HStack(spacing: 4) {
            Text(shortCode(for: clock))
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.68))
            Text(compactTime(for: clock, at: now))
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .fixedSize()
    }

    // MARK: - Expanded Dynamic Island Panel

    private func expandedContent(now: Date) -> some View {
        let headerHeight = max(state.notchHeight + 6, 40)
        let t = store.l10n

        return VStack(spacing: 0) {
            // Header flanking the physical notch on the same row
            HStack(spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: "globe")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Self.cyanAccent)
                    Text("Time Bar")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(Color(red: 0.85, green: 0.90, blue: 0.98))
                }
                Spacer()
                HStack(spacing: 6) {
                    headerIconButton(
                        symbol: "arrow.clockwise",
                        help: t.refreshWeather,
                        isActive: false
                    ) {
                        store.refreshWeather()
                    }
                    .disabled(!store.showWeather)
                    .opacity(store.showWeather ? 1 : 0.4)

                    headerIconButton(
                        symbol: state.isPinned ? "pin.fill" : "pin",
                        help: state.isPinned ? t.unpinIsland : t.pinIsland,
                        isActive: state.isPinned
                    ) {
                        state.isPinned.toggle()
                    }

                    headerIconButton(
                        symbol: "gearshape",
                        help: t.settingsEllipsis,
                        isActive: false,
                        action: openSettings
                    )
                }
            }
            .padding(.horizontal, 16)
            .frame(height: headerHeight)
            .padding(.top, 2)

            // Running Mac Apps Dock Strip with right ">" scroll chevron
            if store.showRunningApps && !appsMonitor.apps.isEmpty {
                RunningAppsBar(apps: appsMonitor.apps, moreAppsTooltip: t.moreOpenApps(appsMonitor.apps.count)) { app in
                    appsMonitor.activate(app)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
                .padding(.bottom, 8)
            }

            // World Clocks (independent 2-line dark cards)
            ClockList(store: store, now: now, islandStyle: true)
                .padding(.horizontal, 14)
                .padding(.bottom, 10)

            // Micro-footer with subtle top divider
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 0.75)

            microFooter
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .padding(.horizontal, 10)  // clearance for concave top ears
        .frame(width: 472)
    }

    private func headerIconButton(
        symbol: String,
        help: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isActive ? Self.amberAccent : Color(red: 0.83, green: 0.89, blue: 0.98).opacity(0.82))
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isActive ? Self.amberAccent.opacity(0.18) : Color(red: 0.05, green: 0.11, blue: 0.18))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(isActive ? Self.amberAccent.opacity(0.4) : Color.white.opacity(0.07), lineWidth: 0.75)
                        }
                )
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var microFooter: some View {
        HStack(spacing: 8) {
            footerPillButton(label: store.timeFormat == .h24 ? "24H" : "12H", secondary: store.timeFormat == .h24 ? "12H" : "24H") {
                store.timeFormat = store.timeFormat == .h24 ? .h12 : .h24
            }
            if store.showWeather {
                footerPillButton(label: store.unit == .celsius ? "°C" : "°F", secondary: store.unit == .celsius ? "°F" : "°C") {
                    store.unit = store.unit == .celsius ? .fahrenheit : .celsius
                }
            }
            Spacer()
            Text(footerStatusText)
                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                .foregroundStyle(Color(red: 0.83, green: 0.89, blue: 0.98).opacity(0.48))
                .lineLimit(1)
        }
    }

    private func footerPillButton(label: String, secondary: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Text(label)
                    .foregroundStyle(Color(red: 0.85, green: 0.90, blue: 0.98))
                Text("/")
                    .foregroundStyle(.white.opacity(0.32))
                Text(secondary)
                    .foregroundStyle(.white.opacity(0.45))
            }
            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
            .padding(.horizontal, 10)
            .padding(.vertical, 4.5)
            .background(
                Capsule()
                    .fill(Color(red: 0.11, green: 0.17, blue: 0.24))
                    .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 0.75))
            )
        }
        .buttonStyle(.plain)
    }

    private var footerStatusText: String {
        let t = store.l10n
        guard store.showWeather else { return t.weatherOff }
        if store.weatherError != nil { return t.weatherOffline }
        guard let updated = store.lastWeatherUpdate else { return t.weatherSyncing }
        let minutes = max(0, Int(Date().timeIntervalSince(updated) / 60))
        if minutes < 1 { return t.weatherJustNow }
        if minutes < 60 { return t.weatherMinutesAgo(minutes) }
        return t.weatherHoursAgo(minutes / 60)
    }

    // MARK: - Helpers

    private func pickLeftClock(from clocks: [Clock]) -> Clock? {
        clocks.first(where: { $0.city?.isLocal == false }) ?? clocks.first
    }

    private func pickRightClock(from clocks: [Clock], excluding left: Clock?) -> Clock? {
        if let local = clocks.first(where: { $0.city?.isLocal == true && $0.id != left?.id }) {
            return local
        }
        return clocks.last(where: { $0.id != left?.id })
    }

    private func shortCode(for clock: Clock) -> String {
        switch clock {
        case .utc:
            return "UTC"
        case .city(let city):
            let words = city.name.split(separator: " ")
            if words.count >= 2 {
                let initials = words.prefix(3).compactMap { $0.first }.map(String.init).joined()
                if initials.count >= 2 { return initials.uppercased() }
            }
            return String(city.name.prefix(3)).uppercased()
        }
    }

    private func compactTime(for clock: Clock, at now: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = clock.timeZone
        let c = calendar.dateComponents([.hour, .minute], from: now)
        let hour = c.hour ?? 0, minute = c.minute ?? 0
        if store.timeFormat == .h24 {
            return String(format: "%02d:%02d", hour, minute)
        }
        let h12 = hour % 12 == 0 ? 12 : hour % 12
        let suffix = hour < 12 ? "a" : "p"
        return String(format: "%d:%02d%@", h12, minute, suffix)
    }
}

/// Horizontal dock strip inside the Dynamic Island showing all running Mac applications,
/// with a right circular ">" chevron button to page/scroll through more open apps.
private struct RunningAppsBar: View {
    let apps: [RunningApp]
    let moreAppsTooltip: String
    let onSelect: (RunningApp) -> Void
    @State private var hoveredID: pid_t?
    @State private var scrollIndex: Int = 0

    var body: some View {
        ScrollViewReader { proxy in
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(apps) { app in
                            let isHovered = hoveredID == app.id
                            Button {
                                onSelect(app)
                            } label: {
                                VStack(spacing: 2) {
                                    Image(nsImage: app.icon)
                                        .resizable()
                                        .interpolation(.high)
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 26, height: 26)
                                        .opacity(app.isHidden ? 0.45 : 1)
                                        .scaleEffect(isHovered ? 1.12 : 1.0)
                                        .frame(width: 30, height: 30)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .fill(app.isActive
                                                    ? Color.white.opacity(0.14)
                                                    : (isHovered ? Color.white.opacity(0.08) : Color.clear))
                                        )
                                    Circle()
                                        .fill(Color(red: 0.34, green: 0.90, blue: 0.66))
                                        .frame(width: 4, height: 4)
                                        .opacity(app.isActive ? 1 : 0)
                                }
                                .animation(.easeOut(duration: 0.14), value: isHovered)
                            }
                            .id(app.id)
                            .buttonStyle(.plain)
                            .help(app.name)
                            .onHover { hovering in
                                hoveredID = hovering ? app.id : (hoveredID == app.id ? nil : hoveredID)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 4)
                }
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0.0),
                            .init(color: .black, location: 0.90),
                            .init(color: .black.opacity(0.25), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }

                // Circular ">" chevron button to page through open apps
                Button {
                    guard !apps.isEmpty else { return }
                    let step = 4
                    let next = scrollIndex + step
                    scrollIndex = next >= apps.count ? 0 : next
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                        proxy.scrollTo(apps[scrollIndex].id, anchor: .leading)
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(width: 26, height: 26)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.10))
                                .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 0.75))
                        )
                }
                .buttonStyle(.plain)
                .help(moreAppsTooltip)
                .padding(.trailing, 4)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.07), lineWidth: 0.75)
                    }
            )
            .onChange(of: apps.count) { _, newCount in
                if scrollIndex >= newCount { scrollIndex = 0 }
            }
        }
    }
}

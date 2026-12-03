import AppKit
import Combine
import SwiftUI

/// Manages the borderless floating Dynamic Island window anchored to the MacBook notch (or top-center).
/// Expands smoothly on hover and collapses back into the notch when the pointer leaves (unless pinned).
@MainActor
final class NotchIslandController: NSObject {
    private let state = NotchIslandState()
    private let panel: NotchPanel
    private let hostingView: NotchHostingView<NotchIslandView>
    private var cancellables = Set<AnyCancellable>()
    private var hoverWorkItem: DispatchWorkItem?
    private var isPointerInside = false
    private var lastContentSize = CGSize(width: 340, height: 32)

    init(store: Store, appsMonitor: RunningAppsMonitor, openSettings: @escaping () -> Void) {
        panel = NotchPanel(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 32),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        var onSizeChange: ((CGSize) -> Void)?
        let rootView = NotchIslandView(
            store: store,
            appsMonitor: appsMonitor,
            state: state,
            openSettings: openSettings,
            onVisibleSizeChange: { size in
                onSizeChange?(size)
            }
        )
        hostingView = NotchHostingView(rootView: rootView)
        hostingView.sizingOptions = []

        super.init()

        onSizeChange = { [weak self] size in
            DispatchQueue.main.async {
                self?.updateWindowFrame(for: size)
            }
        }

        hostingView.onHoverChange = { [weak self] inside in
            self?.handleHoverChange(inside: inside)
        }

        panel.contentView = hostingView
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.mainMenuWindow)) + 3)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.isMovable = false

        detectNotchGeometry()
        updateWindowFrame(for: hostingView.fittingSize)

        store.$showInDynamicIsland
            .sink { [weak self] show in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    if show {
                        self.detectNotchGeometry()
                        self.updateWindowFrame(for: self.lastContentSize)
                        self.panel.orderFrontRegardless()
                    } else {
                        self.state.isPinned = false
                        self.state.isExpanded = false
                        self.panel.orderOut(nil)
                    }
                }
            }
            .store(in: &cancellables)

        state.$isPinned
            .dropFirst()
            .sink { [weak self] pinned in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    if !pinned && !self.isPointerInside {
                        self.scheduleCollapse(delay: 0.25)
                    }
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.detectNotchGeometry()
                if let size = self?.lastContentSize {
                    self?.updateWindowFrame(for: size)
                }
            }
        }
    }

    // MARK: - Notch Geometry & Positioning

    private var targetScreen: NSScreen? {
        // Prefer the built-in display with a hardware notch if present; otherwise the main display.
        NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main ?? NSScreen.screens.first
    }

    private func detectNotchGeometry() {
        guard let screen = targetScreen else { return }
        let topInset = screen.safeAreaInsets.top
        if topInset > 0,
           let leftArea = screen.auxiliaryTopLeftArea,
           let rightArea = screen.auxiliaryTopRightArea {
            let gap = max(0, screen.frame.width - leftArea.width - rightArea.width)
            state.hasHardwareNotch = gap > 40
            state.notchWidth = state.hasHardwareNotch ? gap : 0
            state.notchHeight = topInset
        } else {
            state.hasHardwareNotch = false
            state.notchWidth = 0
            state.notchHeight = 32
        }
    }

    private func updateWindowFrame(for contentSize: CGSize) {
        guard contentSize.width > 0, contentSize.height > 0 else { return }
        lastContentSize = contentSize
        guard let screen = targetScreen else { return }

        let screenFrame = screen.frame
        let width = ceil(contentSize.width)
        let height = ceil(contentSize.height)
        let originX = round(screenFrame.midX - width / 2)
        let originY = screenFrame.maxY - height

        let newFrame = NSRect(x: originX, y: originY, width: width, height: height)
        if panel.frame != newFrame {
            panel.setFrame(newFrame, display: true)
        }
    }

    // MARK: - Hover Expand / Collapse

    private func handleHoverChange(inside: Bool) {
        isPointerInside = inside
        hoverWorkItem?.cancel()

        if inside {
            guard !state.isExpanded else { return }
            let item = DispatchWorkItem { [weak self] in
                MainActor.assumeIsolated {
                    guard let self, self.isPointerInside else { return }
                    self.state.isExpanded = true
                }
            }
            hoverWorkItem = item
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10, execute: item)
        } else {
            guard state.isExpanded, !state.isPinned else { return }
            scheduleCollapse(delay: 0.28)
        }
    }

    private func scheduleCollapse(delay: TimeInterval) {
        hoverWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated {
                guard let self, !self.isPointerInside, !self.state.isPinned else { return }
                self.state.isExpanded = false
            }
        }
        hoverWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }
}

private final class NotchPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Hosting view with an always-active tracking area so hovering the notch expands the island
/// even when another application is frontmost.
private final class NotchHostingView<Content: View>: NSHostingView<Content> {
    var onHoverChange: ((Bool) -> Void)?
    private var trackingArea: NSTrackingArea?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = trackingArea {
            removeTrackingArea(existing)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        super.mouseEntered(with: event)
        onHoverChange?(true)
    }

    override func mouseExited(with event: NSEvent) {
        super.mouseExited(with: event)
        onHoverChange?(false)
    }
}

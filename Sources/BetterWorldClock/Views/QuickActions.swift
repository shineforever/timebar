import SwiftUI

/// Right-click menu shared by the desktop widget and the menu bar panel.
struct QuickActions: View {
    @ObservedObject var store: Store
    var openSettings: () -> Void
    @ObservedObject private var updater = Updater.shared

    var body: some View {
        let t = store.l10n
        Button(t.settingsEllipsis, action: openSettings)
        Divider()
        Toggle(t.showInDynamicIsland, isOn: $store.showInDynamicIsland)
        Toggle(t.showRunningApps, isOn: $store.showRunningApps)
            .disabled(!store.showInDynamicIsland)
        Toggle(t.showWeather, isOn: $store.showWeather)
        Toggle(t.showSun, isOn: $store.showSun)
        Picker(t.timeFormat, selection: $store.timeFormat) {
            ForEach(TimeFormat.allCases) { Text(t.timeFormatLabel($0)).tag($0) }
        }
        Picker(t.temperature, selection: $store.unit) {
            ForEach(TemperatureUnit.allCases) { Text($0.label).tag($0) }
        }
        .disabled(!store.showWeather)
        Picker(t.languageTitle, selection: $store.language) {
            ForEach(AppLanguage.allCases) { lang in
                Text(lang.optionLabel(in: store.language)).tag(lang)
            }
        }
        Divider()
        Button(t.refreshWeather) { store.refreshWeather() }
            .disabled(!store.showWeather)
        if let release = updater.available {
            Button(updater.canInstall(release) ? t.updateTo(release.version) : t.downloadVersion(release.version)) {
                updater.install()
            }
        } else {
            Button(t.checkForUpdatesEllipsis) {
                updater.check()
                openSettings()
            }
            .disabled(updater.isBusy)
        }
        Divider()
        Button(t.quitApp) { NSApp.terminate(nil) }
    }
}

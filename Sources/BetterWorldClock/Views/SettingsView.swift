import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @ObservedObject var store: Store
    @ObservedObject private var updater = Updater.shared
    @State private var query = ""
    @State private var results: [City] = []
    @State private var isSearching = false
    @State private var searchFailed = false
    @State private var confirmingReset = false

    private var t: L10n { store.l10n }

    var body: some View {
        Form {
            Section {
                ForEach(sortedCities) { city in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(city.name)
                            Text(city.detail(at: Date()))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { store.remove(city) } label: {
                            Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                        }
                        .disabled(!store.canRemove)
                        .opacity(store.canRemove ? 1 : 0.35)
                        .help(store.canRemove ? t.remove : t.keepAtLeastCities(Store.minCities))
                    }
                    .buttonStyle(.borderless)
                }
            } header: {
                Text(t.citiesHeader(count: store.cities.count, max: Store.maxCities))
            } footer: {
                Text(t.citiesFooter(min: Store.minCities, max: Store.maxCities))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section(t.addCitySection) {
                HStack {
                    TextField(t.searchLabel, text: $query, prompt: Text(t.searchPrompt))
                        .labelsHidden()
                    if isSearching { ProgressView().controlSize(.small) }
                }
                if searchFailed {
                    Text(t.searchFailed)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ForEach(results) { city in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(city.name)
                            Text(city.detail(at: Date()))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(t.add) {
                            store.add(city)
                            query = ""
                        }
                        .disabled(!store.canAdd(city))
                    }
                }
                if store.cities.count >= Store.maxCities {
                    Text(t.maxCitiesReached(Store.maxCities))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section(t.displaySection) {
                Picker(t.languageTitle, selection: $store.language) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(lang.optionLabel(in: store.language)).tag(lang)
                    }
                }
                Toggle(t.showInDynamicIsland, isOn: $store.showInDynamicIsland)
                Toggle(t.showRunningAppsInIsland, isOn: $store.showRunningApps)
                    .disabled(!store.showInDynamicIsland)
                Picker(t.timeFormatSetting, selection: $store.timeFormat) {
                    ForEach(TimeFormat.allCases) { Text(t.timeFormatLabel($0)).tag($0) }
                }
                .pickerStyle(.segmented)
                Toggle(t.showWeatherSetting, isOn: $store.showWeather)
                Picker(t.temperature, selection: $store.unit) {
                    ForEach(TemperatureUnit.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                .disabled(!store.showWeather)
                Toggle(t.showSunSetting, isOn: $store.showSun)
                Toggle(t.launchAtLogin, isOn: $store.launchAtLogin)
                if store.loginItemNeedsApproval {
                    HStack {
                        Text(t.loginItemApproval)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(t.openSettings) { SMAppService.openSystemSettingsLoginItems() }
                    }
                } else if let error = store.loginItemError {
                    Text(error).font(.caption).foregroundStyle(.secondary)
                }
            }

            Section(t.updatesSection) {
                HStack {
                    Text("Time Bar \(updater.currentVersion)")
                    Spacer()
                    Button(t.checkNow) { updater.check() }
                        .disabled(updater.isBusy)
                }
                Toggle(t.checkAutomatically, isOn: $updater.checksAutomatically)
                updateStatus
            }

            Section {
                HStack {
                    Text(weatherStatus)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(t.refresh) { store.refreshWeather() }
                        .disabled(!store.showWeather)
                }
                Text(t.usageHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } footer: {
                HStack {
                    Button(t.resetToDefaultsEllipsis) { confirmingReset = true }
                    Spacer()
                    Button(t.quitApp) { NSApp.terminate(nil) }
                }
            }
        }
        .confirmationDialog(t.resetDialogTitle, isPresented: $confirmingReset) {
            Button(t.resetCitiesButton, role: .destructive) { store.cities = City.defaults }
        } message: {
            Text(City.defaults.map(\.name).joined(separator: ", "))
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 740)
        .task(id: query) { await search() }
    }

    @ViewBuilder private var updateStatus: some View {
        switch updater.status {
        case .unknown:
            EmptyView()
        case .checking:
            HStack {
                ProgressView().controlSize(.small)
                Text(t.checking).font(.caption).foregroundStyle(.secondary)
            }
        case .upToDate:
            Text(t.upToDate).font(.caption).foregroundStyle(.secondary)
        case .available(let release):
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t.versionAvailable(release.version))
                    Link(t.whatsNew, destination: release.page).font(.caption)
                }
                Spacer()
                Button(updater.canInstall(release) ? t.installAndRelaunch : t.download) { updater.install() }
            }
            if !updater.canInstall(release) {
                Text(t.cantSelfUpdate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        case .installing(let release):
            HStack {
                ProgressView().controlSize(.small)
                Text(t.downloadingVersion(release.version)).font(.caption).foregroundStyle(.secondary)
            }
        case .failed(let message):
            Text(message).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var sortedCities: [City] {
        Clock.sorted(store.cities.map(Clock.city), at: Date()).compactMap(\.city)
    }

    private var weatherStatus: String {
        guard store.showWeather else { return t.weatherTurnedOff }
        if let error = store.weatherError { return t.weatherUnavailable(error) }
        guard let updated = store.lastWeatherUpdate else { return t.weatherLoading }
        return t.weatherUpdated(at: updated)
    }

    private func search() async {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard text.count >= 2 else {
            results = []
            searchFailed = false
            return
        }
        try? await Task.sleep(for: .milliseconds(350))  // debounce typing
        guard !Task.isCancelled else { return }
        isSearching = true
        defer { isSearching = false }
        do {
            let found = try await Geocoder.search(text)
            guard !Task.isCancelled else { return }
            results = found
            searchFailed = false
        } catch {
            if !Task.isCancelled { searchFailed = true }
        }
    }
}

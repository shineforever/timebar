import Testing
@testable import BetterWorldClock

@Suite struct LocalizationTests {
    @Test func systemLanguageDetection() {
        #expect(AppLanguage.systemResolved(preferredLanguages: ["zh-Hans-CN", "en-US"]) == .zhHans)
        #expect(AppLanguage.systemResolved(preferredLanguages: ["zh-CN"]) == .zhHans)
        #expect(AppLanguage.systemResolved(preferredLanguages: ["en-US", "zh-Hans"]) == .en)
        #expect(AppLanguage.systemResolved(preferredLanguages: ["ja-JP"]) == .en)
        #expect(AppLanguage.systemResolved(preferredLanguages: []) == .en)
    }

    @Test func manualLanguageOverride() {
        let zh = L10n(language: .zhHans)
        let en = L10n(language: .en)
        #expect(zh.settingsEllipsis == "设置…")
        #expect(en.settingsEllipsis == "Settings…")
        #expect(zh.localLabel == "本地")
        #expect(en.localLabel == "Local")
        #expect(AppLanguage.system.optionLabel(in: .zhHans) == "跟随系统")
        #expect(AppLanguage.system.optionLabel(in: .en) == "Follow System")
    }
}

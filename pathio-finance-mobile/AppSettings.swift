import Foundation

@MainActor
@Observable
final class AppSettings {
    private enum Keys {
        static let selectedLanguage = "selected_language"
        static let selectedTheme = "selected_theme"
    }

    var selectedLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(selectedLanguage.rawValue, forKey: Keys.selectedLanguage)
        }
    }

    var selectedTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(selectedTheme.rawValue, forKey: Keys.selectedTheme)
        }
    }

    init() {
        if let rawValue = UserDefaults.standard.string(forKey: Keys.selectedLanguage),
           let language = AppLanguage(rawValue: rawValue) {
            selectedLanguage = language
        } else {
            let preferredLanguageCode = Locale.preferredLanguages
                .first?
                .split(separator: "-")
                .first
                .map(String.init)

            selectedLanguage = AppLanguage(rawValue: preferredLanguageCode ?? "") ?? .english
        }

        if let rawValue = UserDefaults.standard.string(forKey: Keys.selectedTheme),
           let theme = AppTheme(rawValue: rawValue) {
            selectedTheme = theme
        } else {
            selectedTheme = .system
        }
    }
}

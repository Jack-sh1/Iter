import SwiftUI
import Combine

// MARK: - Theme Enum
enum AppTheme: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .light:
            return "浅色模式"
        case .dark:
            return "深色模式"
        case .system:
            return "跟随系统"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
}

// MARK: - Theme Manager
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme {
        didSet {
            saveTheme()
        }
    }
    
    private let userDefaults = UserDefaults.standard
    private let themeKey = "app_theme"
    
    private init() {
        // 从UserDefaults加载保存的主题设置
        if let savedTheme = userDefaults.string(forKey: themeKey),
           let theme = AppTheme(rawValue: savedTheme) {
            self.currentTheme = theme
        } else {
            self.currentTheme = .system
        }
    }
    
    // MARK: - Public Methods
    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
    }
    
    func toggleDarkMode() {
        switch currentTheme {
        case .light:
            currentTheme = .dark
        case .dark:
            currentTheme = .light
        case .system:
            currentTheme = .dark
        }
    }
    
    // MARK: - Private Methods
    private func saveTheme() {
        userDefaults.set(currentTheme.rawValue, forKey: themeKey)
    }
    
    // MARK: - Computed Properties
    var isDarkMode: Bool {
        switch currentTheme {
        case .dark:
            return true
        case .light:
            return false
        case .system:
            return UITraitCollection.current.userInterfaceStyle == .dark
        }
    }
    
    var preferredColorScheme: ColorScheme? {
        return currentTheme.colorScheme
    }
}

// MARK: - Theme Colors Extension
extension Color {
    static var themeBackground: Color {
        Color(UIColor.systemBackground)
    }
    
    static var themeSecondaryBackground: Color {
        Color(UIColor.secondarySystemBackground)
    }
    
    static var themeTertiaryBackground: Color {
        Color(UIColor.tertiarySystemBackground)
    }
    
    static var themePrimary: Color {
        Color(UIColor.label)
    }
    
    static var themeSecondary: Color {
        Color(UIColor.secondaryLabel)
    }
    
    static var themeTertiary: Color {
        Color(UIColor.tertiaryLabel)
    }
    
    static var themeAccent: Color {
        Color.accentColor
    }
    
    static var themeSeparator: Color {
        Color(UIColor.separator)
    }
    
    static var themeGroupedBackground: Color {
        Color(UIColor.systemGroupedBackground)
    }
    
    static var themeSecondaryGroupedBackground: Color {
        Color(UIColor.secondarySystemGroupedBackground)
    }
}

// MARK: - View Extension for Theme
extension View {
    func themedBackground() -> some View {
        self.background(Color.themeBackground)
    }
    
    func themedSecondaryBackground() -> some View {
        self.background(Color.themeSecondaryBackground)
    }
    
    func themedGroupedBackground() -> some View {
        self.background(Color.themeGroupedBackground)
    }
}
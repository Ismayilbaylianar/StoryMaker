import SwiftUI

class ThemeManager: ObservableObject {
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    init() {
        // Load user preference or use system setting as default
        self.isDarkMode = UserDefaults.standard.object(forKey: "isDarkMode") as? Bool ?? 
            colorSchemePreference()
    }
    
    private func colorSchemePreference() -> Bool {
        // Get the system color scheme preference
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            return window.traitCollection.userInterfaceStyle == .dark
        }
        return false
    }
    
    func toggleTheme() {
        isDarkMode.toggle()
    }
}
import SwiftUI

@main
struct XZSApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @AppStorage("base") private var base = ""
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            LibraryView()
                .tabItem { Label("片库", systemImage: "film.stack") }
                .tag(0)
            ConsoleView()
                .tabItem { Label("指挥", systemImage: "terminal") }
                .tag(1)
            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape") }
                .tag(2)
        }
        .tint(Theme.green)
        .onAppear {
            if base.trimmingCharacters(in: .whitespaces).isEmpty { tab = 2 }
        }
    }
}

enum Theme {
    static let bg = Color(red: 0.055, green: 0.067, blue: 0.086)
    static let card = Color.white.opacity(0.06)
    static let line = Color.white.opacity(0.10)
    static let text = Color(red: 0.93, green: 0.96, blue: 0.95)
    static let dim = Color(red: 0.62, green: 0.68, blue: 0.72)
    static let green = Color(red: 0.24, green: 0.90, blue: 0.60)
}

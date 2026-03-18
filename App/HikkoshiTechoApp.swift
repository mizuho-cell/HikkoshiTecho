import SwiftData
import SwiftUI

@main
struct HikkoshiTechoApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
        .modelContainer(for: [UserProfile.self, MoveTask.self])
    }
}


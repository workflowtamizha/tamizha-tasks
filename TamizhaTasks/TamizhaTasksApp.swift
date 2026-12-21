import SwiftUI

// Tamizha Tasks — an original, free task manager concept.
// No account, no payments, no tracking. Tasks stay on this device.
@main
struct TamizhaTasksApp: App {
    @StateObject private var store = TaskStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}

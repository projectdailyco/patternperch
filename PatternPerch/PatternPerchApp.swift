import SwiftUI

@main
struct PatternPerchApp: App {
    @StateObject private var store = ProjectStore()
    @StateObject private var purchases = PurchaseManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(purchases)
                .tint(Color(red: 0.36, green: 0.30, blue: 0.85))
        }
    }
}

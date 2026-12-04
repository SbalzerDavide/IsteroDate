import SwiftUI

@main
struct UteroDateApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task { AdsManager.shared.start() }
        }
    }
}

import SwiftUI

@main
struct UteroDateApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.locale, Locale(identifier: "it_IT"))
        }
    }
}

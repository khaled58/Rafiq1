import SwiftUI

@main
struct RafiqApp: App {
    @State private var store = SessionStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .preferredColorScheme(.dark)
        }
    }
}

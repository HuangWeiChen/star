import SwiftUI

@main
struct MyApp: App {
    @State private var game = GameModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(game)
        }
    }
}

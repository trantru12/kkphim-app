import SwiftUI

@main
struct KKPhimApp: App {
    @StateObject private var library = LibraryStore()
    @StateObject private var player = PlayerStore()

    init() {
        UITableView.appearance().backgroundColor = .clear
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(library)
                .environmentObject(player)
                .preferredColorScheme(.dark)
        }
    }
}

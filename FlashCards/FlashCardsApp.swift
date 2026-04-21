import SwiftUI
import SwiftData

@main
struct FlashCardsApp: App {
    @State private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(viewModel)
        }
        .modelContainer(for: Word.self)
    }
}

import SwiftUI

@main
struct DecipherApp: App {
    @State private var viewModel = DebateViewModel()

    var body: some Scene {
        WindowGroup {
            switch viewModel.phase {
            case .setup:
                SetupView(viewModel: viewModel)
            case .debate:
                DebateView(viewModel: viewModel)
            case .results:
                ResultsView(viewModel: viewModel)
            }
        }
    }
}

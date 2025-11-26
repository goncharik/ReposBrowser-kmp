import Foundation
import ComposeApp
import Combine

@MainActor
class FavoritesViewModelObservable: ObservableObject {
    private let viewModel: FavoritesViewModel

    @Published var favorites: [Repository_] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    @Published var isEmpty: Bool = true

    init() {
        // Get ViewModel from Koin
        viewModel = KoinHelperKt.getFavoritesViewModel()
    }

    /// Start observing ViewModel state flows
    /// Call this from .task modifier in SwiftUI view
    func startObserving() async {
        await withTaskGroup(of: Void.self) { group in
            // Observe favorites
            group.addTask { @MainActor in
                for await value in self.viewModel.favorites {
                    self.favorites = value.map { $0 as! Repository_ }
                }
            }

            // Observe isLoading
            group.addTask { @MainActor in
                for await value in self.viewModel.isLoading {
                    self.isLoading = value.boolValue
                }
            }

            // Observe error
            group.addTask { @MainActor in
                for await value in self.viewModel.error {
                    self.error = value
                }
            }

            // Observe isEmpty
            group.addTask { @MainActor in
                for await value in self.viewModel.isEmpty {
                    self.isEmpty = value.boolValue
                }
            }
        }
    }

    // MARK: - ViewModel Methods

    func toggleFavorite(_ repository: Repository_) {
        viewModel.toggleFavorite(repository: repository)
    }

    func removeFavorite(_ repository: Repository_) {
        viewModel.removeFavorite(repository: repository)
    }

    func clearAllFavorites() {
        viewModel.clearAllFavorites()
    }

    func clearError() {
        viewModel.clearError()
    }
}

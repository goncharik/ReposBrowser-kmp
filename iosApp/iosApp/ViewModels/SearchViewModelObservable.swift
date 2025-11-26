import Foundation
import ComposeApp
import Combine

@MainActor
class SearchViewModelObservable: ObservableObject {
    private let viewModel: SearchViewModel

    @Published var searchQuery: String = ""
    @Published var repositories: [Repository_] = []
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var error: String? = nil
    @Published var hasNextPage: Bool = false
    @Published var favoritesMap: [String: KotlinBoolean] = [:]

    init() {
        // Get ViewModel from Koin
        viewModel = KoinHelperKt.getSearchViewModel()
    }

    /// Start observing ViewModel state flows
    /// Call this from .task modifier in SwiftUI view
    func startObserving() async {
        await withTaskGroup(of: Void.self) { group in
            // Observe search query
            group.addTask { @MainActor in
                for await value in self.viewModel.searchQuery {
                    self.searchQuery = value
                }
            }

            // Observe repositories
            group.addTask { @MainActor in
                for await value in self.viewModel.repositories {
                    self.repositories = value.map { $0 as! Repository_ }
                }
            }

            // Observe isLoading
            group.addTask { @MainActor in
                for await value in self.viewModel.isLoading {
                    self.isLoading = value.boolValue
                }
            }

            // Observe isLoadingMore
            group.addTask { @MainActor in
                for await value in self.viewModel.isLoadingMore {
                    self.isLoadingMore = value.boolValue
                }
            }

            // Observe error
            group.addTask { @MainActor in
                for await value in self.viewModel.error {
                    self.error = value
                }
            }

            // Observe hasNextPage
            group.addTask { @MainActor in
                for await value in self.viewModel.hasNextPage {
                    self.hasNextPage = value.boolValue
                }
            }

            // Observe favoritesMap
            group.addTask { @MainActor in
                for await value in self.viewModel.favoritesMap {
                    self.favoritesMap = value as! [String: KotlinBoolean]
                }
            }
        }
    }

    // MARK: - ViewModel Methods

    func onSearchQueryChanged(_ query: String) {
        viewModel.onSearchQueryChanged(query: query)
    }

    func onSearch() {
        viewModel.onSearch()
    }

    func loadMore() {
        viewModel.loadMore()
    }

    func toggleFavorite(_ repository: Repository_) {
        viewModel.toggleFavorite(repository: repository)
    }

    func clearError() {
        viewModel.clearError()
    }

    func isFavorite(_ repositoryId: String) -> Bool {
        return favoritesMap[repositoryId]?.boolValue ?? false
    }
}

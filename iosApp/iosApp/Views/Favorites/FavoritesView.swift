import SwiftUI
import ComposeApp

struct FavoritesView: View {
    @StateObject private var viewModel = FavoritesViewModelObservable()
    let onRepositoryClick: (Repository_) -> Void

    var body: some View {
        ZStack {
            if viewModel.isLoading && viewModel.favorites.isEmpty {
                // Loading state
                LoadingIndicator(message: "Loading favorites...")
            } else if viewModel.favorites.isEmpty {
                // Empty state
                EmptyFavoritesView()
            } else {
                // Favorites list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.favorites, id: \.id) { repository in
                            RepositoryCard(
                                repository: repository,
                                isFavorite: true, // All items in favorites are favorited
                                onFavoriteClick: {
                                    viewModel.toggleFavorite(repository)
                                },
                                onClick: {
                                    onRepositoryClick(repository)
                                }
                            )
                        }
                    }
                    .padding()
                }
            }
        }
        .alert("Error", isPresented: .constant(viewModel.error != nil), presenting: viewModel.error) { _ in
            Button("OK") {
                viewModel.clearError()
            }
        } message: { error in
            Text(error)
        }
        .task {
            await viewModel.startObserving()
        }
    }
}

#Preview {
    NavigationStack {
        FavoritesView(onRepositoryClick: { _ in })
            .navigationTitle("Favorites")
    }
}

import ComposeApp
import SwiftUI

struct SearchView: View {
  @StateObject private var viewModel = SearchViewModelObservable()
  @State private var searchText: String = ""
  let onRepositoryClick: (Repository_) -> Void

  var body: some View {
    ZStack {
      if viewModel.isLoading && viewModel.repositories.isEmpty {
        // Initial loading state
        LoadingIndicator(message: "Searching...")
      } else if viewModel.repositories.isEmpty && !searchText.isEmpty {
        // No results
        ContentUnavailableView(
          "No repositories found",
          systemImage: "magnifyingglass",
          description: Text("Try a different search term")
        )
      } else if viewModel.repositories.isEmpty {
        // Initial state
        ContentUnavailableView(
          "Search for GitHub repositories",
          systemImage: "magnifyingglass",
          description: Text("Enter a search term to find repositories")
        )
      } else {
        // Repository list
        ScrollView {
          LazyVStack(spacing: 12) {
            ForEach(viewModel.repositories, id: \.id) { repository in
              RepositoryCard(
                repository: repository,
                isFavorite: viewModel.isFavorite(repository.id),
                onFavoriteClick: {
                  viewModel.toggleFavorite(repository)
                },
                onClick: {
                  onRepositoryClick(repository)
                }
              )

              // Pagination trigger
              if repository.id == viewModel.repositories.last?.id && viewModel.hasNextPage
                && !viewModel.isLoadingMore
              {
                LoadingIndicator(message: "Loading more...")
                  .onAppear {
                    viewModel.loadMore()
                  }
              }
            }
          }
          .padding()
        }
      }
    }
    .searchable(text: $searchText, prompt: "Search repositories...")
    .onSubmit(of: .search) {
      viewModel.onSearchQueryChanged(searchText)
      viewModel.onSearch()
    }
    .onChange(of: searchText) { _, newValue in
      viewModel.onSearchQueryChanged(newValue)
    }
    .alert("Error", isPresented: .constant(viewModel.error != nil), presenting: viewModel.error) {
      _ in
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
    SearchView(onRepositoryClick: { _ in })
      .navigationTitle("Search")
  }
}

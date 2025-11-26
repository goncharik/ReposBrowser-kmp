import UIKit
import SwiftUI
import ComposeApp

// MARK: - Compose View Wrappers

// RepoDetailsScreen remains in Compose Multiplatform
struct RepositoryDetailsComposeView: UIViewControllerRepresentable {
    let repository: Repository_

    func makeUIViewController(context: Context) -> UIViewController {
        return MainViewControllerKt.RepoDetailsViewController(repository: repository)
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

// MARK: - Main Content View

struct ContentView: View {
    @State private var searchSelectedRepository: Repository_?
    @State private var favoritesSelectedRepository: Repository_?

    var body: some View {
        TabView {
            // Search Tab - Native SwiftUI
            NavigationStack {
                SearchView(onRepositoryClick: { repository in
                    searchSelectedRepository = repository
                })
                .navigationTitle("Search")
                .navigationBarTitleDisplayMode(.large)
                .navigationDestination(item: $searchSelectedRepository) { repository in
                    RepositoryDetailsComposeView(repository: repository)
                        .navigationTitle(repository.name)
                        .navigationBarTitleDisplayMode(.inline)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }

            // Favorites Tab - Native SwiftUI
            NavigationStack {
                FavoritesView(onRepositoryClick: { repository in
                    favoritesSelectedRepository = repository
                })
                .navigationTitle("Favorites")
                .navigationBarTitleDisplayMode(.large)
                .navigationDestination(item: $favoritesSelectedRepository) { repository in
                    RepositoryDetailsComposeView(repository: repository)
                        .navigationTitle(repository.name)
                        .navigationBarTitleDisplayMode(.inline)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .tabItem {
                Label("Favorites", systemImage: "star.fill")
            }
        }
    }
}

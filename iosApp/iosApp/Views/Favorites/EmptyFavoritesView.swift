import SwiftUI

struct EmptyFavoritesView: View {
    var body: some View {
        ContentUnavailableView(
            "No favorites yet",
            systemImage: "star.fill",
            description: Text("Tap the ♥ on repositories to save them here")
        )
    }
}

#Preview {
    EmptyFavoritesView()
}

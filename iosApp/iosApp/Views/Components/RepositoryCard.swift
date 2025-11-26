import SwiftUI
import ComposeApp

struct RepositoryCard: View {
    let repository: Repository_
    let isFavorite: Bool
    let onFavoriteClick: () -> Void
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            VStack(alignment: .leading, spacing: 12) {
                // Header: Avatar + Name + Favorite
                HStack(alignment: .center, spacing: 12) {
                    // Owner avatar
                    AsyncImage(url: URL(string: repository.ownerAvatarUrl ?? "")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())

                    // Repository name
                    Text(repository.nameWithOwner)
                        .font(.headline)
                        .foregroundColor(.gitHubPrimary)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Favorite button
                    Button(action: onFavoriteClick) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(isFavorite ? .gitHubError : .gitHubOnSurfaceVariant)
                            .imageScale(.large)
                    }
                    .buttonStyle(.plain)
                }

                // Description (note: SKIE renamed description to description_)
                if let description = repository.description_, !description.isEmpty {
                    Text(description)
                        .font(.body)
                        .foregroundColor(.gitHubOnSurface)
                        .lineLimit(3)
                }

                // Stats row
                HStack(spacing: 16) {
                    // Stars
                    StatItem(icon: "star.fill", count: Int(repository.stargazersCount))

                    // Language badge
                    if let language = repository.language, !language.isEmpty {
                        Text(language)
                            .font(.caption)
                            .foregroundColor(.gitHubOnSurfaceVariant)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.gitHubSurface)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 12) {
        // Preview cards would need mock Repository_ objects
        // Since Repository_ is from Kotlin, we can't easily create mocks here
        Text("RepositoryCard Preview")
            .foregroundColor(.gray)
    }
    .padding()
}

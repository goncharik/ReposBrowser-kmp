import SwiftUI

struct LoadingIndicator: View {
    let message: String?

    init(message: String? = nil) {
        self.message = message
    }

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(.gitHubPrimary)

            if let message = message {
                Text(message)
                    .font(.body)
                    .foregroundColor(.gitHubOnSurfaceVariant)
            }
        }
        .padding()
    }
}

#Preview {
    VStack(spacing: 32) {
        LoadingIndicator()
        LoadingIndicator(message: "Loading...")
        LoadingIndicator(message: "Searching repositories...")
    }
}

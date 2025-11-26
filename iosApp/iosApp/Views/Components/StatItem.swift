import SwiftUI

struct StatItem: View {
    let icon: String  // SF Symbol name
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.gitHubOnSurfaceVariant)

            Text(count.formatted(.number.notation(.compactName)))
                .font(.caption)
                .foregroundColor(.gitHubOnSurfaceVariant)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        StatItem(icon: "star.fill", count: 1234)
        StatItem(icon: "star.fill", count: 567)
        StatItem(icon: "star.fill", count: 12345)
    }
    .padding()
}

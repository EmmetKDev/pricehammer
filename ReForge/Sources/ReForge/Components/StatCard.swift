import SwiftUI

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    var accent: Color = .rfAccent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(accent)
                    .font(.title3)
                Spacer()
            }
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(.primary)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .cardStyle()
    }
}

#Preview {
    HStack {
        StatCard(icon: "figure.run", title: "Athletes", value: "42")
        StatCard(icon: "calendar", title: "Workouts This Week", value: "5")
    }
    .padding()
}

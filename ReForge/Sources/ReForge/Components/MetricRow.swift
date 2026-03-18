import SwiftUI

struct MetricRow: View {
    let label: String
    let value: String
    var valueColor: Color = .primary

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .foregroundStyle(valueColor)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}

#Preview {
    List {
        MetricRow(label: "Workouts Logged", value: "127")
        MetricRow(label: "RX Rate", value: "68%", valueColor: .rfAccent)
        MetricRow(label: "Streak", value: "5 days")
    }
}

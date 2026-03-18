import SwiftUI

// MARK: - Color
extension Color {
    static let rfBackground = Color("Background", bundle: nil)
    static let rfCard = Color(uiColor: .secondarySystemBackground)
    static let rfAccent = Color(red: 0.96, green: 0.42, blue: 0.13)  // brand orange
    static let rfPrimary = Color(red: 0.10, green: 0.10, blue: 0.10) // near-black
}

// MARK: - View
extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.rfCard)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    func primaryButton() -> some View {
        self
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.rfAccent)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .font(.headline)
    }
}

// MARK: - String
extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespaces).isEmpty }
}

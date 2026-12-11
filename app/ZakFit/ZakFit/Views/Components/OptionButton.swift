import SwiftUI

struct OptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray6))
                .foregroundStyle(isSelected ? Color.white : Color.titleGray)
                .clipShape(Capsule())
        }
    }
}

#Preview {
    OptionButton(title: "Déjeuner", isSelected: true) {}
}

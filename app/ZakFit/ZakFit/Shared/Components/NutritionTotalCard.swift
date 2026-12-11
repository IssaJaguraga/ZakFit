import SwiftUI

struct NutritionTotalCard: View {
    let title: String
    let nutrition: Nutrition

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            HStack {
                value("\(Int(nutrition.calories.rounded()))", label: "kcal", highlighted: true)
                value("\(Int(nutrition.proteins.rounded())) g", label: "Protéines")
                value("\(Int(nutrition.carbs.rounded())) g", label: "Glucides")
                value("\(Int(nutrition.fats.rounded())) g", label: "Lipides")
            }
        }
        .foregroundStyle(.titleGray)
        .cardStyle()
    }

    private func value(_ text: String, label: String, highlighted: Bool = false) -> some View {
        VStack(alignment: .leading) {
            Text(text)
                .font(.title3)
                .bold()
                .foregroundStyle(highlighted ? Color.accentColor : Color.titleGray)
            Text(label)
                .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

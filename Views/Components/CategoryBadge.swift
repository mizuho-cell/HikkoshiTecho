import SwiftUI

struct CategoryBadge: View {
    let category: TaskCategory

    var body: some View {
        Label(category.rawValue, systemImage: category.iconName)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.appSecondary.opacity(0.12))
            .clipShape(Capsule())
    }
}


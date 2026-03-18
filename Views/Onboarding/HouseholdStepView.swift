import SwiftUI

struct HouseholdStepView: View {
    @Binding var householdType: UserProfile.HouseholdType

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("世帯構成を選択")
                .font(.title2.bold())
            ForEach(UserProfile.HouseholdType.allCases) { type in
                Button {
                    householdType = type
                } label: {
                    HStack {
                        Text(type.rawValue)
                            .font(.body.weight(.medium))
                        Spacer()
                        if householdType == type {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.appPrimary)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(householdType == type ? Color.appPrimary.opacity(0.12) : Color(.secondarySystemBackground))
                    )
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding()
    }
}


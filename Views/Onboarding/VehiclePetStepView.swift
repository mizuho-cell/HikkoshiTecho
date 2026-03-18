import SwiftUI

struct VehiclePetStepView: View {
    @Binding var hasVehicle: Bool
    @Binding var hasBike: Bool
    @Binding var hasPet: Bool
    @Binding var petType: UserProfile.PetType?

    var body: some View {
        Form {
            Section("所有状況") {
                Toggle("車がある", isOn: $hasVehicle)
                Toggle("バイクがある", isOn: $hasBike)
                Toggle("ペットがいる", isOn: $hasPet)
            }

            if hasPet {
                Section("ペット種別") {
                    Picker("種別", selection: petTypeBinding) {
                        ForEach(UserProfile.PetType.allCases) { type in
                            Text(type.rawValue).tag(Optional(type))
                        }
                    }
                    .pickerStyle(.inline)
                }
            }
        }
    }

    private var petTypeBinding: Binding<UserProfile.PetType?> {
        Binding(
            get: { petType },
            set: { petType = $0 }
        )
    }
}


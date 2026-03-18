import SwiftData
import SwiftUI

struct OnboardingContainerView: View {
    let existingProfile: UserProfile?

    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [MoveTask]

    @AppStorage("draft_move_date") private var draftMoveDate: Double = 0
    @AppStorage("draft_household") private var draftHousehold = UserProfile.HouseholdType.single.rawValue
    @AppStorage("draft_has_vehicle") private var draftHasVehicle = false
    @AppStorage("draft_has_bike") private var draftHasBike = false
    @AppStorage("draft_has_pet") private var draftHasPet = false
    @AppStorage("draft_pet_type") private var draftPetType = ""
    @AppStorage("draft_from_prefecture") private var draftFromPrefecture = "東京都"
    @AppStorage("draft_to_prefecture") private var draftToPrefecture = "東京都"
    @AppStorage("draft_same_municipality") private var draftSameMunicipality = false
    @AppStorage("draft_notification_enabled") private var draftNotificationEnabled = true

    @State private var currentStep = 0
    @State private var isSaving = false
    @State private var errorMessage: String?

    private let totalSteps = 6

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                    .tint(.appPrimary)
                    .padding(.horizontal)
                Text("\(currentStep + 1) / \(totalSteps)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                TabView(selection: $currentStep) {
                    MoveDateStepView(moveDate: moveDateBinding)
                        .tag(0)
                    HouseholdStepView(householdType: householdBinding)
                        .tag(1)
                    VehiclePetStepView(
                        hasVehicle: $draftHasVehicle,
                        hasBike: $draftHasBike,
                        hasPet: $draftHasPet,
                        petType: petTypeBinding
                    )
                    .tag(2)
                    AddressStepView(
                        fromPrefecture: $draftFromPrefecture,
                        toPrefecture: $draftToPrefecture,
                        isSameMunicipality: $draftSameMunicipality
                    )
                    .tag(3)
                    NotificationStepView(notificationEnabled: $draftNotificationEnabled) {
                        await requestNotificationPermission()
                    }
                    .tag(4)
                    confirmationStep
                        .tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                HStack {
                    Button("戻る") {
                        withAnimation {
                            currentStep = max(currentStep - 1, 0)
                        }
                    }
                    .disabled(currentStep == 0 || isSaving)

                    Spacer()

                    if currentStep < totalSteps - 1 {
                        Button("次へ") {
                            withAnimation {
                                currentStep = min(currentStep + 1, totalSteps - 1)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.appPrimary)
                        .disabled(canProceed == false || isSaving)
                    } else {
                        Button("この内容で始める") {
                            Task { await finishOnboarding() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.appPrimary)
                        .disabled(canProceed == false || isSaving)
                    }
                }
                .padding()
            }
            .navigationTitle("初期設定")
            .alert("保存できませんでした", isPresented: errorBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "不明なエラー")
            }
        }
        .onAppear {
            if draftMoveDate == 0 {
                draftMoveDate = Date().adding(days: 1).timeIntervalSince1970
            }
        }
    }

    private var confirmationStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("確認")
                    .font(.title2.bold())
                Text("以下の内容でチェックリストを作成します。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                summaryRow("引っ越し予定日", value: moveDateBinding.wrappedValue.shortJapaneseDate)
                summaryRow("世帯構成", value: householdBinding.wrappedValue.rawValue)
                summaryRow("車", value: draftHasVehicle ? "あり" : "なし")
                summaryRow("バイク", value: draftHasBike ? "あり" : "なし")
                summaryRow("ペット", value: draftHasPet ? (petTypeBinding.wrappedValue?.rawValue ?? "あり") : "なし")
                summaryRow("旧住所", value: draftFromPrefecture)
                summaryRow("新住所", value: draftToPrefecture)
                if draftFromPrefecture == draftToPrefecture {
                    summaryRow("同一市区町村", value: draftSameMunicipality ? "はい" : "いいえ")
                }
                summaryRow("通知", value: draftNotificationEnabled ? "有効" : "無効")
            }
            .padding()
        }
    }

    private func summaryRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
    }

    private var moveDateBinding: Binding<Date> {
        Binding(
            get: {
                let fallback = Date().adding(days: 1)
                guard draftMoveDate > 0 else { return fallback }
                return Date(timeIntervalSince1970: draftMoveDate)
            },
            set: { draftMoveDate = $0.timeIntervalSince1970 }
        )
    }

    private var householdBinding: Binding<UserProfile.HouseholdType> {
        Binding(
            get: { UserProfile.HouseholdType(rawValue: draftHousehold) ?? .single },
            set: { draftHousehold = $0.rawValue }
        )
    }

    private var petTypeBinding: Binding<UserProfile.PetType?> {
        Binding(
            get: { UserProfile.PetType(rawValue: draftPetType) },
            set: { draftPetType = $0?.rawValue ?? "" }
        )
    }

    private var canProceed: Bool {
        switch currentStep {
        case 0:
            let minDate = Date().adding(days: 1).startOfDay
            let maxDate = Date().adding(days: 365).startOfDay
            let selected = moveDateBinding.wrappedValue.startOfDay
            return selected >= minDate && selected <= maxDate
        case 1:
            return UserProfile.HouseholdType(rawValue: draftHousehold) != nil
        case 2:
            if draftHasPet { return petTypeBinding.wrappedValue != nil }
            return true
        case 3:
            return draftFromPrefecture.isEmpty == false && draftToPrefecture.isEmpty == false
        default:
            return true
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if $0 == false { errorMessage = nil } }
        )
    }

    private func requestNotificationPermission() async {
        let granted = await NotificationService.requestAuthorization()
        if granted == false {
            draftNotificationEnabled = false
        }
    }

    @MainActor
    private func finishOnboarding() async {
        guard isSaving == false else { return }
        isSaving = true
        defer { isSaving = false }

        let selectedPetType = draftHasPet ? UserProfile.PetType(rawValue: draftPetType) : nil
        let selectedHousehold = UserProfile.HouseholdType(rawValue: draftHousehold) ?? .single
        let moveDate = moveDateBinding.wrappedValue

        let profile = existingProfile ?? UserProfile(
            moveDate: moveDate,
            householdType: selectedHousehold,
            hasVehicle: draftHasVehicle,
            hasBike: draftHasBike,
            hasPet: draftHasPet,
            petType: selectedPetType,
            fromPrefecture: draftFromPrefecture,
            toPrefecture: draftToPrefecture,
            isSameMunicipality: draftSameMunicipality,
            notificationEnabled: draftNotificationEnabled
        )

        profile.moveDate = moveDate
        profile.householdType = selectedHousehold
        profile.hasVehicle = draftHasVehicle
        profile.hasBike = draftHasBike
        profile.hasPet = draftHasPet
        profile.petType = selectedPetType
        profile.fromPrefecture = draftFromPrefecture
        profile.toPrefecture = draftToPrefecture
        profile.isSameMunicipality = draftSameMunicipality
        profile.notificationEnabled = draftNotificationEnabled
        profile.onboardingCompleted = true

        if existingProfile == nil {
            modelContext.insert(profile)
        }

        tasks.forEach { modelContext.delete($0) }
        let generated = TaskGenerator.generate(for: profile)
        generated.forEach { modelContext.insert($0) }

        if profile.notificationEnabled {
            let granted = await NotificationService.requestAuthorization()
            if granted {
                NotificationService.rescheduleAll(tasks: generated)
            } else {
                profile.notificationEnabled = false
            }
        }

        AnalyticsService.track(.onboardingCompleted)

        do {
            try modelContext.save()
            clearDraft()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func clearDraft() {
        draftMoveDate = Date().adding(days: 1).timeIntervalSince1970
        draftHousehold = UserProfile.HouseholdType.single.rawValue
        draftHasVehicle = false
        draftHasBike = false
        draftHasPet = false
        draftPetType = ""
        draftFromPrefecture = "東京都"
        draftToPrefecture = "東京都"
        draftSameMunicipality = false
        draftNotificationEnabled = true
    }
}


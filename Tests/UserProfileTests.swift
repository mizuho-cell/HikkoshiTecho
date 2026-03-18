import XCTest
@testable import HikkoshiTecho

final class UserProfileTests: XCTestCase {
    func test_initialOnboardingState_isFalse() {
        let profile = UserProfile(
            moveDate: .now,
            householdType: .single,
            hasVehicle: false,
            hasBike: false,
            hasPet: false,
            petType: nil,
            fromPrefecture: "東京都",
            toPrefecture: "神奈川県",
            notificationEnabled: false
        )

        XCTAssertFalse(profile.onboardingCompleted)
    }

    func test_onboardingCompleted_generatesTasks() {
        let profile = UserProfile(
            moveDate: .now,
            householdType: .family,
            hasVehicle: true,
            hasBike: true,
            hasPet: true,
            petType: .dog,
            fromPrefecture: "東京都",
            toPrefecture: "千葉県",
            notificationEnabled: true
        )
        profile.onboardingCompleted = true

        let tasks = TaskGenerator.generate(for: profile)

        XCTAssertTrue(profile.onboardingCompleted)
        XCTAssertFalse(tasks.isEmpty)
    }
}


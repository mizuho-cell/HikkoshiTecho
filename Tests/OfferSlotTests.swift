import XCTest
@testable import HikkoshiTecho

final class OfferSlotTests: XCTestCase {
    func test_onlyInternetTasksHaveOfferSlot() {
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
        let tasks = TaskGenerator.generate(for: profile)

        let nonInternetWithOffer = tasks.filter { $0.category != .internet && $0.hasOfferSlot }
        XCTAssertTrue(nonInternetWithOffer.isEmpty)
    }

    func test_offerSlotHasSponsorLabel() {
        let slot = OfferProvider.loadOffers()
        XCTAssertEqual(slot?.label, "スポンサー")
    }

    func test_offerSlotHasDisclosureText() {
        let slot = OfferProvider.loadOffers()
        XCTAssertFalse(slot?.disclosureText.isEmpty ?? true)
    }

    func test_offerCountIsAtMostThree() {
        let slot = OfferProvider.loadOffers()
        XCTAssertLessThanOrEqual(slot?.offers.count ?? 0, 3)
    }
}


import XCTest
@testable import HikkoshiTecho

final class OfflineTests: XCTestCase {
    func test_offerDefinitionsAreLocallyReadable() {
        let slot = OfferProvider.loadOffers()
        XCTAssertNotNil(slot)
    }

    func test_offlineLinkHandling_requiresIntegrationTest() throws {
        throw XCTSkip("公式リンク/提携リンクのオフラインUI挙動はUIテストで検証します。")
    }
}


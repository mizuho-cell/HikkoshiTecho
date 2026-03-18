import Foundation

struct OfferProvider {
    static func loadOffers() -> OfferSlot? {
        guard let data = loadResourceData(named: "OfferDefinitions"),
              let slots = try? JSONDecoder().decode([OfferSlot].self, from: data),
              var slot = slots.first(where: { $0.taskCategory == .internet }) else {
            return fallbackSlot()
        }

        let shuffled = Array(slot.offers.shuffled().prefix(3))
        slot = OfferSlot(
            id: slot.id,
            taskCategory: slot.taskCategory,
            label: slot.label,
            offers: shuffled,
            disclosureText: slot.disclosureText
        )
        return slot
    }

    private static func loadResourceData(named fileName: String) -> Data? {
        let bundleCandidates: [Bundle] = [
            .main,
            Bundle(for: BundleToken.self)
        ]

        for bundle in bundleCandidates {
            if let url = bundle.url(forResource: fileName, withExtension: "json"),
               let data = try? Data(contentsOf: url) {
                return data
            }
        }

        let fileManager = FileManager.default
        let cwd = URL(fileURLWithPath: fileManager.currentDirectoryPath)
        let localURL = cwd.appendingPathComponent("Resources/\(fileName).json")
        return try? Data(contentsOf: localURL)
    }

    private static func fallbackSlot() -> OfferSlot {
        OfferSlot(
            id: "fallback_slot_internet",
            taskCategory: .internet,
            label: "スポンサー",
            offers: [
                AffiliateOffer(
                    id: "fallback_offer_1",
                    providerName: "光回線A",
                    summary: "標準的な光回線プラン",
                    benefit: "初期費用サポートの可能性あり",
                    ctaLabel: "外部サイトへ",
                    destinationURL: URL(string: "https://example.com/internet-a")!
                ),
                AffiliateOffer(
                    id: "fallback_offer_2",
                    providerName: "光回線B",
                    summary: "スマホセット割を確認したい方向け",
                    benefit: "月額割引の対象プランあり",
                    ctaLabel: "外部サイトへ",
                    destinationURL: URL(string: "https://example.com/internet-b")!
                ),
                AffiliateOffer(
                    id: "fallback_offer_3",
                    providerName: "光回線C",
                    summary: "高速通信を重視したい方向け",
                    benefit: "キャッシュバック対象の場合あり",
                    ctaLabel: "外部サイトへ",
                    destinationURL: URL(string: "https://example.com/internet-c")!
                )
            ],
            disclosureText: "申込により当アプリが紹介料を受け取る場合があります"
        )
    }
}

private final class BundleToken {}

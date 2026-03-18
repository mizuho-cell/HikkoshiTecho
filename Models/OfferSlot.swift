import Foundation

struct OfferSlot: Codable, Identifiable {
    let id: String
    let taskCategory: TaskCategory
    let label: String
    let offers: [AffiliateOffer]
    let disclosureText: String
}

struct AffiliateOffer: Codable, Identifiable {
    let id: String
    let providerName: String
    let summary: String
    let benefit: String
    let ctaLabel: String
    let destinationURL: URL

    var trackedURL: URL {
        guard var components = URLComponents(url: destinationURL, resolvingAgainstBaseURL: false) else {
            return destinationURL
        }

        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: "utm_source", value: "hikkoshi_app"))
        items.append(URLQueryItem(name: "utm_medium", value: "affiliate"))
        components.queryItems = items

        return components.url ?? destinationURL
    }
}


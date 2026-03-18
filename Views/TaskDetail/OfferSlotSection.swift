import SwiftUI

struct OfferSlotSection: View {
    let slot: OfferSlot
    let isOnline: Bool

    @Environment(\.openURL) private var openURL
    @State private var hasTrackedViewed = false
    @State private var showOfflineAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(slot.label)
                .font(.caption)
                .foregroundStyle(.secondary)

            if isOnline == false {
                Label("オフライン", systemImage: "wifi.slash")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(slot.offers) { offer in
                VStack(alignment: .leading, spacing: 6) {
                    Text(offer.providerName)
                        .font(.headline)
                    Text(offer.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(offer.benefit)
                        .font(.subheadline.weight(.semibold))
                    Button(offer.ctaLabel) {
                        guard isOnline else {
                            showOfflineAlert = true
                            return
                        }
                        AnalyticsService.track(.offerClicked, params: ["offer_id": offer.id])
                        openURL(offer.trackedURL)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.appSecondary)
                    .disabled(isOnline == false)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.offerSlotBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button("自分で調べる") {
                openURL(URL(string: "https://www.google.com/search?q=インターネット回線+比較")!)
            }
            .font(.subheadline)

            Text(slot.disclosureText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .onAppear {
            if hasTrackedViewed == false {
                hasTrackedViewed = true
                AnalyticsService.track(.offerViewed, params: ["slot_id": slot.id])
            }
        }
        .alert("オフラインです", isPresented: $showOfflineAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("インターネット接続が必要です。接続後に再度お試しください。")
        }
    }
}


import SafariServices
import SwiftUI

struct OfficialLinkSection: View {
    let links: [OfficialLink]
    let isOnline: Bool

    @State private var selectedURL: URL?
    @State private var showSafari = false
    @State private var alertMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if isOnline == false {
                Label("オフライン", systemImage: "wifi.slash")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(links) { link in
                Button {
                    open(link)
                } label: {
                    HStack(spacing: 8) {
                        if link.isGovernment {
                            Image(systemName: "checkmark.shield.fill")
                                .foregroundStyle(Color.governmentBadge)
                        }
                        Text(link.label)
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .disabled(isOnline == false)
                .opacity(isOnline ? 1.0 : 0.5)
            }
        }
        .sheet(isPresented: $showSafari) {
            if let selectedURL {
                SafariView(url: selectedURL)
            }
        }
        .alert("リンクを開けません", isPresented: alertBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "不明なエラー")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if $0 == false { alertMessage = nil } }
        )
    }

    private func open(_ link: OfficialLink) {
        guard isOnline else {
            alertMessage = "インターネット接続が必要です。接続後に再度お試しください。"
            return
        }

        Task {
            do {
                var request = URLRequest(url: link.url)
                request.httpMethod = "HEAD"
                request.timeoutInterval = 8
                let (_, response) = try await URLSession.shared.data(for: request)
                if let http = response as? HTTPURLResponse, (200...399).contains(http.statusCode) == false {
                    await MainActor.run {
                        alertMessage = "現在リンク先にアクセスできません。時間をおいて再度お試しください。"
                    }
                    return
                }
                await MainActor.run {
                    selectedURL = link.url
                    showSafari = true
                }
            } catch {
                await MainActor.run {
                    alertMessage = "現在リンク先にアクセスできません。時間をおいて再度お試しください。"
                }
            }
        }
    }
}

private struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}


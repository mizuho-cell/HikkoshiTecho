import Foundation
import Network

@MainActor
final class AppState: ObservableObject {
    @Published var showDisclaimer: Bool
    @Published var isOnline: Bool = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "hikkoshi.network.monitor")
    private let disclaimerSeenKey = "hasSeenDisclaimer"

    init() {
        let seen = UserDefaults.standard.bool(forKey: disclaimerSeenKey)
        showDisclaimer = seen == false
        startNetworkMonitoring()
    }

    func markDisclaimerSeen() {
        UserDefaults.standard.set(true, forKey: disclaimerSeenKey)
        showDisclaimer = false
    }

    func reopenDisclaimer() {
        showDisclaimer = true
    }

    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isOnline = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}


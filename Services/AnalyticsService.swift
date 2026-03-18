import Foundation
import os

struct AnalyticsService {
    private static let logger = Logger(subsystem: "HikkoshiTecho", category: "analytics")

    enum Event: String {
        case onboardingCompleted = "onboarding_completed"
        case taskCompleted = "task_completed"
        case taskSkipped = "task_skipped"
        case offerViewed = "offer_viewed"
        case offerClicked = "offer_clicked"
        case moveDateChanged = "move_date_changed"
    }

    static func track(_ event: Event, params: [String: String] = [:]) {
        let payload = params
            .map { "\($0.key)=\($0.value)" }
            .sorted()
            .joined(separator: ",")
        logger.log("event=\(event.rawValue, privacy: .public) params=\(payload, privacy: .public)")
    }
}


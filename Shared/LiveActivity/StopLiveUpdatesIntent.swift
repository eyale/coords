import ActivityKit
import AppIntents

@MainActor
enum LiveUpdatesStopRelay {
    static var onStopRequested: (@MainActor () -> Void)?
}

struct StopLiveUpdatesIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop live updates"
    static let isDiscoverable = false

    @MainActor
    func perform() async throws -> some IntentResult {
        LiveUpdatesStopRelay.onStopRequested?()
        for activity in Activity<LiveCoordinateAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }
}

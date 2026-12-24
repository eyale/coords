import ActivityKit
import CoordsDomain
import CoordsPresentation
import Foundation

@MainActor
final class LiveActivityPresenter: LiveCoordinatePresenting {
    private typealias CoordinateActivity = Activity<LiveCoordinateAttributes>

    private var endsAt: Date?
    private var pendingWork: Task<Void, Never>?

    init() {
        endAllActivities()
    }

    func begin(with coordinate: Coordinate, endsAt: Date) {
        self.endsAt = endsAt
        enqueue { [self] in
            guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            _ = try? CoordinateActivity.request(
                attributes: LiveCoordinateAttributes(endsAt: endsAt),
                content: content(for: coordinate)
            )
        }
    }

    func update(_ coordinate: Coordinate) {
        let content = content(for: coordinate)
        enqueue {
            for activity in CoordinateActivity.activities {
                await activity.update(content)
            }
        }
    }

    func end() {
        endAllActivities()
    }

    private func endAllActivities() {
        enqueue {
            for activity in CoordinateActivity.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    private func content(for coordinate: Coordinate) -> ActivityContent<LiveCoordinateAttributes.ContentState> {
        ActivityContent(state: LiveCoordinateAttributes.ContentState(coordinate: coordinate), staleDate: endsAt)
    }

    private func enqueue(_ work: @escaping @MainActor () async -> Void) {
        let previousWork = pendingWork
        pendingWork = Task {
            await previousWork?.value
            await work()
        }
    }
}

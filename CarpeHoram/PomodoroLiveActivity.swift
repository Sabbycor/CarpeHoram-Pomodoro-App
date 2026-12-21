import ActivityKit
import Foundation

struct PomodoroTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var remainingSeconds: Int
        var isPaused: Bool
    }

    var title: String
}

@MainActor
enum PomodoroLiveActivityController {
    private static var activity: Activity<PomodoroTimerAttributes>? {
        Activity<PomodoroTimerAttributes>.activities.first
    }

    static func startOrUpdate(remainingSeconds: Int, isPaused: Bool) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        let state = PomodoroTimerAttributes.ContentState(
            endDate: endDate,
            remainingSeconds: remainingSeconds,
            isPaused: isPaused
        )

        if let activity {
            await activity.update(ActivityContent(state: state, staleDate: endDate))
            return
        }

        do {
            _ = try Activity.request(
                attributes: PomodoroTimerAttributes(title: "Focus"),
                content: ActivityContent(state: state, staleDate: endDate),
                pushType: nil
            )
        } catch {
            // Live Activities can be unavailable or disabled by the user.
        }
    }

    static func end() async {
        for activity in Activity<PomodoroTimerAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}

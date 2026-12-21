import ActivityKit
import SwiftUI
import WidgetKit

struct PomodoroTimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var endDate: Date
        var remainingSeconds: Int
        var isPaused: Bool
    }

    var title: String
}

struct CarpeHoramLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroTimerAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "hourglass")
                    .font(.title2)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.title)
                        .font(.headline)
                    Text(context.state.isPaused ? "Paused" : "Time remaining")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if context.state.isPaused {
                    Text(timerText(context.state.remainingSeconds))
                        .font(.system(.title2, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                } else {
                    Text(timerInterval: Date.now...context.state.endDate, countsDown: true)
                        .font(.system(.title2, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding()
            .activityBackgroundTint(Color(.systemBackground))
            .activitySystemActionForegroundColor(.primary)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "hourglass")
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    timerView(state: context.state)
                        .font(.headline)
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.isPaused ? "Focus paused" : "Focus session")
                        .font(.caption)
                }
            } compactLeading: {
                Image(systemName: "hourglass")
            } compactTrailing: {
                timerView(state: context.state)
                    .font(.caption2)
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "hourglass")
            }
        }
    }

    @ViewBuilder
    private func timerView(state: PomodoroTimerAttributes.ContentState) -> some View {
        if state.isPaused {
            Text(timerText(state.remainingSeconds))
        } else {
            Text(timerInterval: Date.now...state.endDate, countsDown: true)
        }
    }

    private func timerText(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

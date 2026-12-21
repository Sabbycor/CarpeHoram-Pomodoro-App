import SwiftUI
import SwiftData
import Charts

private enum StatsPeriod: String, CaseIterable, Identifiable {
    case day = "Day"
    case week = "Week"
    case month = "Month"
    case year = "Year"
    case total = "Total"

    var id: String { rawValue }
}

private struct SessionCount: Identifiable {
    let name: String
    let count: Int

    var id: String { name }
}

private struct SessionBucket: Identifiable {
    let date: Date
    let type: String
    let count: Int

    var id: String { "\(date.timeIntervalSince1970)-\(type)" }
}

private struct StatsTrendPoint: Identifiable {
    let date: Date
    let minutes: Int

    var id: Date { date }
}

struct StatsView: View {
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    @State private var selectedPeriod: StatsPeriod = .month

    private var filteredSessions: [FocusSession] {
        guard let interval = dateInterval(for: selectedPeriod) else {
            return sessions
        }
        return sessions.filter { interval.contains($0.date) }
    }

    private var sessionCounts: [SessionCount] {
        [
            SessionCount(name: "Focus", count: filteredSessions.filter { $0.type == "focus" }.count),
            SessionCount(name: "Rest", count: filteredSessions.filter { $0.type == "rest" }.count)
        ]
    }

    private var bucketedSessions: [SessionBucket] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredSessions) { session in
            if selectedPeriod == .day {
                calendar.dateInterval(of: .hour, for: session.date)?.start ?? session.date
            } else {
                calendar.startOfDay(for: session.date)
            }
        }

        return grouped.flatMap { date, sessions in
            ["focus", "rest"].compactMap { type in
                let count = sessions.filter { $0.type == type }.count
                return count > 0 ? SessionBucket(date: date, type: type, count: count) : nil
            }
        }
        .sorted { $0.date < $1.date }
    }

    private var trendPoints: [StatsTrendPoint] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredSessions.filter { $0.type == "focus" }) { session in
            if selectedPeriod == .day {
                calendar.dateInterval(of: .hour, for: session.date)?.start ?? session.date
            } else {
                calendar.startOfDay(for: session.date)
            }
        }

        return grouped.map { date, sessions in
            StatsTrendPoint(
                date: date,
                minutes: sessions.reduce(0) { $0 + $1.durationMinutes }
            )
        }
        .sorted { $0.date < $1.date }
    }

    var body: some View {
        ZStack {
            Color.lightVellum.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    Text("Stats")
                        .font(.custom("Palatino", size: 42))
                        .bold()
                        .foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    StatsPeriodSelector(selection: $selectedPeriod)

                    SessionDonutCard(
                        counts: sessionCounts,
                        totalMinutes: filteredSessions.reduce(0) { $0 + $1.durationMinutes }
                    )
                    SessionBarCard(buckets: bucketedSessions, period: selectedPeriod)
                    SessionTrendCard(points: trendPoints, period: selectedPeriod)
                }
                .padding()
            }
        }
    }

    private func dateInterval(for period: StatsPeriod) -> DateInterval? {
        let calendar = Calendar.current
        let now = Date()

        switch period {
        case .day:
            return calendar.dateInterval(of: .day, for: now)
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now)
        case .month:
            return calendar.dateInterval(of: .month, for: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now)
        case .total:
            return nil
        }
    }
}

private struct StatsPeriodSelector: View {
    @Binding var selection: StatsPeriod

    var body: some View {
        HStack(spacing: 0) {
            ForEach(StatsPeriod.allCases) { period in
                Button {
                    selection = period
                } label: {
                    Text(period.rawValue)
                        .font(.system(size: 16, weight: selection == period ? .semibold : .medium))
                        .foregroundStyle(selection == period ? Color.ink : Color.ink.opacity(0.55))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background {
                            if selection == period {
                                Capsule()
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.08), radius: 3, y: 1)
                                    .padding(3)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("stats.period.\(period.rawValue.lowercased())")
            }
        }
        .padding(3)
        .background(Color.ink.opacity(0.06), in: Capsule())
        .accessibilityLabel("Statistics period")
    }
}

private struct SessionDonutCard: View {
    let counts: [SessionCount]
    let totalMinutes: Int

    private var totalTimeLabel: String {
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours)h\(String(format: "%02d", minutes))m"
        }
        return "\(minutes)m"
    }

    var body: some View {
        StatsChartCard(title: "Sessions") {
            Chart(counts) { item in
                SectorMark(
                    angle: .value("Sessions", item.count),
                    innerRadius: .ratio(0.66),
                    angularInset: 3
                )
                .foregroundStyle(by: .value("Type", item.name))
                .cornerRadius(5)
            }
            .chartForegroundStyleScale([
                "Focus": Color.cinnabar,
                "Rest": Color.verdigris
            ])
            .chartLegend(position: .bottom, alignment: .center)
            .overlay {
                VStack(spacing: 2) {
                    Text(totalTimeLabel)
                        .font(.title2.bold())
                        .minimumScaleFactor(0.75)
                        .lineLimit(1)
                    Text("Total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .accessibilityHidden(true)
            }
            .frame(height: 190)
            .accessibilityLabel("Donut chart showing focus and rest session counts")
            .accessibilityIdentifier("stats.chart.donut")
        }
    }
}

private struct SessionBarCard: View {
    let buckets: [SessionBucket]
    let period: StatsPeriod

    var body: some View {
        StatsChartCard(title: "Sessions over time") {
            Chart(buckets) { item in
                BarMark(
                    x: .value("Date", item.date, unit: period == .day ? .hour : .day),
                    y: .value("Sessions", item.count)
                )
                .foregroundStyle(by: .value("Type", item.type == "focus" ? "Focus" : "Rest"))
                .position(by: .value("Type", item.type))
            }
            .chartForegroundStyleScale([
                "Focus": Color.cinnabar,
                "Rest": Color.verdigris
            ])
            .chartLegend(position: .bottom, alignment: .center)
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine()
                    AxisValueLabel(format: period == .day ? .dateTime.hour() : .dateTime.month(.abbreviated).day())
                }
            }
            .frame(height: 210)
            .accessibilityLabel("Bar chart showing focus and rest sessions over time")
            .accessibilityIdentifier("stats.chart.bar")
        }
    }
}

private struct SessionTrendCard: View {
    let points: [StatsTrendPoint]
    let period: StatsPeriod

    var body: some View {
        StatsChartCard(title: "Focus time") {
            Chart(points) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Minutes", point.minutes)
                )
                .foregroundStyle(Color.cinnabar)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Minutes", point.minutes)
                )
                .foregroundStyle(Color.cinnabar)
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine()
                    AxisValueLabel(format: period == .day ? .dateTime.hour() : .dateTime.month(.abbreviated).day())
                }
            }
            .frame(height: 210)
            .accessibilityLabel("Line chart showing focus minutes over time")
            .accessibilityIdentifier("stats.chart.line")
        }
    }
}

private struct StatsChartCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.custom("Palatino", size: 23))
                .bold()
                .foregroundStyle(Color.ink)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    StatsView()
        .modelContainer(for: FocusSession.self, inMemory: true)
}

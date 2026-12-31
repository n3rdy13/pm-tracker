import SwiftUI

/// Small widget: Home Screen, StandBy and CarPlay. nil = the app hasn't shared anything yet.
struct NextStopView: View {
    let content: WidgetContent?

    var body: some View {
        Group {
            switch content {
            case .stop(let stop, let status):
                card(title: stop.name, word: status.rawValue, color: status.color,
                     label: "Last PM", value: stop.last.map { Day.pretty($0) } ?? "None logged")
            case .routeDone(let stops):
                card(title: "Route finished", word: "DONE", color: WidgetStatus.done.color,
                     label: "Stops", value: "All \(stops)")
            case .noRoute:
                message("No route", "Build one in PM Tracker or with Siri")
            case nil:
                message("PM Tracker", "Open the app once to load your next stop")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func card(title: String, word: String, color: Color, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 2)
            Text(word)
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .layoutPriority(1)
            Spacer(minLength: 2)
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
        }
    }

    private func message(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 26, weight: .heavy, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
            Text(detail).font(.system(size: 16, weight: .medium)).foregroundStyle(.secondary)
        }
    }
}

extension WidgetStatus {
    /// Same colors the app uses for its statuses.
    var color: Color {
        switch self {
        case .overdue: return PMStatus.overdue.color
        case .due: return PMStatus.soon.color
        case .done: return PMStatus.current.color
        }
    }
}

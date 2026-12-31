import Foundation

/// The only data the widget gets: a small copy of the next stop on the route.
/// The saved PM data stays in the app's own file.
struct WidgetSnapshot: Codable, Equatable {
    struct Stop: Codable, Equatable {
        var name: String
        var last: String?     // local YYYY-MM-DD, nil = no visit logged
        var due: String?
    }

    var stopCount: Int
    var next: Stop?           // nil with stopCount > 0 = every stop is done
    var soonDays: Int

    init(stopCount: Int, next: Stop?, soonDays: Int) {
        self.stopCount = stopCount
        self.next = next
        self.soonDays = soonDays
    }

    init(state: AppState, today: String) {
        let stops = state.route.stops.compactMap { state.retailers[$0] }
        let since = routeStartDay(state.route, today: today)
        let first = stops.first { !visited($0, since: since) }
        self.init(stopCount: stops.count,
                  next: first.map { r in
                      Stop(name: r.name.isEmpty ? "Retailer \(r.id)" : r.name, last: r.lastVisit,
                           due: r.lastVisit.map { Day.addMonths($0, cycleMonths) })
                  },
                  soonDays: state.settings.soonDays)
    }

    func content(on today: String) -> WidgetContent {
        guard stopCount > 0 else { return .noRoute }
        guard let next else { return .routeDone(stops: stopCount) }
        guard let due = next.due else { return .stop(next, .due) }
        let days = Day.between(today, due)
        return .stop(next, days < 0 ? .overdue : (days <= soonDays ? .due : .done))
    }

    /// Midnights when the word on the widget changes by itself (done -> due -> overdue).
    func changes(after now: Date) -> [Date] {
        guard let due = next?.due else { return [] }
        return [Day.addDays(due, -soonDays), Day.addDays(due, 1)]
            .compactMap { Day.date($0).map { Day.calendar.startOfDay(for: $0) } }
            .filter { $0 > now }
            .sorted()
    }
}

enum WidgetStatus: String {
    case due = "DUE", overdue = "OVERDUE", done = "DONE"
}

enum WidgetContent: Equatable {
    case noRoute
    case routeDone(stops: Int)
    case stop(WidgetSnapshot.Stop, WidgetStatus)
}

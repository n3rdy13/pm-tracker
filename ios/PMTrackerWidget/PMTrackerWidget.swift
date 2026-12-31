import SwiftUI
import WidgetKit

@main
struct PMTrackerWidgets: WidgetBundle {
    var body: some Widget { NextStopWidget() }
}

struct NextStopEntry: TimelineEntry {
    let date: Date
    let content: WidgetContent?
}

struct NextStopProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextStopEntry {
        NextStopEntry(date: Date(), content: .stop(.init(name: "Main Street Market", last: "2026-06-03", due: "2026-12-03"), .due))
    }

    func getSnapshot(in context: Context, completion: @escaping (NextStopEntry) -> Void) {
        if let snapshot = SharedGroup.snapshot {
            completion(NextStopEntry(date: Date(), content: snapshot.content(on: Day.today)))
        } else {
            completion(context.isPreview ? placeholder(in: context) : NextStopEntry(date: Date(), content: nil))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NextStopEntry>) -> Void) {
        let now = Date()
        let snapshot = SharedGroup.snapshot
        // The app reloads this on every change. The later entries flip due/overdue without it.
        let dates = [now] + (snapshot?.changes(after: now) ?? [])
        completion(Timeline(entries: dates.map { NextStopEntry(date: $0, content: snapshot?.content(on: Day.string($0))) },
                            policy: .never))
    }
}

struct NextStopWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "pm.nextStop", provider: NextStopProvider()) { entry in
            NextStopView(content: entry.content)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Next PM Stop")
        .description("Your next retailer, its last PM date, and whether it's due, overdue or done.")
        .supportedFamilies([.systemSmall])
    }
}

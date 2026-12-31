import SwiftUI
import XCTest
@testable import PMTracker

@MainActor
final class WidgetTests: XCTestCase {
    private var file: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("pm-tracker-state.json")
    }

    private let saved = """
    {"schema":1,"retailers":{
     "1":{"id":"1","name":"FIRST","address":"1 A ST","city":"OZARK","state":"MO","tab":"600","visits":[],"notes":"gate 1","lat":37.0,"lng":-93.2,"geo":"exact","archived":false},
     "2":{"id":"2","name":"SECOND","address":"2 B ST","city":"NIXA","state":"MO","tab":"600","visits":[{"id":"x","date":"2026-01-05","note":"old"}],"notes":"","lat":37.1,"lng":-93.3,"geo":"manual","archived":false}},
     "route":{"stops":["1","2"],"end":"last","builtAt":"2026-12-30T15:00:00Z","start":{"lat":37.2,"lng":-93.3}},
     "settings":{"soonDays":30,"autoLocate":false,"leadDays":14,"mapsMode":"app","nearRadius":25,"routeStops":2},
     "meta":{"createdAt":"2026-11-22T00:00:00Z","changesSinceBackup":3}}
    """

    func testSavedDataIsKeptAndWidgetFollowsRoute() throws {
        let raw = Data(saved.utf8)
        try raw.write(to: file)
        let store = Store()
        store.updateWidget()
        XCTAssertEqual(try Data(contentsOf: file), raw, "opening the app and updating the widget must not touch the saved file")
        XCTAssertTrue(SharedGroup.isAvailable, "App Group in simulator")
        XCTAssertEqual(SharedGroup.snapshot?.next?.name, "FIRST")

        store.markDone("1")
        XCTAssertEqual(SharedGroup.snapshot?.next?.name, "SECOND")
        XCTAssertEqual(SharedGroup.snapshot?.next?.last, "2026-01-05")

        let again = Store()
        XCTAssertEqual(again.retailer("1")?.notes, "gate 1")
        XCTAssertEqual(again.retailer("1")?.visits.count, 1)
        XCTAssertEqual(again.retailer("2")?.visits.first?.note, "old")
        XCTAssertEqual(again.retailer("2")?.geoKind, .manual)

        // Re-optimizing or changing the finish must not bring finished stops back.
        store.optimizeRoute(start: Coord(lat: 37.2, lng: -93.3))
        XCTAssertEqual(store.state.route.builtAt, "2026-12-30T15:00:00Z")

        store.markDone("2")
        XCTAssertEqual(SharedGroup.snapshot?.content(on: store.today), .routeDone(stops: 2))
        XCTAssertNil(store.routeURL())

        // A route made by hand starts fresh.
        store.clearRoute()
        XCTAssertEqual(SharedGroup.snapshot?.content(on: store.today), .noRoute)
        store.toggleRoute("2")
        XCTAssertNotEqual(store.state.route.builtAt, "2026-12-30T15:00:00Z")

        for key in (SharedGroup.defaults?.dictionaryRepresentation().keys.filter { $0.contains("nextStop") } ?? []) {
            XCTAssertTrue(key.hasPrefix("pm."))
        }
    }

    private func shot(_ name: String, dark: Bool = true, _ content: WidgetContent?) throws {
        let side: CGFloat = 158
        let view = NextStopView(content: content)
            .padding(16)
            .frame(width: side, height: side)
            .background(dark ? Color.black : Color.white)
            .environment(\.colorScheme, dark ? .dark : .light)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: side, height: side)
        window.windowLevel = .alert
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        let host = UIHostingController(rootView: view)
        host.safeAreaRegions = []
        window.rootViewController = host
        window.isHidden = false
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        let image = UIGraphicsImageRenderer(size: window.bounds.size).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        try image.pngData()?.write(to: URL(fileURLWithPath: "/tmp/pm-shots/\(name).png"))
    }

    func testPictures() throws {
        typealias Stop = WidgetSnapshot.Stop
        try shot("1-overdue", .stop(Stop(name: "MAIN STREET MARKET #1234", last: "2026-05-21", due: "2026-11-21"), .overdue))
        try shot("2-due", .stop(Stop(name: "CORNER STOP 235", last: nil, due: nil), .due))
        try shot("3-done", .stop(Stop(name: "NORTHSIDE CONVENIENCE AND FUEL CENTER 4417", last: "2026-09-28", due: "2027-03-28"), .done))
        try shot("4-finished", .routeDone(stops: 5))
        try shot("5-noroute", .noRoute)
        try shot("6-light", dark: false, .stop(Stop(name: "MAIN STREET MARKET #1234", last: "2026-07-03", due: "2027-01-03"), .due))
        try shot("7-empty", nil)
    }
}

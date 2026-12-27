import ActivityKit
import Foundation
import TorqueCore

/// Hält die Anzeige des nächsten Termins aktuell. Fehlt die Erweiterung in der Installation, passiert einfach nichts.
@MainActor enum Island {
    static var enabled: Bool {
        get { UserDefaults.standard.object(forKey: "island") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "island") }
    }
    static func update(events: [DayEvent]) async {
        let now = Date()
        // iOS zeigt eine Aktivität höchstens acht Stunden, deshalb nur Termine der nächsten sechs
        let next = enabled ? events.first { !$0.isAllDay && $0.end > now && $0.start.timeIntervalSince(now) < 6 * 3600 } : nil
        guard let e = next else {
            for a in Activity<NextEvent>.activities { await a.end(nil, dismissalPolicy: .immediate) }
            return
        }
        let after = events.first { !$0.isAllDay && $0.start >= e.end && $0.id != e.id && Calendar.current.isDate($0.start, inSameDayAs: e.start) }
        let look = SlimeWardrobe.shared.look
        let state = NextEvent.ContentState(title: e.title, place: e.location, start: e.start, end: e.end, picture: PictureBook.match(e.title),
                                           after: after.map { "\($0.start.formatted(.dateTime.locale(Locale(identifier: "de_DE")).hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))) \($0.title)" },
                                           color: look.color, gear: look.gear.rawValue)
        // Am staleDate zeichnet iOS neu: Zum Beginn springt der Countdown so von „in“ auf „noch“, auch ohne die App.
        let content = ActivityContent(state: state, staleDate: e.start > now ? e.start : e.end)
        if let a = Activity<NextEvent>.activities.first { if a.content.state != content.state { await a.update(content) }; return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        _ = try? Activity.request(attributes: NextEvent(), content: content)
    }
}

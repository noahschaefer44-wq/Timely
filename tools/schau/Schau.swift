import SwiftUI
import TorqueCore

@main struct Schau: App { var body: some Scene { WindowGroup { Board() } } }

struct Board: View {
    private let island = UserDefaults.standard.bool(forKey: "island"), dark = UserDefaults.standard.bool(forKey: "dark")
    private func event(_ t: String, _ from: Double, _ to: Double, _ place: String = "", after: String? = nil, color: SlimeTint = .blue, gear: SlimeGear = .none) -> NextEvent.ContentState {
        .init(title: t, place: place, start: .now.addingTimeInterval(from * 60), end: .now.addingTimeInterval(to * 60), picture: PictureBook.match(t), after: after, color: color.color, gear: gear.rawValue)
    }
    private func run(_ target: Int?) -> PulseActivity { .init(sport: "Laufen", start: .now.addingTimeInterval(-1460), target: target, color: SlimeTint.blue.color, gear: SlimeGear.headphones.rawValue) }
    var body: some View {
        VStack(spacing: 14) {
            if island { islands } else {
                card { EventLockFace(state: event("Zahnarzt", 85, 130, "Königsplatz 4", after: "19:00 Abendessen")) }
                card { EventLockFace(state: event("Berufsschule", -200, 45)) }
                card { EventLockFace(state: event("Rückruf wegen der Nebenkostenabrechnung", 312, 340, "Stadtberger Straße", color: .mint, gear: .glasses)) }
                card { PulseLockFace(training: run(3), state: .init(bpm: 148, zone: 3, zoneName: "Zügig", share: 0.76)) }
                card { PulseLockFace(training: run(2), state: .init(bpm: 182, zone: 5, zoneName: "Maximum", share: 0.94)) }
            }
            Spacer(minLength: 0)
        }.padding(.horizontal, 14).padding(.top, 8).frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(ink: dark ? 0x26324A : 0x9FB3CE)).environment(\.colorScheme, dark ? .dark : .light)
    }
    private func card(@ViewBuilder _ c: () -> some View) -> some View { c().background(Tone.ground).clipShape(.rect(cornerRadius: 24)) }
    @ViewBuilder private var islands: some View {
        let ahead = event("Zahnarzt", 85, 130, "Königsplatz 4"), now = event("Berufsschule", -200, 45), pulse = PulseActivity.ContentState(bpm: 148, zone: 3, zoneName: "Zügig", share: 0.76)
        pill { EventSlime(state: ahead, small: true).frame(width: 24, height: 24) } right: { EventCountdown(state: ahead).font(.ui(14)).foregroundStyle(IslandTone.accent).minimumScaleFactor(0.8).lineLimit(1).frame(maxWidth: 56) }
        pill { SlimeStill(mood: .happy, look: run(3).look).frame(width: 24, height: 24) } right: { Text("148").font(.ui(16)).foregroundStyle(IslandTone.accent) }
        ForEach([ahead, now], id: \.self) { e in
            big { HStack { EventSlime(state: e).frame(width: 60, height: 60); Spacer(); EventCountdown(state: e).font(.wide(28, .title)).foregroundStyle(IslandTone.paper).multilineTextAlignment(.trailing) }.padding(.horizontal, 8); EventIslandBottom(state: e) }
        }
        big {
            HStack(spacing: 8) { SlimeStill(mood: .happy, look: run(3).look).frame(width: 44, height: 44); Text("148").font(.wide(32, .title)).foregroundStyle(IslandTone.paper); Spacer(); TrainingClock(start: run(3).start).font(.wide(20, .title3)).foregroundStyle(IslandTone.paper) }.padding(.horizontal, 8)
            PulseIslandBottom(training: run(3), state: pulse)
        }
    }
    private func pill(@ViewBuilder _ l: () -> some View, @ViewBuilder right: () -> some View) -> some View { HStack { l(); Spacer(); right() }.padding(.horizontal, 8).frame(width: 250, height: 37).background(.black, in: .capsule) }
    private func big(@ViewBuilder _ c: () -> some View) -> some View { VStack(spacing: 6) { c() }.padding(14).background(.black, in: .rect(cornerRadius: 44)) }
}

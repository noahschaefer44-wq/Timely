import SwiftUI
import TorqueCore

// Die Gesichter der Live-Aktivitäten. Ohne WidgetKit, damit tools/schau sie zum Ansehen zeichnen kann.

/// Die Insel ist immer schwarz, dort gelten feste Farben. Der Sperrbildschirm folgt Hell und Dunkel.
enum IslandTone {
    static let paper = Color(ink: 0xF2F2F4), quiet = Color(ink: 0xA2A2A9), faint = Color(ink: 0x3A3A3E), accent = Color(ink: 0x8AAEFF)
}
private struct Shade { var paper: Color, quiet: Color, faint: Color, accent: Color
    static let lock = Shade(paper: Tone.paper, quiet: Tone.quiet, faint: Tone.faint, accent: Tone.pair(0x2B5FD0, 0x8AAEFF))
    static let island = Shade(paper: IslandTone.paper, quiet: IslandTone.quiet, faint: IslandTone.faint, accent: IslandTone.accent)
}
func slimeLook(_ color: UInt32?, _ gear: String?) -> SlimeLook { SlimeLook(color: color ?? SlimeTint.blue.color, gear: SlimeGear(rawValue: gear ?? "") ?? .none) }

// MARK: Nächster Termin

extension NextEvent.ContentState {
    enum Phase { case ahead, running, over }
    /// Zum Beginn zeichnet iOS neu und meldet `stale`, manchmal einen Moment zu früh.
    func phase(_ now: Date = .now, stale: Bool) -> Phase {
        if now >= end { return .over }
        return now >= start || (stale && start.timeIntervalSince(now) < 5) ? .running : .ahead
    }
    var look: SlimeLook { slimeLook(color, gear) }
    var hours: String { "\(start.clock) bis \(end.clock)" }
}

/// Zählt bis zum Beginn, danach bis zum Ende. Läuft ohne die App weiter.
struct EventCountdown: View {
    var state: NextEvent.ContentState, stale = false
    var body: some View {
        let now = Date.now
        switch state.phase(now, stale: stale) {
        case .over: Text("Vorbei")
        case .running: Text(timerInterval: min(now, state.end)...state.end, countsDown: true).monospacedDigit()
        case .ahead: Text(timerInterval: min(now, state.start)...state.start, countsDown: true).monospacedDigit()
        }
    }
}
/// Linie, die von selbst voll wird
private struct EventLine: View {
    var state: NextEvent.ContentState, tint: Color
    var body: some View {
        ProgressView(timerInterval: state.start...max(state.end, state.start.addingTimeInterval(1)), countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
            .progressViewStyle(.linear).tint(tint).accessibilityHidden(true)
    }
}
struct EventSlime: View {
    var state: NextEvent.ContentState, stale = false
    /// In klein wäre das Bild in seinem Bauch nur ein Fleck.
    var small = false
    var body: some View {
        SlimeStill(mood: state.phase(stale: stale) == .running ? .happy : .calm, look: state.look, inside: small ? nil : state.picture.flatMap { PictureBook.code($0) })
    }
}

struct EventLockFace: View {
    var state: NextEvent.ContentState, stale = false
    var body: some View {
        let phase = state.phase(stale: stale), s = Shade.lock
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(state.title).font(.wide(19, .headline)).lineLimit(1).minimumScaleFactor(0.8).privacySensitive()
                Text([state.hours, state.place].filter { !$0.isEmpty }.joined(separator: ", ")).font(.ui(14)).foregroundStyle(s.quiet).lineLimit(1).privacySensitive()
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if phase != .over { Text(phase == .running ? "noch" : "in").font(.ui(16)).foregroundStyle(s.quiet) }
                    EventCountdown(state: state, stale: stale).font(.wide(36, .largeTitle)).lineLimit(1).minimumScaleFactor(0.7)
                }.padding(.top, 8)
                if phase == .running { EventLine(state: state, tint: s.accent).padding(.top, 8) }
                else if let after = state.after { Text("Danach \(after)").font(.ui(14)).foregroundStyle(s.quiet).lineLimit(1).padding(.top, 4).privacySensitive() }
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 16)
            // Er sitzt auf dem unteren Rand, wie in den Widgets
            EventSlime(state: state, stale: stale).frame(width: 104, height: 104)
        }
        .padding(.leading, 20).padding(.trailing, 16).foregroundStyle(s.paper)
        .accessibilityElement(children: .combine)
    }
}
struct EventIslandBottom: View {
    var state: NextEvent.ContentState, stale = false
    var body: some View {
        let s = Shade.island
        VStack(alignment: .leading, spacing: 0) {
            Text(state.title).font(.wide(18, .headline)).foregroundStyle(s.paper).lineLimit(1).privacySensitive()
            Text([state.hours, state.place].filter { !$0.isEmpty }.joined(separator: ", ")).font(.ui(14)).foregroundStyle(s.quiet).lineLimit(1).privacySensitive()
            if state.phase(stale: stale) == .running { EventLine(state: state, tint: s.accent).padding(.top, 8) }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8)
    }
}

// MARK: Training

struct TrainingClock: View {
    var start: Date
    var body: some View { Text(timerInterval: start...start.addingTimeInterval(28_800), countsDown: false).monospacedDigit().multilineTextAlignment(.trailing) }
}
func pulseText(_ bpm: Int) -> String { bpm > 0 ? "\(bpm)" : "–" }

/// Fünf Stufen. Die aktuelle ist voll, ein Strich darunter zeigt das Ziel.
struct PulseSteps: View {
    var zone: Int, target: Int?, accent: Color, faint: Color, height: CGFloat = 10
    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(1..<6, id: \.self) { i in
                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: height * 0.4).fill(i == zone ? accent : i < zone ? accent.opacity(0.4) : faint).frame(height: height)
                    if target != nil { Capsule().fill(i == target ? accent : .clear).frame(width: 16, height: 3) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Zone \(zone) von 5" + (target.flatMap { PulseZone(rawValue: $0) }.map { ", Ziel \($0.name)" } ?? ""))
    }
}
extension PulseActivity {
    var look: SlimeLook { slimeLook(color, gear) }
    func mood(_ s: ContentState) -> SlimeMood { s.bpm == 0 ? .calm : s.zone == target ? .happy : s.zone == 5 ? .sulky : .calm }
    func note(_ s: ContentState) -> String {
        guard s.bpm > 0 else { return "Kein Puls" }
        guard let target, target != s.zone, let goal = PulseZone(rawValue: target) else { return s.zoneName }
        return "\(s.zoneName), Ziel \(goal.name)"
    }
}
struct PulseLockFace: View {
    var training: PulseActivity, state: PulseActivity.ContentState, stale = false
    var body: some View {
        // Bleibt der Puls länger aus, soll keine alte Zahl als aktuell dastehen
        let s = Shade.lock, now = stale ? PulseActivity.ContentState(bpm: 0, zone: 0, zoneName: "", share: 0) : state
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 12) {
                SlimeStill(mood: training.mood(now), look: training.look).frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(pulseText(now.bpm)).font(.wide(40, .largeTitle)).monospacedDigit().contentTransition(.numericText())
                        Text("Puls").font(.ui(14)).foregroundStyle(s.quiet)
                    }
                    Text(training.note(now)).font(.ui(14)).foregroundStyle(s.quiet).lineLimit(1).minimumScaleFactor(0.85)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 0) {
                    TrainingClock(start: training.start).font(.wide(20, .title3))
                    Text(training.sport).font(.ui(14)).foregroundStyle(s.quiet).lineLimit(1)
                }.frame(maxWidth: 92, alignment: .trailing)
            }
            PulseSteps(zone: now.zone, target: training.target, accent: s.accent, faint: s.faint)
        }
        .padding(.horizontal, 20).padding(.vertical, 16).foregroundStyle(s.paper)
    }
}
struct PulseIslandBottom: View {
    var training: PulseActivity, state: PulseActivity.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text(training.note(state)).foregroundStyle(IslandTone.paper); Spacer(); Text(training.sport).foregroundStyle(IslandTone.quiet) }.font(.ui(14)).lineLimit(1)
            PulseSteps(zone: state.zone, target: training.target, accent: IslandTone.accent, faint: IslandTone.faint)
        }.padding(.horizontal, 8)
    }
}

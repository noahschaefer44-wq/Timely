import SwiftUI
import TorqueCore

/// Live-Gespräch. Der Kern füllt die Bühne und bewegt sich mit der echten Stimme.
struct TalkScreen: View {
    @Environment(Conductor.self) private var c
    @State private var held = false
    private var line: String {
        switch c.talk.phase {
        case .listening: c.listener.transcript.isEmpty ? "Ich höre zu" : c.listener.transcript
        case .thinking: c.step ?? "Moment"
        case .speaking: Blocks.visible(c.live.isEmpty ? c.chat.messages.last?.text ?? "" : c.live)
        case .idle: c.talk.problem ?? "Halt die Taste und red. Oder tipp Slimely an."
        }
    }
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(c.brain.lastModelName.isEmpty ? c.brain.activeModelName : c.brain.lastModelName).font(.small).foregroundStyle(Ink.secondary)
                Spacer()
                PaceMenu()
                Button { c.back() } label: { Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Ink.primary).frame(width: 46, height: 46).glassEffect(.regular.interactive(), in: .circle) }.accessibilityLabel("Gespräch beenden")
            }.padding(.horizontal, 24).padding(.top, 10)
            SlimeSlot().frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle()).onTapGesture { c.talk.tap() }
                .accessibilityLabel("Unterbrechen oder weiterreden").accessibilityAddTraits(.isButton)
            ScrollView {
                Text(line).font(.wide(24, .medium)).lineSpacing(7).multilineTextAlignment(.center).foregroundStyle(c.talk.phase == .listening && c.listener.transcript.isEmpty ? Ink.secondary : Ink.primary)
                    .frame(maxWidth: .infinity).padding(.horizontal, 32).padding(.bottom, 22).contentTransition(.opacity).animation(.quick, value: line)
            }.scrollIndicators(.hidden).defaultScrollAnchor(.bottom).frame(height: 190)
            Text(held ? "Loslassen zum Senden" : "Halten zum Sprechen").font(.ui(17, .semibold)).foregroundStyle(Ink.onLight)
                .frame(maxWidth: .infinity, minHeight: 64).background(held ? c.accent : Ink.primary, in: Capsule()).scaleEffect(held ? 0.97 : 1)
                .contentShape(Capsule())
                .gesture(DragGesture(minimumDistance: 0).onChanged { _ in if !held { held = true; c.talk.press() } }.onEnded { _ in held = false; c.talk.release() })
                .sensoryFeedback(.impact(weight: .heavy), trigger: held).animation(.quick, value: held)
                .padding(.horizontal, 24).padding(.bottom, 20)
                .accessibilityElement().accessibilityLabel("Sprechen").accessibilityAddTraits(.isButton).accessibilityAction { c.talk.tap() }
        }
    }
}

/// Tempo während des Gesprächs. Gilt sofort, auch mitten im Satz.
struct PaceMenu: View {
    @Environment(Conductor.self) private var c
    static func text(_ x: Double) -> String { x.formatted(.number.locale(.de).precision(.fractionLength(1))) }
    var body: some View {
        Menu {
            Picker("Tempo", selection: Binding(get: { c.speaker.pace }, set: { c.speaker.pace = $0 })) {
                ForEach([0.8, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0], id: \.self) { Text(Self.text($0) + "×").tag($0) }
                if ![0.8, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0].contains(c.speaker.pace) { Text(Self.text(c.speaker.pace) + "×").tag(c.speaker.pace) }
            }
        } label: {
            Text(Self.text(c.speaker.pace) + "×").font(.ui(16, .semibold)).monospacedDigit().foregroundStyle(Ink.primary).frame(minWidth: 58, minHeight: 46).glassEffect(.regular.interactive(), in: .capsule)
        }.accessibilityLabel("Sprechtempo \(Self.text(c.speaker.pace))")
    }
}
struct PaceSlider: View {
    @Environment(Conductor.self) private var c
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack { Text("Tempo").foregroundStyle(Ink.primary); Spacer(); Text(PaceMenu.text(c.speaker.pace) + "×").monospacedDigit().foregroundStyle(Ink.secondary) }.font(.read)
            Slider(value: Binding(get: { c.speaker.pace }, set: { c.speaker.pace = SlimeVoice.pace($0) }), in: SlimeVoice.paces, step: 0.1) { Text("Tempo") } minimumValueLabel: { Image(systemName: "tortoise").foregroundStyle(Ink.secondary) } maximumValueLabel: { Image(systemName: "hare").foregroundStyle(Ink.secondary) } onEditingChanged: { on in if !on, !c.speaker.isSpeaking { c.speaker.speak("So schnell rede ich jetzt. Passt das?") } }
                .tint(c.accent).sensoryFeedback(.selection, trigger: c.speaker.pace)
            Text("Geht auch gesprochen: „Red schneller“.").font(.small).foregroundStyle(Ink.secondary)
        }
    }
}

/// Fokus: Die Feder läuft mit der echten Restzeit ab.
struct FocusScreen: View {
    @Environment(Conductor.self) private var c
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            ZStack {
                SlimeSlot()
                if let end = c.focusEnd { FocusClock(end: end) }
            }.frame(height: 400)
            Spacer()
            if let next = c.agenda.events.first(where: { !$0.isAllDay && $0.start > Date() }), let end = c.focusEnd, next.start < end.addingTimeInterval(1800) {
                Text("Danach \(next.start.clock) \(next.title)").font(.read).foregroundStyle(Ink.secondary)
            }
            ActionButton(title: "Beenden") { c.stopFocus(done: false) }.padding(.vertical, 24)
        }
    }
}

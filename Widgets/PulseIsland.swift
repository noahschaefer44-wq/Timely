import ActivityKit
import SwiftUI
import TorqueCore
import WidgetKit

/// Puls und Zone während eines Trainings.
struct PulseIsland: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PulseActivity.self) { context in
            PulseLockFace(training: context.attributes, state: context.state, stale: context.isStale)
                .activityBackgroundTint(Tone.ground).activitySystemActionForegroundColor(Tone.paper).widgetURL(TorqueLink.open("body").url)
        } dynamicIsland: { context in
            let t = context.attributes
            let s = context.isStale ? PulseActivity.ContentState(bpm: 0, zone: 0, zoneName: "", share: 0) : context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        SlimeStill(mood: t.mood(s), look: t.look).frame(width: 44, height: 44)
                        Text(pulseText(s.bpm)).font(.wide(32, .title)).monospacedDigit().foregroundStyle(IslandTone.paper).contentTransition(.numericText())
                    }.padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) { TrainingClock(start: t.start).font(.wide(20, .title3)).foregroundStyle(IslandTone.paper).frame(maxWidth: 96, maxHeight: .infinity, alignment: .trailing).padding(.trailing, 8) }
                DynamicIslandExpandedRegion(.bottom) { PulseIslandBottom(training: t, state: s) }
            } compactLeading: { SlimeStill(mood: t.mood(s), look: t.look).frame(width: 24, height: 24) }
            compactTrailing: { Text(pulseText(s.bpm)).font(.ui(16)).monospacedDigit().foregroundStyle(IslandTone.accent).accessibilityLabel("Puls \(s.bpm)") }
            minimal: { Text(pulseText(s.bpm)).font(.ui(13)).monospacedDigit().foregroundStyle(IslandTone.accent) }
            .keylineTint(IslandTone.accent).widgetURL(TorqueLink.open("body").url)
        }
    }
}

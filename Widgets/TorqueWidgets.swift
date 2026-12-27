import ActivityKit
import SwiftUI
import TorqueCore
import WidgetKit

@main struct TorqueWidgets: WidgetBundle {
    var body: some Widget {
        NextWidget(); RingWidget(); WattWidget(); StreakWidget(); AgendaWidget(); KeysWidget()
        NextEventActivity(); PulseIsland()
    }
}

struct NextEventActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NextEvent.self) { context in
            EventLockFace(state: context.state, stale: context.isStale)
                .activityBackgroundTint(Tone.ground).activitySystemActionForegroundColor(Tone.paper).widgetURL(TorqueLink.open("day").url)
        } dynamicIsland: { context in
            let s = context.state, stale = context.isStale
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { EventSlime(state: s, stale: stale).frame(width: 60, height: 60).padding(.leading, 8) }
                DynamicIslandExpandedRegion(.trailing) {
                    EventCountdown(state: s, stale: stale).font(.wide(28, .title)).foregroundStyle(IslandTone.paper).multilineTextAlignment(.trailing).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: 132, maxHeight: .infinity, alignment: .trailing).padding(.trailing, 8)
                }
                DynamicIslandExpandedRegion(.bottom) { EventIslandBottom(state: s, stale: stale) }
            } compactLeading: { EventSlime(state: s, stale: stale, small: true).frame(width: 24, height: 24) }
            compactTrailing: { EventCountdown(state: s, stale: stale).font(.ui(14)).foregroundStyle(IslandTone.accent).multilineTextAlignment(.trailing).lineLimit(1).minimumScaleFactor(0.8).frame(maxWidth: 56) }
            minimal: { EventSlime(state: s, stale: stale, small: true).frame(width: 24, height: 24) }
            .keylineTint(IslandTone.accent).widgetURL(TorqueLink.open("day").url)
        }
    }
}

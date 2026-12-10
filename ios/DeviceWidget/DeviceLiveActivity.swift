import ActivityKit
import WidgetKit
import SwiftUI

struct DeviceLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DeviceAccessActivityAttributes.self) { context in
            DeviceAccessLiveView(state: context.state, stale: context.isStale)
                .activityBackgroundTint(Color(red: 0.03, green: 0.09, blue: 0.15))
                .activitySystemActionForegroundColor(.white)
                .foregroundStyle(.white)
                .widgetURL(URL(string: "familyframe://devices"))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    DeviceAccessLiveView(state: context.state, stale: context.isStale)
                }
            } compactLeading: {
                Image(systemName: "gamecontroller.fill")
            } compactTrailing: {
                if #available(iOS 27, *) {
                    AdaptiveDeviceActivityStatus(context: context)
                } else { DeviceActivityStatus(context: context, limitedWidth: false) }
            } minimal: {
                Image(systemName: "gamecontroller.fill")
            }.widgetURL(URL(string: "familyframe://devices"))
        }
    }
}

@available(iOS 27, *)
private struct AdaptiveDeviceActivityStatus: View {
    @Environment(\.isDynamicIslandLimitedInWidth) private var limitedWidth
    let context: ActivityViewContext<DeviceAccessActivityAttributes>
    var body: some View { DeviceActivityStatus(context: context, limitedWidth: limitedWidth) }
}

private struct DeviceActivityStatus: View {
    let context: ActivityViewContext<DeviceAccessActivityAttributes>
    let limitedWidth: Bool

    var body: some View {
        let now = Date()
        if context.isStale {
            Text("?").accessibilityLabel("Waiting for a network update")
        } else if !limitedWidth, let end = context.state.items.first?.end, end > now {
            Text(timerInterval: now...end, countsDown: true).monospacedDigit().frame(width: 55)
        } else {
            let count = context.state.totalCount
            Text(count > 99 ? "99+" : String(count)).monospacedDigit()
                .accessibilityLabel("\(count) devices")
        }
    }
}

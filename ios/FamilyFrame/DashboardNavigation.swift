import SwiftUI

// Keep the six navigation stacks mounted. Placing the navigation around that
// content lets a fold move the controls without replacing an editor or its draft.
struct DashboardNavigation: ViewModifier {
    @EnvironmentObject private var model: AppModel

    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content.modifier(SystemEdgeNavigation(selection: $model.selectedTab, unread: model.unreadCount))
        } else {
            content.modifier(DestinationBar(edge: nil, selection: $model.selectedTab, unread: model.unreadCount))
        }
    }
}

@available(iOS 27.1, *)
private struct SystemEdgeNavigation: ViewModifier {
    @Environment(\.toolbarVerticalEdge) private var systemEdge
    @Binding var selection: Int
    let unread: Int

    func body(content: Content) -> some View {
        content.modifier(DestinationBar(edge: systemEdge, selection: $selection, unread: unread))
    }
}

private enum DashboardDestination: Int, CaseIterable, Identifiable {
    case today = 0, tasks = 1, calendar = 2, library = 5, devices = 3, activity = 4
    var id: Self { self }
    var label: String {
        switch self {
        case .today: "Today"
        case .tasks: "Tasks"
        case .calendar: "Calendar"
        case .library: "Library"
        case .devices: "Devices"
        case .activity: "Activity"
        }
    }
    var symbol: String {
        switch self {
        case .today: "house.fill"
        case .tasks: "checklist"
        case .calendar: "calendar"
        case .library: "photo.on.rectangle.angled"
        case .devices: "gamecontroller.fill"
        case .activity: "bell.fill"
        }
    }
}

struct DestinationBar: ViewModifier {
    let edge: HorizontalEdge?
    @Binding var selection: Int
    let unread: Int

    func body(content: Content) -> some View {
        HStack(spacing: 0) {
            if edge == .leading { rail }
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
            if edge == .trailing { rail }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if edge == nil { HStack(spacing: 0) { buttons }.padding(.top, 10).padding(.bottom, 4).background(.bar) }
        }
    }

    private var rail: some View {
        ScrollView(.vertical) { VStack(spacing: 4) { buttons }.padding(.vertical, 6) }
            .scrollBounceBehavior(.basedOnSize).frame(width: 68).background(.bar)
    }

    private var buttons: some View {
        ForEach(DashboardDestination.allCases) { destination in
            let selected = selection == destination.rawValue
            Button { selection = destination.rawValue } label: {
                VStack(spacing: 4) {
                    Image(systemName: destination.symbol).font(.system(size: 20))
                        .overlay(alignment: .topTrailing) {
                            if destination == .activity && unread > 0 {
                                Text(unread > 99 ? "99+" : String(unread)).font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.white).padding(.horizontal, 4).frame(minWidth: 15, minHeight: 15)
                                    .background(Brand.red, in: Capsule()).offset(x: 10, y: -5)
                            }
                        }
                    Text(destination.label).font(.system(size: 10, weight: .medium))
                }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain).foregroundStyle(selected ? Brand.actionInk : Brand.muted)
            .accessibilityLabel(destination.label)
            .accessibilityValue(destination == .activity && unread > 0 ? "\(unread) unread" : "")
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }
}

import AppKit
import QuorraAppLogic
import SwiftUI

/// What the menu's rows show. The rows watch it, so they stay current while the menu is open.
@Observable
final class MenuBarRowsModel {
    var items: [String: MenuBarItem] = [:]
    var highlightedID: String?
}

/// Hosts a row in an `NSMenuItem` and handles its clicks, which don't close the menu: one on the
/// control works the control, and one anywhere else opens the submenu.
///
/// The row tracks the mouse itself, as AppKit's own controls do, because the menu's event loop can
/// take the mouse-up before a SwiftUI button sees it. It is also one accessibility element, because
/// SwiftUI's own elements don't reach VoiceOver from inside a menu.
final class MenuBarItemHostingView: NSHostingView<MenuBarItemView> {
    private let id: String
    private let model: MenuBarRowsModel
    private let performControl: () -> Void
    private let openSubmenu: (_ pressedAt: TimeInterval) -> Void
    private var controlFrame = CGRect.null

    init(id: String, model: MenuBarRowsModel, performControl: @escaping () -> Void, openSubmenu: @escaping (_ pressedAt: TimeInterval) -> Void) {
        self.id = id
        self.model = model
        self.performControl = performControl
        self.openSubmenu = openSubmenu
        super.init(rootView: MenuBarItemView(id: id, model: model, controlFrameChanged: { _ in }))
        rootView.controlFrameChanged = { [weak self] in self?.controlFrame = $0 }
        frame.size = fittingSize
        autoresizingMask = .width
    }

    @available(*, unavailable)
    required init(rootView: MenuBarItemView) { fatalError("init(rootView:) has not been implemented") }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func hitTest(_ point: NSPoint) -> NSView? { frame.contains(point) ? self : nil }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        // The row can change before the release, so what was pressed is settled first.
        let pressedControl = isOnControl(event)
        guard let release = window?.nextEvent(matching: .leftMouseUp), bounds.contains(convert(release.locationInWindow, from: nil)),
              isOnControl(release) == pressedControl else { return }
        click(onControl: pressedControl, pressedAt: event.timestamp)
    }

    /// Reached when the press began elsewhere, such as a drag from the menu bar icon.
    override func mouseUp(with event: NSEvent) {
        click(onControl: isOnControl(event), pressedAt: event.timestamp)
    }

    private func click(onControl: Bool, pressedAt: TimeInterval) {
        if onControl { performControl() } else { openSubmenu(pressedAt) }
    }

    private func isOnControl(_ event: NSEvent) -> Bool {
        item?.control != nil && controlFrame.insetBy(dx: -6, dy: -8).contains(convert(event.locationInWindow, from: nil))
    }

    // MARK: - Accessibility

    private var item: MenuBarItem? { model.items[id] }

    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityChildren() -> [Any]? { [] }
    override func isAccessibilityEnabled() -> Bool { item?.control == nil || item?.control?.action != nil }

    override func accessibilityRole() -> NSAccessibility.Role? {
        switch item?.control {
        case .toggle: .checkBox
        case .button: .button
        case nil: .menuButton
        }
    }

    override func accessibilitySubrole() -> NSAccessibility.Subrole? {
        if case .toggle = item?.control { .switch } else { nil }
    }

    override func accessibilityLabel() -> String? {
        guard let item else { return nil }
        let action: [String] = if case .button(let title, _) = item.control { [title] } else { [] }
        return (action + [item.title, item.subtitle].filter { !$0.isEmpty }).joined(separator: ", ")
    }

    override func accessibilityValue() -> Any? {
        if case .toggle(let isOn, _) = item?.control { isOn ? 1 : 0 } else { nil }
    }

    override func accessibilityPerformPress() -> Bool {
        guard let item else { return false }
        guard let control = item.control else { return accessibilityPerformShowMenu() }
        guard control.action != nil else { return false }
        performControl()
        return true
    }

    override func accessibilityPerformShowMenu() -> Bool {
        openSubmenu(ProcessInfo.processInfo.systemUptime)
        return true
    }
}

/// Draws one item: its symbol, name and state, with the control that changes it at the trailing edge.
struct MenuBarItemView: View {
    let id: String
    let model: MenuBarRowsModel
    var controlFrameChanged: (CGRect) -> Void

    /// The row's own space. In a menu, `.global` is the whole menu's window.
    private static let rowSpace = "row"

    var body: some View {
        if let item = model.items[id] {
            if item.kind == .new { newRow(item) } else { row(item) }
        }
    }

    /// Drawn like the standard items below it. A standard item would open its submenu on hover.
    private func newRow(_ item: MenuBarItem) -> some View {
        let isHighlighted = model.highlightedID == id
        return HStack {
            Text(item.title)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
        }
        .font(.system(size: 13))
        .foregroundStyle(isHighlighted ? Color(nsColor: .selectedMenuItemTextColor) : .primary)
        .padding(.leading, 9)
        .padding(.trailing, 9)
        .frame(width: 385, height: 24)
        .background(isHighlighted ? Color(nsColor: .selectedContentBackgroundColor) : .clear, in: .rect(cornerRadius: 9))
        .padding(.horizontal, 5)
    }

    private func row(_ item: MenuBarItem) -> some View {
        let isLarge = item.kind == .defaultEndpoint
        return HStack(spacing: 10) {
            symbol(item, isLarge: isLarge)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: isLarge ? 2 : 1) {
                Text(item.title)
                    .font(.system(size: isLarge ? 14 : 13, weight: isLarge ? .semibold : .regular))
                    .minimumScaleFactor(0.85)
                Text(item.subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .truncationMode(item.status == .attention ? .tail : .middle)
            Spacer(minLength: 4)
            control(item, isLarge: isLarge)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.rowSpace)) } action: { controlFrameChanged($0) }
            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.leading, 5)
        .padding(.trailing, 9)
        .frame(width: 385, height: isLarge ? 50 : 40)
        .background(.primary.opacity(model.highlightedID == id ? 0.09 : 0), in: .rect(cornerRadius: 9))
        .padding(.horizontal, 5)
        .coordinateSpace(.named(Self.rowSpace))
        .help([item.title, item.subtitle].joined(separator: "\n"))
    }

    @ViewBuilder private func symbol(_ item: MenuBarItem, isLarge: Bool) -> some View {
        switch item.status {
        case .working:
            ProgressView().controlSize(.small)
        case .attention:
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: isLarge ? 19 : 14, weight: .medium))
                .foregroundStyle(.orange)
        case .on, .off:
            if let symbolName = item.kind.symbolName {
                Image(systemName: symbolName)
                    .font(.system(size: isLarge ? 19 : 14, weight: .medium))
                    .foregroundStyle(item.status == .on ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
            }
        }
    }

    @ViewBuilder private func control(_ item: MenuBarItem, isLarge: Bool) -> some View {
        switch item.control {
        case .toggle(let isOn, let action):
            MenuBarSwitch(isOn: isOn, isEnabled: action != nil, height: isLarge ? 20 : 16)
        case .button(let title, _):
            Button(title) {}
                .controlSize(.small)
        case nil:
            Color.clear.frame(width: 0, height: 0)
        }
    }
}

/// A switch that keeps its colour in a menu. AppKit draws its own switch grey there, so on and off
/// look alike, because a menu's window is never the key window. The hosting view handles its clicks.
private struct MenuBarSwitch: View {
    let isOn: Bool
    let isEnabled: Bool
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Capsule()
            .fill(isOn ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.primary.opacity(0.18)))
            .overlay(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.2), radius: 1, y: 0.5)
                    .frame(width: height * 1.25)
                    .padding(2)
            }
            .frame(width: height * 2.1, height: height)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(reduceMotion ? nil : .snappy(duration: 0.18), value: isOn)
    }
}

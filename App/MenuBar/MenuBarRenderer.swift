import AppKit
import QuorraAppLogic

/// Turns the menu's standard sections into AppKit menu items.
struct MenuBarRenderer {
    let perform: (MenuBarAction) -> Void

    func items(for sections: [MenuBarSection]) -> [NSMenuItem] {
        sections.enumerated().flatMap { index, section in
            (index == 0 ? [] : [NSMenuItem.separator()])
                + (section.title.map { [NSMenuItem.sectionHeader(title: $0)] } ?? [])
                + section.rows.map(item(for:))
        }
    }

    private func item(for row: MenuBarRow) -> NSMenuItem {
        let item = NSMenuItem(title: row.displayTitle, action: nil, keyEquivalent: row.shortcut ?? "")
        item.toolTip = row.displayTitle == row.title ? nil : row.title
        item.state = row.isChecked ? .on : .off
        if !row.submenu.isEmpty {
            let submenu = NSMenu(title: row.title)
            submenu.autoenablesItems = false
            submenu.items = items(for: row.submenu)
            item.submenu = submenu
        }
        // Set after the submenu, which replaces the item's action. An item with both opens its
        // submenu on hover and performs its action on a click.
        if let action = row.action {
            let target = MenuBarActionTarget { [perform] in perform(action) }
            item.target = target
            item.action = #selector(MenuBarActionTarget.run)
            item.representedObject = target // `target` is weak.
        }
        item.isEnabled = row.action != nil || !row.submenu.isEmpty
        return item
    }
}

private final class MenuBarActionTarget: NSObject {
    private let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }

    @objc func run() {
        action()
    }
}

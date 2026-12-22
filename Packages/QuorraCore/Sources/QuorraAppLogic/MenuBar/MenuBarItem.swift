/// One of Quorra's things in the menu bar menu: what it is, how it is doing, and the one control
/// that changes that. Everything else it can do is in its submenu, which opens on a click.
public struct MenuBarItem: Equatable, Sendable, Identifiable {
    public enum Kind: Equatable, Sendable, CaseIterable {
        case defaultEndpoint, endpoint, session, vpn, database
        /// The New item. It looks like the standard items below it, so it has only a title.
        case new

        public var symbolName: String? {
            switch self {
            case .new: nil
            case .defaultEndpoint: "laptopcomputer"
            case .endpoint: "antenna.radiowaves.left.and.right"
            case .session: "person.fill"
            case .vpn: "lock.fill"
            case .database: "cylinder.split.1x2.fill"
            }
        }
    }

    public enum Control: Equatable, Sendable {
        /// Disabled when it has no action.
        case toggle(isOn: Bool, MenuBarAction?)
        /// A single step the item needs, such as Sign In or Repair.
        case button(String, MenuBarAction)

        public var action: MenuBarAction? {
            switch self {
            case .toggle(_, let action): action
            case .button(_, let action): action
            }
        }
    }

    /// Stable while the item stands for the same thing, so an open menu can be updated in place.
    public var id: String
    public var kind: Kind
    public var title: String
    public var subtitle: String
    public var status: MenuBarStatus
    public var control: Control?

    public init(id: String, kind: Kind, title: String, subtitle: String, status: MenuBarStatus, control: Control? = nil) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.status = status
        self.control = control
    }
}

/// How an item is doing. The subtitle always says the same thing in words.
public enum MenuBarStatus: Equatable, Sendable, CaseIterable {
    case off, working, on, attention
}

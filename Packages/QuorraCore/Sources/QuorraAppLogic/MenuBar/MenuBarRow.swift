/// A group of standard menu items with a separator before it and, sometimes, a header.
public struct MenuBarSection: Equatable, Sendable {
    public var title: String?
    public var rows: [MenuBarRow]

    public init(_ title: String? = nil, rows: [MenuBarRow]) {
        self.title = title
        self.rows = rows
    }
}

/// One standard menu item. An item with neither an action nor a submenu is shown disabled.
public struct MenuBarRow: Equatable, Sendable {
    public var title: String
    public var isChecked: Bool
    /// The key that, with ⌘, chooses the item while the menu is open.
    public var shortcut: String?
    public var action: MenuBarAction?
    public var submenu: [MenuBarSection]

    public init(_ title: String, isChecked: Bool = false, shortcut: String? = nil, action: MenuBarAction? = nil, submenu: [MenuBarSection] = []) {
        self.title = title
        self.isChecked = isChecked
        self.shortcut = shortcut
        self.action = action
        self.submenu = submenu
    }

    /// The title, shortened in the middle when it is very long so the role that ends a profile name stays.
    public var displayTitle: String {
        guard title.count > Self.maximumLength else { return title }
        return "\(title.prefix(Self.maximumLength / 2))…\(title.suffix(Self.maximumLength / 2 - 1))"
    }

    private static let maximumLength = 60
}

/// What a control or menu item does. Things are named by the identifiers in `MenuBarSnapshot`, and
/// secrets are never part of an action: they are read when it runs.
public enum MenuBarAction: Equatable, Sendable {
    public enum CredentialPart: Equatable, Sendable {
        case environment(CredentialShell), accessKey, secretKey, sessionToken
    }

    /// Something the user can add, edit or delete from the menu.
    public enum Object: Equatable, Sendable {
        case session(String), profile(String), endpoint(String), vpn(String), database(String)
    }

    public enum NewObject: Equatable, Sendable, CaseIterable {
        case session, profile, endpoint, database, databaseCredential
    }

    case startEndpoint(String), stopEndpoint(String), restartEndpoint(String), repairDefaultEndpoint
    case serveProfile(String, endpoint: String)
    case copyCredentials(CredentialPart, profile: String), renewCredentials(profile: String)
    case signIn(String), cancelSignIn(String), openSignInPage(String), refreshSession(String), signOut(String)
    case connectVPN(String), signInToVPNAgain(String), disconnectVPN
    case startDatabase(String), stopDatabase(String), testDatabase(String), copyDatabasePassword(String)
    case copy(String)
    case showProfile(String), showEndpoint(String), showSession(String), showVPN(String), showDatabase(String)
    case new(NewObject), importVPN, importDatabase, edit(Object), delete(Object)
    case openQuorra, openSettings, quit
}

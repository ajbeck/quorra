import DatabaseProxy
import Foundation
import IAMIdentityCenter

/// Builds the menu bar menu from a snapshot.
///
/// Every endpoint, session, VPN and database is an item with one control, and everything else it
/// can do is in its submenu. Submenus open on a click, so that reaching for a control never opens
/// one, and New is an item for the same reason. Items say what they are in their subtitle, so groups have no headers.
public enum MenuBarContent {
    /// The items, in the groups that separators divide.
    public static func groups(for snapshot: MenuBarSnapshot, now: Date = .now) -> [[MenuBarItem]] {
        [
            snapshot.endpoints.filter(isDefault).map { item(for: $0, in: snapshot) },
            snapshot.sessions.map { item(for: $0, in: snapshot, now: now) },
            snapshot.endpoints.filter { !isDefault($0) }.map { item(for: $0, in: snapshot) },
            favoritesFirst(snapshot.vpns, \.isFavorite).map { item(for: $0, in: snapshot) }
                + favoritesFirst(snapshot.databases, \.isFavorite).map { item(for: $0, in: snapshot) },
        ].filter { !$0.isEmpty }
    }

    /// The first item below the groups, for adding something.
    public static let newItem = MenuBarItem(id: "new", kind: .new, title: "New", subtitle: "", status: .off)

    /// The standard items after New, which belong to Quorra itself.
    public static let appSections = [
        MenuBarSection(rows: [
            MenuBarRow("Settings…", shortcut: ",", action: .openSettings),
            MenuBarRow("Open Quorra", shortcut: "o", action: .openQuorra),
        ]),
        MenuBarSection(rows: [
            MenuBarRow("Quit Quorra", shortcut: "q", action: .quit),
        ]),
    ]

    private static func newSubmenu(in snapshot: MenuBarSnapshot) -> [MenuBarSection] {
        [
            MenuBarSection(rows: [
                MenuBarRow("Session…", action: .new(.session)),
                // A profile belongs to a session, and an endpoint serves a profile.
                MenuBarRow("Profile…", action: snapshot.sessions.isEmpty ? nil : .new(.profile)),
                MenuBarRow("Endpoint…", action: snapshot.profileChoices.isEmpty ? nil : .new(.endpoint)),
                MenuBarRow("Database…", action: .new(.database)),
                MenuBarRow("Database Credential…", action: .new(.databaseCredential)),
            ]),
            MenuBarSection(rows: [
                MenuBarRow("Import VPN Profile…", action: .importVPN),
                MenuBarRow("Import Database…", action: .importDatabase),
            ]),
        ]
    }

    /// What an item can do besides its control. After any explanation too long for its row, the
    /// control comes first here too, so that the keyboard and VoiceOver reach it as an ordinary menu item. `activity` is newest first.
    public static func submenu(forItem id: String, in snapshot: MenuBarSnapshot, activity: [String] = []) -> [MenuBarSection] {
        let sections: [MenuBarSection]
        if let endpoint = snapshot.endpoints.first(where: { itemID($0) == id }) {
            sections = submenu(for: endpoint, in: snapshot, activity: activity)
        } else if let session = snapshot.sessions.first(where: { itemID($0) == id }) {
            sections = submenu(for: session)
        } else if let vpn = snapshot.vpns.first(where: { itemID($0) == id }) {
            sections = submenu(for: vpn, in: snapshot)
        } else if let database = snapshot.databases.first(where: { itemID($0) == id }) {
            sections = submenu(for: database, in: snapshot, activity: activity)
        } else if id == newItem.id {
            sections = newSubmenu(in: snapshot)
        } else {
            sections = []
        }
        let explanation = groups(for: snapshot).joined().first { $0.id == id && ($0.status == .attention || snapshot.messages[id] != nil) }.map(explanation(of:)) ?? []
        return ([MenuBarSection(rows: explanation)] + sections).filter { !$0.rows.isEmpty }
    }

    public static func itemID(_ endpoint: MenuBarSnapshot.Endpoint) -> String { endpointItemID(endpoint.id) }
    public static func itemID(_ session: MenuBarSnapshot.Session) -> String { sessionItemID(session.name) }
    public static func itemID(_ vpn: MenuBarSnapshot.VPN) -> String { vpnItemID(vpn.id) }
    public static func itemID(_ database: MenuBarSnapshot.Database) -> String { databaseItemID(database.id) }
    public static func endpointItemID(_ id: String) -> String { "endpoint.\(id)" }
    public static func sessionItemID(_ name: String) -> String { "session.\(name)" }
    public static func vpnItemID(_ id: String) -> String { "vpn.\(id)" }
    public static func databaseItemID(_ id: String) -> String { "database.\(id)" }

    // MARK: - Endpoints

    private static func item(for endpoint: MenuBarSnapshot.Endpoint, in snapshot: MenuBarSnapshot) -> MenuBarItem {
        let isDefault = isDefault(endpoint), id = itemID(endpoint), hasProfile = !endpoint.profileName.isEmpty
        var item = MenuBarItem(
            id: id, kind: isDefault ? .defaultEndpoint : .endpoint,
            title: isDefault ? (hasProfile ? endpoint.profileName : "No Profile") : endpoint.name,
            subtitle: "", status: .off
        )
        let serves = endpoint.name == endpoint.profileName ? "" : ", serves \(endpoint.profileName)"
        if let session = snapshot.waitingForSignIn[id] {
            item.status = .working
            item.subtitle = "Waiting for you to sign in to \(session)"
            item.control = .toggle(isOn: true, .stopEndpoint(endpoint.id))
            return item
        }
        switch endpoint.state {
        case .inactive where !hasProfile:
            item.subtitle = isDefault ? "Choose the profile this Mac uses" : "Endpoint off, needs a profile"
            item.control = snapshot.profileChoices.isEmpty ? .button("Set Up", .openQuorra) : .toggle(isOn: false, nil)
        case .inactive:
            item.subtitle = isDefault ? "Off. Apps on this Mac get no AWS credentials" : "Endpoint off\(serves)"
            item.control = .toggle(isOn: false, .startEndpoint(endpoint.id))
        case .starting:
            item.status = .working
            item.subtitle = "Starting…"
            item.control = .toggle(isOn: true, .stopEndpoint(endpoint.id))
        case .active:
            if let session = endpoint.sessionNeedingSignIn {
                item.status = .attention
                item.subtitle = "Sign in to \(session) to renew credentials"
                item.control = .button("Sign In", .signIn(session))
            } else {
                item.status = .on
                item.subtitle = isDefault ? "Available to every app on this Mac" : "Endpoint on, port \(port(of: endpoint))\(serves)"
                item.control = .toggle(isOn: true, .stopEndpoint(endpoint.id))
            }
        case .failed(_, let message):
            item.status = .attention
            item.subtitle = message
            if let session = endpoint.sessionNeedingSignIn {
                item.subtitle = "Sign in to \(session) to turn this on"
                item.control = .button("Sign In", .startEndpoint(endpoint.id))
            } else if endpoint.canRepair {
                item.subtitle = "macOS isn't sending requests to Quorra"
                item.control = .button("Repair", .repairDefaultEndpoint)
            } else {
                item.control = .button("Retry", .startEndpoint(endpoint.id))
            }
        }
        return adding(snapshot.messages[id], to: item)
    }

    private static func submenu(for endpoint: MenuBarSnapshot.Endpoint, in snapshot: MenuBarSnapshot, activity: [String]) -> [MenuBarSection] {
        let isDefault = isDefault(endpoint), isOn = endpoint.state.isActive
        let item = item(for: endpoint, in: snapshot)
        var details: [MenuBarRow] = []
        if isDefault, !endpoint.profileName.isEmpty {
            details.append(MenuBarRow("Copy Credentials", action: .copyCredentials(.environment(.bash), profile: endpoint.profileName)))
        }
        details.append(MenuBarRow("Copy Address", action: .copy("http://\(endpoint.bindAddress):\(port(of: endpoint))")))
        details.append(MenuBarRow("Restart", action: isOn ? .restartEndpoint(endpoint.id) : nil))
        details.append(activityRow("Recent Requests", activity))
        let profiles = snapshot.profileChoices.map { name in
            MenuBarRow(
                name, isChecked: name == endpoint.profileName, action: .serveProfile(name, endpoint: endpoint.id),
                submenu: isDefault ? profileSubmenu(name) : []
            )
        }
        return [
            controlSection(item, turnOff: .stopEndpoint(endpoint.id)),
            MenuBarSection(rows: details),
            MenuBarSection(isDefault ? "Use on This Mac" : "Serve", rows: profiles),
            isDefault ? show(.showEndpoint(endpoint.id)) : manage(.endpoint(endpoint.id), show: .showEndpoint(endpoint.id)),
        ]
    }

    private static func profileSubmenu(_ name: String) -> [MenuBarSection] {
        func copy(_ title: String, _ part: MenuBarAction.CredentialPart) -> MenuBarRow {
            MenuBarRow(title, action: .copyCredentials(part, profile: name))
        }
        return [
            MenuBarSection(rows: [
                copy("Copy Credentials", .environment(.bash)),
                copy("Copy for fish", .environment(.fish)),
                copy("Copy for PowerShell", .environment(.powershell)),
            ]),
            MenuBarSection(rows: [
                copy("Copy Access Key", .accessKey), copy("Copy Secret Key", .secretKey), copy("Copy Session Token", .sessionToken),
            ]),
            MenuBarSection(rows: [MenuBarRow("Renew Credentials", action: .renewCredentials(profile: name))]),
            manage(.profile(name), show: .showProfile(name)),
        ]
    }

    private static func isDefault(_ endpoint: MenuBarSnapshot.Endpoint) -> Bool {
        DefaultIMDSEndpoint.matches(endpointID: endpoint.id)
    }

    /// The default endpoint's address is fixed, so the port it listens on behind the proxy is never shown.
    private static func port(of endpoint: MenuBarSnapshot.Endpoint) -> String {
        String(isDefault(endpoint) ? endpoint.port : endpoint.state.port ?? endpoint.port)
    }

    // MARK: - Sessions

    private static func item(for session: MenuBarSnapshot.Session, in snapshot: MenuBarSnapshot, now: Date) -> MenuBarItem {
        var item = MenuBarItem(id: itemID(session), kind: .session, title: session.name, subtitle: "", status: .off)
        switch session.status {
        case .signedIn(let expiresAt, _):
            item.status = .on
            item.subtitle = "Signed in until \(time(expiresAt, now: now))"
        case .signingIn:
            item.status = .working
            item.subtitle = "Finish signing in with your browser"
            item.control = .button("Cancel", .cancelSignIn(session.name))
        case .expired(_, canRefresh: true):
            item.subtitle = "Expired, renews when used"
        case .expired:
            item.subtitle = "Sign-in expired"
            item.control = .button("Sign In", .signIn(session.name))
        case .signedOut:
            item.subtitle = "Signed out"
            item.control = .button("Sign In", .signIn(session.name))
        }
        return adding(snapshot.messages[item.id], to: item)
    }

    private static func submenu(for session: MenuBarSnapshot.Session) -> [MenuBarSection] {
        let signIn = MenuBarRow("Sign In…", action: .signIn(session.name))
        let signOut = MenuBarRow("Sign Out", action: .signOut(session.name))
        let rows: [MenuBarRow]
        switch session.status {
        case .signedIn(_, let canRefresh):
            rows = (canRefresh ? [MenuBarRow("Refresh", action: .refreshSession(session.name))] : [])
                + [MenuBarRow("Sign In Again…", action: .signIn(session.name)), signOut]
        case .signingIn:
            rows = [MenuBarRow("Open Browser Again", action: .openSignInPage(session.name))]
                + (session.userCode.map { [MenuBarRow("Copy Code \($0)", action: .copy($0))] } ?? [])
                + [MenuBarRow("Cancel Sign-In", action: .cancelSignIn(session.name))]
        case .expired(_, canRefresh: true):
            rows = [MenuBarRow("Refresh", action: .refreshSession(session.name)), signIn, signOut]
        case .expired, .signedOut:
            rows = [signIn]
        }
        return [MenuBarSection(rows: rows), manage(.session(session.name), show: .showSession(session.name))]
    }

    // MARK: - VPNs

    private static func item(for vpn: MenuBarSnapshot.VPN, in snapshot: MenuBarSnapshot) -> MenuBarItem {
        var item = MenuBarItem(id: itemID(vpn), kind: .vpn, title: vpn.name, subtitle: "VPN off", status: .off)
        switch vpn.status {
        case .connected:
            item.status = .on
            item.subtitle = "VPN connected"
            item.control = .toggle(isOn: true, .disconnectVPN)
        case .connecting, .signingIn:
            item.status = .working
            item.subtitle = vpn.status == .signingIn ? "Finish signing in with your browser" : "Connecting…"
            item.control = .toggle(isOn: true, .disconnectVPN)
        case .disconnecting:
            item.status = .working
            item.subtitle = "Disconnecting…"
            item.control = .toggle(isOn: false, nil)
        case .disconnected:
            item.control = .toggle(isOn: false, .connectVPN(vpn.id))
        case .blocked:
            item.subtitle = "Disconnect \(activeVPNName(snapshot)) first"
            item.control = .toggle(isOn: false, nil)
        case .dropped(let failure), .failed(let failure):
            item.status = .attention
            item.subtitle = failure.localizedDescription
            item.control = .button("Retry", .connectVPN(vpn.id))
        }
        return adding(snapshot.messages[item.id], to: item)
    }

    private static func submenu(for vpn: MenuBarSnapshot.VPN, in snapshot: MenuBarSnapshot) -> [MenuBarSection] {
        var details: [MenuBarRow] = []
        if vpn.status == .connected, let address = snapshot.vpnAddress {
            details.append(MenuBarRow("Copy IP Address", action: .copy(address)))
        }
        if vpn.hasSavedSignIn, !vpn.status.isActive, vpn.status != .blocked {
            details.append(MenuBarRow("Sign In Again…", action: .signInToVPNAgain(vpn.id)))
        }
        // A database that names this VPN keeps it from being deleted.
        let isUsed = snapshot.databases.contains { $0.vpnID == vpn.id }
        return [
            controlSection(item(for: vpn, in: snapshot)), MenuBarSection(rows: details),
            manage(.vpn(vpn.id), canDelete: !isUsed, show: .showVPN(vpn.id)),
        ]
    }

    /// The saved VPN holding the one tunnel macOS runs.
    private static func activeVPNName(_ snapshot: MenuBarSnapshot) -> String {
        snapshot.vpns.first { $0.status.isActive }?.name ?? "the other VPN"
    }

    // MARK: - Databases

    private static func item(for database: MenuBarSnapshot.Database, in snapshot: MenuBarSnapshot) -> MenuBarItem {
        var item = MenuBarItem(id: itemID(database), kind: .database, title: database.name, subtitle: "Database off", status: .off)
        let vpn = snapshot.vpns.first { $0.id == database.vpnID }
        if let session = snapshot.waitingForSignIn[item.id] {
            item.status = .working
            item.subtitle = "Waiting for you to sign in to \(session)"
            item.control = .toggle(isOn: true, .stopDatabase(database.id))
            return item
        }
        switch database.status.state {
        case .stopped, .failed:
            if database.isWorking {
                item.status = .working
                item.subtitle = database.isTesting ? "Testing…" : "Starting…"
                if let vpn, vpn.status != .connected { item.subtitle = "Connecting \(vpn.name) first" }
                // The start can't be cancelled until the proxy has it.
                item.control = .toggle(isOn: !database.isTesting, nil)
                return item
            }
            if vpn?.status == .blocked {
                item.subtitle = "Disconnect \(activeVPNName(snapshot)) first"
                item.control = .toggle(isOn: false, nil)
            } else if database.status.state == .failed {
                item.status = .attention
                item.subtitle = database.status.issue ?? "Couldn't start"
                item.control = .button("Retry", .startDatabase(database.id))
            } else {
                item.control = .toggle(isOn: false, .startDatabase(database.id))
            }
        case .starting, .checkingUpstream:
            item.status = .working
            item.subtitle = "Starting…"
            item.control = .toggle(isOn: true, .stopDatabase(database.id))
        case .listening:
            let clients = database.status.activeConnections
            item.status = .on
            item.subtitle = "Database on localhost:\(String(database.localPort))"
                + (clients == 0 ? "" : ", \(clients) \(clients == 1 ? "client" : "clients")")
            item.control = .toggle(isOn: true, .stopDatabase(database.id))
        }
        return adding(snapshot.messages[item.id], to: item)
    }

    private static func submenu(for database: MenuBarSnapshot.Database, in snapshot: MenuBarSnapshot, activity: [String]) -> [MenuBarSection] {
        let item = item(for: database, in: snapshot)
        var details: [MenuBarRow] = []
        if let url = database.localURL {
            details.append(MenuBarRow("Copy URL", action: .copy(url)))
        }
        if database.hasLocalPassword {
            details.append(MenuBarRow("Copy Password", action: .copyDatabasePassword(database.id)))
        }
        if !database.clientCommand.isEmpty {
            details.append(MenuBarRow("Copy Command", action: .copy(database.clientCommand)))
        }
        let canStart = item.control?.action == .startDatabase(database.id)
        details.append(MenuBarRow("Test Connection", action: canStart ? .testDatabase(database.id) : nil))
        details.append(activityRow("Recent Activity", activity))
        let isStopped = !database.isWorking && [.stopped, .failed].contains(database.status.state)
        return [
            controlSection(item, turnOff: .stopDatabase(database.id)), MenuBarSection(rows: details),
            manage(.database(database.id), canEdit: isStopped, show: .showDatabase(database.id)),
        ]
    }

    // MARK: - Shared

    /// The item's control as a menu item, with a way to turn off something that is on or failed
    /// while its control is a button.
    private static func controlSection(_ item: MenuBarItem, turnOff: MenuBarAction? = nil) -> MenuBarSection {
        switch item.control {
        case .toggle(let isOn, let action):
            let title = switch (item.kind, isOn) {
            case (.vpn, true): item.status == .working ? "Cancel" : "Disconnect"
            case (.vpn, false): "Connect"
            case (_, true): "Turn Off"
            case (_, false): "Turn On"
            }
            return MenuBarSection(rows: [MenuBarRow(title, action: action)])
        case .button(let title, let action):
            let turnOff = item.status == .attention ? turnOff : nil
            return MenuBarSection(rows: [MenuBarRow(title, action: action)] + (turnOff.map { [MenuBarRow("Turn Off", action: $0)] } ?? []))
        case nil:
            return MenuBarSection(rows: [])
        }
    }

    /// A message replaces the subtitle, except while the item is working and has news of its own.
    private static func adding(_ message: String?, to item: MenuBarItem) -> MenuBarItem {
        guard let message, item.status != .working else { return item }
        var item = item
        item.subtitle = message
        return item
    }

    /// A problem or result in full, as lines of text, when it is too long to read in the item's row.
    private static func explanation(of item: MenuBarItem) -> [MenuBarRow] {
        let lineLength = 48
        guard item.subtitle.count > lineLength else { return [] }
        var lines = [""]
        for word in item.subtitle.split(separator: " ") {
            if !lines[lines.count - 1].isEmpty, lines[lines.count - 1].count + word.count >= lineLength { lines.append("") }
            lines[lines.count - 1] += (lines[lines.count - 1].isEmpty ? "" : " ") + word
        }
        return lines.map { MenuBarRow($0) }
    }

    private static func activityRow(_ title: String, _ lines: [String]) -> MenuBarRow {
        MenuBarRow(title, submenu: lines.isEmpty ? [] : [MenuBarSection(rows: lines.map { MenuBarRow($0) })])
    }

    private static func show(_ action: MenuBarAction) -> MenuBarSection {
        MenuBarSection(rows: [MenuBarRow("Show in Quorra", action: action)])
    }

    private static func manage(_ object: MenuBarAction.Object, canEdit: Bool = true, canDelete: Bool = true, show action: MenuBarAction) -> MenuBarSection {
        MenuBarSection(rows: [
            MenuBarRow("Edit…", action: canEdit ? .edit(object) : nil),
            MenuBarRow("Delete…", action: canDelete ? .delete(object) : nil),
        ] + show(action).rows)
    }

    private static func favoritesFirst<Value>(_ values: [Value], _ isFavorite: (Value) -> Bool) -> [Value] {
        values.filter(isFavorite) + values.filter { !isFavorite($0) }
    }

    /// The time, with the date when it isn't today.
    private static func time(_ date: Date, now: Date) -> String {
        date.formatted(date: Calendar.current.isDate(date, inSameDayAs: now) ? .omitted : .abbreviated, time: .shortened)
    }
}

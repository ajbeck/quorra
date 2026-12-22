import AppKit
import ClientVPN
import DatabaseProxy
import IAMIdentityCenter
import Observation
import QuorraAppLogic
import SwiftData
import UniformTypeIdentifiers

/// Owns Quorra's menu bar item and menu. The menu is rebuilt from the store each time it opens, and
/// its rows follow the running models while it is open; what it says is decided by `MenuBarContent`.
///
/// AppKit opens submenus on hover, but never one without items. So a row's submenu is empty until
/// the row is clicked, when AppKit opens it as soon as it is filled, and it is emptied when it closes.
final class MenuBarController: NSObject, NSMenuDelegate {
    private let context: ModelContext
    private let presentationController: AppPresentationController
    private let sceneActions: SceneActions
    private let runtimeCoordinator: AppRuntimeCoordinator
    private let imdsModel: IMDSModel
    private let credentialsModel: CredentialsModel
    private let databaseModel: DatabaseModel
    private let clientVPNController: ClientVPNController
    private let clientVPNSecrets: ClientVPNProfileSecrets
    private let notificationCoordinator: DefaultIMDSNotificationCoordinator

    private let menu = NSMenu()
    private let rows = MenuBarRowsModel()
    private let activity = MenuBarActivity()
    private var statusItem: NSStatusItem?
    private var updates: Task<Void, Never>?
    private var openRow: NSMenuItem?
    private var closedRow: (item: NSMenuItem, at: TimeInterval)?

    init(
        context: ModelContext,
        presentationController: AppPresentationController,
        sceneActions: SceneActions,
        runtimeCoordinator: AppRuntimeCoordinator,
        imdsModel: IMDSModel,
        credentialsModel: CredentialsModel,
        databaseModel: DatabaseModel,
        clientVPNController: ClientVPNController,
        clientVPNSecrets: ClientVPNProfileSecrets,
        notificationCoordinator: DefaultIMDSNotificationCoordinator
    ) {
        self.context = context
        self.presentationController = presentationController
        self.sceneActions = sceneActions
        self.runtimeCoordinator = runtimeCoordinator
        self.imdsModel = imdsModel
        self.credentialsModel = credentialsModel
        self.databaseModel = databaseModel
        self.clientVPNController = clientVPNController
        self.clientVPNSecrets = clientVPNSecrets
        self.notificationCoordinator = notificationCoordinator
        super.init()
    }

    func start() {
        guard statusItem == nil else { return }
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.autosaveName = "Quorra"
        menu.delegate = self
        menu.autoenablesItems = false
        statusItem.menu = menu
        self.statusItem = statusItem

        updates = Task { [weak self] in
            for await state in Observations({ [weak self] in self?.state() }) {
                guard let self, let state else { return }
                for (id, item) in state.items { rows.items[id] = item }
                showIcon(state.icon)
            }
        }
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        guard menu === self.menu else { return }
        let groups = MenuBarContent.groups(for: snapshot())
        rows.items = Dictionary(uniqueKeysWithValues: (groups.joined() + [MenuBarContent.newItem]).map { ($0.id, $0) })
        menu.items = groups.flatMap { group in group.map(menuItem(for:)) + [.separator()] } + [menuItem(for: MenuBarContent.newItem)]
            + MenuBarRenderer(perform: performMenuAction).items(for: MenuBarContent.appSections)
    }

    func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?) {
        guard menu === self.menu else { return }
        rows.highlightedID = item?.identifier?.rawValue
    }

    func menuWillOpen(_ menu: NSMenu) {
        guard menu === self.menu else {
            // The keyboard has no hover to confuse with a click, so a key that opens submenus opens
            // this one. It has to be filled here for the key to move into it: AppKit asks for an
            // update only the first time the row is highlighted.
            if isOpeningWithKeyboard, let row = self.menu.highlightedItem, row.submenu === menu {
                openSubmenu(of: row, pressedAt: ProcessInfo.processInfo.systemUptime)
            }
            return
        }
        activity.hasUnseenFailure = false
        activity.isMenuOpen = true
    }

    /// Messages last until the user has seen them, so one that arrives while the menu is closed is
    /// there the next time it opens.
    func menuDidClose(_ menu: NSMenu) {
        guard menu === self.menu else {
            guard let row = openRow, row.submenu === menu else { return }
            openRow = nil
            closedRow = (row, ProcessInfo.processInfo.systemUptime)
            // When the whole menu closes, the chosen item still has to perform its action.
            Task { if activity.isMenuOpen, openRow !== row { menu.removeAllItems() } }
            return
        }
        openRow = nil
        closedRow = nil
        activity.isMenuOpen = false
        activity.messages = [:]
        rows.highlightedID = nil
    }

    private func menuItem(for item: MenuBarItem) -> NSMenuItem {
        let submenu = NSMenu(title: item.id)
        submenu.delegate = self
        submenu.autoenablesItems = false
        let menuItem = NSMenuItem(title: item.title, action: nil, keyEquivalent: "")
        menuItem.identifier = NSUserInterfaceItemIdentifier(item.id)
        menuItem.submenu = submenu
        menuItem.view = MenuBarItemHostingView(id: item.id, model: rows) { [weak self] in
            guard let self, let action = rows.items[item.id]?.control?.action else { return }
            perform(action)
        } openSubmenu: { [weak self, weak menuItem] pressedAt in
            guard let self, let menuItem else { return }
            openSubmenu(of: menuItem, pressedAt: pressedAt)
        }
        return menuItem
    }

    /// A press on a row whose submenu is open has already closed it, so that click has nothing left to do.
    private func openSubmenu(of row: NSMenuItem, pressedAt: TimeInterval) {
        guard let submenu = row.submenu, row !== openRow else { return }
        if let closedRow, closedRow.item === row, closedRow.at >= pressedAt { return }
        let id = submenu.title, snapshot = snapshot()
        // One that was filled but never opened, as VoiceOver can ask for, would open on hover.
        openRow?.submenu?.removeAllItems()
        openRow = row
        submenu.items = MenuBarRenderer(perform: performMenuAction).items(
            for: MenuBarContent.submenu(forItem: id, in: snapshot, activity: recentActivity(forItem: id, in: snapshot))
        )
    }

    private var isOpeningWithKeyboard: Bool {
        guard let event = NSApplication.shared.currentEvent, event.type == .keyDown else { return false }
        guard let key = event.specialKey else { return event.charactersIgnoringModifiers == " " }
        return key == .rightArrow || key == .carriageReturn || key == .enter
    }

    private var performMenuAction: (MenuBarAction) -> Void {
        { [weak self] in self?.perform($0) }
    }

    // MARK: - Icon

    private enum Icon: Equatable, Sendable {
        case idle, working, confirming, attention(String)
    }

    private struct State: Sendable {
        var items: [String: MenuBarItem]
        var icon: Icon
    }

    private func state() -> State {
        let items = MenuBarContent.groups(for: snapshot()).joined()
        let icon: Icon = if activity.isConfirming {
            .confirming
        } else if let reason = runtimeCoordinator.attentionReason {
            .attention(reason)
        } else if activity.hasUnseenFailure {
            .attention("the last action failed")
        } else if items.contains(where: { $0.status == .working }) {
            .working
        } else {
            .idle
        }
        return State(items: Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) }), icon: icon)
    }

    /// The Quorra glyph: dimmed while something is under way, with a badge while something needs the
    /// user, and briefly a tick after a copy. All are template images, so macOS tints them.
    private func showIcon(_ icon: Icon) {
        guard let button = statusItem?.button else { return }
        let image: NSImage
        var description = "Quorra"
        switch icon {
        case .idle:
            image = NSImage(resource: .quorraMenuBarIcon)
        case .working:
            image = NSImage(resource: .quorraMenuBarIcon)
            description = "Quorra, working"
        case .confirming:
            image = NSImage(systemSymbolName: "checkmark", accessibilityDescription: nil) ?? NSImage(resource: .quorraMenuBarIcon)
            description = "Quorra, done"
        case .attention(let reason):
            image = NSImage(resource: .quorraMenuBarIconAttention)
            description = "Quorra, \(reason)"
        }
        image.accessibilityDescription = description
        button.image = image
        button.appearsDisabled = icon == .working
    }

    // MARK: - Content

    private func snapshot() -> MenuBarSnapshot {
        var snapshot = MenuBarSnapshot()
        snapshot.endpoints = fetch(sortedBy: \IMDSEndpointDefinition.name).map { definition in
            .init(
                id: definition.stableIDString, name: definition.name, profileName: definition.profileName,
                bindAddress: definition.bindAddress, port: definition.port,
                state: imdsModel.state(forEndpointID: definition.stableIDString),
                sessionNeedingSignIn: definition.profile.flatMap(sessionNeedingSignIn),
                canRepair: DefaultIMDSEndpoint.matches(definition)
                    && IMDSProxyControllerError.canRepair(imdsModel.state(forEndpointID: definition.stableIDString).failureMessage)
            )
        }
        snapshot.profileChoices = runtimeCoordinator.endpointProfileChoices
        snapshot.sessions = fetch(sortedBy: \SessionDefinition.name).map { session in
            .init(
                name: session.name, status: credentialsModel.status[session.name] ?? .signedOut,
                userCode: credentialsModel.inFlight[session.name]?.userCode
            )
        }
        snapshot.vpns = fetch(sortedBy: \ClientVPNProfileDefinition.name).map { profile in
            .init(
                id: profile.stableIDString, name: profile.name, isFavorite: profile.isFavorite,
                status: clientVPNController.status(for: profile.stableID),
                hasSavedSignIn: clientVPNController.savedSignIn(for: profile.stableID) != nil
            )
        }
        snapshot.vpnAddress = clientVPNController.tunnel?.address
        snapshot.databases = fetch(sortedBy: \DatabaseConnectionDefinition.name).map { connection in
            let draft = connection.draft
            return .init(
                id: connection.stableIDString, name: connection.name, isFavorite: connection.isFavorite,
                localPort: connection.localPort, localURL: draft.localURL, clientCommand: draft.clientCommand,
                hasLocalPassword: draft.localAuthentication == .generatedPassword,
                vpnID: connection.clientVPN?.stableIDString,
                status: databaseModel.status(for: connection.stableID),
                isWorking: databaseModel.workingConnectionIDs.contains(connection.stableID),
                isTesting: activity.testingDatabaseIDs.contains(connection.stableIDString)
            )
        }
        snapshot.waitingForSignIn = activity.waitingForSignIn
        snapshot.messages = activity.messages
        return snapshot
    }

    private func fetch<Model: PersistentModel>(sortedBy name: KeyPath<Model, String> & Sendable) -> [Model] {
        (try? context.fetch(FetchDescriptor(sortBy: [SortDescriptor(name)]))) ?? []
    }

    private func sessionNeedingSignIn(for profile: ProfileDefinition) -> String? {
        guard case .needsSignIn(let session) = credentialsModel.readiness(for: profile) else { return nil }
        return session
    }

    /// The newest requests or events, as single lines, for the item whose submenu is opening.
    private func recentActivity(forItem id: String, in snapshot: MenuBarSnapshot) -> [String] {
        func line(_ date: Date, _ parts: String...) -> String {
            ([date.formatted(date: .omitted, time: .standard)] + parts).joined(separator: "  ")
        }
        if let endpoint = snapshot.endpoints.first(where: { MenuBarContent.itemID($0) == id }) {
            if let live = imdsModel.runtimeInfo(forEndpointID: endpoint.id)?.activity, !live.isEmpty {
                return live.prefix(10).map { line($0.timestamp, $0.path, String($0.status)) }
            }
            let endpointID = endpoint.id
            var descriptor = FetchDescriptor<IMDSEndpointLogEntry>(
                predicate: #Predicate { $0.endpointIDString == endpointID }, sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
            )
            descriptor.fetchLimit = 10
            return ((try? context.fetch(descriptor)) ?? []).map { line($0.timestamp, $0.path, String($0.statusCode)) }
        }
        if let database = snapshot.databases.first(where: { MenuBarContent.itemID($0) == id }) {
            databaseModel.flushLog()
            let connectionID = database.id
            var descriptor = FetchDescriptor<DatabaseConnectionLogEntry>(
                predicate: #Predicate { $0.connectionIDString == connectionID }, sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
            )
            descriptor.fetchLimit = 10
            return ((try? context.fetch(descriptor)) ?? []).map { line($0.timestamp, $0.title) }
        }
        return []
    }

    // MARK: - Actions

    private func perform(_ action: MenuBarAction) {
        switch action {
        case .startEndpoint(let id):
            guard let definition = endpoint(id) else { return }
            attempt(MenuBarContent.endpointItemID(id), signingInFor: definition.profile) { [runtimeCoordinator] in
                try await runtimeCoordinator.startEndpoint(definition)
            }
        case .stopEndpoint(let id):
            guard let definition = endpoint(id) else { return }
            cancelAttempt(MenuBarContent.endpointItemID(id))
            Task { await runtimeCoordinator.stopEndpoint(definition) }
        case .restartEndpoint(let id):
            guard let definition = endpoint(id) else { return }
            attempt(MenuBarContent.endpointItemID(id), signingInFor: definition.profile) { [imdsModel, runtimeCoordinator] in
                imdsModel.stopEndpoint(forEndpointID: id)
                try await runtimeCoordinator.startEndpoint(definition)
            }
        case .repairDefaultEndpoint:
            Task { await runtimeCoordinator.repairDefaultEndpoint() }
        case .serveProfile(let name, let id):
            serveProfile(name, endpointID: id)

        case .copyCredentials(let part, let profileName):
            guard let profile = profile(profileName) else { return }
            attempt(MenuBarContent.endpointItemID(DefaultIMDSEndpoint.stableIDString), signingInFor: profile) { [self] in
                let credentials = try await credentials(for: profile, renewing: false)
                copy(part.text(from: credentials))
            }
        case .renewCredentials(let profileName):
            guard let profile = profile(profileName) else { return }
            attempt(MenuBarContent.endpointItemID(DefaultIMDSEndpoint.stableIDString), signingInFor: profile) { [self] in
                _ = try await credentials(for: profile, renewing: true)
                activity.confirm()
            }

        case .signIn(let name):
            menu.cancelTracking()
            attempt(MenuBarContent.sessionItemID(name)) { [runtimeCoordinator] in
                if case .failed(let error) = await runtimeCoordinator.signInAndWait(to: name) { throw error }
            }
        case .cancelSignIn(let name):
            Task { await credentialsModel.cancelSignIn(sessionName: name) }
        case .openSignInPage(let name):
            runtimeCoordinator.openAuthenticationPage(for: name)
        case .refreshSession(let name):
            Task { await credentialsModel.refreshNow(sessionName: name) }
        case .signOut(let name):
            Task { await credentialsModel.signOut(sessionName: name) }

        case .connectVPN(let id):
            connectVPN(id, signInAgain: false)
        case .signInToVPNAgain(let id):
            connectVPN(id, signInAgain: true)
        case .disconnectVPN:
            Task { await clientVPNController.disconnect() }

        case .startDatabase(let id):
            guard let connection = database(id) else { return }
            attempt(MenuBarContent.databaseItemID(id), signingInFor: awsProfile(for: connection), describe: Self.describeDatabaseError) { [databaseModel] in
                try await databaseModel.start(connection)
            }
        case .stopDatabase(let id):
            guard let connection = database(id) else { return }
            cancelAttempt(MenuBarContent.databaseItemID(id))
            Task { await databaseModel.stop(connection.stableID) }
        case .testDatabase(let id):
            guard let connection = database(id) else { return }
            attempt(MenuBarContent.databaseItemID(id), signingInFor: awsProfile(for: connection), describe: Self.describeDatabaseError) { [activity, databaseModel] in
                activity.testingDatabaseIDs.insert(id)
                defer { activity.testingDatabaseIDs.remove(id) }
                try await databaseModel.test(connection)
                activity.messages[MenuBarContent.databaseItemID(id)] = connection.draft.tlsMode == .verified
                    ? "Verified TLS and database sign-in succeeded."
                    : "Database sign-in succeeded. Upstream TLS is off."
                activity.confirm()
            }
        case .copyDatabasePassword(let id):
            guard let connection = database(id) else { return }
            attempt(MenuBarContent.databaseItemID(id)) { [self] in copy(try await databaseModel.localPassword(for: connection)) }

        case .copy(let value):
            copy(value)

        case .showProfile(let name):
            show(.profile(name: name))
        case .showEndpoint(let id):
            show(.imds(endpointID: id))
        case .showSession(let name):
            show(.session(name: name))
        case .showVPN(let id):
            show(.clientVPN(id: id))
        case .showDatabase(let id):
            show(.databaseConnection(id: id))

        case .new(let object):
            openForm(object.form)
        case .importVPN:
            chooseFile(.openVPNProfile) { .importVPN($0) }
        case .importDatabase:
            chooseFile(.json) { .importDatabase($0) }
        case .edit(let object):
            openForm(object.form)
        case .delete(let object):
            confirmDeletion(of: object)

        case .openQuorra:
            menu.cancelTracking()
            presentMainWindow()
        case .openSettings:
            presentationController.prepareForInteractivePresentation()
            sceneActions.showSettings()
            NSApplication.shared.activate()
        case .quit:
            presentationController.terminate()
        }
    }

    private func openForm(_ form: QuorraForm) {
        presentationController.prepareForInteractivePresentation()
        sceneActions.openForm(form)
        NSApplication.shared.activate()
    }

    private func chooseFile(_ type: UTType, _ form: @escaping (URL) -> QuorraForm) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [type]
        NSApplication.shared.activate()
        panel.begin { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            self?.openForm(form(url))
        }
    }

    private func confirmDeletion(of object: MenuBarAction.Object) {
        guard let item = listItem(for: object) else { return }
        let alert = NSAlert()
        alert.messageText = item.deletionTitle
        alert.informativeText = item.deletionMessage
        alert.addButton(withTitle: item.deletionButtonTitle).hasDestructiveAction = true
        alert.addButton(withTitle: "Cancel")
        NSApplication.shared.activate()
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let deletion = ObjectDeletion(
            modelContext: context, imdsModel: imdsModel, databaseModel: databaseModel, vpnController: clientVPNController, vpnSecrets: clientVPNSecrets
        )
        attempt(object.itemID) { try await deletion.delete(item) }
    }

    private func listItem(for object: MenuBarAction.Object) -> ObjectListItem? {
        switch object {
        case .session(let name):
            (try? IdentityStore.session(named: name, in: context)).map { .session(SessionListItem($0)) }
        case .profile(let name):
            profile(name).map { .profile(ProfileListItem($0)) }
        case .endpoint(let id):
            endpoint(id).map { .imds(IMDSEndpointListItem($0, state: imdsModel.state(forEndpointID: id))) }
        case .vpn(let id):
            vpn(id).map { .clientVPN(ClientVPNListItem($0, status: clientVPNController.status(for: $0.stableID))) }
        case .database(let id):
            database(id).map { .databaseConnection(DatabaseConnectionListItem($0, state: databaseModel.status(for: $0.stableID).state)) }
        }
    }

    /// Choosing a profile for this Mac also turns its endpoint on. Any other endpoint stays as it is,
    /// so one that is off needs no sign-in yet.
    private func serveProfile(_ name: String, endpointID id: String) {
        guard let definition = endpoint(id), let profile = profile(name) else { return }
        let isDefault = DefaultIMDSEndpoint.matches(definition), isOn = imdsModel.state(forEndpointID: id).isActive
        guard definition.profileName != name || (isDefault && !isOn) else { return }
        attempt(MenuBarContent.endpointItemID(id), signingInFor: isDefault || isOn ? profile : nil) { [imdsModel, runtimeCoordinator] in
            if definition.profileName != name {
                try await runtimeCoordinator.switchEndpointProfile(definition, to: name)
            }
            if isDefault, !imdsModel.state(forEndpointID: id).isActive {
                try await runtimeCoordinator.startEndpoint(definition)
            }
        }
    }

    private func connectVPN(_ id: String, signInAgain: Bool) {
        guard let profile = vpn(id) else { return }
        attempt(MenuBarContent.vpnItemID(id)) { [clientVPNController, clientVPNSecrets] in
            try await clientVPNController.connect(profile, secrets: clientVPNSecrets, signInAgain: signInAgain)
        }
    }

    /// Runs an action for an item, first signing in to the session `profile` needs. A failure becomes
    /// the item's subtitle, because the user may never open Quorra's window.
    private func attempt(
        _ itemID: String, signingInFor profile: ProfileDefinition? = nil,
        describe: @escaping (any Error) -> String = { $0.localizedDescription }, _ operation: @escaping () async throws -> Void
    ) {
        activity.messages[itemID] = nil
        activity.tasks[itemID]?.cancel()
        let session = profile.flatMap { profile in
            credentialsModel.readiness(for: profile) == .signingIn ? profile.session?.name : sessionNeedingSignIn(for: profile)
        }
        if let session {
            activity.waitingForSignIn[itemID] = session
            menu.cancelTracking()
        }
        activity.tasks[itemID] = Task { [activity, runtimeCoordinator] in
            do {
                if let session {
                    let result = await runtimeCoordinator.signInAndWait(to: session)
                    guard !Task.isCancelled else { return }
                    activity.waitingForSignIn[itemID] = nil
                    switch result {
                    case .succeeded: break
                    case .cancelled: return
                    case .failed(let error): throw error
                    }
                }
                try await operation()
            } catch is CancellationError {
            } catch {
                guard !Task.isCancelled else { return }
                activity.messages[itemID] = describe(error)
                activity.hasUnseenFailure = !activity.isMenuOpen
            }
        }
    }

    /// Turning an item off while it waits for a sign-in cancels the sign-in, unless another item waits for it too.
    private func cancelAttempt(_ itemID: String) {
        activity.messages[itemID] = nil
        activity.tasks.removeValue(forKey: itemID)?.cancel()
        guard let session = activity.waitingForSignIn.removeValue(forKey: itemID),
              !activity.waitingForSignIn.values.contains(session) else { return }
        Task { await credentialsModel.cancelSignIn(sessionName: session) }
    }

    private func credentials(for profile: ProfileDefinition, renewing: Bool) async throws -> RoleCredentials {
        guard let coordinates = profile.credentialCoordinates else { throw AppRuntimeOperationError.profileNotFound(profile.name) }
        let fetch = renewing ? credentialsModel.renewCredentials : credentialsModel.liveCredentials
        return try await fetch(coordinates.session, coordinates.account, coordinates.role, coordinates.region)
    }

    /// The proxy's own wording for a failed start or test, unless the VPN it needs was the problem.
    private static func describeDatabaseError(_ error: any Error) -> String {
        error is ClientVPNProfileError ? error.localizedDescription : ProxyCoordinator.message(error)
    }

    private func awsProfile(for connection: DatabaseConnectionDefinition) -> ProfileDefinition? {
        connection.authentication == .awsIAM ? connection.profile : nil
    }

    private func profile(_ name: String) -> ProfileDefinition? {
        try? IdentityStore.profile(named: name, in: context)
    }

    private func endpoint(_ id: String) -> IMDSEndpointDefinition? {
        fetch(sortedBy: \IMDSEndpointDefinition.name).first { $0.stableIDString == id }
    }

    private func vpn(_ id: String) -> ClientVPNProfileDefinition? {
        fetch(sortedBy: \ClientVPNProfileDefinition.name).first { $0.stableIDString == id }
    }

    private func database(_ id: String) -> DatabaseConnectionDefinition? {
        fetch(sortedBy: \DatabaseConnectionDefinition.name).first { $0.stableIDString == id }
    }

    private func show(_ selection: DetailSelection) {
        notificationCoordinator.requestOpen(selection)
        presentMainWindow()
    }

    private func presentMainWindow() {
        presentationController.prepareForInteractivePresentation()
        sceneActions.openMainWindow()
        NSApplication.shared.activate()
    }

    private func copy(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
        activity.confirm()
    }
}

/// What the menu's own actions are doing, beyond what the running models already publish.
@Observable
private final class MenuBarActivity {
    var waitingForSignIn: [String: String] = [:]
    var messages: [String: String] = [:]
    var testingDatabaseIDs: Set<String> = []
    var hasUnseenFailure = false
    private(set) var isConfirming = false
    @ObservationIgnored var isMenuOpen = false
    @ObservationIgnored var tasks: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var confirmation: Task<Void, Never>?

    /// Shows a tick in the menu bar for a moment, because the menu closes when something is copied.
    func confirm() {
        isConfirming = true
        confirmation?.cancel()
        confirmation = Task {
            try? await Task.sleep(for: .seconds(1.2))
            guard !Task.isCancelled else { return }
            isConfirming = false
        }
    }
}

private extension MenuBarAction.NewObject {
    var form: QuorraForm {
        switch self {
        case .session: .newSession
        case .profile: .newProfile
        case .endpoint: .newEndpoint
        case .database: .newDatabase
        case .databaseCredential: .newDatabaseCredential
        }
    }
}

private extension MenuBarAction.Object {
    var form: QuorraForm {
        switch self {
        case .session(let name): .editSession(name)
        case .profile(let name): .editProfile(name)
        case .endpoint(let id): .editEndpoint(id)
        case .vpn(let id): .editVPN(id)
        case .database(let id): .editDatabase(id)
        }
    }

    /// The menu item that shows a message about this object. Profiles are listed under this Mac's.
    var itemID: String {
        switch self {
        case .session(let name): MenuBarContent.sessionItemID(name)
        case .profile: MenuBarContent.endpointItemID(DefaultIMDSEndpoint.stableIDString)
        case .endpoint(let id): MenuBarContent.endpointItemID(id)
        case .vpn(let id): MenuBarContent.vpnItemID(id)
        case .database(let id): MenuBarContent.databaseItemID(id)
        }
    }
}

private extension MenuBarAction.CredentialPart {
    func text(from credentials: RoleCredentials) -> String {
        switch self {
        case .environment(let shell):
            shell.script(
                accessKeyId: credentials.accessKeyId, secretAccessKey: credentials.secretAccessKey,
                sessionToken: credentials.sessionToken, region: credentials.region
            )
        case .accessKey: credentials.accessKeyId
        case .secretKey: credentials.secretAccessKey
        case .sessionToken: credentials.sessionToken
        }
    }
}

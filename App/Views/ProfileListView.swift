import SwiftUI
import DatabaseProxy
import QuorraAppLogic
import SwiftData
import UniformTypeIdentifiers

struct ObjectListView: View {
    @Binding var sourceSelection: SourceSelection
    @Binding var detailSelection: DetailSelection?
    @Binding var searchText: String
    @Environment(IMDSModel.self) private var imdsModel
    @Environment(CredentialsModel.self) private var credentialsModel
    @Environment(DatabaseModel.self) private var databaseModel
    @Environment(ClientVPNController.self) private var vpnController
    @Environment(\.clientVPNSecrets) private var vpnSecrets
    @Environment(\.modelContext) private var modelContext
    @Query private var sessionDefinitions: [SessionDefinition]
    @Query private var profileDefinitions: [ProfileDefinition]
    @Query private var endpointDefinitions: [IMDSEndpointDefinition]
    @Query private var vpnProfiles: [ClientVPNProfileDefinition]
    @Query private var databaseConnections: [DatabaseConnectionDefinition]
    @Query private var databaseCredentials: [DatabaseCredentialDefinition]

    @State private var presentedSheet: CreationSheet?
    @State private var pendingDeletion: ObjectListItem?
    @State private var deletionError: String?
    @State private var isImportingConnection = false
    @State private var isImportingVPN = false
    @State private var importError: String?
    @FocusState private var isListFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            listContent
                .frame(maxHeight: .infinity)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    objectMutationBar
                }
        }
        .task(id: profileDefinitions.compactMap { $0.credentialCoordinates?.key }) {
            // Observe every profile's status once, so the first frame of a profile's detail
            // already knows it is ready instead of drawing "Checking" and then redrawing
            // (post-1.0 D3). Both calls return at once for entries already cached, and the
            // event stream keeps the entries fresh (D30).
            for profile in profileDefinitions {
                guard let coordinates = profile.credentialCoordinates else { continue }
                await credentialsModel.observeStatus(forSession: coordinates.session)
                await credentialsModel.observeProfileStatus(
                    forSession: coordinates.session,
                    accountId: coordinates.account,
                    roleName: coordinates.role
                )
            }
        }
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .session:
                AddSessionSheet(existingNames: Set(sessionDefinitions.map(\.name))) { session in
                    try modelContext.insertAndSave(session)
                    select(.sessions, .session(name: session.name))
                }
            case .profile:
                AddProfileSheet(
                    existingNames: Set(profileDefinitions.map(\.name)),
                    sessions: sortedSessions
                ) { profile in
                    try modelContext.insertAndSave(profile)
                    select(.profiles, .profile(name: profile.name))
                }
            case .imdsEndpoint:
                IMDSEndpointEditorSheet(
                    mode: .create,
                    existingNames: Set(endpointDefinitions.map(\.name)),
                    usedPorts: Set(endpointDefinitions.map(\.port)),
                    profiles: eligibleProfiles
                ) { draft in
                    let endpoint = draft.makeEndpoint()
                    try modelContext.insertAndSave(endpoint)
                    select(.imdsEndpoints, .imds(endpointID: endpoint.stableIDString))
                }
            case .clientVPN(let imported):
                ClientVPNEditorSheet(mode: .add(imported.profile, fileName: imported.fileName)) { vpn in
                    select(.clientVPN, .clientVPN(id: vpn.stableIDString))
                }
            case .databaseConnection(let imported):
                DatabaseConnectionEditorSheet(existing: nil, imported: imported) { connection in
                    select(.databaseConnections, .databaseConnection(id: connection.stableIDString))
                }
            case .databaseCredential:
                DatabaseCredentialEditorSheet(existing: nil) { credential in
                    select(.databaseCredentials, .databaseCredential(id: credential.stableIDString))
                }
            }
        }
        .fileImporter(isPresented: $isImportingConnection, allowedContentTypes: [.json]) { result in
            importConnection(result)
        }
        .confirmationDialog(
            pendingDeletion?.deletionTitle ?? "Remove item?",
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let pendingDeletion {
                Button(pendingDeletion.deletionButtonTitle, role: .destructive) {
                    delete(pendingDeletion)
                }
            }
            Button("Cancel", role: .cancel) { pendingDeletion = nil }
        } message: {
            if let pendingDeletion {
                Text(pendingDeletion.deletionMessage)
            }
        }
        .alert(
            "Couldn't delete",
            isPresented: Binding(
                get: { deletionError != nil },
                set: { if !$0 { deletionError = nil } }
            )
        ) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(deletionError ?? "")
        }
        .alert(
            "Couldn't import the VPN profile",
            isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )
        ) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(importError ?? "")
        }
    }

    private func importVPN(_ result: Result<URL, any Error>) {
        Task {
            do {
                let url = try result.get()
                presentedSheet = .clientVPN(try await ImportedClientVPN(url: url))
            } catch {
                importError = error.localizedDescription
            }
        }
    }

    private func importConnection(_ result: Result<URL, any Error>) {
        Task {
            do {
                presentedSheet = .databaseConnection(try await ImportedConnection(url: try result.get(), in: modelContext))
            } catch is CancellationError {
            } catch {
                deletionError = ConnectionImportError.message(error)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(isSearching ? "Searching" : sourceSelection.title)
                .font(.headline.weight(.semibold))
                .lineLimit(1)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    /// The list, with the VPN profile importer here rather than beside the connection importer:
    /// SwiftUI presents only one `fileImporter` per view.
    private var listContent: some View {
        listRows
            .fileImporter(isPresented: $isImportingVPN, allowedContentTypes: [.openVPNProfile]) { result in
                importVPN(result)
            }
    }

    @ViewBuilder private var listRows: some View {
        if visibleItems.isEmpty {
            emptyState
        } else {
            ScrollViewReader { proxy in
                List(selection: $detailSelection) {
                    if isSearching {
                        if !filteredSessionItems.isEmpty {
                            Section("Sessions") {
                                ForEach(filteredSessionItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                        if !filteredProfileItems.isEmpty {
                            Section("Profiles") {
                                ForEach(filteredProfileItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                        if !filteredIMDSItems.isEmpty {
                            Section("IMDS Endpoints") {
                                ForEach(filteredIMDSItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                        if !filteredVPNItems.isEmpty {
                            Section("Client VPN") {
                                ForEach(filteredVPNItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                        if !filteredConnectionItems.isEmpty {
                            Section("Database Connections") {
                                ForEach(filteredConnectionItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                        if !filteredCredentialItems.isEmpty {
                            Section("Database Credentials") {
                                ForEach(filteredCredentialItems, id: \.detailSelection) { item in
                                    ObjectListRow(item: item)
                                        .tag(item.detailSelection)
                                }
                            }
                        }
                    } else {
                        ForEach(visibleItems, id: \.detailSelection) { item in
                            ObjectListRow(item: item)
                                .tag(item.detailSelection)
                        }
                    }
                }
                .focusable()
                .focused($isListFocused)
                .focusEffectDisabled()
                .simultaneousGesture(TapGesture().onEnded { isListFocused = true })
                .onMoveCommand { direction in
                    guard let next = adjacentSelection(direction) else { return }
                    detailSelection = next
                    proxy.scrollTo(next)
                }
            }
        }
    }

    /// The row the arrow keys move to, in the order the list shows its rows.
    private func adjacentSelection(_ direction: MoveCommandDirection) -> DetailSelection? {
        let rows = visibleItems.map(\.detailSelection)
        guard let current = detailSelection, let index = rows.firstIndex(of: current) else {
            return direction == .up ? rows.last : rows.first
        }
        switch direction {
        case .up:
            return rows[max(index - 1, 0)]
        case .down:
            return rows[min(index + 1, rows.count - 1)]
        default:
            return nil
        }
    }

    private var objectMutationBar: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 0) {
                if let defaultCreationSheet {
                    Button {
                        presentedSheet = defaultCreationSheet
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: 18, height: 18)
                    }
                    .frame(width: 26, height: 26)
                    .contentShape(.rect)
                    .disabled(isCreationDisabled(defaultCreationSheet))
                    .help(creationHelp(for: defaultCreationSheet))
                } else {
                    Menu {
                        creationMenu
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: 18, height: 18)
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .frame(width: 26, height: 26)
                    .contentShape(.rect)
                    .help("Add an item")
                }

                Rectangle()
                    .fill(Color.secondary.opacity(0.16))
                    .frame(width: 1, height: 14)

                Button {
                    if let selectedItem {
                        pendingDeletion = selectedItem
                    }
                } label: {
                    Image(systemName: "minus")
                        .frame(width: 18, height: 18)
                }
                .frame(width: 26, height: 26)
                .contentShape(.rect)
                .disabled(!canDeleteSelectedItem)
                .help(removeHelp)

                Spacer(minLength: 0)
            }
            .buttonStyle(.borderless)
            .controlSize(.small)
            .padding(.horizontal, 8)
            .frame(height: 26)
        }
        .background(.bar)
    }

    @ViewBuilder private var creationMenu: some View {
        Button {
            presentedSheet = .session
        } label: {
            Label("New Session", systemImage: "cloud")
        }

        Button {
            presentedSheet = .profile
        } label: {
            Label("New Profile", systemImage: "key")
        }
        .disabled(isCreationDisabled(.profile))

        Button {
            presentedSheet = .imdsEndpoint
        } label: {
            Label("New IMDS Endpoint", systemImage: "antenna.radiowaves.left.and.right")
        }
        .disabled(isCreationDisabled(.imdsEndpoint))

        Divider()

        Button {
            isImportingVPN = true
        } label: {
            Label("Import Client VPN Profile…", systemImage: "network.badge.shield.half.filled")
        }

        Divider()

        Button {
            presentedSheet = .databaseConnection(nil)
        } label: {
            Label("New Database Connection", systemImage: "cylinder.split.1x2")
        }

        Button {
            isImportingConnection = true
        } label: {
            Label("Import Database Connection…", systemImage: "square.and.arrow.down")
        }

        Button {
            presentedSheet = .databaseCredential
        } label: {
            Label("New Database Credential", systemImage: "person.badge.key")
        }
    }

    private var defaultCreationSheet: CreationSheet? {
        switch sourceSelection {
        case .sessions:
            .session
        case .profiles:
            .profile
        case .imdsEndpoints:
            .imdsEndpoint
        case .clientVPN, .databaseConnections:
            nil
        case .databaseCredentials:
            .databaseCredential
        }
    }

    private func isCreationDisabled(_ sheet: CreationSheet) -> Bool {
        switch sheet {
        case .session:
            false
        case .profile:
            sessionDefinitions.isEmpty
        case .imdsEndpoint:
            eligibleProfiles.isEmpty
        case .clientVPN, .databaseConnection, .databaseCredential:
            false
        }
    }

    private func creationHelp(for sheet: CreationSheet) -> String {
        switch sheet {
        case .session:
            return "New Session"
        case .profile:
            return sessionDefinitions.isEmpty ? "Add a session before adding profiles." : "New Profile"
        case .imdsEndpoint:
            return eligibleProfiles.isEmpty ? "Add a profile before adding IMDS endpoints." : "New IMDS Endpoint"
        case .clientVPN:
            return "Import Client VPN Profile"
        case .databaseConnection:
            return "New Database Connection"
        case .databaseCredential:
            return "New Database Credential"
        }
    }

    @ViewBuilder private var emptyState: some View {
        if isSearching {
            ContentUnavailableView.search(text: searchText)
        } else {
            ContentUnavailableView(
                "No Items",
                systemImage: sourceSelection.emptySystemImage,
                description: Text(sourceSelection.emptyDescription)
            )
        }
    }

    private var sortedSessions: [SessionDefinition] {
        sessionDefinitions.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    /// `default` first, then by name, matching the AWS CLI's own ordering.
    private var sortedProfiles: [ProfileDefinition] {
        profileDefinitions.sorted { lhs, rhs in
            let lhsDefault = lhs.name == "default"
            let rhsDefault = rhs.name == "default"
            if lhsDefault != rhsDefault { return lhsDefault }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }

    private var eligibleProfiles: [ProfileDefinition] {
        sortedProfiles.filter { $0.session != nil }
    }

    private var sessionItems: [ObjectListItem] {
        sortedSessions.map {
            .session(SessionListItem($0))
        }
    }

    private var profileItems: [ObjectListItem] {
        sortedProfiles.map {
            .profile(ProfileListItem($0))
        }
    }

    private var imdsItems: [ObjectListItem] {
        endpointDefinitions.map { definition in
            IMDSEndpointListItem(definition, state: imdsModel.state(forEndpointID: definition.stableIDString))
        }
            .sorted {
                if $0.isDefault != $1.isDefault {
                    return $0.isDefault
                }
                return $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
            .map { .imds($0) }
    }

    private var vpnItems: [ObjectListItem] {
        vpnProfiles
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map { .clientVPN(ClientVPNListItem($0, status: vpnController.status(for: $0.stableID))) }
    }

    private var connectionItems: [ObjectListItem] {
        databaseConnections
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map { .databaseConnection(DatabaseConnectionListItem($0, state: databaseModel.status(for: $0.stableID).state)) }
    }

    private var credentialItems: [ObjectListItem] {
        databaseCredentials
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map {
                .databaseCredential(DatabaseCredentialListItem(id: $0.stableIDString, name: $0.name, username: $0.username,
                                                               connectionCount: $0.connections.count))
            }
    }

    private var filteredVPNItems: [ObjectListItem] {
        filtered(vpnItems)
    }

    private var filteredConnectionItems: [ObjectListItem] {
        filtered(connectionItems)
    }

    private var filteredCredentialItems: [ObjectListItem] {
        filtered(credentialItems)
    }

    private var filteredSessionItems: [ObjectListItem] {
        filtered(sessionItems)
    }

    private var filteredProfileItems: [ObjectListItem] {
        filtered(profileItems)
    }

    private var filteredIMDSItems: [ObjectListItem] {
        filtered(imdsItems)
    }

    /// Search spans every source, so a match is found whichever source is selected.
    private var sourceItems: [ObjectListItem] {
        if isSearching {
            return sessionItems + profileItems + imdsItems + vpnItems + connectionItems + credentialItems
        }
        switch sourceSelection {
        case .sessions:
            return sessionItems
        case .profiles:
            return profileItems
        case .imdsEndpoints:
            return imdsItems
        case .clientVPN:
            return vpnItems
        case .databaseConnections:
            return connectionItems
        case .databaseCredentials:
            return credentialItems
        }
    }

    private var visibleItems: [ObjectListItem] {
        if isSearching {
            return filteredSessionItems + filteredProfileItems + filteredIMDSItems + filteredVPNItems + filteredConnectionItems + filteredCredentialItems
        }
        switch sourceSelection {
        case .sessions:
            return filteredSessionItems
        case .profiles:
            return filteredProfileItems
        case .imdsEndpoints:
            return filteredIMDSItems
        case .clientVPN:
            return filteredVPNItems
        case .databaseConnections:
            return filteredConnectionItems
        case .databaseCredentials:
            return filteredCredentialItems
        }
    }

    private func filtered(_ items: [ObjectListItem]) -> [ObjectListItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return items }
        return items.filter {
            $0.searchText.localizedCaseInsensitiveContains(query)
        }
    }

    private var selectedItem: ObjectListItem? {
        guard let detailSelection else { return nil }
        return sourceItems.first { $0.detailSelection == detailSelection }
    }

    private var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var subtitle: String {
        if isSearching {
            return "\(visibleItems.count) \(visibleItems.count == 1 ? "result" : "results")"
        }

        let count = sourceItems.count
        return "\(count) \(count == 1 ? "item" : "items")"
    }

    private var canDeleteSelectedItem: Bool {
        guard let selectedItem else { return false }
        switch selectedItem {
        case .session, .profile, .databaseConnection:
            return true
        case .imds(let endpoint):
            return !endpoint.isDefault
        case .clientVPN(let vpn):
            return vpn.usedBy.isEmpty
        case .databaseCredential(let credential):
            return credential.connectionCount == 0
        }
    }

    private var removeHelp: String {
        guard let selectedItem else { return "Select an item to remove." }
        switch selectedItem {
        case .session:
            return "Delete selected session"
        case .profile:
            return "Delete selected profile"
        case .imds(let endpoint):
            return endpoint.isDefault
                ? "The Default IMDS Endpoint is always available."
                : "Remove selected IMDS endpoint"
        case .clientVPN(let vpn):
            return vpn.usedBy.isEmpty
                ? "Delete selected VPN profile"
                : ClientVPNProfileError.inUse(vpn.usedBy).localizedDescription
        case .databaseConnection:
            return "Delete selected database connection"
        case .databaseCredential(let credential):
            return credential.connectionCount == 0
                ? "Delete selected database credential"
                : "Move its connections to another credential before deleting it."
        }
    }

    private func select(_ source: SourceSelection, _ detail: DetailSelection) {
        searchText = ""
        sourceSelection = source
        detailSelection = detail
    }

    private func delete(_ item: ObjectListItem) {
        pendingDeletion = nil
        let deletion = ObjectDeletion(
            modelContext: modelContext, imdsModel: imdsModel, databaseModel: databaseModel, vpnController: vpnController, vpnSecrets: vpnSecrets
        )
        Task {
            do {
                try await deletion.delete(item)
                deselect(item)
            } catch {
                deletionError = error.localizedDescription
            }
        }
    }

    /// Clears the detail after a delete succeeds; a refused delete leaves it showing where the item is used.
    private func deselect(_ item: ObjectListItem) {
        if detailSelection == item.detailSelection {
            detailSelection = nil
        }
    }
}

private enum CreationSheet: Identifiable {
    case session
    case profile
    case imdsEndpoint
    case clientVPN(ImportedClientVPN)
    case databaseConnection(ImportedConnection?)
    case databaseCredential

    var id: String {
        switch self {
        case .session: return "session"
        case .profile: return "profile"
        case .imdsEndpoint: return "imdsEndpoint"
        case .clientVPN: return "clientVPN"
        case .databaseConnection: return "databaseConnection"
        case .databaseCredential: return "databaseCredential"
        }
    }
}

private extension SourceSelection {
    var emptySystemImage: String {
        switch self {
        case .sessions:
            return "cloud"
        case .profiles:
            return "key"
        case .imdsEndpoints, .clientVPN, .databaseConnections, .databaseCredentials:
            return systemImage
        }
    }

    var emptyDescription: String {
        switch self {
        case .sessions:
            return "Add an IAM Identity Center session to see it here."
        case .profiles:
            return "Sign in to a session, then add a profile for one of its accounts."
        case .imdsEndpoints:
            return "Add an IMDS endpoint to see it here."
        case .clientVPN:
            return "Import the .ovpn file your AWS Client VPN administrator gave you, or the one from the self-service portal."
        case .databaseConnections:
            return "Add a database connection, or import a Quorra or Duck Blind connection file."
        case .databaseCredentials:
            return "Add a saved database username and password to share between connections."
        }
    }
}

#if DEBUG

#Preview("Object List - profiles") {
    ObjectListPreviewHarness(
        sourceSelection: .profiles,
        detailSelection: .profile(name: "ac:cp:org_admin")
    )
}

#Preview("Object List - searching") {
    ObjectListPreviewHarness(
        sourceSelection: .profiles,
        searchText: "ac:mgmt",
        seedsEndpointDefinition: true
    )
}

private struct ObjectListPreviewHarness: View {
    @State private var sourceSelection: SourceSelection
    @State private var detailSelection: DetailSelection?
    @State private var searchText: String
    @State private var imdsModel: IMDSModel
    private let metadataContainer: ModelContainer

    init(
        sourceSelection: SourceSelection,
        detailSelection: DetailSelection? = nil,
        searchText: String = "",
        seedsEndpointDefinition: Bool = false
    ) {
        let imdsModel = IMDSModel()
        if seedsEndpointDefinition {
            imdsModel.setState(.active(port: 9678), forEndpointID: PreviewIdentityFixtures.endpointID.uuidString)
        }

        _sourceSelection = State(initialValue: sourceSelection)
        _detailSelection = State(initialValue: detailSelection)
        _searchText = State(initialValue: searchText)
        _imdsModel = State(initialValue: imdsModel)
        metadataContainer = PreviewIdentityFixtures.makeContainer(seedsEndpoint: seedsEndpointDefinition)
    }

    var body: some View {
        NavigationSplitView {
            Text("Sources")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } content: {
            ObjectListView(
                sourceSelection: $sourceSelection,
                detailSelection: $detailSelection,
                searchText: $searchText
            )
        } detail: {
            Text("Detail")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .environment(imdsModel)
        .environment(CredentialsModel(service: PreviewIdentityCenterService()))
        .environment(DatabaseModel.preview(container: metadataContainer))
        .environment(ClientVPNController.preview())
        .environment(\.clientVPNSecrets, .preview)
        .modelContainer(metadataContainer)
        .frame(width: 860, height: 560)
    }
}

#endif

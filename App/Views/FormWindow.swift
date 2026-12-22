import QuorraAppLogic
import SwiftData
import SwiftUI

/// A form that opens in a window of its own, so the menu bar can add and edit things without the main window.
enum QuorraForm: Codable, Hashable {
    case newSession, newProfile, newEndpoint, newDatabase, newDatabaseCredential
    case importVPN(URL), importDatabase(URL)
    case editSession(String), editProfile(String), editEndpoint(String), editVPN(String), editDatabase(String)
}

struct FormWindow: View {
    let form: QuorraForm

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(IMDSModel.self) private var imdsModel
    @Query(sort: \SessionDefinition.name) private var sessions: [SessionDefinition]
    @Query private var profiles: [ProfileDefinition]
    @Query private var endpoints: [IMDSEndpointDefinition]
    @Query private var vpns: [ClientVPNProfileDefinition]
    @Query private var databases: [DatabaseConnectionDefinition]

    var body: some View {
        content
            .fixedSize(horizontal: false, vertical: true)
            .navigationTitle(title)
            .onExitCommand { dismiss() }
    }

    @ViewBuilder private var content: some View {
        switch form {
        case .newSession:
            AddSessionSheet(existingNames: Set(sessions.map(\.name))) { try modelContext.insertAndSave($0) }
        case .newProfile:
            AddProfileSheet(existingNames: Set(profiles.map(\.name)), sessions: sessions) { try modelContext.insertAndSave($0) }
        case .newEndpoint:
            endpointEditor(.create) { try modelContext.insertAndSave($0.makeEndpoint()) }
        case .newDatabase:
            DatabaseConnectionEditorSheet(existing: nil) { _ in }
        case .newDatabaseCredential:
            DatabaseCredentialEditorSheet(existing: nil) { _ in }
        case .importVPN(let url):
            ImportedForm { try await ImportedClientVPN(url: url) } content: { imported in
                ClientVPNEditorSheet(mode: .add(imported.profile, fileName: imported.fileName)) { _ in }
            }
        case .importDatabase(let url):
            ImportedForm { try await ImportedConnection(url: url, in: modelContext) } content: { imported in
                DatabaseConnectionEditorSheet(existing: nil, imported: imported) { _ in }
            }
        case .editSession(let name):
            if let session = sessions.first(where: { $0.name == name }) { EditSessionSheet(session: session) } else { missing }
        case .editProfile(let name):
            if let profile = profiles.first(where: { $0.name == name }) { EditProfileSheet(profile: profile) } else { missing }
        case .editEndpoint(let id):
            if let endpoint = endpoints.first(where: { $0.stableIDString == id }) {
                endpointEditor(.edit, draft: IMDSEndpointEditorDraft(endpoint: endpoint)) { try $0.save(to: endpoint, in: modelContext, imdsModel: imdsModel) }
            } else { missing }
        case .editVPN(let id):
            if let vpn = vpns.first(where: { $0.stableIDString == id }) { ClientVPNEditorSheet(mode: .edit(vpn)) { _ in } } else { missing }
        case .editDatabase(let id):
            if let database = databases.first(where: { $0.stableIDString == id }) { DatabaseConnectionEditorSheet(existing: database) { _ in } } else { missing }
        }
    }

    private func endpointEditor(
        _ mode: IMDSEndpointEditorSheet.Mode,
        draft: IMDSEndpointEditorDraft? = nil,
        onSave: @escaping (IMDSEndpointEditorDraft) throws -> Void
    ) -> some View {
        IMDSEndpointEditorSheet(
            mode: mode,
            existingNames: Set(endpoints.map(\.name)),
            usedPorts: Set(endpoints.map(\.port)),
            profiles: profiles.filter { $0.session != nil },
            initialDraft: draft,
            onSave: onSave
        )
    }

    private var missing: some View {
        FormUnavailable(title: "No Longer in Quorra", systemImage: "questionmark.circle", explanation: "It may have been deleted while this window was open.")
    }

    /// Names the window for the Window menu and VoiceOver; the form has its own heading.
    private var title: String {
        switch form {
        case .newSession: "Add Session"
        case .newProfile: "Add Profile"
        case .newEndpoint: "Add IMDS Endpoint"
        case .newDatabase, .importDatabase: "Add Database Connection"
        case .newDatabaseCredential: "Add Database Credential"
        case .importVPN: "Add VPN Profile"
        case .editSession(let name), .editProfile(let name): "Edit \(name)"
        case .editEndpoint: "Edit IMDS Endpoint"
        case .editVPN: "Edit VPN Profile"
        case .editDatabase: "Edit Database Connection"
        }
    }
}

/// Reads the file the user picked, then shows the form it fills in.
private struct ImportedForm<Value, Content: View>: View {
    let load: () async throws -> Value
    @ViewBuilder let content: (Value) -> Content

    @State private var value: Value?
    @State private var failure: String?

    var body: some View {
        if let value {
            content(value)
        } else if let failure {
            FormUnavailable(title: "Couldn't Import the File", systemImage: "exclamationmark.triangle", explanation: failure)
        } else {
            ProgressView()
                .frame(width: 420, height: 220)
                .task {
                    do {
                        value = try await load()
                    } catch is CancellationError {
                    } catch {
                        failure = error.localizedDescription
                    }
                }
        }
    }
}

private struct FormUnavailable: View {
    let title: String
    let systemImage: String
    let explanation: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(explanation)
        } actions: {
            Button("Close") { dismiss() }
                .keyboardShortcut(.cancelAction)
        }
        .frame(width: 420, height: 240)
    }
}

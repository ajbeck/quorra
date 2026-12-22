import QuorraAppLogic
import SwiftData

/// Deletes items for the main window and the menu bar menu, stopping whatever uses them first.
struct ObjectDeletion {
    let modelContext: ModelContext
    let imdsModel: IMDSModel
    let databaseModel: DatabaseModel
    let vpnController: ClientVPNController
    let vpnSecrets: ClientVPNProfileSecrets

    func delete(_ item: ObjectListItem) async throws {
        switch item {
        case .session(let session):
            guard let definition = try IdentityStore.session(named: session.name, in: modelContext) else { return }
            for profile in definition.profiles {
                stopEndpoints(serving: profile)
            }
            try deleteAndSave(definition)
        case .profile(let profile):
            guard let definition = try IdentityStore.profile(named: profile.name, in: modelContext) else { return }
            stopEndpoints(serving: definition)
            try deleteAndSave(definition)
        case .imds(let endpoint):
            guard let definition = try first(IMDSEndpointDefinition.self, where: { $0.stableIDString == endpoint.endpointID }) else { return }
            imdsModel.stopEndpoint(forEndpointID: definition.stableIDString)
            do {
                try IMDSEndpointLogStore.deleteAll(endpointID: definition.stableID, in: modelContext)
            } catch {
                modelContext.rollback()
                throw error
            }
            try deleteAndSave(definition)
        case .clientVPN(let vpn):
            guard let definition = try first(ClientVPNProfileDefinition.self, where: { $0.stableIDString == vpn.id }) else { return }
            let id = definition.stableID
            // Also clears a failure, so the menu bar badge doesn't outlive the profile.
            if vpnController.profileID == id { await vpnController.disconnect() }
            try await ClientVPNProfileStore.delete(definition, secrets: vpnSecrets, in: modelContext)
            vpnController.forgetSignIn(for: id)
        case .databaseConnection(let connection):
            guard let definition = try first(DatabaseConnectionDefinition.self, where: { $0.stableIDString == connection.id }) else { return }
            await databaseModel.stop(definition.stableID)
            try DatabaseConnectionLogStore.deleteAll(connectionID: definition.stableID, in: modelContext)
            try await DatabaseStore.deleteConnection(definition, secrets: databaseModel.secrets, in: modelContext)
        case .databaseCredential(let credential):
            guard let definition = try first(DatabaseCredentialDefinition.self, where: { $0.stableIDString == credential.id }) else { return }
            try await DatabaseStore.deleteCredential(definition, secrets: databaseModel.secrets, in: modelContext)
        }
    }

    private func first<Model: PersistentModel>(_ type: Model.Type, where matches: (Model) -> Bool) throws -> Model? {
        try modelContext.fetch(FetchDescriptor<Model>()).first(where: matches)
    }

    private func deleteAndSave(_ definition: some PersistentModel) throws {
        modelContext.delete(definition)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    private func stopEndpoints(serving profile: ProfileDefinition) {
        for endpoint in profile.endpoints {
            imdsModel.stopEndpoint(forEndpointID: endpoint.stableIDString)
        }
    }
}

extension ObjectListItem {
    var deletionTitle: String {
        switch self {
        case .session:
            return "Delete session?"
        case .profile:
            return "Delete profile?"
        case .imds:
            return "Remove IMDS endpoint?"
        case .clientVPN:
            return "Delete VPN profile?"
        case .databaseConnection:
            return "Delete database connection?"
        case .databaseCredential:
            return "Delete database credential?"
        }
    }

    var deletionButtonTitle: String {
        switch self {
        case .session(let session):
            return "Delete \(session.name)"
        case .profile(let profile):
            return "Delete \(profile.name)"
        case .imds(let endpoint):
            return "Remove \(endpoint.title)"
        case .clientVPN(let vpn):
            return "Delete \(vpn.name)"
        case .databaseConnection(let connection):
            return "Delete \(connection.name)"
        case .databaseCredential(let credential):
            return "Delete \(credential.name)"
        }
    }

    var deletionMessage: String {
        switch self {
        case .session(let session):
            let profiles = "\(session.profileCount) \(session.profileCount == 1 ? "profile" : "profiles")"
            return "This deletes \(session.name) and its \(profiles) from Quorra. IMDS endpoints serving those profiles are stopped and left without a profile."
        case .profile(let profile):
            return "This deletes \(profile.name) from Quorra. Any IMDS endpoint serving it is stopped and left without a profile."
        case .imds(let endpoint):
            return "This removes the \(endpoint.title) IMDS endpoint and its activity log from Quorra."
        case .clientVPN(let vpn):
            let disconnect = vpn.status.isActive ? "This disconnects \(vpn.name), then deletes" : "This deletes \(vpn.name) and"
            return "\(disconnect) its profile from Quorra and the Keychain. Your .ovpn file isn't changed."
        case .databaseConnection(let connection):
            return "This stops \(connection.name) and deletes it, its local password and its log from Quorra."
        case .databaseCredential(let credential):
            return "This deletes \(credential.name) and its password from Quorra and the Keychain."
        }
    }
}

extension ModelContext {
    /// Inserts and saves a new record, taking it back out when the save fails.
    func insertAndSave(_ model: some PersistentModel) throws {
        insert(model)
        do {
            try save()
        } catch {
            delete(model)
            throw error
        }
    }
}

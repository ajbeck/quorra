import DatabaseProxy
import Foundation
import QuorraAppLogic

/// A row in the object list: a value snapshot of a store record, keyed by the detail selection it opens.
enum ObjectListItem: Identifiable, Hashable {
    case session(SessionListItem)
    case profile(ProfileListItem)
    case imds(IMDSEndpointListItem)
    case clientVPN(ClientVPNListItem)
    case databaseConnection(DatabaseConnectionListItem)
    case databaseCredential(DatabaseCredentialListItem)

    var id: String {
        switch self {
        case .session(let session):
            return "session:\(session.name)"
        case .profile(let profile):
            return "profile:\(profile.name)"
        case .imds(let endpoint):
            return "imds:\(endpoint.id)"
        case .clientVPN(let vpn):
            return "vpn:\(vpn.id)"
        case .databaseConnection(let connection):
            return "database:\(connection.id)"
        case .databaseCredential(let credential):
            return "credential:\(credential.id)"
        }
    }

    var detailSelection: DetailSelection {
        switch self {
        case .session(let session):
            return .session(name: session.name)
        case .profile(let profile):
            return .profile(name: profile.name)
        case .imds(let endpoint):
            return .imds(endpointID: endpoint.endpointID)
        case .clientVPN(let vpn):
            return .clientVPN(id: vpn.id)
        case .databaseConnection(let connection):
            return .databaseConnection(id: connection.id)
        case .databaseCredential(let credential):
            return .databaseCredential(id: credential.id)
        }
    }

    var searchText: String {
        switch self {
        case .session(let session):
            return "session \(session.name) \(session.startURL) \(session.region)"
        case .profile(let profile):
            return "profile \(profile.name) \(profile.sessionName ?? "") \(profile.accountID) \(profile.roleName)"
        case .imds(let endpoint):
            return "imds endpoint \(endpoint.title) \(endpoint.profileName) \(endpoint.subtitle) \(endpoint.state.searchText)"
        case .clientVPN(let vpn):
            return "client vpn \(vpn.name) \(vpn.endpoint) \(vpn.status.title)"
        case .databaseConnection(let connection):
            return "database connection \(connection.name) \(connection.subtitle) \(connection.localPort) \(connection.state.rawValue)"
        case .databaseCredential(let credential):
            return "database credential \(credential.name) \(credential.username)"
        }
    }
}

struct SessionListItem: Hashable {
    let name: String
    let startURL: String
    let region: String
    let profileCount: Int
}

struct ProfileListItem: Hashable {
    let name: String
    let sessionName: String?
    let accountID: String
    let roleName: String
}

struct ClientVPNListItem: Identifiable, Hashable {
    let id: String
    let name: String
    let endpoint: String
    let status: ClientVPNStatus
    /// The databases that name this VPN, which keep it from being deleted.
    let usedBy: [String]
}

struct DatabaseConnectionListItem: Identifiable, Hashable {
    let id: String
    let name: String
    let engine: DatabaseEngine
    let authentication: CredentialKind
    let localPort: Int
    let state: ProxyEndpointStatus.State

    var subtitle: String {
        "\(engine.displayName) · \(authentication == .awsIAM ? "AWS IAM" : "Password")"
    }
}

struct DatabaseCredentialListItem: Identifiable, Hashable {
    let id: String
    let name: String
    let username: String
    let connectionCount: Int
}

struct IMDSEndpointListItem: Identifiable, Hashable {
    let endpointID: String
    let name: String?
    let profileName: String
    let port: Int?
    let state: IMDSEndpointState

    var id: String { endpointID }
    var isDefault: Bool { DefaultIMDSEndpoint.matches(endpointID: endpointID) }

    var title: String {
        if let name {
            return name
        }
        if let port = state.port ?? port {
            return "localhost:\(port)"
        }
        return profileName
    }

    var subtitle: String {
        if let port = state.port ?? port {
            return "localhost:\(port) -> \(profileName)"
        }
        return "serving \(profileName)"
    }
}

// MARK: - Store records

extension SessionListItem {
    init(_ definition: SessionDefinition) {
        self.init(name: definition.name, startURL: definition.startURL, region: definition.region, profileCount: definition.profiles.count)
    }
}

extension ProfileListItem {
    init(_ definition: ProfileDefinition) {
        self.init(name: definition.name, sessionName: definition.session?.name, accountID: definition.accountID, roleName: definition.roleName)
    }
}

extension IMDSEndpointListItem {
    init(_ definition: IMDSEndpointDefinition, state: IMDSEndpointState) {
        self.init(
            endpointID: definition.stableIDString, name: definition.name, profileName: definition.profile?.name ?? "",
            port: definition.port, state: state
        )
    }
}

extension ClientVPNListItem {
    init(_ definition: ClientVPNProfileDefinition, status: ClientVPNStatus) {
        self.init(
            id: definition.stableIDString, name: definition.name, endpoint: definition.endpoint, status: status,
            usedBy: definition.connections.map(\.name).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        )
    }
}

extension DatabaseConnectionListItem {
    init(_ definition: DatabaseConnectionDefinition, state: ProxyEndpointStatus.State) {
        self.init(
            id: definition.stableIDString, name: definition.name, engine: definition.engine, authentication: definition.authentication,
            localPort: definition.localPort, state: state
        )
    }
}

private extension IMDSEndpointState {
    var searchText: String {
        switch self {
        case .inactive:
            return "imds inactive"
        case .starting(let port):
            return "imds starting localhost 127.0.0.1 \(port)"
        case .active(let port):
            return "imds active live localhost 127.0.0.1 \(port)"
        case .failed(let port, let message):
            return "imds failed localhost 127.0.0.1 \(port) \(message)"
        }
    }
}

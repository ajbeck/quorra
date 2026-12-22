import DatabaseProxy
import Foundation
import IAMIdentityCenter

/// Everything the menu bar menu shows, read from the store and the running models as plain values.
public struct MenuBarSnapshot: Equatable, Sendable {
    public struct Endpoint: Equatable, Sendable {
        public var id: String
        public var name: String
        /// The profile it serves; empty when none is chosen.
        public var profileName: String
        public var bindAddress: String
        public var port: Int
        public var state: IMDSEndpointState
        /// The session its profile needs signed in before it can serve credentials.
        public var sessionNeedingSignIn: String?
        /// It failed in a way that recreating the macOS routing configuration can fix.
        public var canRepair: Bool

        public init(id: String, name: String, profileName: String, bindAddress: String, port: Int, state: IMDSEndpointState, sessionNeedingSignIn: String? = nil, canRepair: Bool = false) {
            self.id = id
            self.name = name
            self.profileName = profileName
            self.bindAddress = bindAddress
            self.port = port
            self.state = state
            self.sessionNeedingSignIn = sessionNeedingSignIn
            self.canRepair = canRepair
        }
    }

    public struct Session: Equatable, Sendable {
        public var name: String
        public var status: SessionAuthStatus
        /// The device code to confirm in the browser, for a sign-in that uses one.
        public var userCode: String?

        public init(name: String, status: SessionAuthStatus, userCode: String? = nil) {
            self.name = name
            self.status = status
            self.userCode = userCode
        }
    }

    public struct VPN: Equatable, Sendable {
        public var id: String
        public var name: String
        public var isFavorite: Bool
        public var status: ClientVPNStatus
        public var hasSavedSignIn: Bool

        public init(id: String, name: String, isFavorite: Bool = false, status: ClientVPNStatus, hasSavedSignIn: Bool = false) {
            self.id = id
            self.name = name
            self.isFavorite = isFavorite
            self.status = status
            self.hasSavedSignIn = hasSavedSignIn
        }
    }

    public struct Database: Equatable, Sendable {
        public var id: String
        public var name: String
        public var isFavorite: Bool
        public var localPort: Int
        public var localURL: String?
        /// The psql or mysql command that connects to it.
        public var clientCommand: String
        public var hasLocalPassword: Bool
        /// The saved VPN it connects through.
        public var vpnID: String?
        public var status: ProxyEndpointStatus
        /// A start or test is under way.
        public var isWorking: Bool
        public var isTesting: Bool

        public init(id: String, name: String, isFavorite: Bool = false, localPort: Int, localURL: String? = nil, clientCommand: String = "", hasLocalPassword: Bool = false, vpnID: String? = nil, status: ProxyEndpointStatus = .init(), isWorking: Bool = false, isTesting: Bool = false) {
            self.id = id
            self.name = name
            self.isFavorite = isFavorite
            self.localPort = localPort
            self.localURL = localURL
            self.clientCommand = clientCommand
            self.hasLocalPassword = hasLocalPassword
            self.vpnID = vpnID
            self.status = status
            self.isWorking = isWorking
            self.isTesting = isTesting
        }
    }

    public var endpoints: [Endpoint] = []
    /// Names of the profiles an endpoint can serve.
    public var profileChoices: [String] = []
    public var sessions: [Session] = []
    public var vpns: [VPN] = []
    /// The address of the one VPN macOS runs, while it is connected.
    public var vpnAddress: String?
    public var databases: [Database] = []

    /// The session an item is waiting for the user to sign in to before it turns on, by item id.
    public var waitingForSignIn: [String: String] = [:]
    /// What the last action on an item had to say, such as why it failed, by item id.
    public var messages: [String: String] = [:]

    public init() {}
}

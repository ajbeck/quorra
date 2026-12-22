import ClientVPN
import Foundation

/// What a saved VPN profile is doing, as the window and menu bar show it.
public enum ClientVPNStatus: Hashable, Sendable {
    case disconnected
    /// Another profile holds the one VPN macOS runs at a time.
    case blocked
    case connecting, signingIn, connected, disconnecting
    /// The tunnel was up and then stopped.
    case dropped(ClientVPNLiveFailure)
    /// The tunnel stopped before it connected.
    case failed(ClientVPNLiveFailure)

    public var title: String {
        switch self {
        case .disconnected, .blocked: "Disconnected"
        case .connecting: "Connecting…"
        case .signingIn: "Signing in…"
        case .connected: "Connected"
        case .disconnecting: "Disconnecting…"
        case .dropped: "Dropped"
        case .failed: "Couldn't connect"
        }
    }

    public var systemImage: String {
        switch self {
        case .disconnected, .blocked: "circle"
        case .connecting, .signingIn, .disconnecting: "circle.lefthalf.filled"
        case .connected: "circle.fill"
        case .dropped, .failed: "exclamationmark.triangle.fill"
        }
    }

    public var isActive: Bool {
        switch self {
        case .connecting, .signingIn, .connected, .disconnecting: true
        case .disconnected, .blocked, .dropped, .failed: false
        }
    }

    public var failure: ClientVPNLiveFailure? {
        switch self {
        case .dropped(let failure), .failed(let failure): failure
        default: nil
        }
    }
}

extension ClientVPNController {
    public func status(for id: UUID) -> ClientVPNStatus {
        guard profileID == id else { return isActive ? .blocked : .disconnected }
        switch state {
        case .disconnected: return .disconnected
        case .connecting: return .connecting
        case .signingIn: return .signingIn
        case .connected: return .connected
        case .disconnecting: return .disconnecting
        case .failed(let failure): return connectedDate == nil ? .failed(failure) : .dropped(failure)
        }
    }
}

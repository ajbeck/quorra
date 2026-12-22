import ClientVPN
import Foundation
import IAMIdentityCenter
import QuorraAppLogic
import SwiftUI

extension ClientVPNStatus {
    var tint: Color {
        switch self {
        case .disconnected, .blocked: .secondary
        case .connecting, .signingIn, .disconnecting: .blue
        case .connected: .green
        case .dropped, .failed: .orange
        }
    }
}

extension ClientVPNController {
    /// Connects a saved profile with its chosen endpoint; the saved sign-in is reused unless `signInAgain`.
    func connect(_ definition: ClientVPNProfileDefinition, secrets: ClientVPNProfileSecrets, signInAgain: Bool = false) async throws {
        let text = try await ClientVPNProfileStore.connectionText(for: definition, secrets: secrets)
        connect(profileID: definition.stableID, profileName: definition.name, profile: text, signInAgain: signInAgain)
    }
}

extension EnvironmentValues {
    @Entry var clientVPNSecrets = ClientVPNProfileSecrets(keychain: Keychain(accessGroup: KeychainAccessGroup.shared))
}

extension ClientVPNTunnelSettings {
    /// Whether every destination goes through the tunnel.
    var routesAllTraffic: Bool {
        routes.contains("0.0.0.0/0") || routes.contains("::/0")
    }

    /// The first assigned address without its prefix length, as people read an IP address.
    var address: String? {
        addresses.first.map { String($0.split(separator: "/").first ?? Substring($0)) }
    }
}

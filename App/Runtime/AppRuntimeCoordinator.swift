import AWSConfigINI
import Foundation
import IAMIdentityCenter
import Observation
import QuorraAppLogic
import QuorraProfiles
import SwiftData
import os

private let runtimeLogger = Logger(subsystem: "dev.ajbeck.quorra", category: "Runtime")

struct DefaultEndpointAuthenticationNotice: Equatable, Identifiable {
    let endpointID: String
    let profileName: String
    let sessionName: String

    var id: String { endpointID }
}

enum AppRuntimeOperationError: LocalizedError {
    case profileNotFound(String)
    case endpointNotConfigured(String)
    case authenticationRequired(profileName: String, sessionName: String)
    case endpointFailed(String)
    case profileSwitchUnavailable
    case persistenceFailed(String)

    var errorDescription: String? {
        switch self {
        case .profileNotFound(let name):
            return "The profile ‘\(name)’ is unavailable or is missing its SSO configuration."
        case .endpointNotConfigured(let name):
            return "The endpoint ‘\(name)’ does not have a profile to serve."
        case .authenticationRequired(let profileName, let sessionName):
            return "Profile ‘\(profileName)’ requires sign-in to session ‘\(sessionName)’. Run `quorra profiles sign-in \(profileName)`, then try again."
        case .endpointFailed(let message):
            return message
        case .profileSwitchUnavailable:
            return "The Default IMDS Endpoint is not set up yet."
        case .persistenceFailed(let message):
            return "Quorra could not remember the endpoint change. \(message)"
        }
    }
}

/// Owns work that must continue when Quorra has no open main window.
///
/// The coordinator observes the app-scoped models directly instead of relying on
/// SwiftUI view tasks. This keeps profile loading, credential recovery, and the
/// persistent Default IMDS Endpoint tied to the process lifecycle.
@MainActor
@Observable
final class AppRuntimeCoordinator {
    private(set) var authenticationNotice: DefaultEndpointAuthenticationNotice?
    private(set) var defaultEndpointProfileName: String?

    var isDefaultEndpointEnabled: Bool {
        imdsModel.shouldRestoreDefaultEndpoint
    }

    /// Names of the profiles an IMDS endpoint can serve, for the menu bar pickers.
    var endpointProfileChoices: [String] {
        eligibleDefaultEndpointProfiles.map(\.name)
    }

    /// Why the menu bar icon shows its attention badge, or `nil` when nothing needs the user.
    var attentionReason: String? {
        if let sessionName = defaultEndpointSignInSessionName {
            return "\(sessionName) needs sign-in"
        }
        if imdsModel.endpointsByEndpointID.values.contains(where: \.isFailed) {
            return "an IMDS endpoint failed"
        }
        if databaseModel?.hasFailure == true {
            return "a database connection failed"
        }
        if let clientVPNController, case .failed = clientVPNController.state {
            return clientVPNController.connectedDate == nil ? "a VPN couldn't connect" : "a VPN dropped"
        }
        return nil
    }

    /// The session the served profile needs signed in, or `nil` when its credentials are ready.
    var defaultEndpointSignInSessionName: String? {
        guard let profileName = defaultEndpointProfileName,
              let profile = try? IdentityStore.profile(named: profileName, in: modelContext),
              case .needsSignIn(let sessionName) = credentialsModel.readiness(for: profile) else { return nil }
        return sessionName
    }

    var activeSignIns: [SignInProgress] {
        credentialsModel.inFlight.values.sorted {
            $0.sessionName.localizedStandardCompare($1.sessionName) == .orderedAscending
        }
    }

    @ObservationIgnored private let appModel: AppModel
    @ObservationIgnored private let credentialsModel: CredentialsModel
    @ObservationIgnored private let imdsModel: IMDSModel
    @ObservationIgnored private let imdsProxyController: IMDSProxyController
    @ObservationIgnored private let notificationCoordinator: DefaultIMDSNotificationCoordinator
    @ObservationIgnored private let authenticationBrowser: AuthenticationBrowser
    @ObservationIgnored private let modelContext: ModelContext
    @ObservationIgnored private let databaseModel: DatabaseModel?
    @ObservationIgnored private let clientVPNController: ClientVPNController?
    @ObservationIgnored private let identityImportStorage: IdentityImportStorage

    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var isReconciling = false
    @ObservationIgnored private var needsReconciliation = false
    @ObservationIgnored private var needsForcedReconciliation = false
    @ObservationIgnored private var isRestoringDefaultEndpoint = false
    @ObservationIgnored private var loadedFolderURL: URL?
    @ObservationIgnored private var previousEligibleProfileNames: [String] = []
    @ObservationIgnored private var previousProfileStatus: [String: ProfileAuthStatus] = [:]
    @ObservationIgnored private var previousSessionStatus: [String: SessionAuthStatus] = [:]
    @ObservationIgnored private var previousRefreshFailure: Set<String> = []
    @ObservationIgnored private var previousSignIns: [String: SignInProgress] = [:]
    @ObservationIgnored private var storeSaveObserver: (any NSObjectProtocol)?

    init(
        appModel: AppModel,
        credentialsModel: CredentialsModel,
        imdsModel: IMDSModel,
        imdsProxyController: IMDSProxyController,
        notificationCoordinator: DefaultIMDSNotificationCoordinator,
        authenticationBrowser: AuthenticationBrowser,
        modelContext: ModelContext,
        databaseModel: DatabaseModel? = nil,
        clientVPNController: ClientVPNController? = nil,
        identityImportStorage: IdentityImportStorage = .default
    ) {
        self.appModel = appModel
        self.credentialsModel = credentialsModel
        self.imdsModel = imdsModel
        self.imdsProxyController = imdsProxyController
        self.notificationCoordinator = notificationCoordinator
        self.authenticationBrowser = authenticationBrowser
        self.modelContext = modelContext
        self.databaseModel = databaseModel
        self.clientVPNController = clientVPNController
        self.identityImportStorage = identityImportStorage
    }

    func start() async {
        guard !hasStarted else { return }
        hasStarted = true
        previousSignIns = credentialsModel.inFlight
        installObservation()
        storeSaveObserver = NotificationCenter.default.addObserver(
            forName: ModelContext.didSave,
            object: modelContext,
            queue: .main
        ) { [weak self] notification in
            guard Self.saveAffectsRuntime(notification) else { return }
            Task { @MainActor [weak self] in
                await self?.requestReconciliation()
            }
        }

        await requestReconciliation(force: true)
    }

    func openAuthenticationPage(for sessionName: String) {
        guard let progress = credentialsModel.inFlight[sessionName] else { return }
        authenticationBrowser.open(progress.verificationUriComplete)
    }

    func setDefaultEndpointEnabled(_ isEnabled: Bool) async {
        imdsModel.rememberDefaultEndpointShouldRun(isEnabled)
        if isEnabled {
            await notificationCoordinator.requestAuthorizationIfNeeded()
            await requestReconciliation(force: true)
        } else {
            await stopDefaultEndpoint()
            authenticationNotice = nil
            notificationCoordinator.clearAuthenticationRequiredNotification()
        }
    }

    func repairDefaultEndpoint() async {
        let endpointID = DefaultIMDSEndpoint.stableIDString
        let shouldResume = imdsModel.shouldRestoreDefaultEndpoint
        await stopDefaultEndpoint()

        do {
            try await imdsProxyController.repairConfiguration()
            if shouldResume {
                await requestReconciliation(force: true)
            }
        } catch {
            imdsModel.setState(
                .failed(port: DefaultIMDSEndpoint.port, message: error.localizedDescription),
                forEndpointID: endpointID
            )
        }
    }

    func signIn(to sessionName: String) {
        Task { await signInAndWait(to: sessionName) }
    }

    /// Signs in and returns how it ended, joining a sign-in to the session that is already under way.
    @discardableResult
    func signInAndWait(to sessionName: String) async -> CredentialsSignInResult {
        if credentialsModel.inFlight[sessionName] != nil || credentialsModel.status[sessionName] == .signingIn {
            openAuthenticationPage(for: sessionName)
            let progress = Observations { [credentialsModel] in
                credentialsModel.inFlight[sessionName] != nil || credentialsModel.status[sessionName] == .signingIn
            }
            for await isSigningIn in progress where !isSigningIn { break }
            if let error = credentialsModel.lastError[sessionName] { return .failed(error) }
            if case .signedIn = credentialsModel.status[sessionName] { return .succeeded }
            return .cancelled
        }
        guard let session = try? IdentityStore.session(named: sessionName, in: modelContext),
              let startURL = URL(string: session.startURL) else { return .cancelled }
        return await credentialsModel.signIn(
            sessionName: sessionName,
            startUrl: startURL,
            region: session.region,
            scopes: session.registrationScopes
        )
    }

    func startEndpoint(_ definition: IMDSEndpointDefinition) async throws {
        guard !definition.profileName.isEmpty else {
            throw AppRuntimeOperationError.endpointNotConfigured(definition.name)
        }
        guard let node = eligibleDefaultEndpointProfiles.first(where: { $0.name == definition.profileName }) else {
            throw AppRuntimeOperationError.profileNotFound(definition.profileName)
        }

        if DefaultIMDSEndpoint.matches(definition) {
            await setDefaultEndpointEnabled(true)
        } else {
            await imdsModel.startEndpoint(
                endpointID: definition.stableIDString,
                for: node,
                credentialsModel: credentialsModel,
                bindAddress: definition.bindAddress,
                port: definition.port,
                allowsIMDSv1: definition.allowsIMDSv1,
                logContext: modelContext
            )
        }
        await observeCredentialStatus(for: node)
        try throwIfEndpointFailed(definition)
    }

    func stopEndpoint(_ definition: IMDSEndpointDefinition) async {
        if DefaultIMDSEndpoint.matches(definition) {
            await setDefaultEndpointEnabled(false)
        } else {
            imdsModel.stopEndpoint(forEndpointID: definition.stableIDString)
        }
    }

    func switchDefaultEndpointProfile(to profileName: String) async throws {
        let definitions = try modelContext.fetch(FetchDescriptor<IMDSEndpointDefinition>())
        guard let definition = definitions.first(where: DefaultIMDSEndpoint.matches) else {
            throw AppRuntimeOperationError.profileSwitchUnavailable
        }
        try await switchEndpointProfile(definition, to: profileName)
    }

    /// Changes the profile an endpoint serves. A running endpoint keeps its listener and
    /// keeps serving the previous profile until the new profile's credentials are ready.
    func switchEndpointProfile(_ definition: IMDSEndpointDefinition, to profileName: String) async throws {
        guard let targetNode = eligibleDefaultEndpointProfiles.first(where: { $0.name == profileName }) else {
            throw AppRuntimeOperationError.profileNotFound(profileName)
        }
        guard definition.profileName != profileName else { return }
        let isDefault = DefaultIMDSEndpoint.matches(definition)

        let state = imdsModel.state(forEndpointID: definition.stableIDString)
        let previousProfileName = definition.profileName
        let previousProfile = definition.profile
        let switchedLive: Bool
        do {
            switchedLive = state.isActive
                ? try await imdsModel.switchEndpointProfile(
                    endpointID: definition.stableIDString,
                    to: targetNode,
                    credentialsModel: credentialsModel
                )
                : false
        } catch {
            throw AppRuntimeOperationError.endpointFailed(
                "The endpoint is still serving ‘\(previousProfileName)’. \(error.localizedDescription)"
            )
        }
        guard !state.isActive || switchedLive else {
            throw AppRuntimeOperationError.endpointFailed(
                "Quorra could not switch the running endpoint ‘\(definition.name)’."
            )
        }

        definition.profileName = profileName
        definition.profile = targetNode
        definition.updatedAt = .now
        do {
            try modelContext.save()
            if isDefault {
                defaultEndpointProfileName = profileName
            }
        } catch {
            if !switchedLive {
                definition.profileName = previousProfileName
                definition.profile = previousProfile
            }
            throw AppRuntimeOperationError.persistenceFailed(error.localizedDescription)
        }

        if isDefault, !switchedLive, imdsModel.shouldRestoreDefaultEndpoint {
            await requestReconciliation(force: true)
            try throwIfEndpointFailed(definition)
        }
    }

    private func throwIfEndpointFailed(_ definition: IMDSEndpointDefinition) throws {
        let state = imdsModel.state(forEndpointID: definition.stableIDString)
        if let failureMessage = state.failureMessage {
            if let node = try? IdentityStore.profile(named: definition.profileName, in: modelContext),
               let authenticationError = authenticationRequiredError(for: node) {
                throw authenticationError
            }
            throw AppRuntimeOperationError.endpointFailed(failureMessage)
        }
        guard state.isActive else {
            throw AppRuntimeOperationError.endpointFailed(
                "Quorra could not start ‘\(definition.name)’ with the selected profile."
            )
        }
    }

    private func observeCredentialStatus(for node: ProfileDefinition) async {
        guard let coordinates = credentialCoordinates(for: node) else { return }
        await credentialsModel.observeStatus(forSession: coordinates.session)
        await credentialsModel.observeProfileStatus(
            forSession: coordinates.session,
            accountId: coordinates.account,
            roleName: coordinates.role
        )
    }

    private func authenticationRequiredError(for node: ProfileDefinition) -> AppRuntimeOperationError? {
        guard case .needsSignIn(let sessionName) = credentialsModel.readiness(for: node) else { return nil }
        return .authenticationRequired(profileName: node.name, sessionName: sessionName)
    }

    /// Sessions, profiles, and endpoint definitions live in the store, so a save that touches them
    /// re-runs reconciliation; log batches and other saves do not.
    private nonisolated static func saveAffectsRuntime(_ notification: Notification) -> Bool {
        let keys: [ModelContext.NotificationKey] = [.insertedIdentifiers, .updatedIdentifiers, .deletedIdentifiers]
        let entityNames: Set<String> = ["SessionDefinition", "ProfileDefinition", "IMDSEndpointDefinition"]
        return keys.contains { key in
            guard let identifiers = notification.userInfo?[key] as? [PersistentIdentifier] else { return false }
            return identifiers.contains { entityNames.contains($0.entityName) }
        }
    }

    private func installObservation() {
        withObservationTracking {
            _ = appModel.folderURL
            _ = credentialsModel.profileStatus
            _ = credentialsModel.status
            _ = credentialsModel.refreshFailure
            _ = credentialsModel.inFlight
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.installObservation()
                await self.requestReconciliation()
            }
        }
    }

    private func requestReconciliation(force: Bool = false) async {
        needsReconciliation = true
        if force {
            needsForcedReconciliation = true
        }
        guard !isReconciling else { return }

        isReconciling = true
        defer { isReconciling = false }
        while needsReconciliation {
            needsReconciliation = false
            let isForced = needsForcedReconciliation
            needsForcedReconciliation = false
            await reconcileObservedState(force: isForced)
        }
    }

    private func importIdentityStoreIfNeeded(from folderURL: URL) async {
        guard !identityImportStorage.hasCompleted else { return }
        do {
            // Reading and parsing the folder grows with the user's configuration; keep it off the main actor.
            let catalog = try await Task.detached(priority: .userInitiated) {
                try ProfileCatalogLoader.load(folder: folderURL)
            }.value
            let summary = try IdentityStoreImporter.importSSOProfiles(from: catalog.groups, into: modelContext)
            identityImportStorage.markCompleted()
            runtimeLogger.info("Imported \(summary.sessions) sessions and \(summary.profiles) profiles into the identity store; linked \(summary.linkedEndpoints) endpoints; left \(summary.skippedProfiles.count) profiles in the file.")
        } catch {
            runtimeLogger.error("Identity store import failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func reconcileObservedState(force: Bool) async {
        handleSignInPresentationChange()

        let folderURL = appModel.folderURL
        let folderChanged = loadedFolderURL != folderURL
        if folderChanged {
            loadedFolderURL = folderURL
            await importIdentityStoreIfNeeded(from: folderURL)
        }
        let eligibleProfileNames = eligibleDefaultEndpointProfiles.map(\.name)
        let profilesChanged = eligibleProfileNames != previousEligibleProfileNames
        let credentialStatusChanged = credentialsModel.profileStatus != previousProfileStatus
            || credentialsModel.status != previousSessionStatus
            || credentialsModel.refreshFailure != previousRefreshFailure

        guard force || folderChanged || profilesChanged || credentialStatusChanged else { return }

        previousEligibleProfileNames = eligibleProfileNames
        if force || folderChanged || profilesChanged {
            await credentialsModel.initializeStatuses(
                forSessions: ((try? IdentityStore.sessions(in: modelContext)) ?? []).map(\.name)
            )
        }
        previousProfileStatus = credentialsModel.profileStatus
        previousSessionStatus = credentialsModel.status
        previousRefreshFailure = credentialsModel.refreshFailure
        await reconcileDefaultEndpoint()
    }

    private func handleSignInPresentationChange() {
        let currentSignIns = credentialsModel.inFlight
        defer { previousSignIns = currentSignIns }

        for (sessionName, progress) in currentSignIns where previousSignIns[sessionName] == nil {
            authenticationBrowser.open(progress.verificationUriComplete)
            return
        }
    }

    private var eligibleDefaultEndpointProfiles: [ProfileDefinition] {
        (try? IdentityStore.eligibleProfiles(in: modelContext)) ?? []
    }

    private func reconcileDefaultEndpoint() async {
        guard let definition = try? DefaultIMDSEndpoint.ensureDefinition(
            in: modelContext,
            availableProfiles: eligibleDefaultEndpointProfiles
        ) else { return }
        defaultEndpointProfileName = definition.profileName.isEmpty ? nil : definition.profileName

        guard imdsModel.shouldRestoreDefaultEndpoint else {
            await stopDefaultEndpoint()
            authenticationNotice = nil
            notificationCoordinator.clearAuthenticationRequiredNotification()
            return
        }

        let endpointID = definition.stableIDString
        guard let node = definition.profile ?? (try? IdentityStore.profile(named: definition.profileName, in: modelContext)) else {
            imdsModel.stopEndpoint(forEndpointID: endpointID)
            return
        }

        let state = imdsModel.state(forEndpointID: endpointID)
        let runtime = imdsModel.runtimeInfo(forEndpointID: endpointID)
        if state.isActive, runtime?.servedProfileName != definition.profileName {
            do {
                try await imdsModel.switchEndpointProfile(
                    endpointID: endpointID,
                    to: node,
                    credentialsModel: credentialsModel
                )
                authenticationNotice = nil
                notificationCoordinator.clearAuthenticationRequiredNotification()
                return
            } catch {
                imdsModel.stopEndpoint(forEndpointID: endpointID)
            }
        } else if state.isActive {
            // The endpoint keeps serving cached credentials after its session expires, so the
            // sign-in call to action has to come from here rather than from a failed restore.
            await observeCredentialStatus(for: node)
            if case .needsSignIn = credentialsModel.readiness(for: node) {
                await presentAuthenticationNoticeIfNeeded(for: node, endpointID: endpointID)
            } else {
                authenticationNotice = nil
                notificationCoordinator.clearAuthenticationRequiredNotification()
            }
            return
        }

        await restoreDefaultEndpointIfNeeded(definition, node: node)
    }

    private func restoreDefaultEndpointIfNeeded(
        _ definition: IMDSEndpointDefinition,
        node: ProfileDefinition
    ) async {
        guard !isRestoringDefaultEndpoint else { return }
        let state = imdsModel.state(forEndpointID: definition.stableIDString)
        guard !state.isActive, !state.isStarting else { return }

        isRestoringDefaultEndpoint = true
        defer { isRestoringDefaultEndpoint = false }
        await imdsModel.startEndpoint(
            endpointID: definition.stableIDString,
            for: node,
            credentialsModel: credentialsModel,
            bindAddress: DefaultIMDSEndpoint.backendBindAddress,
            port: DefaultIMDSEndpoint.backendPort,
            allowsIMDSv1: definition.allowsIMDSv1,
            logContext: modelContext
        )

        guard imdsModel.state(forEndpointID: definition.stableIDString).isActive else {
            await presentAuthenticationNoticeIfNeeded(
                for: node,
                endpointID: definition.stableIDString
            )
            return
        }

        do {
            try await imdsProxyController.start()
            authenticationNotice = nil
            notificationCoordinator.clearAuthenticationRequiredNotification()
        } catch {
            imdsModel.stopEndpoint(forEndpointID: definition.stableIDString)
            imdsModel.setState(
                .failed(port: definition.port, message: error.localizedDescription),
                forEndpointID: definition.stableIDString
            )
        }
    }

    private func stopDefaultEndpoint() async {
        let endpointID = DefaultIMDSEndpoint.stableIDString
        imdsProxyController.stop()
        imdsModel.stopEndpoint(forEndpointID: endpointID)
        await imdsProxyController.setInstalled(false)
    }

    private func presentAuthenticationNoticeIfNeeded(
        for node: ProfileDefinition,
        endpointID: String
    ) async {
        await observeCredentialStatus(for: node)
        guard case .needsSignIn(let sessionName) = credentialsModel.readiness(for: node) else { return }

        let notice = DefaultEndpointAuthenticationNotice(
            endpointID: endpointID,
            profileName: node.name,
            sessionName: sessionName
        )
        let shouldNotify = authenticationNotice != notice
        authenticationNotice = notice
        if shouldNotify {
            await notificationCoordinator.notifyAuthenticationRequired(profileName: node.name, sessionName: sessionName)
        }
    }

    private func credentialCoordinates(
        for node: ProfileDefinition
    ) -> (session: String, account: String, role: String, key: String)? {
        guard let coordinates = node.credentialCoordinates else { return nil }
        return (coordinates.session, coordinates.account, coordinates.role, coordinates.key)
    }

}

#if DEBUG
extension AppRuntimeCoordinator {
    static func preview() -> AppRuntimeCoordinator {
        let container = try! QuorraMetadataSchema.makeContainer(inMemory: true)
        let appModel = AppModel(folderURL: URL(filePath: "/Users/example/.aws"))
        let credentialsModel = CredentialsModel(service: PreviewIdentityCenterService())
        let imdsModel = IMDSModel()
        let notificationCoordinator = DefaultIMDSNotificationCoordinator()
        return AppRuntimeCoordinator(
            appModel: appModel,
            credentialsModel: credentialsModel,
            imdsModel: imdsModel,
            imdsProxyController: IMDSProxyController(),
            notificationCoordinator: notificationCoordinator,
            authenticationBrowser: AuthenticationBrowser(),
            modelContext: container.mainContext
        )
    }
}
#endif

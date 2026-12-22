import AppKit
import IAMIdentityCenter
import QuorraAppLogic
import SwiftData

@MainActor
final class AppLifecycleDelegate: NSObject, NSApplicationDelegate {
    let presentationController: AppPresentationController
    let launchAtLoginController: LaunchAtLoginController
    let systemExtensionController: SystemExtensionController
    let imdsProxyController: IMDSProxyController
    let metadataContainer: ModelContainer
    let appModel: AppModel
    let appUpdater: AppUpdater
    let editorState: EditorState
    let imdsModel: IMDSModel
    let notificationCoordinator: DefaultIMDSNotificationCoordinator
    let authenticationBrowser: AuthenticationBrowser
    let credentialsModel: CredentialsModel
    let databaseModel: DatabaseModel
    let clientVPNController: ClientVPNController
    let clientVPNSecrets: ClientVPNProfileSecrets
    let runtimeCoordinator: AppRuntimeCoordinator
    let exportCoordinator: IdentityExportCoordinator
    let ipcController: AppIPCController
    let sceneActions: SceneActions
    let menuBarController: MenuBarController

    override init() {
        SandboxContainer.importPreferences()
        let presentationController = AppPresentationController()
        self.presentationController = presentationController
        launchAtLoginController = LaunchAtLoginController()
        let systemExtensionController = SystemExtensionController()
        self.systemExtensionController = systemExtensionController
        imdsProxyController = IMDSProxyController(systemExtension: systemExtensionController)
        let metadataContainer = try! QuorraMetadataSchema.makeContainer()
        let appModel = AppModel()
        let appUpdater = AppUpdater()
        let editorState = EditorState()
        let imdsModel = IMDSModel()
        let notificationCoordinator = DefaultIMDSNotificationCoordinator()
        let authenticationBrowser = AuthenticationBrowser()
        let keychain = Keychain(accessGroup: KeychainAccessGroup.shared)
        let credentialsModel = CredentialsModel(
            service: IdentityCenterService(
                keychain: keychain,
                oidcClientProvider: SDKOIDCClientProvider()
            )
        )
        // The VPN's SAML sign-in opens the browser the way Identity Center's does.
        let clientVPNController = ClientVPNController(
            transport: ClientVPNSystemTransport(systemExtension: systemExtensionController),
            signIn: ClientVPNBrowserSignIn(open: { [authenticationBrowser] url in
                authenticationBrowser.open(url)
                return authenticationBrowser.failedURL == nil
            })
        )
        let clientVPNSecrets = ClientVPNProfileSecrets(keychain: keychain)
        self.clientVPNController = clientVPNController
        self.clientVPNSecrets = clientVPNSecrets
        // A database that names a VPN connects it before Start and Test (M012).
        let databaseModel = DatabaseModel(
            context: metadataContainer.mainContext,
            secrets: DatabaseSecrets(keychain: keychain),
            prepareNetwork: { [context = metadataContainer.mainContext] connection in
                try await clientVPNController.prepareNetwork(for: connection, secrets: clientVPNSecrets, in: context)
            }
        ) { [credentialsModel] session, account, role, region in
            try await credentialsModel.liveCredentials(forSession: session, accountId: account, roleName: role, region: region)
        }

        self.metadataContainer = metadataContainer
        self.appModel = appModel
        self.appUpdater = appUpdater
        self.editorState = editorState
        self.imdsModel = imdsModel
        self.notificationCoordinator = notificationCoordinator
        self.authenticationBrowser = authenticationBrowser
        self.credentialsModel = credentialsModel
        self.databaseModel = databaseModel
        let runtimeCoordinator = AppRuntimeCoordinator(
            appModel: appModel,
            credentialsModel: credentialsModel,
            imdsModel: imdsModel,
            imdsProxyController: imdsProxyController,
            notificationCoordinator: notificationCoordinator,
            authenticationBrowser: authenticationBrowser,
            modelContext: metadataContainer.mainContext,
            databaseModel: databaseModel,
            clientVPNController: clientVPNController
        )
        self.runtimeCoordinator = runtimeCoordinator
        self.exportCoordinator = IdentityExportCoordinator(appModel: appModel, modelContext: metadataContainer.mainContext)
        notificationCoordinator.signInHandler = { [weak runtimeCoordinator] sessionName in
            runtimeCoordinator?.signIn(to: sessionName)
        }
        self.ipcController = AppIPCController(
            runtimeCoordinator: runtimeCoordinator,
            credentialsModel: credentialsModel,
            imdsModel: imdsModel,
            modelContext: metadataContainer.mainContext,
            terminate: { presentationController.terminate() }
        )
        let sceneActions = SceneActions()
        self.sceneActions = sceneActions
        menuBarController = MenuBarController(
            context: metadataContainer.mainContext,
            presentationController: presentationController,
            sceneActions: sceneActions,
            runtimeCoordinator: runtimeCoordinator,
            imdsModel: imdsModel,
            credentialsModel: credentialsModel,
            databaseModel: databaseModel,
            clientVPNController: clientVPNController,
            clientVPNSecrets: clientVPNSecrets,
            notificationCoordinator: notificationCoordinator
        )
        super.init()
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        presentationController.applyCurrentActivationPolicy()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        menuBarController.start()
        exportCoordinator.start()
        ipcController.start()

        Task { [weak self] in
            await self?.runtimeCoordinator.start()
        }

        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            self?.appUpdater.start()
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        launchAtLoginController.refresh()
        Task { [weak self] in
            await self?.imdsProxyController.refresh()
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        presentationController.prepareForInteractivePresentation()

        if let window = sender.windows.first(where: { $0.title == "Quorra" }) {
            window.makeKeyAndOrderFront(nil)
        } else {
            NSWorkspace.shared.open(AppNavigationRoute.mainWindowURL)
        }
        sender.activate()
        return true
    }

    /// An app whose main scene is a single `Window` quits when that window closes; Quorra keeps
    /// running in the menu bar.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    /// ⌘Q from a window closes the window while the app runs in the menu bar only; see
    /// `AppPresentationController.shouldCloseWindowsInsteadOfTerminating`.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if presentationController.shouldCloseWindowsInsteadOfTerminating() {
            presentationController.closeInteractiveWindows()
            return .terminateCancel
        }
        return .terminateNow
    }

    func applicationWillTerminate(_ notification: Notification) {
        databaseModel.flushLog()
        imdsProxyController.stop()
        ipcController.stop()
    }
}

import SwiftUI
import SwiftData

@main
struct quorraApp: App {
    @NSApplicationDelegateAdaptor(AppLifecycleDelegate.self) private var appDelegate
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openSettings) private var openSettings

    var body: some Scene {
        let _ = appDelegate.sceneActions.update(openWindow: openWindow, openSettings: openSettings)

        Window("Quorra", id: QuorraSceneID.mainWindow) {
            RootView()
                .environment(appDelegate.appModel)
                .environment(appDelegate.editorState)
                .environment(appDelegate.credentialsModel)
                .environment(appDelegate.databaseModel)
                .environment(appDelegate.clientVPNController)
                .environment(\.clientVPNSecrets, appDelegate.clientVPNSecrets)
                .environment(appDelegate.imdsModel)
                .environment(appDelegate.imdsProxyController)
                .environment(appDelegate.notificationCoordinator)
                .environment(appDelegate.runtimeCoordinator)
                .environment(appDelegate.presentationController)
                .environment(\.authenticationBrowser, appDelegate.authenticationBrowser)
                .background(
                    InteractiveWindowRegistration(
                        presentationController: appDelegate.presentationController
                    )
                )
        }
        .modelContainer(appDelegate.metadataContainer)
        .defaultSize(width: 1280, height: 760)
        .windowResizability(.contentMinSize)
        .defaultLaunchBehavior(.automatic)
        .restorationBehavior(.automatic)
        .handlesExternalEvents(matching: [AppNavigationRoute.externalEventMatchPrefix])
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Check for Updates…") {
                    appDelegate.appUpdater.checkForUpdates()
                }
            }
        }

        WindowGroup(id: QuorraSceneID.form, for: QuorraForm.self) { $form in
            if let form {
                FormWindow(form: form)
                    .environment(appDelegate.credentialsModel)
                    .environment(appDelegate.databaseModel)
                    .environment(appDelegate.clientVPNController)
                    .environment(\.clientVPNSecrets, appDelegate.clientVPNSecrets)
                    .environment(appDelegate.imdsModel)
                    .background(
                        InteractiveWindowRegistration(
                            presentationController: appDelegate.presentationController
                        )
                    )
            }
        }
        .modelContainer(appDelegate.metadataContainer)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commandsRemoved()

        Settings {
            SettingsView()
                .environment(appDelegate.appModel)
                .environment(appDelegate.exportCoordinator)
                .environment(appDelegate.appUpdater)
                .environment(appDelegate.editorState)
                .environment(appDelegate.presentationController)
                .environment(appDelegate.launchAtLoginController)
                .environment(appDelegate.imdsProxyController)
                .environment(appDelegate.runtimeCoordinator)
                .background(
                    InteractiveWindowRegistration(
                        presentationController: appDelegate.presentationController
                    )
                )
        }
        .modelContainer(appDelegate.metadataContainer)
    }
}

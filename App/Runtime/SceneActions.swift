import SwiftUI

/// SwiftUI's window-opening actions, for AppKit code such as the menu bar menu. The app's body
/// sets them, so they work while Quorra has no window open.
final class SceneActions {
    private var openWindow: OpenWindowAction?
    private var openSettings: OpenSettingsAction?

    func update(openWindow: OpenWindowAction, openSettings: OpenSettingsAction) {
        self.openWindow = openWindow
        self.openSettings = openSettings
    }

    func openMainWindow() {
        openWindow?(id: QuorraSceneID.mainWindow)
    }

    /// Opens a form in a window of its own, or brings it forward when it is already open.
    func openForm(_ form: QuorraForm) {
        openWindow?(id: QuorraSceneID.form, value: form)
    }

    func showSettings() {
        openSettings?()
    }
}

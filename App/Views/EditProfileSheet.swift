import QuorraAppLogic
import SwiftUI

/// Edits a profile outside the main window, where its detail view edits the same draft in place.
struct EditProfileSheet: View {
    let profile: ProfileDefinition
    @State private var draft: ProfileDraft

    init(profile: ProfileDefinition) {
        self.profile = profile
        _draft = State(initialValue: ProfileDraft(profile))
    }

    var body: some View {
        EditSheet(title: "Edit \(profile.name)", validationMessage: draft.validationMessage, apply: { draft.apply(to: profile) }) {
            TextField("Region", text: $draft.region, prompt: Text("us-east-1"))
                .fontDesign(.monospaced)
            TextField("Account ID", text: $draft.accountID, prompt: Text("123456789012"))
                .fontDesign(.monospaced)
            TextField("Role Name", text: $draft.roleName, prompt: Text("AdministratorAccess"))
        }
    }
}

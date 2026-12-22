import QuorraAppLogic
import SwiftUI

/// Edits a session outside the main window, where its detail view edits the same draft in place.
struct EditSessionSheet: View {
    let session: SessionDefinition
    @State private var draft: SessionDraft

    init(session: SessionDefinition) {
        self.session = session
        _draft = State(initialValue: SessionDraft(session))
    }

    var body: some View {
        EditSheet(title: "Edit \(session.name)", validationMessage: draft.validationMessage, apply: { draft.apply(to: session) }) {
            TextField("Start URL", text: $draft.startURL, prompt: Text("https://my-domain.awsapps.com/start"))
                .fontDesign(.monospaced)
            TextField("Region", text: $draft.region, prompt: Text("us-east-1"))
                .fontDesign(.monospaced)
            TextField("Scopes", text: scopesText, prompt: Text("sso:account:access"))
        }
    }

    private var scopesText: Binding<String> {
        Binding(
            get: { draft.registrationScopes.joined(separator: ", ") },
            set: { draft.registrationScopes = AddSessionSheet.scopes(from: $0) }
        )
    }
}

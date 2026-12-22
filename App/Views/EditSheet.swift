import SwiftData
import SwiftUI

/// The frame the session and profile edit forms share: a heading, the fields, and Cancel and Save.
struct EditSheet<Fields: View>: View {
    let title: String
    let validationMessage: String?
    let apply: () -> Void
    @ViewBuilder let fields: Fields

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var problem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(title)
                .font(.title3.weight(.semibold))
                .lineLimit(1)
                .truncationMode(.middle)

            Form { fields }
                .formStyle(.grouped)

            if let problem {
                Label(problem, systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                Button("Save") { save() }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 440)
    }

    private func save() {
        problem = validationMessage
        guard problem == nil else { return }
        apply()
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            problem = error.localizedDescription
        }
    }
}

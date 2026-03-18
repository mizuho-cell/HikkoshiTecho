import SwiftUI

struct RequiredDocsView: View {
    let requiredDocuments: [String]
    @Binding var checkedDocuments: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(requiredDocuments, id: \.self) { doc in
                Button {
                    toggle(doc)
                } label: {
                    HStack {
                        Image(systemName: checkedDocuments.contains(doc) ? "checkmark.square.fill" : "square")
                            .foregroundStyle(checkedDocuments.contains(doc) ? .green : .secondary)
                        Text(doc)
                            .foregroundStyle(.primary)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func toggle(_ doc: String) {
        if let index = checkedDocuments.firstIndex(of: doc) {
            checkedDocuments.remove(at: index)
        } else {
            checkedDocuments.append(doc)
        }
    }
}


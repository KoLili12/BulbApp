import SwiftUI

struct TestNoteCard: View {
    let note: TestNote
    let sources: [TestSource]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title = note.title {
                Text(title).font(.headline).foregroundStyle(Color.startAccent)
            }
            Text(note.text).font(.body).foregroundStyle(Color.text.opacity(0.8))
            TestSourceLinks(sources: sources.filter { note.sourceIds?.contains($0.id) == true })
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(TestResultCardBackground())
    }
}

struct TestSourceLinks: View {
    let sources: [TestSource]

    var body: some View {
        ForEach(sources) { source in
            if let url = URL(string: source.url), ["https", "http"].contains(url.scheme?.lowercased()) {
                Link(destination: url) {
                    Label(source.title, systemImage: "arrow.up.right.square")
                        .font(.subheadline)
                }.tint(.startAccent)
            } else {
                Text(source.title).font(.footnote)
            }
        }
    }
}

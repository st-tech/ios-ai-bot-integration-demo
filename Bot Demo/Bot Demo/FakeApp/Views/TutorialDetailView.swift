import SwiftUI

struct TutorialDetailView: View {
    let tutorial: Tutorial

    var body: some View {
        List {
            Section {
                Text(LocalizedStringKey(tutorial.summary))
            }
            Section("Steps") {
                ForEach(Array(tutorial.steps.enumerated()), id: \.offset) { index, step in
                    Label {
                        Text("\(index + 1). ") + Text(LocalizedStringKey(step))
                    } icon: {
                        Image(systemName: "checkmark.circle")
                    }
                }
            }
        }
        .navigationTitle(LocalizedStringKey(tutorial.title))
    }
}

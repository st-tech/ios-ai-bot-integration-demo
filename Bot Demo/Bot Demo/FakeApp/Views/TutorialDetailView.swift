import SwiftUI

struct TutorialDetailView: View {
    let tutorial: Tutorial

    var body: some View {
        List {
            Section {
                Text(tutorial.summary)
            }
            Section("Steps") {
                ForEach(Array(tutorial.steps.enumerated()), id: \.offset) { index, step in
                    Label("\(index + 1). \(step)", systemImage: "checkmark.circle")
                }
            }
        }
        .navigationTitle(tutorial.title)
    }
}

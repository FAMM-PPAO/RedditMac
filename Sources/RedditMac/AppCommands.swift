import RedditCore
import SwiftUI

/// Menu bar commands and keyboard shortcuts.
struct AppCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandGroup(after: .sidebar) {
            Button("Zoom In") { model.web.zoom(by: 0.1) }
                .keyboardShortcut("+", modifiers: .command)
            Button("Zoom Out") { model.web.zoom(by: -0.1) }
                .keyboardShortcut("-", modifiers: .command)
            Button("Actual Size") { model.web.resetZoom() }
                .keyboardShortcut("0", modifiers: .command)
            Divider()
            Button("Reload Page") { model.web.reloadOrStop() }
                .keyboardShortcut("r", modifiers: .command)
        }
        CommandMenu("Go") {
            Button("Back") { model.web.goBack() }
                .keyboardShortcut("[", modifiers: .command)
            Button("Forward") { model.web.goForward() }
                .keyboardShortcut("]", modifiers: .command)
            Divider()
            ForEach(Array((AppModel.feeds + AppModel.account).enumerated()), id: \.element) { index, destination in
                Button(destination.title) { model.open(destination) }
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
            }
            Divider()
            Button("Go to…") { model.isShowingGoTo = true }
                .keyboardShortcut("l", modifiers: .command)
        }
    }
}

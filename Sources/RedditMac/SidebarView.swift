import RedditCore
import SwiftUI

struct SidebarView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        List(selection: $model.selection) {
            Section("Feeds") {
                ForEach(AppModel.feeds) { row($0) }
            }
            Section("Favorites") {
                ForEach(model.favorites, id: \.self) { name in
                    row(.subreddit(name))
                        .contextMenu {
                            Button("Remove from Favorites", role: .destructive) {
                                model.removeFavorite(name)
                            }
                        }
                }
                Button {
                    model.isShowingAddFavorite = true
                } label: {
                    Label("Add Subreddit…", systemImage: "plus")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            Section("Account") {
                ForEach(AppModel.account) { row($0) }
            }
        }
        .listStyle(.sidebar)
    }

    private func row(_ destination: Destination) -> some View {
        Label(destination.title, systemImage: destination.systemImage)
            .tag(destination)
    }
}

struct AddFavoriteSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @ViewState private var name = ""

    private var isValid: Bool { RouteParser.normalizedSubreddit(name) != nil }

    var body: some View {
        Form {
            TextField("Subreddit", text: $name, prompt: Text("r/swift"))
                .onSubmit(add)
            if !name.isEmpty && !isValid {
                Text("Names are 2 to 21 letters, numbers or underscores.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 360)
        .navigationTitle("Add to Favorites")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Add", action: add).disabled(!isValid) }
        }
    }

    private func add() {
        guard model.addFavorite(name) else { return }
        dismiss()
    }
}

/// ⌘L: jump anywhere by typing r/name, u/name, a link, or search words.
struct GoToSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @ViewState private var text = ""
    @FocusState private var focused: Bool

    private var preview: Destination? { RouteParser.destination(for: text) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("r/subreddit, u/user, a link, or search", text: $text)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .focused($focused)
                    .onSubmit(go)
            }
            if let preview {
                Label(preview.title, systemImage: preview.systemImage)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .frame(width: 460)
        .onAppear { focused = true }
        .onExitCommand { dismiss() }
    }

    private func go() {
        guard let destination = preview else { return }
        dismiss()
        model.open(destination)
    }
}

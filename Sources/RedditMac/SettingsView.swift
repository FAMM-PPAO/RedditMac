import RedditCore
import SwiftUI
import WebKit

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(AppModel.Keys.startPage) private var startPage = StartPage.home.rawValue
    @ViewState private var confirmingSignOut = false

    var body: some View {
        Form {
            Picker("Start page", selection: $startPage) {
                ForEach(StartPage.allCases) { page in
                    Text(page.destination.title).tag(page.rawValue)
                }
            }
            LabeledContent("Website data") {
                Button("Sign Out and Clear Data…", role: .destructive) { confirmingSignOut = true }
            }
            Text("Links to other sites open in your default browser.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .confirmationDialog(
            "Sign out of Reddit and clear cookies and cache?",
            isPresented: $confirmingSignOut
        ) {
            Button("Sign Out and Clear", role: .destructive, action: clearWebsiteData)
        }
    }

    private func clearWebsiteData() {
        let store = WKWebsiteDataStore.default()
        store.removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            modifiedSince: .distantPast
        ) { [model] in
            Task { @MainActor in model.web.load(.home) }
        }
    }
}

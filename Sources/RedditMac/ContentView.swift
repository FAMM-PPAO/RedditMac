import RedditCore
import SwiftUI

struct ContentView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 190, ideal: 220, max: 300)
        } detail: {
            WebView(controller: model.web)
                .overlay(alignment: .top) { LoadingBar(web: model.web) }
                .ignoresSafeArea(.container, edges: .bottom)
                .navigationTitle(model.selection?.title ?? "Reddit")
                .navigationSubtitle(model.web.title)
                .toolbar { BrowserToolbar(model: model) }
        }
        .onChange(of: model.selection, initial: true) { _, destination in
            if let destination { model.web.load(destination) }
        }
        .sheet(isPresented: $model.isShowingGoTo) { GoToSheet() }
        .sheet(isPresented: $model.isShowingAddFavorite) { AddFavoriteSheet() }
    }
}

/// A thin progress line under the toolbar, like Safari's.
private struct LoadingBar: View {
    let web: WebController

    var body: some View {
        GeometryReader { proxy in
            Rectangle()
                .fill(.tint)
                .frame(width: proxy.size.width * web.progress, height: 2)
                .opacity(web.isLoading ? 1 : 0)
                .animation(.easeOut(duration: 0.2), value: web.progress)
                .animation(.easeOut(duration: 0.3), value: web.isLoading)
        }
        .frame(height: 2)
        .allowsHitTesting(false)
    }
}

private struct BrowserToolbar: ToolbarContent {
    let model: AppModel

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button("Back", systemImage: "chevron.left", action: model.web.goBack)
                .disabled(!model.web.canGoBack)
                .help("Go back")
            Button("Forward", systemImage: "chevron.right", action: model.web.goForward)
                .disabled(!model.web.canGoForward)
                .help("Go forward")
        }
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Go to…", systemImage: "magnifyingglass") { model.isShowingGoTo = true }
                .help("Go to a subreddit, user or search (⌘L)")
            Button(
                model.web.isLoading ? "Stop" : "Reload",
                systemImage: model.web.isLoading ? "xmark" : "arrow.clockwise",
                action: model.web.reloadOrStop
            )
            .help(model.web.isLoading ? "Stop loading" : "Reload this page")
            if let name = model.currentSubreddit {
                Button(
                    model.currentSubredditIsFavorite ? "In Favorites" : "Add to Favorites",
                    systemImage: model.currentSubredditIsFavorite ? "star.fill" : "star"
                ) {
                    if model.currentSubredditIsFavorite {
                        model.removeFavorite(name)
                    } else {
                        model.addFavorite(name)
                    }
                }
                .help(model.currentSubredditIsFavorite ? "Remove r/\(name) from Favorites" : "Add r/\(name) to Favorites")
            }
            if let url = model.web.currentURL {
                ShareLink(item: url)
                    .help("Share this page")
            }
        }
    }
}

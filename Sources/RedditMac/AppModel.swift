import Foundation
import Observation
import RedditCore

/// App-wide state: what the sidebar has selected, the person's favorite
/// subreddits, and the web view that shows Reddit.
@MainActor
@Observable
final class AppModel {
    static let feeds: [Destination] = [.home, .popular, .all]
    static let account: [Destination] = [.inbox, .chat, .profile, .saved]

    let web = WebController()

    var selection: Destination?
    var isShowingGoTo = false
    var isShowingAddFavorite = false

    private(set) var favorites: [String] {
        didSet { UserDefaults.standard.set(favorites, forKey: Keys.favorites) }
    }

    init() {
        favorites = UserDefaults.standard.stringArray(forKey: Keys.favorites)
            ?? ["apple", "macapps", "swift"]
        let start = UserDefaults.standard.string(forKey: Keys.startPage) ?? StartPage.home.rawValue
        selection = (StartPage(rawValue: start) ?? .home).destination
    }

    /// Shows a destination. Sidebar items become selected; anything else
    /// (a search, a pasted link) loads without a sidebar selection.
    func open(_ destination: Destination) {
        var destination = destination
        if case .subreddit(let name) = destination,
           let favorite = favorites.first(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
            destination = .subreddit(favorite) // Match the sidebar row's spelling.
        }
        if isInSidebar(destination) {
            if selection == destination {
                web.load(destination)   // Re-selecting reloads, like tapping a tab again.
            } else {
                selection = destination // The view loads it on change.
            }
        } else {
            selection = nil
            web.load(destination)
        }
    }

    func isInSidebar(_ destination: Destination) -> Bool {
        if Self.feeds.contains(destination) || Self.account.contains(destination) { return true }
        if case .subreddit(let name) = destination {
            return favorites.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        }
        return false
    }

    // MARK: Favorites

    /// Adds a subreddit; returns false if the name isn't valid.
    @discardableResult
    func addFavorite(_ raw: String) -> Bool {
        guard let name = RouteParser.normalizedSubreddit(raw) else { return false }
        if !favorites.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
            favorites.append(name)
            favorites.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        }
        return true
    }

    func removeFavorite(_ name: String) {
        let removed = favorites.filter { $0.caseInsensitiveCompare(name) == .orderedSame }
        favorites.removeAll { removed.contains($0) }
        if case .subreddit(let selected) = selection, removed.contains(selected) {
            selection = nil
        }
    }

    /// The subreddit on screen right now, if any, for "Add to Favorites".
    var currentSubreddit: String? {
        web.currentURL.flatMap(RouteParser.subreddit(in:))
    }

    var currentSubredditIsFavorite: Bool {
        guard let name = currentSubreddit else { return false }
        return favorites.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
    }

    enum Keys {
        static let favorites = "favoriteSubreddits"
        static let startPage = "startPage"
    }
}

/// The page shown at launch, chosen in Settings.
enum StartPage: String, CaseIterable, Identifiable {
    case home, popular, all
    var id: Self { self }
    var destination: Destination {
        switch self {
        case .home: return .home
        case .popular: return .popular
        case .all: return .all
        }
    }
}

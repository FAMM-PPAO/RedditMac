import Foundation

/// A place in Reddit the app can show. The sidebar, the Go menu and the
/// "Go to…" field all resolve to one of these.
public enum Destination: Hashable, Identifiable, Sendable {
    case home
    case popular
    case all
    case inbox
    case chat
    case profile
    case saved
    case subreddit(String)
    case user(String)
    case search(String)
    case url(URL)

    public var id: Self { self }

    public static let base = URL(string: "https://www.reddit.com")!

    public var url: URL {
        switch self {
        case .home: return Self.base
        case .popular: return Self.base.appending(path: "r/popular/")
        case .all: return Self.base.appending(path: "r/all/")
        case .inbox: return Self.base.appending(path: "message/inbox/")
        case .chat: return URL(string: "https://chat.reddit.com/")!
        case .profile: return Self.base.appending(path: "user/me/")
        case .saved: return Self.base.appending(path: "user/me/saved/")
        case .subreddit(let name): return Self.base.appending(path: "r/\(name)/")
        case .user(let name): return Self.base.appending(path: "user/\(name)/")
        case .search(let query):
            var components = URLComponents(url: Self.base.appending(path: "search/"), resolvingAgainstBaseURL: false)!
            components.queryItems = [URLQueryItem(name: "q", value: query)]
            return components.url!
        case .url(let url): return url
        }
    }

    public var title: String {
        switch self {
        case .home: return "Home"
        case .popular: return "Popular"
        case .all: return "All"
        case .inbox: return "Inbox"
        case .chat: return "Chat"
        case .profile: return "Profile"
        case .saved: return "Saved"
        case .subreddit(let name): return "r/\(name)"
        case .user(let name): return "u/\(name)"
        case .search(let query): return "Search: \(query)"
        case .url(let url): return url.host() ?? url.absoluteString
        }
    }

    /// SF Symbol name for the sidebar and menus.
    public var systemImage: String {
        switch self {
        case .home: return "house"
        case .popular: return "flame"
        case .all: return "square.grid.2x2"
        case .inbox: return "tray"
        case .chat: return "bubble.left.and.bubble.right"
        case .profile: return "person.crop.circle"
        case .saved: return "bookmark"
        case .subreddit: return "number"
        case .user: return "person"
        case .search: return "magnifyingglass"
        case .url: return "link"
        }
    }
}

import Foundation

/// Turns what someone types into the "Go to…" field into a destination.
///
///     "r/swift", "/r/swift"     -> .subreddit("swift")
///     "u/spez", "/user/spez"    -> .user("spez")
///     "https://redd.it/abc"     -> .url(...)
///     "reddit.com/r/mac"        -> .url(https://reddit.com/r/mac)
///     anything else             -> .search(text)
public enum RouteParser {
    public static func destination(for input: String) -> Destination? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }

        let lowered = text.lowercased()
        if lowered.hasPrefix("http://") || lowered.hasPrefix("https://"),
           let url = URL(string: text), url.host() != nil {
            return .url(url)
        }
        if LinkPolicy.isRedditHost(hostPrefix(of: lowered)),
           let url = URL(string: "https://" + text) {
            return .url(url)
        }

        var path = text
        if path.hasPrefix("/") { path.removeFirst() }
        let parts = path.split(separator: "/", maxSplits: 1).map(String.init)
        if parts.count == 2 {
            let kind = parts[0].lowercased()
            let name = String(parts[1].split(separator: "/").first ?? "")
            if kind == "r", let sub = normalizedSubreddit(name) {
                return .subreddit(sub)
            }
            if kind == "u" || kind == "user", isValidUsername(name) {
                return .user(name)
            }
        }
        return .search(text)
    }

    /// Accepts "swift", "r/swift" or "/r/swift/" and returns "swift",
    /// or nil when it isn't a valid subreddit name.
    public static func normalizedSubreddit(_ raw: String) -> String? {
        var name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while name.hasPrefix("/") { name.removeFirst() }
        if name.lowercased().hasPrefix("r/") { name.removeFirst(2) }
        while name.hasSuffix("/") { name.removeLast() }
        return isValidSubreddit(name) ? name : nil
    }

    /// Subreddit names are 2–21 letters, digits or underscores.
    /// (A few legacy names are 2–3 characters, so the lower bound is 2.)
    public static func isValidSubreddit(_ name: String) -> Bool {
        (2...21).contains(name.count) && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") }
    }

    /// Usernames are 3–20 letters, digits, underscores or hyphens.
    public static func isValidUsername(_ name: String) -> Bool {
        (3...20).contains(name.count) && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
    }

    /// If the URL path is a subreddit listing or post, its subreddit name.
    public static func subreddit(in url: URL) -> String? {
        let parts = url.pathComponents.filter { $0 != "/" }
        guard parts.count >= 2, parts[0].lowercased() == "r" else { return nil }
        return isValidSubreddit(parts[1]) ? parts[1] : nil
    }

    private static func hostPrefix(of text: String) -> String {
        String(text.split(separator: "/", maxSplits: 1).first ?? "")
    }
}

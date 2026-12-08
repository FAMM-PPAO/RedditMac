import Foundation

/// Decides where a link opens: inside the app, in a sign-in popup window,
/// or in the person's default browser.
public enum LinkPolicy {
    public enum Target: Equatable, Sendable {
        /// Load in the main Reddit view.
        case inApp
        /// A sign-in flow (Google, Apple) that must run in a popup so it can
        /// report back to the page that opened it.
        case authPopup
        /// Anything else: hand it to the default browser.
        case external
    }

    static let redditDomains = ["reddit.com", "redd.it", "redditmedia.com", "redditstatic.com", "reddituploads.com"]
    static let authDomains = ["accounts.google.com", "appleid.apple.com"]

    public static func target(for url: URL) -> Target {
        guard let scheme = url.scheme?.lowercased() else { return .inApp }
        // about:blank, data:, blob: and javascript: belong to the page itself.
        guard scheme == "http" || scheme == "https" else {
            return ["about", "data", "blob", "javascript"].contains(scheme) ? .inApp : .external
        }
        let host = url.host()?.lowercased() ?? ""
        if isRedditHost(host) { return .inApp }
        if authDomains.contains(where: { host == $0 || host.hasSuffix("." + $0) }) { return .authPopup }
        return .external
    }

    public static func isRedditHost(_ host: String) -> Bool {
        let host = host.lowercased()
        return redditDomains.contains { host == $0 || host.hasSuffix("." + $0) }
    }
}

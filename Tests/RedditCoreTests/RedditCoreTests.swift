import Foundation
import Testing
@testable import RedditCore

// Swift Testing rather than XCTest: it ships with both full Xcode and the
// Command Line Tools, so `swift test` works with either.

@Suite struct RouteParserTests {
    @Test func subredditForms() {
        #expect(RouteParser.destination(for: "r/swift") == .subreddit("swift"))
        #expect(RouteParser.destination(for: "/r/swift/") == .subreddit("swift"))
        #expect(RouteParser.destination(for: "  r/MacApps  ") == .subreddit("MacApps"))
    }

    @Test func userForms() {
        #expect(RouteParser.destination(for: "u/spez") == .user("spez"))
        #expect(RouteParser.destination(for: "/user/some-name") == .user("some-name"))
    }

    @Test func urls() {
        let url = URL(string: "https://redd.it/abc123")!
        #expect(RouteParser.destination(for: "https://redd.it/abc123") == .url(url))
        #expect(
            RouteParser.destination(for: "reddit.com/r/mac")
                == .url(URL(string: "https://reddit.com/r/mac")!)
        )
    }

    @Test func fallsBackToSearch() {
        #expect(RouteParser.destination(for: "best mac apps") == .search("best mac apps"))
        #expect(RouteParser.destination(for: "r/") == .search("r/"))
        #expect(RouteParser.destination(for: "   ") == nil)
    }

    @Test func normalizedSubreddit() {
        #expect(RouteParser.normalizedSubreddit("r/apple") == "apple")
        #expect(RouteParser.normalizedSubreddit("/r/apple/") == "apple")
        #expect(RouteParser.normalizedSubreddit("not valid") == nil)
        #expect(RouteParser.normalizedSubreddit(String(repeating: "a", count: 22)) == nil)
    }

    @Test func subredditInURL() {
        #expect(RouteParser.subreddit(in: URL(string: "https://www.reddit.com/r/swift/comments/x/y/")!) == "swift")
        #expect(RouteParser.subreddit(in: URL(string: "https://www.reddit.com/user/me/")!) == nil)
    }
}

@Suite struct LinkPolicyTests {
    @Test func targets() {
        #expect(LinkPolicy.target(for: URL(string: "https://www.reddit.com/r/all")!) == .inApp)
        #expect(LinkPolicy.target(for: URL(string: "https://i.redd.it/x.png")!) == .inApp)
        #expect(LinkPolicy.target(for: URL(string: "https://accounts.google.com/o/oauth2")!) == .authPopup)
        #expect(LinkPolicy.target(for: URL(string: "https://example.com")!) == .external)
        #expect(LinkPolicy.target(for: URL(string: "about:blank")!) == .inApp)
        #expect(LinkPolicy.target(for: URL(string: "mailto:a@b.c")!) == .external)
        // Look-alike domains must not count as Reddit.
        #expect(LinkPolicy.target(for: URL(string: "https://notreddit.com")!) == .external)
    }
}

@Suite struct DestinationTests {
    @Test func urls() {
        #expect(Destination.popular.url.absoluteString == "https://www.reddit.com/r/popular/")
        #expect(Destination.subreddit("swift").url.absoluteString == "https://www.reddit.com/r/swift/")
        #expect(Destination.search("mac apps").url.absoluteString == "https://www.reddit.com/search/?q=mac%20apps")
    }
}

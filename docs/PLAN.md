# Architecture and roadmap

## The constraint: Reddit's API is closing

- Oct 31, 2026: Reddit stopped accepting new public Data API access requests.
- Nov 13, 2026: RSS feeds ended.
- Jan 12, 2027: apps that didn't register start losing access.
- March 2027: remaining public Data API access ends. Exemptions are for
  partners with written agreements (for example Narwhal and accessibility
  apps). Reddit points developers to Devvit, which runs inside Reddit and
  can't power a separate client.

Sources: Reddit's r/modnews post of Sep 30, 2026 and r/redditdev post of
Aug 5, 2026, as reported by redditwatch.org and ppc.land.

So a new client can't get OAuth credentials, and one built on existing
credentials stops working in March. Reading the logged-in website's data
directly would break Reddit's User Agreement and could risk the account.

## Approach: a native Mac shell around reddit.com

The app is a SwiftUI shell around one `WKWebView` that loads reddit.com.
The Mac parts are native; the content is Reddit's own site, so feature
parity is automatic and nothing breaks when the API closes.

```
RedditMacApp (Window + Settings + Commands)
 └─ AppModel (@Observable: selection, favorites, sheets)
     └─ WebController (@Observable wrapper over WKWebView)
          ├─ WKNavigationDelegate → LinkPolicy: in app / sign-in popup / default browser
          ├─ WKUIDelegate → target=_blank, Google/Apple sign-in popups, file uploads
          └─ UserStyles: small injected CSS
ContentView: NavigationSplitView(Sidebar | WebView) + toolbar
RedditCore: Destination, RouteParser, LinkPolicy (Foundation only, unit tested)
```

Decisions:
- **Swift Package, no .xcodeproj.** Opens directly in Xcode, builds with
  `swift build`, and `scripts/bundle.sh` makes the .app. Less config to rot.
- **macOS 14+** for the Observation framework and modern SwiftUI.
- **One window.** Sign-in and history are shared; tabs come later.
- **Default WebKit data store.** You stay signed in across launches;
  Settings can sign out and clear data.
- **No analytics, no network calls of our own.**

## Phases

**Phase 0, scaffold (done).** Sidebar (feeds, favorites, account), toolbar
(back, forward, reload, share, favorite), ⌘L "Go to", Go menu shortcuts,
zoom, settings, sign-in popups, file uploads, link policy, tests.

**Phase 1, feel native.**
- Keep the sidebar selection in sync as you click around inside Reddit.
- Tabs (native window tabs or an in-app tab bar).
- App icon and accent color.
- Keyboard navigation for posts (j/k, a/z to vote) via a small injected script.
- Remember window size, last page and zoom.

**Phase 2, Mac integrations.**
- Notifications for new inbox messages and replies (poll the logged-in
  inbox page's unread count; no API).
- Menu bar extra with unread count.
- Handoff and `reddit.com` link handling, so links from other apps open here.
- Share extension and Services menu ("Post to Reddit").
- Picture-in-picture and media keys for video.

**Phase 3, polish and distribution.**
- Optional reader styling (system font, hide app-install banners).
- Sparkle updates, Developer ID signing and notarization if you want to share it.

## If we ever get API access

If Reddit grants a written agreement, the native sidebar and model can grow
native list views on top of the API, with the web view kept for anything not
yet native. `RedditCore` is where an API client would live.

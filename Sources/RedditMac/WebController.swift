import AppKit
import Observation
import RedditCore
import WebKit

/// Owns the single WKWebView that shows Reddit, and publishes its state
/// (title, URL, loading, back/forward) to SwiftUI.
///
/// Sign-in cookies live in the default WebKit data store, so you stay
/// logged in between launches, the same way Safari does.
@MainActor
@Observable
final class WebController: NSObject {
    let webView: WKWebView

    private(set) var title = ""
    private(set) var currentURL: URL?
    private(set) var isLoading = false
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var progress = 0.0

    @ObservationIgnored private var observations: [NSKeyValueObservation] = []
    @ObservationIgnored private var popups: [PopupWindowController] = []

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        // Present as desktop Safari so Reddit serves its full desktop site.
        config.applicationNameForUserAgent = "Version/18.0 Safari/605.1.15"
        config.preferences.isElementFullscreenEnabled = true
        config.userContentController.addUserScript(UserStyles.script)

        webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsMagnification = true
        super.init()

        webView.navigationDelegate = self
        webView.uiDelegate = self
        observe()
    }

    // MARK: Navigation

    func load(_ destination: Destination) { load(destination.url) }

    func load(_ url: URL) {
        webView.load(URLRequest(url: url))
    }

    func goBack() { webView.goBack() }
    func goForward() { webView.goForward() }

    func reloadOrStop() {
        if webView.isLoading { webView.stopLoading() } else { webView.reload() }
    }

    func zoom(by delta: Double) {
        webView.pageZoom = min(max(webView.pageZoom + delta, 0.5), 3.0)
    }

    func resetZoom() { webView.pageZoom = 1.0 }

    // MARK: KVO -> Observation

    private func observe() {
        func bind<Value>(_ keyPath: KeyPath<WKWebView, Value> & Sendable, _ apply: @escaping (WebController, Value) -> Void) -> NSKeyValueObservation {
            webView.observe(keyPath, options: [.initial, .new]) { [weak self] webView, _ in
                // WebKit posts these KVO changes on the main thread.
                MainActor.assumeIsolated {
                    guard let self else { return }
                    apply(self, webView[keyPath: keyPath])
                }
            }
        }
        observations = [
            bind(\.title) { $0.title = $1 ?? "" },
            bind(\.url) { $0.currentURL = $1 },
            bind(\.isLoading) { $0.isLoading = $1 },
            bind(\.canGoBack) { $0.canGoBack = $1 },
            bind(\.canGoForward) { $0.canGoForward = $1 },
            bind(\.estimatedProgress) { $0.progress = $1 },
        ]
    }
}

// MARK: - Link handling

extension WebController: WKNavigationDelegate {
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url,
              navigationAction.targetFrame?.isMainFrame ?? true else {
            // Subframes (embeds, video players) load as the page asks.
            decisionHandler(.allow)
            return
        }
        switch LinkPolicy.target(for: url) {
        case .inApp, .authPopup:
            decisionHandler(.allow)
        case .external:
            // Only send clicked links out. Redirects the page makes on its
            // own (e.g. during sign-in) stay in place.
            if navigationAction.navigationType == .linkActivated {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}

extension WebController: WKUIDelegate {
    /// Called for target="_blank" links and window.open().
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        switch LinkPolicy.target(for: url) {
        case .inApp:
            webView.load(navigationAction.request)
            return nil
        case .external:
            NSWorkspace.shared.open(url)
            return nil
        case .authPopup:
            // Must use the configuration WebKit hands us, so the popup can
            // talk back to the Reddit page through window.opener.
            let popup = PopupWindowController(configuration: configuration) { [weak self] closed in
                self?.popups.removeAll { $0 === closed }
            }
            popups.append(popup)
            popup.showWindow(nil)
            return popup.webView
        }
    }

    func webView(
        _ webView: WKWebView,
        runOpenPanelWith parameters: WKOpenPanelParameters,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping ([URL]?) -> Void
    ) {
        // Lets you attach images and videos when posting or commenting.
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = parameters.allowsDirectories
        panel.canChooseFiles = true
        panel.begin { response in
            completionHandler(response == .OK ? panel.urls : nil)
        }
    }
}

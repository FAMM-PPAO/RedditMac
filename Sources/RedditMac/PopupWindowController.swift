import AppKit
import WebKit

/// A small window for sign-in popups (Sign in with Google / Apple).
/// It closes itself when the page calls window.close().
@MainActor
final class PopupWindowController: NSWindowController, NSWindowDelegate, WKUIDelegate {
    let webView: WKWebView
    private let onClose: (PopupWindowController) -> Void

    init(configuration: WKWebViewConfiguration, onClose: @escaping (PopupWindowController) -> Void) {
        self.webView = WKWebView(frame: NSRect(x: 0, y: 0, width: 480, height: 640), configuration: configuration)
        self.onClose = onClose
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 640),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Sign In"
        window.contentView = webView
        window.isReleasedWhenClosed = false
        window.center()
        super.init(window: window)
        window.delegate = self
        webView.uiDelegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func webViewDidClose(_ webView: WKWebView) {
        window?.close()
    }

    func windowWillClose(_ notification: Notification) {
        onClose(self)
    }
}

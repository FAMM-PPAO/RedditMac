import SwiftUI
import WebKit

/// Hosts the controller's single WKWebView in SwiftUI.
struct WebView: NSViewRepresentable {
    let controller: WebController

    func makeNSView(context: Context) -> WKWebView { controller.webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

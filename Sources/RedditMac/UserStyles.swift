import WebKit

/// CSS injected into every Reddit page, to make it sit better inside a Mac
/// window. Keep rules small and specific: Reddit changes its markup often,
/// and a broad rule can hide real content.
@MainActor
enum UserStyles {
    static let css = """
    /* Text rendering that matches native Mac apps. */
    html { -webkit-font-smoothing: antialiased; }
    """

    static var script: WKUserScript {
        let escaped = css
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "`", with: "\\`")
            .replacingOccurrences(of: "${", with: "\\${")
        let source = """
        (() => {
          const style = document.createElement('style');
          style.id = 'redditmac-user-styles';
          style.textContent = `\(escaped)`;
          document.documentElement.appendChild(style);
        })();
        """
        return WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    }
}

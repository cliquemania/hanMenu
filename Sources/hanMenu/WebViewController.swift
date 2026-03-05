import AppKit
import WebKit

@MainActor
class WebViewController: NSViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private var currentURL: String = ""

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = WKWebsiteDataStore.default()

        let darkModeScript = WKUserScript(
            source: "document.documentElement.style.colorScheme = 'dark';",
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        config.userContentController.addUserScript(darkModeScript)

        let hideHeaderScript = WKUserScript(
            source: hideHeaderJS(),
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        config.userContentController.addUserScript(hideHeaderScript)

        webView = WKWebView(frame: NSRect(x: 0, y: 0, width: Settings.width, height: Settings.height), configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.underPageBackgroundColor = NSColor.black
        webView.setValue(false, forKey: "drawsBackground")

        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        preferredContentSize = NSSize(width: Settings.width, height: Settings.height)
        currentURL = Settings.url
        if let url = URL(string: currentURL) {
            webView.load(URLRequest(url: url))
        }
    }

    func reload() {
        webView.reload()
    }

    func applySettings() {
        let size = NSSize(width: Settings.width, height: Settings.height)
        preferredContentSize = size

        if currentURL != Settings.url, let url = URL(string: Settings.url) {
            currentURL = Settings.url
            webView.load(URLRequest(url: url))
        } else {
            injectAllStyles()
        }
    }

    private func injectAllStyles() {
        webView.evaluateJavaScript(hideHeaderJS())
        webView.evaluateJavaScript(marginJS())
    }

    private func injectHideHeader() {
        webView.evaluateJavaScript(hideHeaderJS())
    }

    private func hideHeaderJS() -> String {
        let headerHeight = Int(Settings.headerHeight)
        if Settings.hideHeader {
            return """
            (function() {
                function hideHeader() {
                    // HA uses nested Shadow DOM: home-assistant > home-assistant-main > ha-panel-lovelace > hui-root
                    var ha = document.querySelector('home-assistant');
                    if (!ha || !ha.shadowRoot) return false;
                    var main = ha.shadowRoot.querySelector('home-assistant-main');
                    if (!main || !main.shadowRoot) return false;
                    var panel = main.shadowRoot.querySelector('ha-panel-lovelace');
                    if (!panel || !panel.shadowRoot) return false;
                    var root = panel.shadowRoot.querySelector('hui-root');
                    if (!root || !root.shadowRoot) return false;

                    var sr = root.shadowRoot;
                    var existing = sr.getElementById('hanmenu-hide-header');
                    if (existing) return true;

                    var style = document.createElement('style');
                    style.id = 'hanmenu-hide-header';
                    style.textContent = `
                        .header { display: none !important; }
                        #view { min-height: 100vh !important; padding-top: 0 !important; margin-top: -\(headerHeight)px !important; }
                    `;
                    sr.appendChild(style);
                    return true;
                }

                if (!hideHeader()) {
                    var attempts = 0;
                    var interval = setInterval(function() {
                        attempts++;
                        if (hideHeader() || attempts > 50) clearInterval(interval);
                    }, 200);
                }
            })();
            """
        } else {
            return """
            (function() {
                function showHeader() {
                    var ha = document.querySelector('home-assistant');
                    if (!ha || !ha.shadowRoot) return;
                    var main = ha.shadowRoot.querySelector('home-assistant-main');
                    if (!main || !main.shadowRoot) return;
                    var panel = main.shadowRoot.querySelector('ha-panel-lovelace');
                    if (!panel || !panel.shadowRoot) return;
                    var root = panel.shadowRoot.querySelector('hui-root');
                    if (!root || !root.shadowRoot) return;
                    var style = root.shadowRoot.getElementById('hanmenu-hide-header');
                    if (style) style.remove();
                }
                showHeader();
            })();
            """
        }
    }

    private func marginJS() -> String {
        let top = Int(Settings.marginTop)
        let bottom = Int(Settings.marginBottom)
        return """
        (function() {
            function applyMargins() {
                var ha = document.querySelector('home-assistant');
                if (!ha || !ha.shadowRoot) return false;
                var main = ha.shadowRoot.querySelector('home-assistant-main');
                if (!main || !main.shadowRoot) return false;
                var panel = main.shadowRoot.querySelector('ha-panel-lovelace');
                if (!panel || !panel.shadowRoot) return false;
                var root = panel.shadowRoot.querySelector('hui-root');
                if (!root || !root.shadowRoot) return false;

                var sr = root.shadowRoot;
                var style = sr.getElementById('hanmenu-margins');
                if (!style) {
                    style = document.createElement('style');
                    style.id = 'hanmenu-margins';
                    sr.appendChild(style);
                }
                style.textContent = `
                    #view { padding-top: \(top)px !important; padding-bottom: \(bottom)px !important; }
                `;
                return true;
            }

            if (!applyMargins()) {
                var attempts = 0;
                var interval = setInterval(function() {
                    attempts++;
                    if (applyMargins() || attempts > 50) clearInterval(interval);
                }, 200);
            }
        })();
        """
    }

    // After page finishes loading, re-inject styles
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        injectAllStyles()
    }

    // Reload if WebKit process crashes
    func webView(_ webView: WKWebView, webContentProcessDidTerminate: WKWebView) {
        webView.reload()
    }

    // Open external links in default browser
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = navigationAction.request.url {
            NSWorkspace.shared.open(url)
        }
        return nil
    }
}

import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private let startURL = URL(string: "https://patch.gg/play/jakey/eat-the-earth")!

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()
        if #available(iOS 15.4, *) { config.preferences.isElementFullscreenEnabled = false }

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        view.addSubview(webView)

        let tap = UITapGestureRecognizer(target: self, action: #selector(debugDump))
        tap.numberOfTouchesRequired = 3
        webView.addGestureRecognizer(tap)

        webView.load(URLRequest(url: startURL))
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        webView.frame = view.bounds
    }

    @objc private func debugDump() {
        let native = "screen \(UIScreen.main.bounds) native \(UIScreen.main.nativeBounds) window \(view.window?.bounds ?? .zero) root \(view.bounds) safe \(view.safeAreaLayoutGuide.layoutFrame) webview \(webView.bounds)"
        let js = """
        (function(){var els=Array.from(document.querySelectorAll('canvas,iframe'));var info=els.map(function(e){var r=e.getBoundingClientRect();return e.tagName+' '+Math.round(r.width)+'x'+Math.round(r.height)+' @'+Math.round(r.left)+','+Math.round(r.top)}).join(' | ');return 'inner '+window.innerWidth+'x'+window.innerHeight+' dpr '+window.devicePixelRatio+' els '+info;})()
        """
        webView.evaluateJavaScript(js) { result, _ in
            let text = native + "\n" + ((result as? String) ?? "no js result")
            UIPasteboard.general.string = text
            let alert = UIAlertController(title: "结构信息（已复制）", message: text, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default))
            self.present(alert, animated: true)
        }
    }

    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url {
            webView.load(URLRequest(url: url))
        }
        return nil
    }
}

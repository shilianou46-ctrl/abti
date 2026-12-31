import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private var navVisible = false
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

        let btn = UIButton(type: .system)
        btn.setTitle("☰", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        btn.layer.cornerRadius = 18
        btn.tag = 99
        btn.frame = CGRect(x: 12, y: 12, width: 36, height: 36)
        btn.addTarget(self, action: #selector(toggleNav), for: .touchUpInside)
        view.addSubview(btn)

        webView.load(URLRequest(url: startURL))
    }

    @objc private func toggleNav() {
        navVisible.toggle()
        UIView.animate(withDuration: 0.25) { self.layoutWebView() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutWebView()
        // 避开灵动岛：按钮放在安全区内右上角
        if let btn = view.viewWithTag(99) {
            let inset = view.safeAreaInsets
            btn.frame = CGRect(x: view.bounds.width - inset.right - 48, y: inset.top + 12, width: 36, height: 36)
        }
    }

    private func layoutWebView() {
        let bar: CGFloat = 56
        if navVisible {
            webView.frame = view.bounds
        } else {
            webView.frame = CGRect(x: 0, y: -bar, width: view.bounds.width, height: view.bounds.height + bar)
        }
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

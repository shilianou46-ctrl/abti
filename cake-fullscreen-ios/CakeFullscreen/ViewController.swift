import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private var navVisible = true
    private var reloadCount = 0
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
        if #available(iOS 15.4, *) { config.preferences.isElementFullscreenEnabled = true }

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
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
        let ver = UILabel()
        ver.tag = 100
        ver.text = "v2.5"
        ver.textColor = .white
        ver.font = .systemFont(ofSize: 11)
        ver.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        view.addSubview(ver)
        let tools: [(Int, String, Selector)] = [(103, "←", #selector(goBack)), (104, "⌂", #selector(goHome)), (105, "↻", #selector(reloadPage))]
        for (tag, title, action) in tools {
            let b = UIButton(type: .system)
            b.tag = tag
            b.setTitle(title, for: .normal)
            b.setTitleColor(.white, for: .normal)
            b.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
            b.backgroundColor = UIColor.black.withAlphaComponent(0.35)
            b.layer.cornerRadius = 18
            b.addTarget(self, action: action, for: .touchUpInside)
            view.addSubview(b)
        }

        let spinner = UIActivityIndicatorView(style: .large)
        spinner.tag = 101
        spinner.color = .gray
        spinner.startAnimating()
        view.addSubview(spinner)
        let status = UILabel()
        status.tag = 102
        status.text = "加载中…"
        status.textColor = .gray
        status.font = .systemFont(ofSize: 14)
        status.textAlignment = .center
        view.addSubview(status)
        webView.load(URLRequest(url: startURL))
    }

    @objc private func goBack() { if webView.canGoBack { webView.goBack() } }
    @objc private func goHome() { webView.load(URLRequest(url: URL(string: "https://patch.gg/")!)) }
    @objc private func reloadPage() { webView.reload() }

    @objc private func toggleNav() {
        navVisible.toggle()
        UIView.animate(withDuration: 0.25) { self.layoutWebView() }
        (view.viewWithTag(102) as? UILabel)?.text = navVisible ? "导航显示" : "导航隐藏"
        if webView.title == nil || webView.title!.isEmpty { webView.reload() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutWebView()
        // 避开灵动岛：按钮放在安全区内右上角
        if let btn = view.viewWithTag(99) {
            let inset = view.safeAreaInsets
            btn.frame = CGRect(x: view.bounds.width - inset.right - 48, y: inset.top + 12, width: 36, height: 36)
            if let ver = view.viewWithTag(100) { ver.frame = CGRect(x: btn.frame.minX - 34, y: btn.frame.minY + 10, width: 32, height: 16) }
        }
        if let btn = view.viewWithTag(99) {
            for (i, tag) in [103, 104, 105].enumerated() {
                view.viewWithTag(tag)?.frame = CGRect(x: btn.frame.minX, y: btn.frame.maxY + 8 + CGFloat(i) * 44, width: 36, height: 36)
            }
        }
        if let sp = view.viewWithTag(101) { sp.center = CGPoint(x: view.bounds.width/2, y: view.bounds.height/2 - 20) }
        if let st = view.viewWithTag(102) { st.frame = CGRect(x: 0, y: view.bounds.height/2 + 10, width: view.bounds.width, height: 24) }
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
        let js = "(function(){var c=document.createElement('canvas');var gl2=!!c.getContext('webgl2');return 'url '+location.href+' title '+document.title+' ready '+document.readyState+' gpu '+(!!navigator.gpu)+' webgl2 '+gl2+' inner '+window.innerWidth+'x'+window.innerHeight+' dpr '+window.devicePixelRatio+' canvas '+document.querySelectorAll('canvas').length+' iframe '+document.querySelectorAll('iframe').length+' text '+(document.body?document.body.innerText.slice(0,200):'');})()"
        webView.evaluateJavaScript(js) { result, _ in
            let text = native + "\n" + ((result as? String) ?? "no js result")
            UIPasteboard.general.string = text
            let alert = UIAlertController(title: "结构信息（已复制）", message: text, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default))
            self.present(alert, animated: true)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        view.viewWithTag(101)?.isHidden = true
        (view.viewWithTag(102) as? UILabel)?.text = ""
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code == -999 { return }
        (view.viewWithTag(102) as? UILabel)?.text = "加载失败，点刷新重试：" + error.localizedDescription
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("didFail", error.localizedDescription)
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if reloadCount < 2 { reloadCount += 1; webView.reload() }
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

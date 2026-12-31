import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    // 要全屏打开的游戏页面
    private let startURL = URL(string: "https://patch.gg/play/jakey/eat-the-earth")!

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    // 注入脚本：让游戏画面铺满 iPhone 14 Pro 横屏（19.5:9），去掉黑边
    private let fitScript = """
    (function() {
      function fit() {
        var meta = document.querySelector('meta[name=viewport]');
        if (!meta) { meta = document.createElement('meta'); meta.name = 'viewport'; document.head.appendChild(meta); }
        meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';
        var style = document.getElementById('cake-fit-style');
        if (!style) { style = document.createElement('style'); style.id = 'cake-fit-style'; document.head.appendChild(style); }
        style.textContent = 'html,body{margin:0!important;padding:0!important;width:100vw!important;height:100dvh!important;overflow:hidden!important;background:#000!important;}' +
          'header,nav{display:none!important;}' +
          'canvas,iframe,video{width:100vw!important;height:100dvh!important;max-width:100vw!important;max-height:100dvh!important;background:#000!important;}';
        var els = Array.from(document.querySelectorAll('canvas,iframe'));
        els.sort(function(a,b){ return (b.clientWidth*b.clientHeight) - (a.clientWidth*a.clientHeight); });
        if (els.length) {
          var el = els[0];
          var anc = el.parentElement;
          while (anc && anc !== document.body) {
            anc.style.setProperty('transform', 'none', 'important');
            anc.style.setProperty('filter', 'none', 'important');
            anc.style.setProperty('contain', 'none', 'important');
            anc.style.setProperty('will-change', 'auto', 'important');
            anc = anc.parentElement;
          }
          el.style.setProperty('position', 'fixed', 'important');
          el.style.setProperty('left', '0', 'important');
          el.style.setProperty('top', '0', 'important');
          el.style.setProperty('width', '100vw', 'important');
          el.style.setProperty('height', '100dvh', 'important');
          el.style.setProperty('max-width', 'none', 'important');
          el.style.setProperty('max-height', 'none', 'important');
          el.style.setProperty('margin', '0', 'important');
          el.style.setProperty('z-index', '2147483647', 'important');
        }
        window.dispatchEvent(new Event('resize'));
      }
      fit();
      setInterval(fit, 1000);
      new MutationObserver(fit).observe(document.documentElement, {childList: true, subtree: true});
    })();
    """

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default() // 保留 Cookie 和存档
        if #available(iOS 15.4, *) { config.preferences.isElementFullscreenEnabled = true }
        let script = WKUserScript(source: fitScript, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        config.userContentController.addUserScript(script)

        webView = WKWebView(frame: UIScreen.main.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.insetsLayoutMarginsFromSafeArea = false
        // 用手机 UA，站点会给适配手机的布局；桌面 UA 会留黑边
        view.addSubview(webView)
        // 三指轻点：导出页面结构信息到剪贴板，方便排查黑边
        let tap = UITapGestureRecognizer(target: self, action: #selector(debugDump))
        tap.numberOfTouchesRequired = 3
        webView.addGestureRecognizer(tap)
        webView.load(URLRequest(url: startURL))
    }

    @objc private func debugDump() {
        let js = """
        (function(){var els=Array.from(document.querySelectorAll('canvas,iframe'));els.sort(function(a,b){return b.clientWidth*b.clientHeight-a.clientWidth*a.clientHeight});var el=els[0];var r=el?el.getBoundingClientRect():null;return 'native '+window.innerWidth+'x'+window.innerHeight+' dpr '+window.devicePixelRatio+' el '+(el?el.tagName+' '+Math.round(r.width)+'x'+Math.round(r.height)+' @'+Math.round(r.left)+','+Math.round(r.top):'none')+' url '+location.href;})()
        """
        webView.evaluateJavaScript(js) { result, _ in
            let text = (result as? String) ?? "no result"
            UIPasteboard.general.string = text
            let alert = UIAlertController(title: "结构信息（已复制）", message: text, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default))
            self.present(alert, animated: true)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        webView.frame = view.bounds
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.evaluateJavaScript(fitScript, completionHandler: nil)
    }

    // 页面里 window.open 的链接在同一个 WebView 打开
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

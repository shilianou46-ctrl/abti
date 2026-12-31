import UIKit
import WebKit

class LocalSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let name = url.lastPathComponent.isEmpty ? "index.html" : url.lastPathComponent
        guard let path = Bundle.main.path(forResource: name, ofType: nil, inDirectory: "Resources"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            task.didFailWithError(NSError(domain: "local", code: 404)); return
        }
        let mime = name.hasSuffix(".js") ? "text/javascript" : "text/html"
        let resp = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": mime, "Content-Length": "\(data.count)"])!
        task.didReceive(resp); task.didReceive(data); task.didFinish()
    }
    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

class ViewController: UIViewController {
    override var prefersStatusBarHidden: Bool { true }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(LocalSchemeHandler(), forURLScheme: "app")
        config.websiteDataStore = .default()
        let webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        view.addSubview(webView)
        webView.load(URLRequest(url: URL(string: "app://local/index.html")!))
    }
}

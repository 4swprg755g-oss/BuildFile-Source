import UIKit
import WebKit

final class ViewController: UIViewController, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {

    private var webView: WKWebView!
    private var pendingImportURL: URL?
    private var isWebLoaded = false

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let midnightBG = UIColor(red: 9/255.0, green: 13/255.0, blue: 22/255.0, alpha: 1.0)
        view.backgroundColor = midnightBG

        let contentController = WKUserContentController()
        contentController.add(self, name: "saveFile")

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.allowsInlineMediaPlayback = true
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = midnightBG
        webView.scrollView.backgroundColor = midnightBG
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.allowsBackForwardNavigationGestures = false

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        loadBundledHTML()
    }

    private func loadBundledHTML() {
        if let htmlURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        } else {
            let errHTML = """
            <html><body style="background:#090D16;color:#F87171;font-family:-apple-system;padding:24px;">
            <h3>Không tìm thấy index.html trong App Bundle</h3>
            </body></html>
            """
            webView.loadHTMLString(errHTML, baseURL: nil)
        }
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isWebLoaded = true
        if let url = pendingImportURL {
            pendingImportURL = nil
            injectFileIntoWebView(url: url)
        }
    }

    // MARK: - WKScriptMessageHandler (Bridge lưu tệp từ JS -> iOS Files / Share Sheet)

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "saveFile",
              let body = message.body as? [String: Any],
              let rawName = body["name"] as? String,
              let b64 = body["b64"] as? String,
              let data = Data(base64Encoded: b64) else {
            return
        }

        let safeName = (rawName as NSString).lastPathComponent
        let fileName = safeName.isEmpty ? "assetindexer_patched" : safeName

        do {
            // 1. Lưu vào thư mục Documents (hiện trực tiếp trong ứng dụng Tệp -> Trên iPhone của tôi -> UnityFS Editor)
            let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let docFileURL = docsDir.appendingPathComponent(fileName)
            if FileManager.default.fileExists(atPath: docFileURL.path) {
                try FileManager.default.removeItem(at: docFileURL)
            }
            try data.write(to: docFileURL, options: .atomic)

            // 2. Phản hồi rung nhẹ (Haptic)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)

            // 3. Mở bảng Chia sẻ / Lưu vào Tệp (Save to Files)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                let activityVC = UIActivityViewController(activityItems: [docFileURL], applicationActivities: nil)
                if let popover = activityVC.popoverPresentationController {
                    popover.sourceView = self.view
                    popover.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 1, height: 1)
                }
                self.present(activityVC, animated: true)
            }
        } catch {
            DispatchQueue.main.async { [weak self] in
                let alert = UIAlertController(
                    title: "Lỗi lưu tệp",
                    message: error.localizedDescription,
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "Đóng", style: .default))
                self?.present(alert, animated: true)
            }
        }
    }

    // MARK: - Hỗ trợ mở tệp assetindexer trực tiếp từ ứng dụng Tệp (Files)

    func importExternalFile(url: URL) {
        if isWebLoaded {
            injectFileIntoWebView(url: url)
        } else {
            pendingImportURL = url
        }
    }

    private func injectFileIntoWebView(url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
        }
        guard let data = try? Data(contentsOf: url) else { return }
        let b64 = data.base64EncodedString()
        let fileName = url.lastPathComponent
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")

        let js = """
        (function(){
          try {
            if (typeof switchTab === 'function') switchTab('tool');
            const b64 = "\(b64)";
            const bin = atob(b64);
            const bytes = new Uint8Array(bin.length);
            for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
            const file = new File([bytes], "\(fileName)", { type: "application/octet-stream" });
            if (typeof load === "function") load(file);
          } catch (e) {
            console.error(e);
          }
        })();
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    deinit {
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "saveFile")
    }
}

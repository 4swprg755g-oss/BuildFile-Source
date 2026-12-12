import SwiftUI
import UIKit
import WebKit
import UniformTypeIdentifiers

@main
struct TunUnityFSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    var body: some View {
        WebEditorView()
            .ignoresSafeArea()
    }
}

struct WebEditorView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        config.userContentController.add(context.coordinator, name: "saveFile")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 9/255, green: 13/255, blue: 22/255, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = false

        if let fileURL = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Resources") {
            webView.loadFileURL(fileURL, allowingReadAccessTo: fileURL.deletingLastPathComponent())
        } else {
            webView.loadHTMLString("<html><body style='background:#090D16;color:white;font:16px -apple-system;padding:24px'>Không tìm thấy Resources/index.html trong ứng dụng.</body></html>", baseURL: nil)
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, UIDocumentPickerDelegate {
        private var pendingData: Data?
        private var pendingName = "assetindexer"

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "saveFile",
                  let body = message.body as? [String: Any],
                  let name = body["name"] as? String,
                  let base64 = body["b64"] as? String,
                  let data = Data(base64Encoded: base64) else { return }

            pendingName = URL(fileURLWithPath: name).lastPathComponent
            pendingData = data

            DispatchQueue.main.async {
                self.exportPendingFile()
            }
        }

        private func exportPendingFile() {
            guard let data = pendingData else { return }
            let safeName = pendingName.isEmpty ? "assetindexer" : pendingName
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(safeName)
            do {
                try data.write(to: tempURL, options: .atomic)
                let picker = UIDocumentPickerViewController(forExporting: [tempURL], asCopy: true)
                picker.delegate = self
                picker.shouldShowFileExtensions = true
                UIApplication.shared.topViewController?.present(picker, animated: true)
            } catch {
                print("Export error: \(error.localizedDescription)")
            }
        }
    }
}

private extension UIApplication {
    var topViewController: UIViewController? {
        let scenes = connectedScenes.compactMap { $0 as? UIWindowScene }
        let root = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })?.rootViewController
        var top = root
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}

import SwiftUI
import UIKit
import WebKit

final class WebBridge: ObservableObject {
    weak var webView: WKWebView?
}

/// 内嵌网页浏览器（适配上游 feature/web：IsolatedWebBrowser / AnnualReport / InstantArticle 外链）
struct WebScreen: View {
    let url: URL
    let title: String
    @StateObject private var bridge = WebBridge()
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var progress: Double = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            if progress > 0 && progress < 1 {
                ProgressView(value: progress).tint(BiliPalette.rose)
            }
            WebContainer(url: url, bridge: bridge, canGoBack: $canGoBack, canGoForward: $canGoForward, progress: $progress)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { bridge.webView?.goBack() } label: { Image(systemName: "chevron.left") }.disabled(!canGoBack)
                Button { bridge.webView?.goForward() } label: { Image(systemName: "chevron.right") }.disabled(!canGoForward)
                Button { bridge.webView?.reload() } label: { Image(systemName: "arrow.clockwise") }
            }
        }
    }
}

private struct WebContainer: UIViewRepresentable {
    let url: URL
    let bridge: WebBridge
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var progress: Double

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        context.coordinator.observe(webView)
        bridge.webView = webView
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        let parent: WebContainer
        private let linkOpenGate = LinkOpenGate()
        private var progressObservation: NSKeyValueObservation?
        init(_ parent: WebContainer) { self.parent = parent }

        func observe(_ webView: WKWebView) {
            progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                DispatchQueue.main.async { self?.parent.progress = view.estimatedProgress }
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let urlString = navigationAction.request.url?.absoluteString else {
                decisionHandler(.allow)
                return
            }
            let hasUserGesture = navigationAction.navigationType == .linkActivated || navigationAction.navigationType == .formSubmitted
            switch WebViewNavigationPolicy.resolve(urlString: urlString, hasUserGesture: hasUserGesture) {
            case .allowWebLoad:
                decisionHandler(.allow)
            case .block:
                decisionHandler(.cancel)
            case .loadInWebView(let target):
                decisionHandler(.cancel)
                if let targetURL = URL(string: target) {
                    webView.load(URLRequest(url: targetURL))
                }
            case .openExternal(let raw):
                decisionHandler(.cancel)
                let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
                guard linkOpenGate.tryAcquire(now: nowMs), let externalURL = URL(string: raw) else { return }
                DispatchQueue.main.async { [weak self] in
                    UIApplication.shared.open(externalURL) { _ in
                        self?.linkOpenGate.release()
                    }
                }
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
            parent.progress = 1
        }
    }
}
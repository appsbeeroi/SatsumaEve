import SwiftUI
import WebKit

struct PolicyWebView: UIViewRepresentable {
    let url: URL
    let reloadToken: Int
    let onStart: () -> Void
    let onProgress: (Double) -> Void
    let onFinish: () -> Void
    let onFail: (Error) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.backgroundColor = .clear
        view.scrollView.showsVerticalScrollIndicator = false
        view.scrollView.showsHorizontalScrollIndicator = false
        view.allowsBackForwardNavigationGestures = true
        context.coordinator.observe(view)
        context.coordinator.token = reloadToken
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        context.coordinator.parent = self
        guard context.coordinator.token != reloadToken else { return }
        context.coordinator.token = reloadToken
        if view.url == nil {
            view.load(URLRequest(url: url))
        } else {
            view.reload()
        }
    }

    static func dismantleUIView(_ view: WKWebView, coordinator: Coordinator) {
        coordinator.observation = nil
        view.stopLoading()
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: PolicyWebView
        var token = 0
        var observation: NSKeyValueObservation?

        init(parent: PolicyWebView) {
            self.parent = parent
        }

        func observe(_ view: WKWebView) {
            observation = view.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                let value = view.estimatedProgress
                Task { @MainActor in
                    self?.parent.onProgress(value)
                }
            }
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.onStart()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.onFinish()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.onFail(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.onFail(error)
        }
    }
}

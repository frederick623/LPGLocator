import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        WebViewWrapper(htmlFile: "lpg")  // Your HTML file name (without .html)
            .ignoresSafeArea()
            .navigationTitle("HK LPG Station Finder")  // Optional: nice native title
            .navigationBarTitleDisplayMode(.inline)
    }
}

struct WebViewWrapper: UIViewRepresentable {
    let htmlFile: String
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.scrollView.bounces = false
        webView.navigationDelegate = context.coordinator  // Handle navigations
        webView.uiDelegate = context.coordinator          // Crucial: Handle window.open
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if let url = Bundle.main.url(forResource: htmlFile, withExtension: "html") {
            uiView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        // Handles window.open() from JavaScript (your Waze buttons)
        func webView(_ webView: WKWebView,
                     createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction,
                     windowFeatures: WKWindowFeatures) -> WKWebView? {
            
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url)  // Opens in Waze if installed, or fallback
            }
            return nil  // We don't create a new internal web view
        }
        
        // Safety net: Handles direct link clicks (if any) to external URLs
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            
            if navigationAction.navigationType == .linkActivated,
               let url = navigationAction.request.url {
                // Optional: Add conditions if you want some URLs to stay inside
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}

#Preview {
    ContentView()
}

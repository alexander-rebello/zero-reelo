import SwiftUI
import WebKit

struct SeamlessWebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        
        // --- Configuration for Session and Fullscreen ---
        let config = WKWebViewConfiguration()
        
        // Ensures cookies and login sessions are permanently saved
        config.websiteDataStore = .default()
        
        // Forces all videos to play inline, preventing automatic fullscreen hijacking
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = false
        
        // Initialize with our new configuration
        let webView = WKWebView(frame: .zero, configuration: config)
        
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 13.0/255.0, green: 16.0/255.0, blue: 20.0/255.0, alpha: 1.0)
        
        // --- Enable the native "swipe to go back" gesture ---
        webView.allowsBackForwardNavigationGestures = true
        
        // --- Enable pull-to-refresh ---
        webView.scrollView.bounces = true
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(context.coordinator, action: #selector(Coordinator.refreshPage(_:)), for: .valueChanged)
        webView.scrollView.addSubview(refreshControl)
        context.coordinator.refreshControl = refreshControl
        context.coordinator.webView = webView
        
        // Set the delegate to our Coordinator
        webView.navigationDelegate = context.coordinator
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        uiView.load(request)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // The Coordinator
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: SeamlessWebView
        var refreshControl: UIRefreshControl?
        var webView: WKWebView?
        
        init(_ parent: SeamlessWebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let targetURL = navigationAction.request.url?.absoluteString {
                let isTargetReel = targetURL.contains("/reels/") || targetURL.contains("/reel/")
                
                if isTargetReel {
                    // Block reel navigation
                    print("Blocked Reel!")
                    decisionHandler(.cancel)
                    return
                }
            }
            
            decisionHandler(.allow)
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Reinjection of JavaScript after every navigation event
            if let filePath = Bundle.main.path(forResource: "script", ofType: "js") {
                do {
                    let jsContent = try String(contentsOfFile: filePath, encoding: .utf8)
                    
                    webView.evaluateJavaScript(jsContent) { (result, error) in
                        if let error = error {
                            print("Injection failed: \(error.localizedDescription)")
                        } else {
                            print("JS Loaded Successfully")
                        }
                    }
                } catch {
                    print("Could not load file: \(error)")
                }
            }
            
            // Stop the refresh control animation
            refreshControl?.endRefreshing()
        }
        
        @objc func refreshPage(_ sender: UIRefreshControl) {
            webView?.reload()
        }
    }
}

//
//  MainWebView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI
import WebKit

struct MainWebView: View {
    let token: String
    let isParent: Bool

    @State private var isLoading = true
    @State private var webView: WKWebView?

    private var dashboardURL: URL {
        // Direct to appropriate dashboard based on role
        let path = isParent ? "/dashboard" : "/child-dashboard"
        let urlString = "https://allowancealley.com\(path)"
        return URL(string: urlString)!
    }

    var body: some View {
        ZStack {
            WebViewContainer(
                url: dashboardURL,
                token: token,
                isLoading: $isLoading,
                webView: $webView
            )

            if isLoading {
                VStack {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("AllowanceAlley")
                    .fontWeight(.semibold)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button(action: refresh) {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
    }

    private func refresh() {
        webView?.reload()
    }
}

// MARK: - WebView Container

struct WebViewContainer: UIViewRepresentable {
    let url: URL
    let token: String
    @Binding var isLoading: Bool
    @Binding var webView: WKWebView?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()

        // Enable JavaScript
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        // Add script message handler for logout detection
        let contentController = configuration.userContentController
        contentController.add(context.coordinator, name: "iosLogout")

        // Handle logout detection and confirm dialogs
        let navScript = WKUserScript(
            source: """
            (function() {
                // Handle clicks on links and buttons - but NOT form submit buttons
                document.addEventListener('click', function(e) {
                    var target = e.target;
                    console.log('iOS Click handler - target:', target.tagName, target.className);

                    // Never intercept form submit buttons
                    if (target.type === 'submit' || (target.tagName && target.tagName.toUpperCase() === 'BUTTON' && target.closest('form'))) {
                        console.log('iOS Click handler - allowing form submit');
                        return; // Let form submission happen naturally
                    }

                    var el = target;
                    while (el && el !== document.body) {
                        var onclick = el.getAttribute ? (el.getAttribute('onclick') || '') : '';
                        var href = el.getAttribute ? (el.getAttribute('href') || '') : '';
                        var tagName = el.tagName ? el.tagName.toUpperCase() : '';

                        // Logout
                        if (onclick.indexOf('/logout') !== -1 || href === '/logout') {
                            console.log('iOS Click handler - intercepting logout');
                            e.preventDefault();
                            e.stopPropagation();
                            window.webkit.messageHandlers.iosLogout.postMessage('logout');
                            return false;
                        }

                        // Handle anchor tags with onclick="return confirm('...')" pattern
                        // This pattern: <a href='/path' onclick="return confirm('message')">
                        if (tagName === 'A' && href && onclick.indexOf('confirm(') !== -1) {
                            console.log('iOS Click handler - intercepting confirm link:', href);
                            e.preventDefault();
                            e.stopPropagation();

                            // Extract confirm message
                            var msgMatch = onclick.match(/confirm\\s*\\(\\s*['\"]([^'\"]+)['\"]/);
                            var message = msgMatch ? msgMatch[1] : 'Are you sure?';

                            // Show native confirm and navigate if confirmed
                            if (confirm(message)) {
                                window.location.href = href;
                            }
                            return false;
                        }

                        // Buttons with onclick="window.location.href='...'" (not inside forms)
                        if (onclick.indexOf('window.location.href') !== -1 && !el.closest('form')) {
                            var m = onclick.match(/window\\.location\\.href\\s*=\\s*['\"]([^'\"]+)['\"]/);
                            if (m) {
                                console.log('iOS Click handler - intercepting window.location button:', m[1]);
                                e.preventDefault();
                                e.stopPropagation();
                                window.location.href = m[1];
                                return false;
                            }
                        }

                        el = el.parentElement;
                    }
                    console.log('iOS Click handler - allowing default behavior');
                }, true);
            })();
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: false
        )
        contentController.addUserScript(navScript)

        // Create WebView
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        // Store reference
        DispatchQueue.main.async {
            self.webView = webView
        }

        // Inject token via cookie before loading
        setAuthCookie(for: webView) {
            // Load the dashboard URL
            let request = URLRequest(url: url)
            webView.load(request)
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // No updates needed
    }

    private func setAuthCookie(for webView: WKWebView, completion: @escaping () -> Void) {
        // Create a cookie with the JWT token
        // The web app should recognize this and use it for authentication
        let cookieStore = webView.configuration.websiteDataStore.httpCookieStore

        // Set the auth token cookie - matching server's cookie settings
        let cookieProperties: [HTTPCookiePropertyKey: Any] = [
            .name: "auth_token",
            .value: token,
            .domain: ".allowancealley.com",  // Leading dot for subdomain compatibility
            .path: "/",
            .secure: false,  // Match server setting (setSecure(false))
            .expires: Date().addingTimeInterval(86400) // 24 hours
        ]

        if let cookie = HTTPCookie(properties: cookieProperties) {
            cookieStore.setCookie(cookie) {
                print("DEBUG - Auth cookie set: \(cookie.name)=\(cookie.value.prefix(20))...")
                completion()
            }
        } else {
            print("DEBUG - Failed to create auth cookie")
            completion()
        }
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
        var parent: WebViewContainer

        init(_ parent: WebViewContainer) {
            self.parent = parent
        }

        // Handle messages from JavaScript
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "iosLogout" {
                print("DEBUG - Logout message received from JavaScript")
                NotificationCenter.default.post(name: .webViewLogout, object: nil)
            }
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false

            // Just inject auth token
            let js = """
            try {
                localStorage.setItem('auth_token', '\(parent.token)');
                sessionStorage.setItem('auth_token', '\(parent.token)');
            } catch(e) {}
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            print("DEBUG - WebView navigation failed: \(error)")
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            let httpMethod = navigationAction.request.httpMethod ?? "GET"
            print("DEBUG - Nav to: \(url.path) type=\(navigationAction.navigationType.rawValue) method=\(httpMethod)")

            // Logout detection
            if url.path == "/logout" {
                print("DEBUG - Logout detected")
                NotificationCenter.default.post(name: .webViewLogout, object: nil)
                decisionHandler(.cancel)
                return
            }

            // Always allow POST requests (form submissions) without modification
            if httpMethod == "POST" {
                print("DEBUG - Allowing POST request")
                decisionHandler(.allow)
                return
            }

            decisionHandler(.allow)
        }

        // Handle JavaScript confirm dialogs
        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                completionHandler(false)
            })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(true)
            })

            // Find the view controller to present from
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let viewController = windowScene.windows.first?.rootViewController {
                var topVC = viewController
                while let presented = topVC.presentedViewController {
                    topVC = presented
                }
                topVC.present(alert, animated: true)
            } else {
                completionHandler(false)
            }
        }

        // Handle JavaScript alert dialogs
        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler()
            })

            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let viewController = windowScene.windows.first?.rootViewController {
                var topVC = viewController
                while let presented = topVC.presentedViewController {
                    topVC = presented
                }
                topVC.present(alert, animated: true)
            } else {
                completionHandler()
            }
        }
    }
}

// MARK: - Notification Extension

extension Notification.Name {
    static let webViewLogout = Notification.Name("webViewLogout")
}

#Preview {
    NavigationStack {
        MainWebView(token: "test-token", isParent: true)
    }
}

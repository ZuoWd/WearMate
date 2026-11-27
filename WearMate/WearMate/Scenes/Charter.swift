import SwiftUI
import UIKit
import WebKit

enum Charter: String, Identifiable {
    case terms, privacy, about
    var id: String { rawValue }

    static let line = "+1 (800) 555-0142"
    static let dial = URL(string: "tel://18005550142")!
    static let mail = "care@wearmate.app"
    static let site = "https://wearmate-64a33.web.app"
    static let host = "wearmate-64a33.web.app"

    var title: String {
        switch self {
        case .terms: "Terms of Use"
        case .privacy: "Privacy Policy"
        case .about: "About WearMate"
        }
    }

    /// Terms and Privacy load the published pages so the app always shows the
    /// current text, without shipping a second copy of it.
    var link: URL? {
        switch self {
        case .terms: URL(string: "\(Self.site)/terms")
        case .privacy: URL(string: "\(Self.site)/privacy")
        case .about: nil
        }
    }

    var sections: [(String, String)] {
        [
            ("Our purpose", "WearMate offers adaptive clothing and dressing aids for people with limited mobility, recovering from injury, or caring for older family members."),
            ("Easy to use", "Large text, high contrast, big buttons and full VoiceOver support. Adjust them anytime in the Me tab."),
            ("How delivery works", "Place an order, we call to confirm, then ship for free. Pay when it arrives."),
            ("Customer care", "\(Charter.line) · \(Charter.mail)")
        ]
    }
}

struct CharterView: View {
    let doc: Charter
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let link = doc.link {
                    CharterWeb(link: link)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            ForEach(doc.sections, id: \.0) { s in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(s.0).font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                                        .accessibilityAddTraits(.isHeader)
                                    Text(s.1).font(.loom(.body)).foregroundStyle(hue.mute)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            Text("Updated November 2026").font(.loom(.footnote, .medium)).foregroundStyle(hue.mute)
                        }
                        .padding(22)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .background(hue.canvas.ignoresSafeArea())
                }
            }
            .navigationTitle(doc.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.font(.loom(.headline, .bold))
                }
            }
        }
    }
}

// MARK: - Web pages

private enum LoadStage: Equatable {
    case loading, ready
    case failed(String)
}

private struct CharterWeb: View {
    let link: URL
    @Environment(\.hue) private var hue
    @State private var stage: LoadStage = .loading
    @State private var attempt = 0

    var body: some View {
        ZStack {
            PageCanvas(link: link, attempt: attempt, stage: $stage)
                .opacity(stage == .ready ? 1 : 0)
                .allowsHitTesting(stage == .ready)
                .animation(.easeOut(duration: 0.2), value: stage)

            if case let .failed(message) = stage {
                VStack(spacing: 16) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(hue.mute)
                        .accessibilityHidden(true)
                    Text("This page did not load")
                        .font(.cut(.title3, .bold))
                        .foregroundStyle(hue.ink)
                    Text(message)
                        .font(.loom(.callout, .medium))
                        .foregroundStyle(hue.mute)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Try Again") {
                        stage = .loading
                        attempt += 1
                    }
                    .buttonStyle(Slab())

                    Button("Open in Safari") {
                        UIApplication.shared.open(link)
                    }
                    .font(.loom(.headline, .bold))
                    .foregroundStyle(hue.tide)
                    .frame(minHeight: 44)
                }
                .padding(28)
                .frame(maxWidth: 420)
                .padding(.horizontal, 24)
            } else if stage == .loading {
                ProgressView()
                    .controlSize(.large)
                    .tint(hue.tide)
                    .accessibilityLabel("Loading page")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(hue.canvas.ignoresSafeArea())
    }
}

private struct PageCanvas: UIViewRepresentable {
    let link: URL
    let attempt: Int
    @Binding var stage: LoadStage

    func makeCoordinator() -> Pilot {
        Pilot(stage: $stage)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        // Inside the app the sheet already has a title bar, so the page drops
        // its own masthead, table of contents and footer.
        config.userContentController.addUserScript(WKUserScript(
            source: """
            document.documentElement.dataset.embed = "";
            var sheet = document.createElement("link");
            sheet.rel = "stylesheet";
            sheet.href = "/assets/embed.css";
            document.head.appendChild(sheet);
            """,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        ))

        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.backgroundColor = .clear
        web.scrollView.showsVerticalScrollIndicator = true
        web.allowsBackForwardNavigationGestures = true

        context.coordinator.attempt = attempt
        web.load(request)
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        guard context.coordinator.attempt != attempt else { return }
        context.coordinator.attempt = attempt
        web.load(request)
    }

    private var request: URLRequest {
        URLRequest(url: link, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 30)
    }
}

private final class Pilot: NSObject, WKNavigationDelegate, WKUIDelegate {
    @Binding private var stage: LoadStage
    var attempt = 0

    init(stage: Binding<LoadStage>) {
        _stage = stage
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        stage = .loading
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        stage = .ready
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        report(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        report(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }

    private func report(_ error: Error) {
        let ns = error as NSError
        guard !(ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled) else { return }
        stage = .failed(ns.localizedDescription)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        switch url.scheme?.lowercased() {
        case "http", "https":
            if url.host == Charter.host {
                decisionHandler(.allow)
            } else {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            }
        case "mailto", "tel":
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
        default:
            decisionHandler(.cancel)
        }
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = navigationAction.request.url {
            UIApplication.shared.open(url)
        }
        return nil
    }
}

struct Consent: View {
    @Binding var doc: Charter?
    @Environment(\.hue) private var hue

    var body: some View {
        let body = (try? AttributedString(markdown: "By continuing you agree to the [Terms](wm://terms) & [Privacy](wm://privacy)")) ?? AttributedString()
        Text(body.restyled(hue.tide))
            .font(.loom(.subheadline, .medium))
            .foregroundStyle(hue.mute)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .environment(\.openURL, OpenURLAction { url in
                doc = Charter(rawValue: url.host() ?? "")
                return .handled
            })
            .accessibilityElement(children: .contain)
    }
}

private extension AttributedString {
    func restyled(_ tint: Color) -> AttributedString {
        var s = self
        for run in s.runs where run.link != nil {
            s[run.range].foregroundColor = tint
            s[run.range].font = .loom(.subheadline, .bold)
            s[run.range].underlineStyle = .single
        }
        return s
    }
}

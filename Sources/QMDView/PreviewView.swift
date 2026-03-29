import SwiftUI
import WebKit
import Ink

struct PreviewView: NSViewRepresentable {
    let markdown: String
    
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        return webView
    }
    
    func updateNSView(_ nsView: WKWebView, context: Context) {
        let html = markdownToHTML(markdown)
        nsView.loadHTMLString(html, baseURL: nil)
    }
    
    private func markdownToHTML(_ markdown: String) -> String {
        let parser = MarkdownParser()
        let body = parser.html(from: markdown)
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="UTF-8">
        <style>
            :root {
                color-scheme: light dark;
            }
            body {
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
                font-size: 16px;
                line-height: 1.6;
                padding: 20px 40px;
                max-width: 900px;
                margin: 0 auto;
                background-color: transparent;
                color: -apple-system-label;
            }
            h1, h2, h3, h4, h5, h6 {
                margin-top: 24px;
                margin-bottom: 16px;
                font-weight: 600;
                line-height: 1.25;
            }
            h1 { font-size: 2em; border-bottom: 1px solid #eaecef; padding-bottom: 0.3em; }
            h2 { font-size: 1.5em; border-bottom: 1px solid #eaecef; padding-bottom: 0.3em; }
            h3 { font-size: 1.25em; }
            p { margin-bottom: 16px; }
            code {
                font-family: SFMono-Regular, Consolas, "Liberation Mono", Menlo, monospace;
                background-color: rgba(175, 184, 193, 0.2);
                padding: 0.2em 0.4em;
                border-radius: 3px;
                font-size: 85%;
            }
            pre {
                background-color: rgba(175, 184, 193, 0.2);
                padding: 16px;
                border-radius: 6px;
                overflow-x: auto;
            }
            pre code {
                background-color: transparent;
                padding: 0;
            }
            blockquote {
                margin: 0;
                padding: 0 1em;
                color: #6a737d;
                border-left: 0.25em solid #dfe2e5;
            }
            ul, ol {
                margin-bottom: 16px;
                padding-left: 2em;
            }
            li + li {
                margin-top: 0.25em;
            }
            a {
                color: #0366d6;
                text-decoration: none;
            }
            a:hover {
                text-decoration: underline;
            }
            img {
                max-width: 100%;
            }
            table {
                border-collapse: collapse;
                margin-bottom: 16px;
                width: 100%;
            }
            th, td {
                padding: 6px 13px;
                border: 1px solid #dfe2e5;
            }
            th {
                background-color: rgba(175, 184, 193, 0.1);
            }
            tr:nth-child(2n) {
                background-color: rgba(175, 184, 193, 0.05);
            }
            @media (prefers-color-scheme: dark) {
                h1, h2 { border-bottom-color: #30363d; }
                blockquote { color: #8b949e; border-left-color: #30363d; }
                th, td { border-color: #30363d; }
                a { color: #58a6ff; }
            }
        </style>
        </head>
        <body>
        \(body)
        </body>
        </html>
        """
    }
}

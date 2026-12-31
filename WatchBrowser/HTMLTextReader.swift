import Foundation

struct WebPage {
    let title: String
    let text: String
    let url: URL
}

enum HTMLTextReader {
    static func read(_ html: String, url: URL) -> WebPage {
        let title = capture(#"(?is)<title\b[^>]*>(.*?)</title>"#, in: html)
            .map(clean)
            .flatMap { $0.isEmpty ? nil : $0 } ?? url.host() ?? "Web page"
        let withoutHidden = html.replacingOccurrences(
            of: #"(?is)<(script|style|noscript|svg)\b[^>]*>.*?</\1\s*>"#,
            with: " ", options: .regularExpression
        )
        let withBreaks = withoutHidden.replacingOccurrences(
            of: #"(?i)</(p|div|li|h[1-6]|br|tr|section|article)\s*>"#,
            with: "\n", options: .regularExpression
        )
        let plain = withBreaks.replacingOccurrences(of: #"(?s)<[^>]+>"#, with: " ", options: .regularExpression)
        return WebPage(title: title, text: clean(plain), url: url)
    }

    private static func capture(_ pattern: String, in source: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: source, range: NSRange(source.startIndex..., in: source)),
              let range = Range(match.range(at: 1), in: source) else { return nil }
        return String(source[range])
    }

    private static func clean(_ source: String) -> String {
        var result = source
        let entities = ["&nbsp;": " ", "&#160;": " ", "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": "\"", "&#39;": "'", "&apos;": "'"]
        for (entity, value) in entities { result = result.replacingOccurrences(of: entity, with: value) }
        result = result.replacingOccurrences(of: #"&#(\d+);"#, with: " ", options: .regularExpression)
        result = result.replacingOccurrences(of: #"&#x[0-9a-fA-F]+;"#, with: " ", options: .regularExpression)
        result = result.replacingOccurrences(of: #"[\t ]+"#, with: " ", options: .regularExpression)
        result = result.replacingOccurrences(of: #" *\n *"#, with: "\n", options: .regularExpression)
        result = result.replacingOccurrences(of: #"\n{3,}"#, with: "\n\n", options: .regularExpression)
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}


import SwiftUI

struct BrowserView: View {
    @State private var address = "https://example.com"
    @State private var page: WebPage?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        TextField("https://…", text: $address)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .font(.system(size: 12))
                            .submitLabel(.go)
                            .onSubmit { Task { await loadPage() } }
                        Button { Task { await loadPage() } } label: {
                            Image(systemName: "arrow.turn.down.left")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .accessibilityLabel("Open address")
                    }

                    if isLoading {
                        ProgressView("Loading")
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if let errorMessage {
                        ContentUnavailableView("Can’t load page", systemImage: "wifi.exclamationmark", description: Text(errorMessage))
                            .font(.caption)
                    } else if let page {
                        Text(page.title)
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(page.url.host() ?? page.url.absoluteString)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Divider()
                        Text(page.text)
                            .font(.system(size: 13))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        ContentUnavailableView("WristBrowse", systemImage: "globe", description: Text("Enter a URL to read its text content."))
                    }
                }
                .padding(.horizontal, 5)
            }
            .navigationTitle("Browse")
            .task { if page == nil { await loadPage() } }
        }
    }

    @MainActor
    private func loadPage() async {
        let input = address.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = input.contains("://") ? input : "https://\(input)"
        guard let url = URL(string: normalized), ["http", "https"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else {
            errorMessage = "Enter a valid web address."
            return
        }

        address = url.absoluteString
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: url, timeoutInterval: 20)
            request.setValue("text/html, text/plain;q=0.9", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let response = response as? HTTPURLResponse, (200..<400).contains(response.statusCode) else {
                throw BrowserError.badResponse
            }
            guard let html = String(data: data.prefix(1_000_000), encoding: .utf8) else {
                throw BrowserError.unreadable
            }
            page = HTMLTextReader.read(html, url: url)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private enum BrowserError: LocalizedError {
    case badResponse, unreadable
    var errorDescription: String? {
        switch self {
        case .badResponse: "The site returned an unsuccessful response."
        case .unreadable: "The page could not be decoded as UTF-8 text."
        }
    }
}


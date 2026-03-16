import Foundation
import UIKit

enum ContactActionRouter {
    private static let smsBodyAllowedCharacters: CharacterSet = {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&+=?")
        return allowed
    }()

    static func sanitizedPhoneNumber(from rawPhone: String?) -> String? {
        guard let rawPhone else { return nil }
        let cleaned = rawPhone.filter { $0.isNumber }
        return cleaned.isEmpty ? nil : cleaned
    }

    static func smsURLs(phoneNumber: String, body: String? = nil) -> [URL] {
        let trimmedBody = body?.trimmingCharacters(in: .whitespacesAndNewlines)
        let encodedBody = trimmedBody?.isEmpty == false
            ? trimmedBody?.addingPercentEncoding(withAllowedCharacters: smsBodyAllowedCharacters)
            : nil

        var urls: [URL] = []

        var components = URLComponents()
        components.scheme = "sms"
        components.host = "open"
        components.queryItems = [
            URLQueryItem(name: "addresses", value: phoneNumber)
        ]

        if let encodedBody {
            components.percentEncodedQuery = "addresses=\(phoneNumber)&body=\(encodedBody)"
        }

        if let url = components.url {
            urls.append(url)
        }

        if let encodedBody, let url = URL(string: "sms:\(phoneNumber)&body=\(encodedBody)") {
            urls.append(url)
        }

        if let url = URL(string: "sms:\(phoneNumber)") {
            urls.append(url)
        }

        if let url = URL(string: "sms://\(phoneNumber)") {
            urls.append(url)
        }

        var uniqueURLs: [URL] = []
        for url in urls where !uniqueURLs.contains(url) {
            uniqueURLs.append(url)
        }
        return uniqueURLs
    }

    @MainActor
    static func openTextMessage(to rawPhone: String?, body: String? = nil) {
        guard let phoneNumber = sanitizedPhoneNumber(from: rawPhone) else { return }
        open(urls: smsURLs(phoneNumber: phoneNumber, body: body))
    }

    @MainActor
    private static func open(urls: [URL], index: Int = 0) {
        guard index < urls.count else { return }

        UIApplication.shared.open(urls[index], options: [:]) { success in
            guard !success else { return }
            Task { @MainActor in
                open(urls: urls, index: index + 1)
            }
        }
    }
}

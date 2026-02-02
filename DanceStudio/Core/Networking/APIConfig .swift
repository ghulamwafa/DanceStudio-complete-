import Foundation

enum APIConfig {

    // ✅ Teacher backend base URL (keep trailing slash)
    static let baseURL = URL(string: "https://dance.arlidi.dev/api/v1/")!

    static func url(_ path: String) -> URL {
        // ✅ Remove leading "/" to avoid "//" issues
        let cleanPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return baseURL.appendingPathComponent(cleanPath)
    }
}

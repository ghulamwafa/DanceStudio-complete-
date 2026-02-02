import Foundation

// MARK: - Teacher backend response (example)
// If teacher backend returns:  [DanceClass]
// then APIClient can decode directly.
//
// If teacher backend returns:  { "items": [DanceClass] }
// then we use ListResponse below.
private struct ListResponse<T: Decodable>: Decodable {
    let items: [T]
}

// MARK: - PocketBase list wrapper
private struct PBList<T: Decodable>: Decodable {
    let items: [T]
}

// PocketBase class record (matches your JSON)
private struct PBClass: Decodable {
    let id: String
    let title: String
    let description: String
    let level: String
    let location: String
    let instructorName: String
    let price: Int
    let capacity: Int
    let imageUrl: String?
}

// MARK: - HomeService
struct HomeService {

    /// ✅ Choose data source
    /// - true  = teacher backend (dance.arlidi.dev)
    /// - false = PocketBase (only if you really use PocketBase)
    private let useTeacherBackend = true

    // ✅ Teacher backend classes endpoint (CHANGE if Swagger uses different path)
    private let teacherClassesPath = "classes/"

    // ✅ PocketBase base URL (ONLY if useTeacherBackend = false)
    // IMPORTANT: 127.0.0.1 works ONLY on Mac, NOT on iPhone.
    private let pocketBaseBaseURL = URL(string: "http://127.0.0.1:8090")!

    func fetchClasses() async throws -> [DanceClass] {

        if useTeacherBackend {
            // ---------- Teacher Backend ----------
            // Try wrapper { items: [...] } first
            if let wrapped: ListResponse<DanceClass> = try? await APIClient.shared.request(teacherClassesPath) {
                return wrapped.items
            }

            // Otherwise try direct array [...]
            let direct: [DanceClass] = try await APIClient.shared.request(teacherClassesPath)
            return direct
        }

        // ---------- PocketBase ----------
        var components = URLComponents()
        components.scheme = pocketBaseBaseURL.scheme
        components.host = pocketBaseBaseURL.host
        components.port = pocketBaseBaseURL.port
        components.path = "/api/collections/classes/records"
        components.queryItems = [
            URLQueryItem(name: "perPage", value: "30")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "No body"
            throw APIError.server("PocketBase error: \(String(body.prefix(300)))")
        }

        let pbList = try JSONDecoder().decode(PBList<PBClass>.self, from: data)

        // ✅ Map PBClass -> DanceClass using real String id
        return pbList.items.map { item in
            DanceClass(
                id: item.id,
                title: item.title,
                description: item.description,
                level: item.level,
                location: item.location,
                instructorName: item.instructorName,
                price: item.price,
                capacity: item.capacity,
                imageUrl: item.imageUrl
            )
        }
    }
}

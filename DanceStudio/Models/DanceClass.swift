import Foundation

struct DanceClass: Identifiable, Codable, Hashable {
    // ✅ PocketBase uses String IDs
    let id: String

    let title: String
    let description: String
    let level: String
    let location: String
    let instructorName: String
    let price: Int
    let capacity: Int
    let imageUrl: String?   // optional image URL

    // ✅ Custom init (still easy to create mock data)
    init(
        id: String,
        title: String,
        description: String,
        level: String,
        location: String,
        instructorName: String,
        price: Int,
        capacity: Int,
        imageUrl: String? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.level = level
        self.location = location
        self.instructorName = instructorName
        self.price = price
        self.capacity = capacity
        self.imageUrl = imageUrl
    }

    // ✅ Helper: allow old code that used Int id
    init(
        id: Int,
        title: String,
        description: String,
        level: String,
        location: String,
        instructorName: String,
        price: Int,
        capacity: Int,
        imageUrl: String? = nil
    ) {
        self.init(
            id: String(id),
            title: title,
            description: description,
            level: level,
            location: location,
            instructorName: instructorName,
            price: price,
            capacity: capacity,
            imageUrl: imageUrl
        )
    }
}

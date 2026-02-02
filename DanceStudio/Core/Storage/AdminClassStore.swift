import Foundation
import Combine

final class AdminClassStore: ObservableObject {
    static let shared = AdminClassStore()

    private init() {
        load() // ✅ Load saved classes when app starts
    }

    @Published var classes: [DanceClass] = [] {
        didSet {
            save() // ✅ Save anytime classes changes
        }
    }

    // MARK: - File location (Documents/classes.json)

    private var fileURL: URL {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return doc.appendingPathComponent("classes.json")
    }

    // MARK: - Public API

    func set(_ list: [DanceClass]) {
        classes = list
    }

    func add(_ item: DanceClass) {
        classes.insert(item, at: 0)
    }

    func update(_ item: DanceClass) {
        guard let idx = classes.firstIndex(where: { $0.id == item.id }) else { return }
        classes[idx] = item
    }

    func delete(id: String) {
        classes.removeAll { $0.id == id }
    }

    func find(id: String) -> DanceClass? {
        classes.first { $0.id == id }
    }

    // MARK: - Save / Load

    private func save() {
        do {
            let data = try JSONEncoder().encode(classes)
            try data.write(to: fileURL)
        } catch {
            print("❌ Failed to save classes:", error)
        }
    }

    private func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            classes = try JSONDecoder().decode([DanceClass].self, from: data)
        } catch {
            classes = []
        }
    }
}

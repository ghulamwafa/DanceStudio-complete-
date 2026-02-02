// DanceStudio/Core/Storage/LocalJSONStore.swift

import Foundation

enum LocalJSONStore {

    // Save location: iOS Documents folder (real persistent storage)
    private static func fileURL(_ filename: String) throws -> URL {
        let folder = try FileManager.default.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return folder.appendingPathComponent(filename)
    }

    static func save<T: Encodable>(_ value: T, as filename: String) {
        do {
            let url = try fileURL(filename)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted]
            let data = try encoder.encode(value)
            try data.write(to: url, options: [.atomic])
        } catch {
            print("❌ LocalJSONStore save error for \(filename):", error)
        }
    }

    static func load<T: Decodable>(_ type: T.Type, from filename: String, default defaultValue: T) -> T {
        do {
            let url = try fileURL(filename)
            guard FileManager.default.fileExists(atPath: url.path) else {
                return defaultValue
            }
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(type, from: data)
            return decoded
        } catch {
            print("❌ LocalJSONStore load error for \(filename):", error)
            return defaultValue
        }
    }

    static func delete(_ filename: String) {
        do {
            let url = try fileURL(filename)
            if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
        } catch {
            print("❌ LocalJSONStore delete error for \(filename):", error)
        }
    }
}

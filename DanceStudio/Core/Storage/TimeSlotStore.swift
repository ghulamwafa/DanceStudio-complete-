import Foundation
import Combine

final class TimeSlotStore: ObservableObject {
    static let shared = TimeSlotStore()
    private init() {}

    // ✅ String classId (PocketBase)
    @Published private(set) var slotsByClassId: [String: [String]] = [:]

    func slots(for classId: String) -> [String] {
        slotsByClassId[classId] ?? []
    }

    func addSlot(classId: String, timeText: String) {
        let clean = timeText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }

        var list = slotsByClassId[classId] ?? []
        if !list.contains(clean) {
            list.append(clean)
            list.sort()
            slotsByClassId[classId] = list
        }
    }

    func updateSlot(classId: String, oldText: String, newText: String) {
        let oldClean = oldText.trimmingCharacters(in: .whitespacesAndNewlines)
        let newClean = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !newClean.isEmpty else { return }

        var list = slotsByClassId[classId] ?? []
        if let idx = list.firstIndex(of: oldClean) {
            list[idx] = newClean
            list = Array(Set(list))
            list.sort()
            slotsByClassId[classId] = list
        }
    }

    func removeSlot(classId: String, timeText: String) {
        let clean = timeText.trimmingCharacters(in: .whitespacesAndNewlines)
        var list = slotsByClassId[classId] ?? []
        list.removeAll { $0 == clean }
        slotsByClassId[classId] = list
    }

    func clearAll() {
        slotsByClassId.removeAll()
    }
}

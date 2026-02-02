import SwiftUI

struct AddTimeSlotView: View {
    let classId: String

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var timeStore = TimeSlotStore.shared

    @State private var timeText: String = ""

    var body: some View {
        Form {
            Section("New Time Slot") {
                TextField("Example: 2026-02-01 18:00", text: $timeText)
            }

            Section {
                Button {
                    timeStore.addSlot(classId: classId, timeText: timeText)
                    dismiss()
                } label: {
                    Text("Save")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .navigationTitle("Add Time Slot")
        .navigationBarTitleDisplayMode(.inline)
    }
}

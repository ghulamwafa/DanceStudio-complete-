import SwiftUI

struct EditTimeSlotView: View {
    let classId: String
    let oldText: String

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var timeStore = TimeSlotStore.shared

    @State private var newText: String

    init(classId: String, oldText: String) {
        self.classId = classId
        self.oldText = oldText
        _newText = State(initialValue: oldText)
    }

    var body: some View {
        Form {
            Section("Edit Time Slot") {
                TextField("Time", text: $newText)
            }

            Section {
                Button {
                    timeStore.updateSlot(classId: classId, oldText: oldText, newText: newText)
                    dismiss()
                } label: {
                    Text("Update")
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                Button(role: .destructive) {
                    timeStore.removeSlot(classId: classId, timeText: oldText)
                    dismiss()
                } label: {
                    Text("Delete")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .navigationTitle("Edit Slot")
        .navigationBarTitleDisplayMode(.inline)
    }
}

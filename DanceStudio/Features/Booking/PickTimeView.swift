// DanceStudio/Features/Booking/PickTimeView.swift

import SwiftUI

struct PickTimeView: View {
    let danceClass: DanceClass

    @ObservedObject private var session = SessionStore.shared
    @ObservedObject private var bookingStore = BookingStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate = Date()
    @State private var selectedSlot: String? = nil

    @State private var showAlert = false
    @State private var alertMessage = ""

    // ✅ Fixed time slots (you can replace later with TimeSlotStore if you want)
    private let slotOptions = ["10:00", "12:00", "14:00", "16:00", "18:00", "20:00"]

    var body: some View {
        Form {

            // CLASS INFO
            Section("Class") {
                Text(danceClass.title).font(.headline)
                Text("Instructor: \(danceClass.instructorName)").font(.subheadline)
                Text("Location: \(danceClass.location)").font(.subheadline)
                Text("Level: \(danceClass.level)").font(.subheadline)
                Text("Price: \(danceClass.price) KZT").font(.subheadline)
            }

            // DATE
            Section("Select date") {
                DatePicker("Date", selection: $selectedDate, displayedComponents: [.date])
            }

            // TIME SLOT
            Section("Select time slot") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(slotOptions, id: \.self) { slot in
                            Button {
                                selectedSlot = slot
                            } label: {
                                Text(slot)
                                    .font(.caption)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 14)
                                    .background(selectedSlot == slot ? Color.orange : Color.gray.opacity(0.2))
                                    .foregroundColor(selectedSlot == slot ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                if selectedSlot == nil {
                    Text("Please select one time slot.")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            // ✅ CONFIRM (NO PAYMENT, NO WHATSAPP)
            Section("Confirm") {
                Button {
                    confirmBooking()
                } label: {
                    Text("Confirm Booking")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .disabled(selectedSlot == nil)
            }

            Section {
                Text("After you confirm, your booking will be sent to the Admin Panel as PENDING. Admin will confirm or reject it.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Pick Time")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Done", isPresented: $showAlert) {
            Button("OK") { dismiss() }
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Logic (NO WhatsApp)

    private func confirmBooking() {
        guard let slot = selectedSlot else { return }

        // Build date string
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        let datePart = formatter.string(from: selectedDate)
        let dateTimeString = "\(datePart) at \(slot)"

        // Student email (or Guest)
        let studentEmail = session.email?.trimmingCharacters(in: .whitespacesAndNewlines)
        let studentText = (studentEmail?.isEmpty == false) ? studentEmail! : "Guest"

        // ✅ Save booking (pending) -> visible in Admin Panel
        let newId = bookingStore.addBooking(
            classId: danceClass.id,
            classTitle: danceClass.title,
            dateTime: dateTimeString,
            amount: danceClass.price
        )

        alertMessage =
        """
        Booking request sent ✅

        ID: \(newId)
        Status: PENDING
        Student: \(studentText)

        Admin will confirm or reject in Admin Panel.
        """

        showAlert = true
    }
}

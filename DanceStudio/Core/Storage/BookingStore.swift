// DanceStudio/Core/Storage/BookingStore.swift

import Foundation
import Combine

final class BookingStore: ObservableObject {
    static let shared = BookingStore()
    private init() {}

    @Published var bookings: [Booking] = []

    // ✅ Add booking as "pending" (admin will confirm/reject)
    @discardableResult
    func addBooking(classId: String, classTitle: String, dateTime: String, amount: Int) -> Int {
        let newId = (bookings.map { $0.id }.max() ?? 0) + 1

        let new = Booking(
            id: newId,
            classId: classId,
            classTitle: classTitle,
            dateTime: dateTime,
            status: "pending",          // ✅ NEW DEFAULT
            paymentStatus: "unpaid",    // kept (legacy)
            amount: amount
        )

        bookings.insert(new, at: 0)
        return newId
    }

    // MARK: - Admin actions (Confirm / Reject)

    func confirm(bookingId: Int) {
        guard let idx = bookings.firstIndex(where: { $0.id == bookingId }) else { return }
        if !isClosedStatus(bookings[idx].status) {
            bookings[idx].status = "confirmed"
        }
    }

    func reject(bookingId: Int) {
        guard let idx = bookings.firstIndex(where: { $0.id == bookingId }) else { return }
        if !isClosedStatus(bookings[idx].status) {
            bookings[idx].status = "rejected"
        }
    }

    // MARK: - Student action (Cancel)

    func cancel(bookingId: Int) {
        guard let idx = bookings.firstIndex(where: { $0.id == bookingId }) else { return }
        bookings[idx].status = "canceled" // support both canceled/cancelled in UI
    }

    // MARK: - Optional legacy payment methods (keep to avoid errors)

    func markPaid(bookingId: Int) {
        guard let idx = bookings.firstIndex(where: { $0.id == bookingId }) else { return }
        let s = bookings[idx].status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if s != "canceled" && s != "cancelled" && s != "rejected" {
            bookings[idx].paymentStatus = "paid"
        }
    }

    func refund(bookingId: Int) {
        guard let idx = bookings.firstIndex(where: { $0.id == bookingId }) else { return }
        if bookings[idx].paymentStatus == "paid" {
            bookings[idx].paymentStatus = "refunded"
        }
    }

    // MARK: - Utilities

    func delete(bookingId: Int) {
        bookings.removeAll { $0.id == bookingId }
    }

    func clear() {
        bookings.removeAll()
    }

    private func isClosedStatus(_ status: String) -> Bool {
        let x = status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return x == "rejected" || x == "canceled" || x == "cancelled"
    }
}

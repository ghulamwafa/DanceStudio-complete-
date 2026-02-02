import Foundation

struct Booking: Identifiable, Codable, Hashable {

    // Local booking id for UI
    let id: Int

    // ✅ PocketBase class id (String)
    let classId: String

    let classTitle: String
    let dateTime: String

    // confirmed / canceled
    var status: String

    // unpaid / paid / refunded
    var paymentStatus: String

    // price in ₸
    let amount: Int

    // ✅ Date when booking was created (very important for teacher explanation)
    let createdAt: Date

    init(
        id: Int,
        classId: String,
        classTitle: String,
        dateTime: String,
        status: String,
        paymentStatus: String,
        amount: Int,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.classId = classId
        self.classTitle = classTitle
        self.dateTime = dateTime
        self.status = status
        self.paymentStatus = paymentStatus
        self.amount = amount
        self.createdAt = createdAt
    }
}

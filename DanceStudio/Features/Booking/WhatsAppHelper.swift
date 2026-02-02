import Foundation
import UIKit

enum WhatsAppHelper {

    // phone must be like: 77076569630 (NO +)
    static func openChat(phone: String, message: String) {
        let phoneClean = phone.filter { $0.isNumber } // remove + and spaces
        let text = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        //  safest method (works even if whatsapp:// fails)
        let waURL = URL(string: "https://wa.me/\(phoneClean)?text=\(text)")!

        UIApplication.shared.open(waURL)
    }
}

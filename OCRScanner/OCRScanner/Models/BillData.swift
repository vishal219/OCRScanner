import Foundation

struct BillData: Identifiable, Equatable {
    let id = UUID()
    var merchantName: String?
    var invoiceNumber: String?
    var date: String?          // normalized dd-MMM-yyyy
    var time: String?          // normalized HH:mm (24h)
    var totalAmount: String?   // preserves currency symbol
    var rawText: String        // full OCR text for debugging

    var isComplete: Bool {
        merchantName != nil && invoiceNumber != nil && date != nil && totalAmount != nil
    }
}

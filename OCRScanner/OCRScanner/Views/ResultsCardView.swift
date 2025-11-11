import SwiftUI

struct ResultsCardView: View {
    let result: BillData

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text("Merchant"); Spacer(); Text(result.merchantName ?? "–").bold() }
            HStack { Text("Bill Number"); Spacer(); Text(result.invoiceNumber ?? "–").bold() }
            HStack { Text("Date"); Spacer(); Text(result.date ?? "–").bold() }
            HStack { Text("Time"); Spacer(); Text(result.time ?? "–").bold() }
            HStack { Text("Total Amount"); Spacer(); Text(result.totalAmount ?? "–").bold() }
            Button { copyAll() } label: { Label("Copy All", systemImage: "doc.on.doc") }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemBackground)))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.secondary.opacity(0.2)))
    }

    private func copyAll() {
        let fields = [
            "Merchant Name: \(result.merchantName ?? "")",
            "Bill Number: \(result.invoiceNumber ?? "")",
            "Date: \(result.date ?? "")",
            "Time: \(result.time ?? "")",
            "Total Amount: \(result.totalAmount ?? "")"
        ]
        UIPasteboard.general.string = fields.joined(separator: "\n")
    }
}

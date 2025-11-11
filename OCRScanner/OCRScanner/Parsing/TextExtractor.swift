import Foundation

struct ExtractionResult<T> { let value: T?; let confidence: Double }

final class TextExtractor {
    struct Keys {
        static let invoice = ["invoice","inv","bill","receipt","txn","transaction"]
        static let totals  = ["grand total","total amount:","amount paid","net payable","total"]
    }

    private let currencyPattern = #"(?:(?:Rs\.?|INR|USD|EUR|GBP|\$|€|£|₹)\s*)?([+-]?\d{1,3}(?:[ ,]\d{3})*(?:\.\d{2})?)"#
    private let invoicePattern  = #"\b([A-Z0-9][A-Z0-9\-\/]{3,})\b"#

    func extract(from raw: String) -> BillData {
        let corrected = raw//OCRCorrection.contextAware(OCRCorrection.basic(raw))
        let norm = corrected.replacingOccurrences(of: "\t", with: " ")
        let lines = norm.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        let merchant = extractMerchant(from: lines)
        let invoice  = bestNearKeyword(lines: lines, keywords: Keys.invoice, pattern: invoicePattern)
        let total    = bestNearKeyword(lines: lines, keywords: Keys.totals, pattern: currencyPattern)

        let normalizedDate = DateFormatterUtility.normalizeDate(in: norm)
        let normalizedTime = DateFormatterUtility.normalizeTime(in: norm)

        return BillData(
            merchantName: merchant.value,
            invoiceNumber: invoice.value?.uppercased(),
            date: normalizedDate,
            time: normalizedTime,
            totalAmount: total.value,
            rawText: norm
        )
    }

    private func extractMerchant(from lines: [String]) -> ExtractionResult<String> {
        let candidates = lines.prefix(8).filter { !$0.isEmpty }
        var best: (String, Double)?
        for (i, line) in candidates.enumerated() {
            let letters = line.filter { $0.isLetter }
            let caps = letters.filter { $0.isUppercase }
            let uppercaseRatio = letters.isEmpty ? 0.0 : Double(caps.count)/Double(letters.count)
            let penalty = (["invoice","receipt","bill","tax","gst"].contains { line.lowercased().contains($0) }) ? 0.3 : 0.0
            let score = uppercaseRatio + (i == 0 ? 0.1 : 0) - penalty
            if best == nil || score > best!.1 { best = (line, score) }
        }
        return ExtractionResult(value: best?.0, confidence: best?.1 ?? 0)
    }

    private func bestNearKeyword(lines: [String], keywords: [String], pattern: String) -> ExtractionResult<String> {
        let regex = try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        var allCandidates: [(value: Double, text: String, index: Int, keyword: String)] = []

        
        for (idx, line) in lines.enumerated() {
            let lower = line.lowercased()
            guard let keyword = keywords.first(where: { lower.contains($0) }) else { continue }

            
            let windowEnd = min(idx + 5, lines.count - 1)
            for subIdx in idx...windowEnd {
                let text = lines[subIdx]
                let range = NSRange(location: 0, length: text.utf16.count)
                for m in regex.matches(in: text, range: range) {
                    if let r = Range(m.range(at: 1), in: text) {
                        let raw = String(text[r]).replacingOccurrences(of: ",", with: "")
                        if let num = Double(raw) {
                            allCandidates.append((num, raw, subIdx, keyword))
                        }
                    }
                }
            }
        }

        guard !allCandidates.isEmpty else {
            return ExtractionResult(value: nil, confidence: 0)
        }

        
        let threshold = (allCandidates.map { $0.value }.max() ?? 0) * 0.5
        let filtered = allCandidates.filter { $0.value >= threshold }

        // Weighted scoring: bottom-most and largest wins
        let best = filtered.max {
            if abs($0.value - $1.value) < 1 {
                return $0.index < $1.index // later line wins
            }
            return $0.value < $1.value    // larger value wins
        }

        return ExtractionResult(value: best?.text, confidence: 0.95)
    }



    private func prefixCurrency(in full: String, for amount: String) -> String? {
        let escaped = NSRegularExpression.escapedPattern(for: amount)
        let pat = "((?:Rs\\.?|INR|USD|EUR|GBP|\\$|€|£|₹)\\s*)" + escaped
        if let r = full.range(of: pat, options: .regularExpression) {
            return String(full[r]).replacingOccurrences(of: amount, with: "").trimmingCharacters(in: .whitespaces)
        }
        return "Rs. "
    }
}

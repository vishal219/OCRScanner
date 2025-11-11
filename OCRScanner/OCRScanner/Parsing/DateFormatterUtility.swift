import Foundation

enum DateFormatterUtility {
    private static let dateFormats: [String] = [
        "dd/MM/yy","dd/MM/yyyy","MM/dd/yy","MM/dd/yyyy",
        "yyyy-MM-dd","dd-MM-yyyy","dd-MM-yy",
        "dd.MM.yyyy","dd.MM.yy",
        "dd MMM yyyy","dd MMM yy","MMM dd yyyy","MMM dd, yyyy",
        "yyyy/MM/dd","dd-MMM-yyyy","yyyy.MM.dd"
    ]

    static func normalizeDate(in text: String) -> String? {
        let pattern = #"\b((?:\d{1,2}[\./\-]){2}\d{2,4}|(?:\d{4}[\-\/]\d{1,2}[\-\/]\d{1,2})|(?:[A-Za-z]{3,9}\s+\d{1,2},?\s+\d{2,4}))\b"#
        guard let match = text.range(of: pattern, options: .regularExpression) else { return nil }
        let candidate = String(text[match])
        let dfIn = DateFormatter(); dfIn.locale = Locale(identifier: "en_US_POSIX")
        let dfOut = DateFormatter(); dfOut.locale = dfIn.locale; dfOut.dateFormat = "dd-MMM-yyyy"
        for f in dateFormats { dfIn.dateFormat = f; if let d = dfIn.date(from: candidate) { return dfOut.string(from: d) } }
        return nil
    }

    static func normalizeTime(in text: String) -> String? {
        let pattern = #"\b([01]?\d|2[0-3]):[0-5]\d(?:\s?[APMapm]{2})?\b"#
        guard let match = text.range(of: pattern, options: .regularExpression) else { return nil }
        var candidate = String(text[match])
        candidate = candidate.replacingOccurrences(of: " ", with: "")
        let dfIn = DateFormatter(); dfIn.locale = Locale(identifier: "en_US_POSIX")
        let dfOut = DateFormatter(); dfOut.locale = dfIn.locale; dfOut.dateFormat = "HH:mm"
        let fmts = ["HH:mm","h:mma","hh:mma","h:mm a","hh:mm a"]
        for f in fmts { dfIn.dateFormat = f; if let d = dfIn.date(from: candidate.uppercased()) { return dfOut.string(from: d) } }
        return nil
    }
}

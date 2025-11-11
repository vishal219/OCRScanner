import Foundation

enum OCRCorrection {
    static func basic(_ text: String) -> String {
        var t = text
        let table: [String:String] = [
            "|": "1", "O ": "0 ", " O": " 0", "O": "0", "o": "0",
            "S": "5", "$": "S", "l": "1", "I": "1",
            "\u{20B9}": "Rs.", "—": "-", "–": "-"
        ]
        for (k,v) in table { t = t.replacingOccurrences(of: k, with: v) }
        return t
    }

    static func contextAware(_ text: String) -> String {
        text
    }
}

import Foundation

enum PhoneOptions {
    static let frenchOpenPrefixes = ["ouvre ", "lance ", "va sur "]
    static let azertyKey = "nativeFrenchAZERTY"
    static let permanentKey = "voice.manualStop"
    static var azerty: Bool { UserDefaults.standard.object(forKey: azertyKey) as? Bool ?? true }
    static var permanent: Bool { UserDefaults.standard.bool(forKey: permanentKey) }

    // The bridge accepts US HID positions. Only translate hardware keys, never pasted text.
    private static let french: [Character: Character] = [
        "a":"q", "q":"a", "z":"w", "w":"z", "m":";",
        "A":"Q", "Q":"A", "Z":"W", "W":"Z", "M":":",
        "1":"!", "2":"@", "3":"#", "4":"$", "5":"%", "6":"^", "7":"&", "8":"*", "9":"(", "0":")",
        ",":"m", "?":"M", ";":",", ".":"<", ":":".", "/":">", "=":"/", "+":"?",
        "&":"1", "\"":"3", "'":"4", "(":"5", "!":"8", ")":"-", "-":"=", "_":"+",
        "$":"]", "*":"}", "%":"\"", "@":"\u{60}", "#":"~"
    ]

    private static func encode(_ text: String, azerty: Bool) -> String? {
        var result = ""
        for c in text {
            guard let code = c.asciiValue else { return nil }
            if [8, 9, 10].contains(code) { result.append(c); continue }
            guard (32...126).contains(code) else { return nil }
            if !azerty || c == " " { result.append(c) }
            else if let key = french[c] { result.append(key) }
            else if c.isLetter { result.append(c) }
            else { return nil }
        }
        return result
    }

    static func typingRequests(_ text: String, frequency: Int?, azerty: Bool) -> [[String: Any]] {
        func keys(_ value: String) -> [String: Any] {
            var request: [String: Any] = ["op": "type_keys", "text": value]
            if let frequency { request["frequency"] = frequency }
            return request
        }
        if let encoded = encode(text, azerty: azerty) { return [keys(encoded)] }
        var requests: [[String: Any]] = []
        var run = ""
        var controls = false
        func flush() {
            guard !run.isEmpty else { return }
            requests.append(encode(run, azerty: azerty).map(keys) ?? ["op": "type_text", "text": run, "clear": false, "submit": false])
            run = ""
        }
        for scalar in text.unicodeScalars {
            let isControl = scalar.value == 8 || scalar.value == 9 || scalar.value == 10
            if isControl != controls { flush(); controls = isControl }
            run.unicodeScalars.append(scalar)
        }
        flush()
        return requests
    }
}

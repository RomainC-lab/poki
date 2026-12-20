import Foundation

// Use a fresh process for each preference: the app reads it once per launch.
@main struct CheckControlMethod {
    static func main() {
        let text = "azqwM 10.?\t\n"
        let keys = PhoneOptions.typingRequests(text, frequency: 55, azerty: true)
        precondition(keys.count == 1 && keys[0]["text"] as? String == "qwaz: !)<M\t\n")
        precondition(keys[0]["frequency"] as? Int == 55)
        precondition(PhoneOptions.typingRequests(text, frequency: nil, azerty: false)[0]["text"] as? String == text)
        let mixed = PhoneOptions.typingRequests("maé👋\u{8}\naz", frequency: nil, azerty: true)
        precondition(mixed.compactMap { $0["op"] as? String } == ["type_text", "type_keys", "type_keys"])
        precondition(mixed.compactMap { $0["text"] as? String } == ["maé👋", "\u{8}\n", "qw"])
        for awaiting in [false, true] {
            for manual in [false, true] {
                let action = VoiceBackgroundIdlePolicy.evaluate(
                    inBackground: true, isIdle: true, awaitingPhoneTaskReturn: awaiting,
                    hasCompletedTurn: true, hasUserTurn: true, startedInBackgroundForInitialUtterance: false,
                    openingBufferedDuration: .zero, permanent: manual)
                precondition((action == .keepOpen) == manual)
            }
        }
        print("Keyboard and background voice checks passed")
        let expected = CommandLine.arguments.last!
        precondition(AutomationPath.current.rawValue == expected)
        precondition(ComputerPreparation.enabled == (expected == "in-process"))
        for (major, method) in [(26, AutomationPath.inProcess), (27, .nativeServices)] {
            let os = OperatingSystemVersion(majorVersion: major, minorVersion: 0, patchVersion: 0)
            precondition(AutomationPath.chosen(nil, iOS: os) == method)
            precondition(AutomationPath.chosen(expected, iOS: os).rawValue == expected)
        }
        print("Loaded \(expected), computer preparation \(ComputerPreparation.enabled)")
    }
}

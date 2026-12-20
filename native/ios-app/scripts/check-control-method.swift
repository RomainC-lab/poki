import Foundation

// Use a fresh process for each preference: the app reads it once per launch.
@main struct CheckControlMethod {
    static func main() {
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

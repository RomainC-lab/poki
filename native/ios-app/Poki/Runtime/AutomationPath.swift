import Foundation

/// Which side carries out PokiCore's actions: Poki Runner (WebDriverAgent on port 8100), Poki's own
/// process (`InProcessWDA`), or the phone's paired developer services (`NativeServicesWDA`). Read once
/// per launch (`-automationPath runner` chooses Poki Runner), so setup, Home and the transport always agree.
enum AutomationPath: String, CaseIterable, Identifiable {
    case runner
    case inProcess = "in-process"
    /// The paired developer services over the device tunnel, from the phone itself: no XCTest session,
    /// so iOS shows no automation banner.
    case nativeServices = "native-services"
    var id: String { rawValue }
    static let current: AutomationPath = {
        #if targetEnvironment(simulator)
        // A simulator has no device tunnel: Automatic stays on the XCTest session there.
        return pinned ?? .inProcess
        #else
        return chosen(savedMethod, iOS: ProcessInfo.processInfo.operatingSystemVersion)
        #endif
    }()

    /// The method saved in Settings (`automationPath`), if any. Nothing saved is Automatic.
    static let savedMethod = UserDefaults.standard.string(forKey: "automationPath")

    /// The saved method when it names a path, otherwise the default for this iOS version.
    static func chosen(_ saved: String?, iOS: OperatingSystemVersion) -> AutomationPath {
        saved.flatMap(AutomationPath.init(rawValue:)) ?? defaultPath(iOS: iOS)
    }

    /// The paired services stream the screen and take touches only from iOS 27: earlier versions
    /// keep the XCTest session.
    static func defaultPath(iOS: OperatingSystemVersion) -> AutomationPath {
        iOS.majorVersion >= 27 ? .nativeServices : .inProcess
    }

    /// The method this launch runs on when the owner pinned one, nil under Automatic.
    static let pinned = savedMethod.flatMap(AutomationPath.init(rawValue:))
}

enum ComputerPreparation {
    // The computer-mounted image alone only supports the in-process XCTest path.
    // Resolve this once, from the same launch snapshot as the transport and Setup.
    static let enabled = usesComputerImage(for: AutomationPath.current)

    static func usesComputerImage(for method: AutomationPath) -> Bool {
        method == .inProcess
    }
}

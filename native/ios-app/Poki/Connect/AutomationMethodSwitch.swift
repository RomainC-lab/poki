import SwiftUI

/// Advanced: how Poki controls the phone, as one switch. The choice is saved as `automationPath` and read
/// once per launch (`AutomationPath.current`), so it takes effect when Poki starts again.
struct AutomationMethodSwitch: View {
    @Environment(AppModel.self) private var model
    @AppStorage(ActivityController.nativeProgressKey) private var showProgress = false
    @AppStorage(PhoneOptions.azertyKey) private var azerty = true
    @AppStorage(PhoneOptions.permanentKey) private var permanent = false
    /// nil is Automatic: the method follows the iOS version.
    @AppStorage("automationPath") private var saved: String?

    private static let automatic = "automatic"
    private static let native = AutomationPath.nativeServices.rawValue
    private static let xctest = AutomationPath.inProcess.rawValue

    /// What the switch shows. A separate Poki Runner, chosen in Testing Options, is neither of the two
    /// methods offered here and reads as Automatic until the owner picks one.
    private var shown: String {
        saved == Self.native || saved == Self.xctest ? (saved ?? Self.automatic) : Self.automatic
    }

    private var detail: LocalizedStringKey {
        switch shown {
        case Self.native: return "Native services: no automation banner. Needs iOS 27, the local connection, and Wi-Fi when it starts."
        case Self.xctest: return "XCTest session: works on every iOS version. iOS shows its automation banner while Poki controls the phone."
        default: return "Automatic: native services on iOS 27 or later, the XCTest session on earlier versions."
        }
    }

    var body: some View {
        Section {
            Picker("Control Method", selection: Binding(get: { shown }, set: { saved = $0 == Self.automatic ? nil : $0 })) {
                Text("Automatic").tag(Self.automatic)
                Text("Native").tag(Self.native)
                Text("XCTest").tag(Self.xctest)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("advanced.controlMethod")
            LabeledContent("Loaded this launch") {
                switch model.automationPath {
                case .nativeServices: Text("Native services")
                case .inProcess: Text("XCTest")
                case .runner: Text("Poki Runner")
                }
            }
            .accessibilityIdentifier("advanced.loadedControlMethod")
            if model.automationPath == .nativeServices {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    LabeledContent("Native commands accepted", value: String(model.nativeCommandCount))
                }
            }
            if model.automationPath == .nativeServices || shown == Self.native {
                Toggle("French keyboard (AZERTY)", isOn: $azerty)
                Toggle("Show task progress in Live Activity", isOn: $showProgress)
            }
            Toggle("Permanent assistant", isOn: $permanent)
        } header: {
            Group {
                SettingsHeader("Control Method")
            }
            .settingsHeader()
        } footer: {
            Group {
                VStack(alignment: .leading, spacing: 4) {
                    Text(detail)
                    Text("Start a new voice session after changing this setting. The permanent assistant keeps the microphone active in other apps, including during media playback, until you tap Stop. iOS can interrupt it. Headphones recommended.")
                    if saved != AutomationPath.savedMethod {
                        Text("Quit Poki and open it again to apply.").foregroundStyle(.orange)
                    }
                }
            }
            .settingsFooter()
        }
    }
}

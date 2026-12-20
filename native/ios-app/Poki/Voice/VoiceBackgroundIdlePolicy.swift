import Foundation

/// Pure decision policy for background voice idle shutdown.
/// Preserves active foreground sessions, running tasks, and initial background capture windows,
/// while by default closing immediately once a background turn or reply finishes or when an idle session backgrounds.
enum VoiceBackgroundIdleAction: Equatable, Sendable {
    case keepOpen
    case closeImmediately(reason: String)
    case closeAfter(delay: Duration, reason: String)
}

struct VoiceBackgroundIdlePolicy: Sendable {
    static let initialUtteranceWindow: Duration = .seconds(15)

    static func evaluate(
        inBackground: Bool,
        isIdle: Bool,
        awaitingPhoneTaskReturn: Bool,
        hasCompletedTurn: Bool,
        hasUserTurn: Bool,
        startedInBackgroundForInitialUtterance: Bool,
        openingBufferedDuration: Duration,
        permanent: Bool = false
    ) -> VoiceBackgroundIdleAction {
        if permanent { return .keepOpen }
        guard inBackground, isIdle else { return .keepOpen }
        if awaitingPhoneTaskReturn {
            return .closeAfter(delay: .seconds(60), reason: "no follow-up after phone task")
        }
        if !hasCompletedTurn && !hasUserTurn && (startedInBackgroundForInitialUtterance || openingBufferedDuration > .zero) {
            let delay = initialUtteranceWindow + openingBufferedDuration
            return .closeAfter(delay: delay, reason: "no opening speech arrived in the background")
        }
        if hasCompletedTurn {
            return .closeImmediately(reason: "background voice turn completed")
        }
        return .closeImmediately(reason: "voice session idle in the background")
    }
}

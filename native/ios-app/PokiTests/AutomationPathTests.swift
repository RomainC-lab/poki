import Foundation
import XCTest
@testable import Poki

final class AutomationPathTests: XCTestCase {
    private let iOS26 = OperatingSystemVersion(majorVersion: 26, minorVersion: 4, patchVersion: 0)
    private let iOS27 = OperatingSystemVersion(majorVersion: 27, minorVersion: 0, patchVersion: 0)

    func testAutomaticFollowsTheIOSVersion() {
        XCTAssertEqual(AutomationPath.chosen(nil, iOS: iOS26), .inProcess)
        XCTAssertEqual(AutomationPath.chosen(nil, iOS: iOS27), .nativeServices)
        XCTAssertEqual(AutomationPath.chosen("automatic", iOS: iOS27), .nativeServices)
    }

    func testASavedMethodWinsOverTheIOSVersion() {
        XCTAssertEqual(AutomationPath.chosen("in-process", iOS: iOS27), .inProcess)
        XCTAssertEqual(AutomationPath.chosen("native-services", iOS: iOS26), .nativeServices)
        XCTAssertEqual(AutomationPath.chosen("runner", iOS: iOS27), .runner)
    }
}

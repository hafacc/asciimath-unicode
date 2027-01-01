import Foundation
import KeyboardKit
import Testing

/// Stands in for the system, recording the calls and failing them if told to.
private final class FakeSystem: InputSourceSystem {
    var registerStatus: Int32 = 0
    var calls: [String] = []

    func register(bundleURL: URL) -> Int32 {
        calls.append("register \(bundleURL.path)")
        return registerStatus
    }
}

private let bundleURL = URL(fileURLWithPath: "/Library/Input Methods/AsciiMathUnicode.app")

@Test func argumentsChooseTheMode() {
    #expect(LaunchMode(arguments: []) == .serve)
    #expect(LaunchMode(arguments: ["-NSDocumentRevisionsDebugMode", "YES"]) == .serve)
    #expect(LaunchMode(arguments: ["-psn_0_12345"]) == .serve)
    #expect(LaunchMode(arguments: ["--install"]) == .serve)
    #expect(LaunchMode(arguments: ["--register"]) == .register)
    #expect(LaunchMode(arguments: ["--register", "--select"]) == .invalid)
}

@Test func registeringOnlyRegisters() throws {
    let system = FakeSystem()
    try InputSourceInstaller.register(bundleURL: bundleURL, system: system)
    #expect(system.calls == ["register /Library/Input Methods/AsciiMathUnicode.app"])
}

@Test func registeringFailsWithTheStatus() {
    let system = FakeSystem()
    system.registerStatus = -50
    let error = #expect(throws: InstallError.self) {
        try InputSourceInstaller.register(bundleURL: bundleURL, system: system)
    }
    #expect(error?.status == -50)
}

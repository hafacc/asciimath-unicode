import Foundation
import KeyboardKit
import Testing

/// Stands in for the system, recording the calls and failing those it's told to.
private final class FakeSystem: InputSourceSystem {
    struct Source: Equatable {
        var name: String
        var enableCapable = true
        var selectCapable = true
        var enabled = false
        var selected = false
    }

    var installed: [Source]
    var registerStatus: Int32 = 0
    var disableStatus: Int32 = 0
    var enableStatus: Int32 = 0
    var selectStatus: Int32 = 0
    var calls: [String] = []

    init(_ installed: [Source]) {
        self.installed = installed
    }

    func register(bundleURL: URL) -> Int32 {
        calls.append("register \(bundleURL.path)")
        return registerStatus
    }

    func sources(bundleIdentifier: String) -> [Source] {
        calls.append("sources \(bundleIdentifier)")
        return installed
    }

    func canEnable(_ source: Source) -> Bool {
        source.enableCapable
    }

    func canSelect(_ source: Source) -> Bool {
        source.selectCapable
    }

    func isEnabled(_ source: Source) -> Bool {
        source.enabled
    }

    func isSelected(_ source: Source) -> Bool {
        source.selected
    }

    func disable(_ source: Source) -> Int32 {
        calls.append("disable \(source.name)")
        return disableStatus
    }

    func enable(_ source: Source) -> Int32 {
        calls.append("enable \(source.name)")
        return enableStatus
    }

    func select(_ source: Source) -> Int32 {
        calls.append("select \(source.name)")
        return selectStatus
    }
}

private let bundleURL = URL(fileURLWithPath: "/Library/Input Methods/AsciiMathUnicode.app")
private let identifier = "cc.hafa.inputmethod.AsciiMathUnicode"

private func install(_ system: FakeSystem, select: Bool) throws(InstallError) {
    try InputSourceInstaller.install(
        bundleURL: bundleURL, bundleIdentifier: identifier, select: select, system: system)
}

@Test func argumentsChooseTheMode() {
    #expect(LaunchMode(arguments: []) == .serve)
    #expect(LaunchMode(arguments: ["-NSDocumentRevisionsDebugMode", "YES"]) == .serve)
    #expect(LaunchMode(arguments: ["-psn_0_12345"]) == .serve)
    #expect(LaunchMode(arguments: ["--select"]) == .serve)
    #expect(LaunchMode(arguments: ["--register"]) == .register)
    #expect(LaunchMode(arguments: ["--register", "--select"]) == .invalid)
    #expect(LaunchMode(arguments: ["--install"]) == .install(select: false))
    #expect(LaunchMode(arguments: ["--install", "--select"]) == .install(select: true))
    #expect(LaunchMode(arguments: ["--install", "--other"]) == .invalid)
    #expect(LaunchMode(arguments: ["--install", "--select", "--select"]) == .invalid)
}

@Test func registeringOnlyRegisters() throws {
    let system = FakeSystem([.init(name: "keyboard")])
    try InputSourceInstaller.register(bundleURL: bundleURL, system: system)
    #expect(system.calls == ["register /Library/Input Methods/AsciiMathUnicode.app"])
}

@Test func registeringFailsWithTheStatus() {
    let system = FakeSystem([.init(name: "keyboard")])
    system.registerStatus = -50
    let error = #expect(throws: InstallError.self) {
        try InputSourceInstaller.register(bundleURL: bundleURL, system: system)
    }
    #expect(error?.status == -50)
}

@Test func installingRegistersAndEnablesWithoutSelecting() throws {
    let system = FakeSystem([.init(name: "keyboard")])
    try install(system, select: false)
    #expect(
        system.calls == [
            "register /Library/Input Methods/AsciiMathUnicode.app", "sources \(identifier)",
            "enable keyboard",
        ])
}

@Test func enabledSourcesAreDisabledBeforeBeingEnabled() throws {
    let system = FakeSystem([.init(name: "on", enabled: true), .init(name: "off")])
    try install(system, select: false)
    #expect(
        system.calls == [
            "register /Library/Input Methods/AsciiMathUnicode.app", "sources \(identifier)",
            "disable on", "enable on", "enable off",
        ])
}

@Test func theSelectedSourceIsSelectedAgain() throws {
    let system = FakeSystem([
        .init(name: "mode", enabled: true),
        .init(name: "other mode", enabled: true, selected: true),
    ])
    try install(system, select: false)
    #expect(system.calls.last == "select other mode")
}

@Test func selectingPicksTheFirstSelectableSource() throws {
    let system = FakeSystem([
        .init(name: "method", selectCapable: false), .init(name: "mode"),
        .init(name: "other mode"),
    ])
    try install(system, select: true)
    #expect(system.calls.filter { $0.hasPrefix("select") } == ["select mode"])
}

@Test func onlyEnableCapableSourcesAreEnabled() throws {
    let system = FakeSystem([.init(name: "fixed", enableCapable: false), .init(name: "mode")])
    try install(system, select: false)
    #expect(system.calls.filter { $0.hasPrefix("enable") } == ["enable mode"])
}

@Test func failuresStopAtTheirStep() {
    let unregistered = FakeSystem([.init(name: "keyboard")])
    unregistered.registerStatus = -50
    #expect(throws: InstallError.self) { try install(unregistered, select: true) }
    #expect(unregistered.calls.count == 1)

    let missing = FakeSystem([])
    #expect(throws: InstallError.self) { try install(missing, select: false) }

    let stuck = FakeSystem([.init(name: "keyboard", enabled: true)])
    stuck.disableStatus = -3
    let disableError = #expect(throws: InstallError.self) { try install(stuck, select: true) }
    #expect(disableError?.status == -3)
    #expect(!stuck.calls.contains("enable keyboard"))

    let disabled = FakeSystem([.init(name: "keyboard")])
    disabled.enableStatus = -1
    let enableError = #expect(throws: InstallError.self) { try install(disabled, select: true) }
    #expect(enableError?.status == -1)
    #expect(!disabled.calls.contains("select keyboard"))

    let unselected = FakeSystem([.init(name: "keyboard")])
    unselected.selectStatus = -2
    let selectError = #expect(throws: InstallError.self) {
        try install(unselected, select: true)
    }
    #expect(selectError?.status == -2)

    let unselectable = FakeSystem([.init(name: "keyboard", selectCapable: false)])
    #expect(throws: InstallError.self) { try install(unselectable, select: true) }
    #expect(throws: Never.self) { try install(unselectable, select: false) }
}

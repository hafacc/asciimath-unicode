public import Foundation

/// What the app was started to do, read from its command-line arguments.
public enum LaunchMode: Equatable, Sendable {
    /// Serve the input method, as when the system starts it.
    case serve
    /// Register the keyboard with the system, then exit.
    case register
    /// Register the keyboard with the system and enable it, selecting it too if `select`, then
    /// exit.
    case install(select: Bool)
    /// `--register` or `--install` followed by something it doesn't take.
    case invalid

    /// The arguments that ask for `register` or `install`.
    public static let usage = "usage: AsciiMathUnicode --register | --install [--select]"

    /// Reads the arguments after the program's name.
    ///
    /// Anything that doesn't start with `--register` or `--install` serves, since the system and Xcode pass
    /// arguments of their own.
    public init(arguments: [String]) {
        switch arguments {
        case ["--register"]: self = .register
        case ["--install"]: self = .install(select: false)
        case ["--install", "--select"]: self = .install(select: true)
        case let arguments where ["--register", "--install"].contains(arguments.first):
            self = .invalid
        default: self = .serve
        }
    }
}

/// The calls to the Text Input Sources service that installing makes, so tests can stand in
/// for the system.
public protocol InputSourceSystem {
    /// An input source the system knows of.
    associatedtype Source

    /// Adds the input sources of the bundle at `bundleURL` to those the system knows of.
    func register(bundleURL: URL) -> Int32
    /// The input sources, enabled or not, of the bundle with `bundleIdentifier`.
    func sources(bundleIdentifier: String) -> [Source]
    /// Whether `source` can be enabled.
    func canEnable(_ source: Source) -> Bool
    /// Whether `source` can be selected.
    func canSelect(_ source: Source) -> Bool
    /// Whether `source` is in the input menu.
    func isEnabled(_ source: Source) -> Bool
    /// Whether typing goes through `source`.
    func isSelected(_ source: Source) -> Bool
    /// Removes `source` from the input menu.
    func disable(_ source: Source) -> Int32
    /// Adds `source` to the input menu.
    func enable(_ source: Source) -> Int32
    /// Makes `source` the one typing goes through.
    func select(_ source: Source) -> Int32
}

/// The error for an installing step that failed.
public struct InstallError: Error, Equatable, CustomStringConvertible {
    /// What failed.
    public let step: String
    /// The status the system returned, or nil if it returned no error.
    public let status: Int32?

    /// Says what failed and the status.
    public var description: String {
        if let status {
            "\(step) failed with status \(status)"
        } else {
            "\(step) failed"
        }
    }
}

/// Registers the keyboard and puts it back in the input menu.
///
/// After the app's bundle is replaced, the system's list of input sources, which only root
/// rewrites, still describes the old bundle, so the keyboard drops out of the input menu the
/// next time a user's list is rebuilt from it. The installer runs the new copy with
/// `--register` as root to update that list and with `--install` as the user to put the keyboard
/// back.
public enum InputSourceInstaller {
    /// Registers the bundle at `bundleURL`.
    ///
    /// - Throws: `InstallError` if the system refuses it.
    public static func register<System: InputSourceSystem>(
        bundleURL: URL, system: System
    ) throws(InstallError) {
        let registered = system.register(bundleURL: bundleURL)
        if registered != 0 {
            throw InstallError(step: "registering \(bundleURL.path)", status: registered)
        }
    }

    /// Registers the bundle at `bundleURL`, enables its input sources and, if `select`, selects
    /// the first that can be.
    ///
    /// A source that is already enabled is disabled and enabled again, so that the input menu and
    /// running apps read it anew, and one that was selected is selected again.
    ///
    /// - Throws: `InstallError` for the first step that fails.
    public static func install<System: InputSourceSystem>(
        bundleURL: URL, bundleIdentifier: String, select: Bool, system: System
    ) throws(InstallError) {
        try register(bundleURL: bundleURL, system: system)
        let sources = system.sources(bundleIdentifier: bundleIdentifier)
        if sources.isEmpty {
            throw InstallError(step: "finding the input source \(bundleIdentifier)", status: nil)
        }
        let selectedBefore = sources.first(where: system.isSelected)
        for source in sources where system.canEnable(source) {
            if system.isEnabled(source) {
                let disabled = system.disable(source)
                if disabled != 0 {
                    throw InstallError(step: "disabling the input source", status: disabled)
                }
            }
            let enabled = system.enable(source)
            if enabled != 0 {
                throw InstallError(step: "enabling the input source", status: enabled)
            }
        }
        if select || selectedBefore != nil {
            if let source = selectedBefore ?? sources.first(where: system.canSelect) {
                let selected = system.select(source)
                if selected != 0 {
                    throw InstallError(step: "selecting the input source", status: selected)
                }
            } else {
                throw InstallError(step: "finding an input source to select", status: nil)
            }
        }
    }
}

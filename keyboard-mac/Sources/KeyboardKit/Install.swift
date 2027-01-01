public import Foundation

/// What the app was started to do, read from its command-line arguments.
public enum LaunchMode: Equatable, Sendable {
    /// Serve the input method, as when the system starts it.
    case serve
    /// Register the keyboard with the system, then exit.
    case register
    /// `--register` followed by something it doesn't take.
    case invalid

    /// The arguments that ask for `register`.
    public static let usage = "usage: AsciiMathUnicode --register"

    /// Reads the arguments after the program's name.
    ///
    /// Anything that doesn't start with `--register` serves, since the system and Xcode pass
    /// arguments of their own.
    public init(arguments: [String]) {
        switch arguments {
        case ["--register"]: self = .register
        case let arguments where arguments.first == "--register": self = .invalid
        default: self = .serve
        }
    }
}

/// The calls to the Text Input Sources service that registering makes, so tests can stand in
/// for the system.
public protocol InputSourceSystem {
    /// Adds the input sources of the bundle at `bundleURL` to those the system knows of.
    func register(bundleURL: URL) -> Int32
}

/// The error for a registering step that failed.
public struct InstallError: Error, Equatable, CustomStringConvertible {
    /// What failed.
    public let step: String
    /// The status the system returned.
    public let status: Int32

    /// Says what failed and the status.
    public var description: String {
        "\(step) failed with status \(status)"
    }
}

/// Registers the keyboard with the system.
///
/// The installer runs the new copy with `--register` as root, to update the system's list of
/// input sources, which only root rewrites, and as the logged-in user. It leaves the running copy
/// alone, since macOS can't switch a running input method to a new version; the new one starts at
/// the next login.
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
}

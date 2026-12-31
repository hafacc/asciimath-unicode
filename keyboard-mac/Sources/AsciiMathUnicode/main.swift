import Cocoa
import InputMethodKit
import KeyboardKit

switch LaunchMode(arguments: Array(CommandLine.arguments.dropFirst())) {
case .serve:
    break
case .register:
    do {
        try InputSourceInstaller.register(
            bundleURL: Bundle.main.bundleURL, system: CarbonInputSources())
        exit(0)
    } catch {
        FileHandle.standardError.write(Data("error: \(error)\n".utf8))
        exit(1)
    }
case .install(let select):
    do {
        try InputSourceInstaller.install(
            bundleURL: Bundle.main.bundleURL,
            bundleIdentifier: Bundle.main.bundleIdentifier ?? "",
            select: select,
            system: CarbonInputSources())
        exit(0)
    } catch {
        FileHandle.standardError.write(Data("error: \(error)\n".utf8))
        exit(1)
    }
case .invalid:
    FileHandle.standardError.write(Data("\(LaunchMode.usage)\n".utf8))
    exit(2)
}

/// The connection apps type through, which the list of offered names shows through too.
let server: IMKServer = {
    if let connectionName = Bundle.main.infoDictionary?["InputMethodConnectionName"] as? String,
        let server = IMKServer(name: connectionName, bundleIdentifier: Bundle.main.bundleIdentifier)
    {
        server
    } else {
        fatalError("can't start the input method server; is this running from its app bundle?")
    }
}()

// the system looks the controller up by its name in Info.plist, which the linker can't see
_ = InputController.self

withExtendedLifetime(server) {
    NSApplication.shared.run()
}

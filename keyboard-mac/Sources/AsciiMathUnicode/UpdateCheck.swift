import KeyboardKit
import SwiftUI

/// What a check for updates found.
private enum CheckResult {
    case upToDate
    case available(Version)
    /// A newer version than the one running is installed, and takes over at the next login.
    case installed(Version)
    case failed
}

private struct UpdateView: View {
    let result: CheckResult
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(message)
            HStack {
                Spacer()
                if case .available = result {
                    Button(Copy.updateLater, role: .cancel, action: close)
                    Button(Copy.updateDownload) {
                        if let url = Updates.downloadURL {
                            NSWorkspace.shared.open(url)
                        }
                        close()
                    }
                    .keyboardShortcut(.defaultAction)
                } else {
                    Button(Copy.updateDismiss, action: close)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(20)
        .frame(width: 360)
        .fixedSize()
    }

    private var message: String {
        switch result {
        case .upToDate: Copy.updateUpToDate
        case .available(let version): Copy.updateAvailable(version.description)
        case .installed(let version): Copy.updateInstalled(version.description)
        case .failed: Copy.updateFailed
        }
    }
}

/// Checks GitHub for a newer release when asked to, and says what it found.
@MainActor
enum UpdateCheck {
    private static var window: NSWindow?
    private static var isChecking = false

    static func run() {
        if !isChecking {
            isChecking = true
            Task {
                let result = await check()
                isChecking = false
                show(result)
            }
        }
    }

    /// Whether a newer version than the one running is installed, waiting for the next login.
    static var isWaitingForLogin: Bool {
        if let running = runningVersion, let installed = installedVersion {
            installed > running
        } else {
            false
        }
    }

    private static var runningVersion: Version? {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String).flatMap(Version.init)
    }

    // the installer replaces the app on disk while the old version keeps running
    private static var installedVersion: Version? {
        Version(bundleAt: Bundle.main.bundleURL) ?? runningVersion
    }

    private static func check() async -> CheckResult {
        if let installed = installedVersion, let url = Updates.latestURL {
            var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                if (response as? HTTPURLResponse)?.statusCode == 200 {
                    let latest = try Updates.latestVersion(from: data)
                    if latest > installed {
                        return .available(latest)
                    } else if let running = runningVersion, installed > running {
                        return .installed(installed)
                    } else {
                        return .upToDate
                    }
                } else {
                    return .failed
                }
            } catch {
                return .failed
            }
        } else {
            return .failed
        }
    }

    // a window rather than a modal alert, which would stop the keyboard answering keys in every
    // app until it was dismissed
    private static func show(_ result: CheckResult) {
        window?.close()
        let view = UpdateView(result: result) { close() }
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = Copy.updateWindowTitle
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        self.window = window
        // an input method has no dock icon or menu bar to come forward with
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private static func close() {
        window?.close()
        window = nil
        // hands the keyboard focus back to the app that was being typed in
        NSApp.deactivate()
    }
}

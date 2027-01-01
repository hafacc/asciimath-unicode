import Carbon
import Foundation
import KeyboardKit

/// The Text Input Sources service itself.
struct CarbonInputSources: InputSourceSystem {
    func register(bundleURL: URL) -> Int32 {
        TISRegisterInputSource(bundleURL as CFURL)
    }

    func sources(bundleIdentifier: String) -> [TISInputSource] {
        let filter = [kTISPropertyBundleID as String: bundleIdentifier] as CFDictionary
        return unsafe TISCreateInputSourceList(filter, true)?.takeRetainedValue()
            as? [TISInputSource] ?? []
    }

    func canEnable(_ source: TISInputSource) -> Bool {
        flag(source, kTISPropertyInputSourceIsEnableCapable)
    }

    func canSelect(_ source: TISInputSource) -> Bool {
        flag(source, kTISPropertyInputSourceIsSelectCapable)
    }

    func isEnabled(_ source: TISInputSource) -> Bool {
        flag(source, kTISPropertyInputSourceIsEnabled)
    }

    func isSelected(_ source: TISInputSource) -> Bool {
        flag(source, kTISPropertyInputSourceIsSelected)
    }

    func disable(_ source: TISInputSource) -> Int32 {
        TISDisableInputSource(source)
    }

    func enable(_ source: TISInputSource) -> Int32 {
        TISEnableInputSource(source)
    }

    func select(_ source: TISInputSource) -> Int32 {
        TISSelectInputSource(source)
    }

    private func flag(_ source: TISInputSource, _ property: CFString) -> Bool {
        if let value = unsafe TISGetInputSourceProperty(source, property) {
            unsafe CFBooleanGetValue(Unmanaged<CFBoolean>.fromOpaque(value).takeUnretainedValue())
        } else {
            false
        }
    }
}

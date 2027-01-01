import Carbon
import Foundation
import KeyboardKit

/// The Text Input Sources service itself.
struct CarbonInputSources: InputSourceSystem {
    func register(bundleURL: URL) -> Int32 {
        TISRegisterInputSource(bundleURL as CFURL)
    }
}

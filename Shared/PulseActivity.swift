import ActivityKit
import Foundation

/// Laufendes Training in der Dynamic Island und auf dem Sperrbildschirm.
struct PulseActivity: ActivityAttributes {
    struct ContentState: Codable, Hashable { var bpm: Int; var zone: Int; var zoneName: String; var share: Double }
    var sport: String
    var start: Date
    /// Zone, in der man bleiben will
    var target: Int?
    var color: UInt32?, gear: String?
}

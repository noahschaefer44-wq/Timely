import ActivityKit
import Foundation

/// Nächster Termin auf dem Sperrbildschirm. Von App und Erweiterung benutzt.
/// Neue Felder können fehlen, eine Anzeige aus der alten Version läuft sonst nicht weiter.
struct NextEvent: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String; var place: String; var start: Date; var end: Date
        /// Name aus dem Bilderbuch, Slimely hat es verschluckt
        var picture: String?
        var after: String?
        var color: UInt32?, gear: String?
    }
}

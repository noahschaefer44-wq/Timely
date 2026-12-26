import Foundation

/// Hebt eine Menschenstimme etwas an, damit sie zu einem kleinen Schleim passt. Sonst bleibt sie, wie sie ist: kein Wabbeln, kein Hall, keine Blasen zwischen den Wörtern.
public enum SlimeVoice {
    /// Wie hoch er klingt. Das Modell spricht um denselben Faktor langsamer, damit das Tempo gleich bleibt.
    public enum Height: String, CaseIterable, Sendable {
        case low, middle, high
        public var lift: Double { switch self { case .low: 1.0; case .middle: 1.12; case .high: 1.24 } }
        public var name: String { switch self { case .low: "Tief"; case .middle: "Mittel"; case .high: "Hoch" } }
    }
    /// So schnell darf er reden. 1 ist normales Erzähltempo.
    public static let paces: ClosedRange<Double> = 0.7...2.0
    /// Rastet auf Zehntel ein und bleibt im erlaubten Bereich.
    public static func pace(_ x: Double) -> Double { min(paces.upperBound, max(paces.lowerBound, (x * 10).rounded() / 10)) }

    public static func shape(_ x: [Float], lift: Double) -> [Float] {
        guard x.count > 64, lift > 1.001 else { return x }
        // Vier Nachbarn statt zwei, sonst zischt das S
        return (0..<Int(Double(x.count - 3) / lift)).map { n in
            let at = Double(n) * lift + 1, i = min(Int(at), x.count - 3), f = Float(at - Double(i))
            let a = x[i - 1], b = x[i], c = x[i + 1], d = x[i + 2]
            return b + 0.5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))
        }
    }

    /// Eine Blase, die platzt: Ton, der schnell steigt und abklingt.
    public static func blub(rate: Double, low: Double = 220, seconds: Double = 0.09) -> [Float] {
        let n = Int(rate * seconds); var phase = 0.0
        return (0..<n).map { i in
            let p = Double(i) / Double(n)
            phase += 2 * .pi * low * (1 + 2.6 * p * p) / rate
            let body = sin(phase) + 0.25 * sin(2 * phase)
            return Float(body * min(1, p * 14) * pow(1 - p, 1.5) * 0.8)
        }
    }
    /// Kurz vor dem ersten und nach dem letzten Wort: zwei Blasen, die zweite höher oder tiefer.
    public static func plop(rate: Double, opening: Bool) -> [Float] {
        let a = blub(rate: rate, low: opening ? 190 : 330, seconds: 0.08), b = blub(rate: rate, low: opening ? 320 : 180, seconds: 0.07)
        return a + [Float](repeating: 0, count: Int(rate * 0.025)) + b + [Float](repeating: 0, count: Int(rate * 0.05))
    }
    /// Drücken: „Sqwb“
    public static func squish(rate: Double) -> [Float] {
        let n = Int(rate * 0.2); var phase = 0.0, noise: UInt64 = 88172645463325252, smooth = 0.0
        return (0..<n).map { i in
            let p = Double(i) / Double(n)
            noise ^= noise << 13; noise ^= noise >> 7; noise ^= noise << 17
            smooth += (Double(noise % 2000) / 1000 - 1 - smooth) * 0.10
            phase += 2 * .pi * (330 - 210 * sin(.pi * p)) / rate
            return Float((sin(phase) * 0.55 + smooth * 1.5 * (0.5 + 0.5 * sin(phase * 0.25))) * sin(.pi * p) * 0.8)
        }
    }
}

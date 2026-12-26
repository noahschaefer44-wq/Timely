import Foundation

/// Erkennt, ob gerade debattiert wird, und schreibt die Spielregeln für Slimely. Reiner Text, ohne KI prüfbar.
public enum Debate {
    public enum State: Equatable, Sendable { case none, running(String), closing(String) }

    private static func hit(_ t: String, _ p: String) -> [String]? {
        guard let m = GermanWhen.rx(p)?.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)) else { return nil }
        return (0..<m.numberOfRanges).map { Range(m.range(at: $0), in: t).map { String(t[$0]) } ?? "" }
    }
    private static func tidy(_ t: String) -> String { t.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters)) }

    /// Thema einer neuen Debatte. Leer: Es soll losgehen, das Thema fehlt noch. nil: keine Debatte.
    public static func opening(_ text: String) -> String? {
        let t = tidy(text)
        for p in ["(?i)^(?:slimely,? )?(?:debattier|debattiere|diskutier|diskutiere|streit|streite)(?: bitte| mal)* mit mir(?: bitte| mal)*(?:\\s*(?:über|darüber,?|um|zu|zum|zur|:)\\s*(.+))?$",
                  "(?i)^(?:slimely,? )?(?:lass uns|wollen wir|können wir)(?: bitte| mal)*(?: über| um)? ?(.*?) ?(?:debattieren|diskutieren|streiten)$",
                  "(?i)^(?:slimely,? )?(?:halt|halte)(?: bitte| mal)* dagegen(?:\\s*[:,.]?\\s*(.+))?$",
                  "(?i)^(?:slimely,? )?(?:debatte|diskussion)\\s*(?:über|zu|zum|zur|:)\\s*(.+)$"] {
            if let g = hit(t, p) { return tidy(g.count > 1 ? g[1] : "") }
        }
        return nil
    }
    public static func closes(_ text: String) -> Bool {
        hit(tidy(text), "(?i)(?:^|\\b)(?:ende|schluss|stopp?)(?: mit)?(?: der| die)? (?:debatte|diskussion)|^(?:hör|höre) (?:auf|bitte auf)(?: zu)? (?:debattieren|diskutieren|streiten)|genug (?:debattiert|diskutiert|gestritten)|wer hat (?:jetzt )?gewonnen|(?:werte|wert) (?:die |unsere )?(?:debatte|diskussion) aus|wie war ich\\b") != nil
    }
    /// Aus allem, was der Nutzer im Gespräch gesagt hat, das Neueste zuletzt.
    public static func state(_ said: [String]) -> State {
        var topic: String?
        for (i, s) in said.enumerated() {
            if let o = opening(s) { topic = o }
            else if let t = topic, closes(s) { if i == said.count - 1 { return .closing(t) }; topic = nil }
        }
        return topic.map(State.running) ?? .none
    }

    public static func rules(_ state: State) -> String {
        switch state {
        case .none: return ""
        case .running(let topic):
            return """

            Gerade läuft eine Debatte\(topic.isEmpty ? "" : " über: \(topic)"). Regeln dafür:
            - Du vertrittst durchgehend die Gegenseite zum Nutzer. Das ist Übung und nicht deine Meinung, sag das höchstens einmal am Anfang.
            - Steht seine Seite noch nicht fest, frag zuerst, wofür er ist. Sonst leg los.
            - Geh immer zuerst auf sein letztes Argument ein: Was daran stimmt, gib zu. Dann greif die schwächste Stelle an, eine Annahme, ein fehlender Beleg, eine Folge, ein Gegenbeispiel.
            - Pro Antwort genau ein neuer Gedanke. Wiederhol nichts, was du schon gesagt hast.
            - Weicht er aus oder begründet er nicht, hak genau dort nach.
            - Bleib hart in der Sache und fair zur Person. Erfinde keine Zahlen, Studien oder Zitate. Eindeutig Belegtes bestreitest du nicht, dann streite über die Folgen.
            - Höchstens vier Sätze, am Ende eine Frage, auf die er antworten muss.
            """
        case .closing(let topic):
            return """

            Die Debatte\(topic.isEmpty ? "" : " über \(topic)") ist zu Ende. Verlass deine Rolle und gib ehrliches Feedback in höchstens sechs Sätzen: sein stärkstes Argument, die Stelle, an der er ausgewichen ist oder nichts belegt hat, ein Argument, das ihm gefehlt hat, und ein Tipp fürs nächste Mal. Lob nur, was es verdient.
            """
        }
    }
}

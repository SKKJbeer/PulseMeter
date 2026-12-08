import Foundation

/// Was einzeln freigeschaltet werden kann.
///
/// **Warum kleine Stücke statt eines großen Kaufs.** Ein einzelner Kauf über
/// 14,99 € ist eine Entscheidung, die jemand vertagt — und vertagte
/// Entscheidungen werden nie getroffen. Drei Euro für die eine Sache, die
/// gerade fehlt, sind keine Entscheidung, sondern ein Tipp. Wer später mehr
/// braucht, kauft mehr; wer alles will, nimmt das Bündel und spart ein Drittel.
///
/// **Warum sechs und nicht acht.** Abschlagsvergleich und Jahresvorschau
/// lassen sich ohne Preise gar nicht rechnen — sie einzeln zu verkaufen hieße,
/// etwas anzubieten, das ohne einen zweiten Kauf nichts tut. Sie gehören
/// deshalb zu ``costsAndTariffs``.
///
/// **Was hier bewusst fehlt: der Export.** Er bleibt dauerhaft kostenlos, und
/// das ist keine Preisfrage, sondern Produktprinzip 5. Der freie Export ist
/// das stärkste Argument gegen die Sorge „was, wenn die App eingestellt wird" —
/// genau die Sorge, die Menschen bei Excel hält. Wer ihn verkauft, löst ein
/// paar Euro und verliert das Argument, das alles andere trägt.
public enum ProductID: String, Hashable, Codable, Sendable, CaseIterable, Identifiable {

    /// Die Kennung ist der Kauf selbst — es gibt jeden nur einmal.
    ///
    /// Damit lässt sich ein Kaufblatt an dem Produkt aufhängen, das jemand
    /// angetippt hat, statt an einem Schalter daneben. Zwei Zustände für eine
    /// Sache geraten aus dem Takt; einer kann das nicht.
    public var id: String { rawValue }

    /// Der dritte und jeder weitere Zähler.
    case additionalMeters

    /// Mehr als ein Zählwerk an einem Gerät: Tag- und Nachtstrom, Einspeisung.
    case multipleRegisters

    /// Preise eintragen, Kosten sehen — und damit auch Abschlagsvergleich und
    /// Vorschau aufs Jahresende, die ohne Preise nicht rechnen können.
    case costsAndTariffs

    /// Der gestaltete Bericht ohne Wasserzeichen.
    ///
    /// **Nicht der Bericht selbst.** Er lässt sich auch ungekauft ansehen,
    /// blättern und drucken — quer darüber steht dann ein Wasserzeichen. Wer
    /// das Dokument weitergeben will, kauft es frei. Das ist ehrlicher als
    /// eine Sperre: Man sieht vorher, was man bekommt.
    case pdfReport

    /// Die App meldet sich, wenn eine Ablesung fällig ist.
    ///
    /// **Der billigste Kauf, und mit Absicht.** 0,99 € statt 1,99 €: Er ist
    /// der erste, den jemand tätigt — nicht weil ihm etwas fehlt, sondern weil
    /// er weiß, dass er es sonst vergisst. Ein Euro ist dafür keine
    /// Entscheidung.
    ///
    /// Er hebt zugleich die Summe der Einzelkäufe auf 8,95 €, während das
    /// Bündel bei 4,99 € steht. Das Bündel war vorher knapp die Hälfte der
    /// Summe; jetzt ist es deutlich darunter.
    case reminders

    /// Die Kamera liest die Zahl am Zähler und schlägt sie vor.
    ///
    /// **Der sechste Kauf, seit 0.139.0, und im Bündel enthalten.** Der Gründer
    /// am 24. Oktober: „kamera soll auch 2€ kosten" und „dass kamera in dem
    /// 5€ paket ist". Apple verkauft in Deutschland zu 1,99 € und 2,99 €, es
    /// sind 1,99 € wie bei den vier großen. Das Bündel bleibt bei 4,99 €; die
    /// Summe der Einzelkäufe steigt auf 10,94 €.
    ///
    /// **Gesperrt ist der Knopf, nicht das Tippen.** Wer die Kamera nicht hat,
    /// liest ab wie immer; der Knopf im Ziffernblock führt aufs Kaufblatt
    /// statt ins Leere. Die Kennung `de.karjoth.pulsemeter.camera` steht seit
    /// dem 24. Oktober in App Store Connect und ändert sich nie.
    case camera

    /// Heizung gewechselt, vorher und nachher (1.9).
    ///
    /// **Der siebte Kauf, 4,99 €, entschieden am 11. November.** Er schaltet
    /// den Wechsel, die Vorher-Nachher-Karte und das Teilen als Bild frei.
    /// Der Schalter „Misst eine Wärmepumpe" gehört nicht dazu: Er behebt einen
    /// Rechenfehler und bleibt kostenlos. Im Bündel enthalten, auch für alle,
    /// die es schon haben (Gründer, 12. November). Die Kennung
    /// `de.karjoth.pulsemeter.heatpump` ändert sich nie.
    case heatPump

    /// Wetter zu den Heizmonaten (1.10 „Heizung im Blick“).
    ///
    /// **Der achte Kauf, 1,99 €, im Bündel, entschieden am 29. November.**
    /// Frei bleibt die Zeile „28 % kälter als 2025“: Sie beantwortet die Frage,
    /// mit der jemand den Verlauf öffnet. Der Kauf schaltet die Zahl bei
    /// gleichem Wetter frei. Die Kennung `de.karjoth.pulsemeter.heatinginsight`
    /// ändert sich nie.
    case heatingInsight

    /// Wechsel-Paket: geschätzte Größe der Wärmepumpe, Angebot gegenprüfen,
    /// Mappe für den Fachbetrieb (0.186.0).
    ///
    /// **Ein Extra, nicht im Bündel, 4,99 €.** Vom Gründer am 6. Dezember 2026:
    /// „nicht so teuer sein und überall was verlangen … als extra feature
    /// gelten und nicht abschrecken“, eigenständig. „Heizung im Blick“ ist
    /// darin enthalten, damit niemand für die Wetterdaten zweimal zahlt.
    /// Wer das Bündel hat, bekommt das Paket nicht mit: Es kam nach dem
    /// Bündel und wird für sich verkauft. Die Kennung
    /// `de.karjoth.pulsemeter.switchpackage` ändert sich nie.
    case switchPackage

    /// Alles auf einmal, günstiger als die Summe.
    case everything

    /// Die Produkt-Kennung im App Store.
    ///
    /// Fest verdrahtet und nie abgeleitet: Diese Zeichenketten stehen in App
    /// Store Connect und dürfen sich nie ändern — ein umbenanntes Produkt ist
    /// für jeden, der es gekauft hat, ein verlorener Kauf.
    public var storeIdentifier: String {
        "de.karjoth.pulsemeter." + rawValue.lowercased()
    }

    /// Was der Kauf freischaltet, in der Sprache des Nutzers.
    public var title: String {
        switch self {
        case .additionalMeters:  return "Unbegrenzt viele Zähler"
        case .multipleRegisters: return "Tag- und Nachtstrom, Einspeisung"
        case .costsAndTariffs:   return "Kosten und Preise"
        case .pdfReport:         return "Bericht ohne Wasserzeichen"
        case .reminders:         return "Erinnerung, wenn ein Zähler dran ist"
        case .camera:            return "Mit Kamera ablesen"
        case .heatPump:          return "Wärmepumpe"
        case .heatingInsight:    return "Heizung im Blick"
        case .switchPackage:     return "Wechsel-Paket"
        case .everything:        return "Alles freischalten"
        }
    }

    /// Ein Satz, der sagt, wozu es gut ist — nicht, wie es gebaut ist.
    public var explanation: String {
        switch self {
        case .additionalMeters:
            return "Kostenlos sind zwei. Wer Strom, Gas und Wasser führt, braucht den dritten."
        case .multipleRegisters:
            return "Ein Gerät mit zwei Zahlen darauf: Nachtstrom, Wärmepumpe, Wallbox oder eine Anlage auf dem Dach."
        case .costsAndTariffs:
            return "Zwei Zahlen von der Rechnung, und aus dem Verbrauch wird ein Betrag — mit Abschlagsvergleich und Vorschau aufs Jahresende."
        case .pdfReport:
            return "Der Bericht zum Weitergeben, ohne den Schriftzug quer darüber. Ansehen und drucken kannst du ihn auch so."
        case .reminders:
            return "Am Abend, im Rhythmus, den du je Zähler einstellst. Sonst fällt es einem im Februar ein, wenn die Abrechnung kommt."
        case .camera:
            return "Die Kamera liest die Zahl am Zähler und schlägt sie vor. Du vergleichst und übernimmst. Liest sie eine Anzeige nicht, tippst du den Stand ein."
        case .heatPump:
            return "Seit wann die Wärmepumpe heizt, und was sie gegenüber Gas oder Öl kostet. Dieselben Monate, ein Jahr früher, in kWh und in Euro."
        case .heatingInsight:
            return "War der Winter kälter, oder hast du mehr geheizt? Zählora rechnet das Wetter heraus und zeigt, was bei gleichem Wetter übrig bleibt."
        case .switchPackage:
            return "Wie groß muss deine Wärmepumpe ungefähr sein? Zählora schätzt es unverbindlich aus deinem Verbrauch, als Hilfe für das Gespräch. Berechnen und festlegen muss es der Fachbetrieb."
        case .everything:
            return "Alle \(ProductID.individuallyCountWord) Freischaltungen zusammen, dauerhaft. Günstiger als einzeln."
        }
    }

    /// Was darin enthalten ist — als Stichpunkte, nicht als Absatz.
    ///
    /// **Warum zusätzlich zu ``explanation``.** Der Satz sagt, *wozu* etwas gut
    /// ist, und das trägt, solange man vor genau dieser einen Sperre steht. Wer
    /// dagegen vor der Liste aller Käufe steht, will nicht vier Absätze lesen,
    /// sondern in fünf Sekunden sehen, was er bekommt. Vom Gründer verlangt:
    /// „nicht so viel Fließtext, sondern einfach nur die klaren Stichpunkte,
    /// was alles enthalten ist."
    ///
    /// Drei Zeilen sind die Grenze, und jede beginnt mit dem Gegenstand, nicht
    /// mit einem Verb: In einer Liste liest man die erste Spalte.
    public var includes: [String] {
        switch self {
        case .additionalMeters:
            return ["Beliebig viele Zähler statt zwei",
                    "Strom, Gas, Wasser und Wärme nebeneinander"]
        case .multipleRegisters:
            return ["Zwei Zählwerke an einem Gerät",
                    "Tag- und Nachtstrom getrennt",
                    "Einspeisung neben dem Bezug"]
        case .costsAndTariffs:
            return ["Grundpreis und Arbeitspreis eintragen",
                    "Kosten statt nur Verbrauch",
                    "Abschlagsvergleich und Vorschau aufs Jahresende"]
        case .pdfReport:
            return ["Bericht ohne Wasserzeichen",
                    "Zum Weitergeben an Vermieter oder Versorger"]
        case .reminders:
            return ["Meldung, sobald ein Zähler dran ist",
                    "Monatlich, vierteljährlich oder jährlich",
                    "Läuft auf dem Gerät, ohne Konto"]
        case .camera:
            return ["Zahl in den Rahmen halten, Kamera schlägt sie vor",
                    "Du prüfst die Zahl, gesichert wird erst danach",
                    "Bilder bleiben auf dem Gerät, nichts wird gesendet"]
        case .heatPump:
            return ["Heizungswechsel mit Tag, altem und neuem Zähler",
                    "Vorher und nachher, dieselben Monate, kWh und Euro",
                    "Als Bild teilen, ohne Zählerstände"]
        case .heatingInsight:
            return ["Verbrauch bei gleichem Wetter wie im Vorjahr",
                    "Vorher und nachher ohne den Einfluss des Winters",
                    "Wetter vom Deutschen Wetterdienst, je Monat"]
        case .switchPackage:
            return ["Geschätzte Größe der Wärmepumpe aus deinem Verbrauch",
                    "Angebot gegenprüfen, mit fertigen Fragen",
                    "Mappe für den Fachbetrieb",
                    "„Heizung im Blick“ inklusive"]
        case .everything:
            return ProductID.individually.map(\.title)
        }
    }

    /// Was dauerhaft nichts kostet — und deshalb genannt gehört.
    ///
    /// **Die Liste steht neben den Preisen, nicht im Kleingedruckten.** Die
    /// häufigste Sorge bei einer Zähler-App ist nicht der Preis, sondern die
    /// Angst, später nicht mehr an die eigenen Zahlen zu kommen. Der freie
    /// Export ist die Antwort darauf (Produktprinzip 5), und der Abgleich
    /// zwischen Geräten gehört genannt, weil ihn sonst niemand bemerkt: Er
    /// läuft von selbst und kostet nichts.
    public static let alwaysFree: [String] = [
        "Zwei Zähler mit unbegrenzt vielen Ablesungen",
        "Die ganze Historie und der Vorjahresvergleich",
        "Abgleich zwischen deinen Geräten über iCloud",
        "Export aller Daten als Tabelle — dauerhaft kostenlos",
    ]

    /// Der Preis, den die App nennt, solange StoreKit keinen liefert.
    ///
    /// **Nur ein Platzhalter.** Sobald die App im Store ist, kommt der Preis
    /// von dort — in der Währung des Ladens, in dem der Nutzer steht, und mit
    /// der Steuer seines Landes. Eine fest verdrahtete Zahl wäre in der
    /// Schweiz falsch und in Österreich womöglich auch.
    public var suggestedPrice: Decimal {
        switch self {
        // 7,99 € seit 1.9 (Gründer, 12. November). Bei 4,99 € hätte das
        // Bündel so viel gekostet wie „Wärmepumpe" allein.
        case .everything: return Decimal(string: "7.99")!
        case .heatPump:   return Decimal(string: "4.99")!
        // Gleiche Preisstufe wie „Wärmepumpe“ (Gründer, 6. Dezember 2026: 5 €).
        case .switchPackage: return Decimal(string: "4.99")!
        // **Erinnerungen liegen darunter, seit 0.100.0.** Sie sind der Kauf,
        // vor dem niemand steht, weil ihm etwas fehlt — sondern weil er weiß,
        // dass er es sonst vergisst. Ein Euro ist dafür keine Entscheidung.
        case .reminders:  return Decimal(string: "0.99")!
        // **Alle vier gleich teuer, seit 0.95.0.** „Kosten und Preise" stand
        // einen Euro über den anderen, weil dort am meisten drinsteckt. Das
        // war von innen gedacht: Wer die Kaufseite ansieht, liest vier Zeilen
        // und stolpert über die eine, die aus der Reihe fällt — und fragt sich,
        // was mit den anderen nicht stimmt. Ein Preis für alles Einzelne ist
        // schneller zu erfassen als eine begründete Staffel.
        default:          return Decimal(string: "1.99")!
        }
    }

    /// Die acht einzeln käuflichen Stücke, in der Reihenfolge, in der sie auf
    /// der Kaufseite stehen. Das Bündel gehört nicht dazu — es steht darunter.
    ///
    /// ``reminders`` steht vorn: Es ist der günstigste und der einzige, den
    /// jemand kauft, bevor er an eine Grenze stößt. ``camera`` steht zuletzt:
    /// Sie ist das jüngste Stück, und die Reihenfolge der übrigen bleibt, wie
    /// jemand sie schon gesehen hat.
    public static var individually: [ProductID] {
        [.reminders, .additionalMeters, .multipleRegisters, .costsAndTariffs,
         .pdfReport, .camera, .heatPump, .heatingInsight]
    }

    /// Wie viele Stücke das Bündel ersetzt, als Wort für den Satz „Alle sechs
    /// zusammen".
    ///
    /// **Gezählt, nicht getippt.** Die Kaufseite sagte „Alle vier", als es
    /// längst fünf waren; eine Anzahl, die man abschreibt, stimmt irgendwann
    /// nicht mehr. Über zwölf fällt es auf die Ziffer zurück.
    public static var individuallyCountWord: String {
        let worte = ["null", "eine", "zwei", "drei", "vier", "fünf", "sechs", "sieben",
                     "acht", "neun", "zehn", "elf", "zwölf"]
        let n = individually.count
        return n < worte.count ? worte[n] : String(n)
    }
}

/// Was ein Nutzer gekauft hat.
///
/// Eine Menge und kein Schalter: Seit 0.40.0 wird einzeln freigeschaltet, und
/// „gekauft oder nicht" ließe sich nicht mehr beantworten, ohne zu fragen
/// *was*.
public struct Entitlement: Hashable, Codable, Sendable {

    public private(set) var owned: Set<ProductID>

    public init(_ owned: Set<ProductID> = []) {
        self.owned = owned
    }

    /// Nichts gekauft — der Zustand, in dem jeder anfängt und in dem viele
    /// dauerhaft bleiben. Er ist kein Mangel: Zwei Zähler, alle Ablesungen,
    /// die ganze Historie und der Export gehören dazu.
    public static let none = Entitlement()

    /// Alles gekauft. Nur für Prüfungen und Bildschirmfotos gedacht.
    public static let everything = Entitlement([.everything])

    /// Ob ein Produkt offensteht — direkt gekauft oder über das Bündel.
    public func owns(_ product: ProductID) -> Bool {
        switch product {
        // Ein Extra außerhalb des Bündels: nur, wer es selbst gekauft hat.
        case .switchPackage: return owned.contains(.switchPackage)
        // Im Wechsel-Paket enthalten.
        case .heatingInsight:
            return owned.contains(product) || owned.contains(.everything) || owned.contains(.switchPackage)
        default: return owned.contains(product) || owned.contains(.everything)
        }
    }

    public var ownsAnything: Bool { !owned.isEmpty }

    public mutating func add(_ product: ProductID) {
        owned.insert(product)
    }

    // MARK: - Speicherform

    /// Als Zeichenkette für `UserDefaults`.
    ///
    /// Sortiert, damit derselbe Bestand immer dieselbe Zeichenkette ergibt —
    /// sonst ist nicht zu erkennen, ob sich etwas geändert hat.
    public var storageValue: String {
        owned.map(\.rawValue).sorted().joined(separator: ",")
    }

    /// Unbekannte Einträge werden übergangen statt den ganzen Bestand zu
    /// verwerfen: Wer mit einer neueren Fassung etwas gekauft hat und die
    /// ältere startet, soll den Rest behalten.
    public init(storageValue: String) {
        let ids = storageValue
            .split(separator: ",")
            .compactMap { ProductID(rawValue: String($0)) }
        self.init(Set(ids))
    }
}

/// Die Regel, wer was darf.
///
/// Ein eigener Typ statt eines Häkchens an jeder Ansicht: Die Grenze soll an
/// **einer** Stelle stehen und ohne Simulator prüfbar sein. Jede Ansicht fragt
/// sie, keine kennt sie.
public struct AccessPolicy: Hashable, Sendable {

    /// Wie viele Zähler kostenlos sind.
    ///
    /// Zwei, und die Zahl ist begründet (docs/04-monetarisierung.md): Der
    /// typische Mieter hat Strom und Wasser, wird nie zahlen und ist trotzdem
    /// ein zufriedener Nutzer. Der Eigenheimbesitzer hat vier bis sechs Zähler
    /// und stößt in der ersten Woche an die Grenze — im Moment des erkannten
    /// Nutzens, nicht davor.
    public static let freeMeterLimit = 2

    public let entitlement: Entitlement

    public init(_ entitlement: Entitlement) {
        self.entitlement = entitlement
    }

    /// Ob eine Leistung offensteht.
    public func allows(_ product: ProductID) -> Bool { entitlement.owns(product) }

    /// Ob ein **weiterer** Zähler angelegt werden darf.
    ///
    /// - Parameter existingCount: Wie viele Zähler es schon gibt, archivierte
    ///   eingeschlossen. Ein archivierter Zähler belegt seinen Platz weiter:
    ///   Er ist nicht gelöscht, seine Ablesungen liegen vollständig vor, und
    ///   er lässt sich jederzeit zurückholen. Zählte er nicht mit, wäre
    ///   Archivieren ein Weg, die Grenze zu umgehen.
    public func canAddMeter(existingCount: Int) -> Bool {
        allows(.additionalMeters) || existingCount < Self.freeMeterLimit
    }

    /// Was schon da ist, bleibt.
    ///
    /// **Die wichtigste Regel dieses Typs.** Die Grenze greift beim *Anlegen*,
    /// nie beim Ansehen, Ablesen, Ändern oder Ausführen. Ein Zähler, der
    /// bereits existiert, ist unabhängig vom Kauf vollständig benutzbar —
    /// einschließlich seiner Ablesungen und seines Exports.
    ///
    /// Auftreten kann ein Bestand über der Grenze über die Beispieldaten und
    /// über iCloud — und in beiden Fällen wäre es unverzeihlich, dem Nutzer
    /// seine eigenen Zahlen wegzunehmen (Produktprinzip 5).
    public func canUse(existingMeterCount: Int) -> Bool { true }

    /// Wie viele Zähler noch frei sind, oder `nil` bei freigeschalteten Zählern.
    ///
    /// Negative Werte werden auf null gezogen: Ein Bestand über der Grenze ist
    /// möglich, und „noch −2 frei" wäre keine Auskunft, sondern ein Fehler.
    public func remainingMeters(existingCount: Int) -> Int? {
        allows(.additionalMeters) ? nil : max(0, Self.freeMeterLimit - existingCount)
    }

    /// Ob die App an fällige Ablesungen erinnern darf.
    ///
    /// **Die Sperre greift beim Planen, nicht beim Schalter.** Wer den Kauf
    /// nicht hat, sieht den Schalter trotzdem — er führt aufs Kaufblatt statt
    /// ins Leere. Ein ausgegrauter Schalter erklärt nichts; einer, der etwas
    /// tut, schon.
    ///
    /// Geprüft wird zusätzlich beim Nachziehen nach jeder Ablesung: Ein
    /// Bestand geplanter Mitteilungen darf einen Kauf nicht überleben, der
    /// zurückerstattet wurde.
    public var canRemind: Bool { allows(.reminders) }

    /// Ob der Bericht ein Wasserzeichen trägt.
    ///
    /// Ansehen und drucken darf ihn jeder — das Wasserzeichen ist keine Sperre,
    /// sondern der Unterschied zwischen „für mich" und „zum Weitergeben".
    public var reportIsWatermarked: Bool { !allows(.pdfReport) }

    /// Ob der Knopf „Mit Kamera ablesen" in die Kamera führt oder aufs Kaufblatt.
    ///
    /// **Nur der Weg über die Kamera ist gesperrt.** Der Ziffernblock, das
    /// Tippen und alles, was schon gelesen wurde, bleiben frei (Produktprinzip 5
    /// und die Regel „was schon da ist, bleibt"). Eine Ablesung, die mit der
    /// Kamera entstand, behält ihre Herkunft, auch wenn der Kauf später
    /// zurückerstattet wird.
    public var canUseCamera: Bool { allows(.camera) }

    /// Ob „Heizung gewechselt am …", die Vorher-Nachher-Karte und das Teilen
    /// als Bild offen sind (1.9). Ohne Kauf führt der Knopf aufs Kaufblatt.
    public var canCompareHeating: Bool { allows(.heatPump) }

    /// Ob die Zahl „bei gleichem Wetter“ erscheint (1.10). Die Zeile, wie kalt
    /// es war, steht auch ohne Kauf da; ohne ihn führt die zweite aufs Kaufblatt.
    public var canSeeWeatherAdjusted: Bool { allows(.heatingInsight) }

    /// Ob das Wechsel-Paket rechnet. Den Start mit dem Hinweis sieht jeder;
    /// ohne Kauf führt „Los geht’s“ aufs Kaufblatt.
    public var canEstimateHeatLoad: Bool { allows(.switchPackage) }
}

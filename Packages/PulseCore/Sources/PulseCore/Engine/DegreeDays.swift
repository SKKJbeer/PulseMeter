import Foundation

// MARK: - Die Tabelle

/// Monatsgradtage des Deutschen Wetterdienstes je Station (1.10 „Heizung im Blick“).
///
/// **Was ein Gradtag ist.** Für jeden Tag unter 15 °C Tagesmittel zählt der
/// Abstand zu 20 °C (VDI 3807). Ein Januar mit 670 Gradtagen hat das Haus
/// rund ein Viertel mehr heizen lassen als einer mit 525. Damit lassen sich
/// zwei Winter vergleichen, ohne dass das Wetter die Antwort bestimmt.
///
/// **Woher die Datei kommt.** `scripts/wetter-holen.py` baut sie einmal im
/// Monat (`wetter.yml`) und legt sie auf zaehlora.de. Die App lädt sie von
/// dort und hat den Stand vom Bau im Bündel. Beides ist dieselbe Datei.
///
/// **Alles von außen wird geprüft, bevor gerechnet wird.** Eine Datei, die
/// nicht passt, wird ganz verworfen, und die alte bleibt. Eine halb gelesene
/// Tabelle wäre schlimmer als eine einen Monat alte: Sie rechnete still mit
/// Lücken.
public struct DegreeDayTable: Hashable, Sendable {

    public struct Station: Hashable, Sendable, Identifiable {
        /// Fünfstellige Stationskennung des DWD, etwa „00433“.
        public let id: String
        public let name: String
        public let latitude: Double
        public let longitude: Double
        /// Meter über dem Meer. Bei einigen Stationen nennt der DWD keine Höhe.
        public let altitude: Int?
    }

    /// Ein Kalendermonat, ohne Tag. Reicht für die Tabelle und vermeidet,
    /// dass ein „1. Januar“ als Tag statt als Monat gelesen wird.
    public struct Month: Hashable, Comparable, Sendable, CustomStringConvertible {
        public let year: Int
        public let month: Int

        public init?(year: Int, month: Int) {
            guard (1...12).contains(month), (1900...2999).contains(year) else { return nil }
            self.year = year
            self.month = month
        }

        public init(containing day: CalendarDay) {
            self.year = day.year
            self.month = day.month
        }

        /// „2026-01“, wie in der Datei.
        init?(text: String) {
            let teile = text.split(separator: "-")
            guard teile.count == 2, teile[0].count == 4, teile[1].count == 2,
                  let j = Int(teile[0]), let m = Int(teile[1]) else { return nil }
            self.init(year: j, month: m)
        }

        var index: Int { year * 12 + (month - 1) }

        public var firstDay: CalendarDay { CalendarDay(year: year, month: month, day: 1)! }

        public static func < (a: Month, b: Month) -> Bool { a.index < b.index }

        public var description: String { String(format: "%04d-%02d", year, month) }
    }

    public enum Problem: Error, Hashable, Sendable {
        case unreadable
        case unknownVersion(Int)
        case badMonth(String)
        case noStations
        case tooManyStations(Int)
        case badStation(String)
        case duplicateStation(String)
        case monthCount(expected: Int, found: Int)
        case rowLength(month: String, expected: Int, found: Int)
        case valueOutOfRange(station: String, value: Double)
        case badMeans(station: String)
    }

    public let stations: [Station]
    /// Erster und letzter Monat mit Werten. Alles dazwischen liegt lückenlos
    /// als Zeile vor, einzelne Stationen dürfen fehlen.
    public let firstMonth: Month
    public let lastMonth: Month
    /// Herkunft, für die Erklärung hinter dem Antippen (Produktprinzip 4).
    public let source: String

    /// Zeile je Monat, Spalte je Station. `nil` heißt: nicht gemessen.
    private let values: [[Decimal?]]
    /// Je Station die zwölf Monatsmittel der zehn Jahre vor der Datei.
    private let means: [[Decimal?]]
    private let position: [String: Int]

    /// Höchster plausibler Monatswert. Die Zugspitze kommt im Januar auf
    /// rund 1.070; mit Luft nach oben, aber weit unter dem, was ein Tippfehler
    /// in der Quelle ergäbe. Dieselbe Grenze wie in `wetter-holen.py`.
    public static let maximumPerMonth: Double = 1550
    /// Mehr Stationen hat der DWD nie geführt; schützt vor einer Datei, die
    /// den Speicher füllt.
    public static let maximumStations = 2000

    public func station(_ id: String) -> Station? {
        position[id].map { stations[$0] }
    }

    /// Ab wann ein Monat in der Tabelle stehen kann.
    ///
    /// Der DWD liefert um den 3. des Folgemonats, der Abruf läuft ab dem 4.
    public static func expectedRelease(of month: Month) -> CalendarDay {
        month.firstDay.endOfMonth.adding(days: 4)
    }

    /// Ab dem 10. des Folgemonats ist ein fehlender Monat verspätet, nicht
    /// unterwegs. Derselbe Tag, an dem `wetter-holen.py --pruefe-stand` rot wird.
    public static func overdueFrom(of month: Month) -> CalendarDay {
        month.firstDay.endOfMonth.adding(days: 10)
    }

    /// Warum für einen Monat kein Wetter da ist, damit die Zeile das Richtige
    /// sagt statt nichts. `nil`, wenn der Monat in der Tabelle liegt.
    public enum Gap: Hashable, Sendable {
        /// Der DWD hat ihn noch nicht geliefert, und das ist normal.
        case notYetReleased(expected: CalendarDay)
        /// Er wäre fällig. Die Tabelle reicht bis `lastMonth`: Der DWD ist spät
        /// dran, das Laden ist aus, oder das Netz fehlt seit Wochen.
        case missing(lastMonth: Month)
    }

    public func gap(for month: Month, today: CalendarDay) -> Gap? {
        guard month > lastMonth else { return nil }
        return today < Self.overdueFrom(of: month)
            ? .notYetReleased(expected: Self.expectedRelease(of: month))
            : .missing(lastMonth: lastMonth)
    }

    /// Ob eine geladene Tabelle die vorhandene ersetzen darf.
    ///
    /// Nie rückwärts: kein älterer Stand, keine kürzere Reihe, nicht weniger
    /// als 90 % der Stationen. Dieselben Regeln wie beim Bau der Datei in
    /// `wetter-holen.py`, damit eine fehlerhafte Datei auf zaehlora.de keine
    /// gute auf dem Telefon überschreibt.
    public func mayReplace(_ current: DegreeDayTable?) -> Bool {
        guard let current else { return true }
        return lastMonth >= current.lastMonth
            && firstMonth <= current.firstMonth
            && stations.count * 10 >= current.stations.count * 9
    }

    /// Gradtage eines Monats an einer Station, `nil` wenn nicht gemessen.
    public func value(station id: String, month: Month) -> Decimal? {
        guard let s = position[id], month >= firstMonth, month <= lastMonth else { return nil }
        return values[month.index - firstMonth.index][s]
    }

    /// Mittel der zehn Jahre vor dem Stand der Datei für einen Kalendermonat.
    public func mean(station id: String, calendarMonth: Int) -> Decimal? {
        guard let s = position[id], (1...12).contains(calendarMonth) else { return nil }
        return means[s][calendarMonth - 1]
    }

    /// Gradtage in einem Zeitraum.
    ///
    /// **Halboffen** wie überall im Rechenkern: `start` zählt, `end` nicht.
    /// Innerhalb eines Monats wird nach Tagen geteilt, wie in
    /// ``SeasonalProfile/share(of:)``. Fehlt auch nur ein berührter Monat,
    /// gibt es kein Ergebnis: Eine fehlende Zahl als null zu lesen, ließe
    /// einen Winter warm aussehen.
    public func sum(over range: DayRange, station id: String) -> Decimal? {
        sumMonthly(over: range) { value(station: id, month: $0) }
    }

    /// Wie ``sum(over:station:)``, aber mit dem langjährigen Mittel statt der
    /// gemessenen Werte. Für Monate, die noch nicht gemessen sind.
    public func meanSum(over range: DayRange, station id: String) -> Decimal? {
        sumMonthly(over: range) { mean(station: id, calendarMonth: $0.month) }
    }

    private func sumMonthly(over range: DayRange, _ monthValue: (Month) -> Decimal?) -> Decimal? {
        guard range.spanInDays > 0 else { return nil }
        var total = Decimal(0)
        var cursor = range.start
        while cursor < range.end {
            let monthEnd = cursor.endOfMonth.adding(days: 1)
            let sliceEnd = Swift.min(monthEnd, range.end)
            let slice = sliceEnd.days(since: cursor)
            let length = monthEnd.days(since: cursor.startOfMonth)
            guard let g = monthValue(Month(containing: cursor)) else { return nil }
            total += g * Decimal(slice) / Decimal(length)
            cursor = sliceEnd
        }
        return total
    }
}

// MARK: Einlesen

extension DegreeDayTable {

    /// Liest `gradtage-v1.json` und prüft alles, bevor eine Zahl benutzt wird.
    public static func decode(_ data: Data) throws -> DegreeDayTable {
        let roh: Roh
        do { roh = try JSONDecoder().decode(Roh.self, from: data) } catch { throw Problem.unreadable }

        guard roh.version == 1 else { throw Problem.unknownVersion(roh.version) }
        guard let erster = Month(text: roh.erster) else { throw Problem.badMonth(roh.erster) }
        guard let stand = Month(text: roh.stand), stand >= erster else { throw Problem.badMonth(roh.stand) }
        guard !roh.stationen.isEmpty else { throw Problem.noStations }
        guard roh.stationen.count <= maximumStations else { throw Problem.tooManyStations(roh.stationen.count) }

        var position: [String: Int] = [:]
        var stations: [Station] = []
        for (i, s) in roh.stationen.enumerated() {
            guard s.id.count == 5, s.id.allSatisfy(\.isASCII), s.id.allSatisfy(\.isNumber),
                  !s.name.isEmpty, s.name.count <= 80,
                  (46.0...56.0).contains(s.lat), (5.0...16.0).contains(s.lon),
                  (-10...3000).contains(s.hoehe ?? 0) else { throw Problem.badStation(s.id) }
            guard position[s.id] == nil else { throw Problem.duplicateStation(s.id) }
            position[s.id] = i
            stations.append(Station(id: s.id, name: s.name, latitude: s.lat, longitude: s.lon, altitude: s.hoehe))
        }

        let erwartet = stand.index - erster.index + 1
        guard roh.monate.count == erwartet else {
            throw Problem.monthCount(expected: erwartet, found: roh.monate.count)
        }
        let werte: [[Decimal?]] = try roh.monate.enumerated().map { k, zeile in
            guard zeile.count == stations.count else {
                let m = Month(year: (erster.index + k) / 12, month: (erster.index + k) % 12 + 1)!
                throw Problem.rowLength(month: m.description, expected: stations.count, found: zeile.count)
            }
            return try zeile.enumerated().map { j, w in try checked(w, station: stations[j].id) }
        }

        guard roh.mittel.count == stations.count else { throw Problem.badMeans(station: "") }
        let mittel: [[Decimal?]] = try roh.mittel.enumerated().map { j, zeile in
            guard zeile.count == 12 else { throw Problem.badMeans(station: stations[j].id) }
            return try zeile.map { try checked($0, station: stations[j].id) }
        }

        return DegreeDayTable(stations: stations, firstMonth: erster, lastMonth: stand,
                              source: roh.quelle, values: werte, means: mittel, position: position)
    }

    /// Auf eine Nachkommastelle, wie der DWD sie liefert. `Double` → `Decimal`
    /// direkt ergäbe 671.6000000000001 und damit Zahlen, die in einem Test
    /// gegen die Quelle knapp danebenliegen.
    private static func checked(_ w: Double?, station: String) throws -> Decimal? {
        guard let w else { return nil }
        guard w.isFinite, w >= 0, w <= maximumPerMonth else {
            throw Problem.valueOutOfRange(station: station, value: w)
        }
        return Decimal((w * 10).rounded()) / 10
    }

    private struct Roh: Decodable {
        let version: Int
        let stand: String
        let erster: String
        let quelle: String
        let stationen: [RohStation]
        let monate: [[Double?]]
        let mittel: [[Double?]]
    }

    private struct RohStation: Decodable {
        let id: String
        let name: String
        let lat: Double
        let lon: Double
        let hoehe: Int?
    }
}

// MARK: - Postleitzahl → Station

/// Die drei nächsten Stationen je Postleitzahl (`plz-v1.json`).
///
/// Die Postleitzahl verlässt das Gerät nicht: Die ganze Zuordnung liegt in
/// der App, nachgeschlagen wird hier.
public struct PostcodeIndex: Hashable, Sendable {

    public struct Candidate: Hashable, Sendable {
        public let stationID: String
        /// Entfernung vom Mittelpunkt der Postleitzahl, ganze Kilometer.
        public let kilometres: Int
    }

    private let entries: [String: [Candidate]]

    public var count: Int { entries.count }

    /// Fünf Ziffern, sonst nichts. Leerzeichen am Rand werden verziehen,
    /// alles andere nicht: „1011“ ist keine Postleitzahl, sondern ein Tippfehler.
    public static func normalized(_ text: String) -> String? {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard t.count == 5, t.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return t
    }

    public func candidates(for postcode: String) -> [Candidate] {
        guard let p = Self.normalized(postcode) else { return [] }
        return entries[p] ?? []
    }

    public static func decode(_ data: Data) throws -> PostcodeIndex {
        struct Roh: Decodable { let version: Int; let plz: [String: [[Wert]]] }
        enum Wert: Decodable {
            case text(String), zahl(Int)
            init(from decoder: Decoder) throws {
                let c = try decoder.singleValueContainer()
                if let s = try? c.decode(String.self) { self = .text(s) } else { self = .zahl(try c.decode(Int.self)) }
            }
        }
        let roh: Roh
        do { roh = try JSONDecoder().decode(Roh.self, from: data) } catch { throw DegreeDayTable.Problem.unreadable }
        guard roh.version == 1, (1...20_000).contains(roh.plz.count) else { throw DegreeDayTable.Problem.unreadable }
        var entries: [String: [Candidate]] = [:]
        for (plz, liste) in roh.plz {
            guard normalized(plz) == plz, (1...5).contains(liste.count) else { throw DegreeDayTable.Problem.unreadable }
            entries[plz] = try liste.map { paar in
                guard paar.count == 2, case .text(let id) = paar[0], case .zahl(let km) = paar[1],
                      id.count == 5, (0...200).contains(km) else { throw DegreeDayTable.Problem.unreadable }
                return Candidate(stationID: id, kilometres: km)
            }
        }
        return PostcodeIndex(entries: entries)
    }
}

// MARK: - Wetter herausrechnen

/// Wie viel ein Zeitraum bei anderem Wetter verbraucht hätte.
///
/// **Nur der Heizanteil folgt dem Wetter.** Warmwasser und Kochen laufen im
/// Juli wie im Januar. Wer den ganzen Verbrauch mit dem Verhältnis der
/// Gradtage multipliziert, rechnet einem milden Januar das Duschen weg.
/// Deshalb: Sockel × Tage bleibt, nur der Rest wird umgerechnet.
///
/// **Beide Seiten, dieselbe Station** (wiederkehrende Fehlerklasse, doppelt):
/// Die Station ist ein Parameter, nicht je Seite wählbar. Wechselt jemand die
/// Station, ändern sich beide Seiten zugleich.
public enum WeatherAdjustment {

    /// Ob ein Zähler überhaupt dem Wetter folgt. Wasser, Haushaltsstrom und
    /// Photovoltaik nicht; eine „Bereinigung“ dort wäre eine erfundene Zahl.
    public static func applies(to kind: ResourceKind, heatPump: Bool) -> Bool {
        switch kind {
        case .gas, .districtHeating, .heatingOil: return true
        case .electricity: return heatPump
        default: return false
        }
    }

    /// Was ohne Heizen täglich verbraucht wird.
    public enum BaseLoad: Hashable, Sendable {
        /// Aus eigenen Sommermonaten gemessen, je Tag.
        case measured(perDay: Decimal)
        /// Kein eigener Sommer: die 18 % Warmwasser aus
        /// ``SeasonalProfile/heating``. Als Annahme gekennzeichnet.
        case assumedShare(Decimal)

        public var isAssumed: Bool { if case .assumedShare = self { return true } else { return false } }
    }

    /// Anteil, wenn kein Sommer gemessen ist. Derselbe Wert wie im Heizprofil,
    /// damit Hochrechnung und Bereinigung nicht zwei Häuser beschreiben.
    public static let assumedShare = Decimal(string: "0.18")!

    /// Mindestens so viele Tage Sommer, bevor ein gemessener Sockel gilt.
    public static let minimumSummerDays = 28

    /// Sockel aus Zeiträumen, die ganz in Juni bis August liegen.
    ///
    /// Ein Zeitraum von Mai bis Juni zählt nicht mit: Im Mai wird noch
    /// geheizt, und ein Sockel mit Heizung darin rechnete den Heizanteil
    /// kleiner, als er ist.
    public static func baseLoad(from samples: [(range: DayRange, amount: Decimal)]) -> BaseLoad {
        var menge = Decimal(0)
        var tage = 0
        for s in samples where s.range.spanInDays > 0 && isSummer(s.range) && s.amount >= 0 {
            menge += s.amount
            tage += s.range.spanInDays
        }
        guard tage >= minimumSummerDays else { return .assumedShare(assumedShare) }
        return .measured(perDay: menge / Decimal(tage))
    }

    static func isSummer(_ range: DayRange) -> Bool {
        let letzter = range.end.adding(days: -1)
        return range.start.year == letzter.year
            && (6...8).contains(range.start.month) && (6...8).contains(letzter.month)
    }

    /// Unter einem Gradtag je Tag im Schnitt wird kaum geheizt. Ein
    /// Verhältnis zweier fast leerer Monate (Juni 11 gegen 5) verdoppelte den
    /// Verbrauch rechnerisch, ohne dass das Wetter etwas damit zu tun hätte.
    public static let minimumDegreeDaysPerDay = Decimal(1)

    public enum Outcome: Hashable, Sendable {
        case adjusted(Result)
        /// Für einen berührten Monat fehlen Gradtage. Keine Zahl, keine Schätzung.
        case weatherMissing
        /// Zu warm, um vom Heizen zu reden.
        case hardlyHeated
    }

    public struct Result: Hashable, Sendable {
        /// Was gemessen wurde.
        public let actual: Decimal
        /// Was es beim Wetter des Vergleichszeitraums gewesen wäre.
        public let adjusted: Decimal
        public let degreeDays: Decimal
        public let comparisonDegreeDays: Decimal
        public let baseLoad: BaseLoad
    }

    /// Verbrauch `amount` im Zeitraum `range`, umgerechnet auf das Wetter von
    /// `comparison`. Beide Zeiträume sollten denselben Ausschnitt des Jahres
    /// zeigen; Tage zählen nur für den Sockel, und der kommt aus `range`.
    public static func adjust(_ amount: Decimal, over range: DayRange, toWeatherOf comparison: DayRange,
                              baseLoad: BaseLoad, station: String, table: DegreeDayTable) -> Outcome {
        guard let g = table.sum(over: range, station: station),
              let gv = table.sum(over: comparison, station: station) else { return .weatherMissing }
        let mindest = minimumDegreeDaysPerDay
        guard g >= mindest * Decimal(range.spanInDays),
              gv >= mindest * Decimal(comparison.spanInDays) else { return .hardlyHeated }

        let sockel: Decimal
        switch baseLoad {
        case .measured(let perDay):
            sockel = Swift.min(perDay * Decimal(range.spanInDays), amount)
        case .assumedShare(let anteil):
            // Jahresverbrauch aus dem Profil hochgerechnet, davon der Anteil
            // nach Tagen. So bleibt die Annahme dieselbe wie in der Prognose.
            let teil = SeasonalProfile.heating.share(of: range)
            guard teil > 0 else { return .hardlyHeated }
            let jahr = amount / teil
            sockel = Swift.min(jahr * anteil * Decimal(range.spanInDays) / 365, amount)
        }
        let heizen = amount - sockel
        return .adjusted(Result(actual: amount, adjusted: sockel + heizen * gv / g,
                                degreeDays: g, comparisonDegreeDays: gv, baseLoad: baseLoad))
    }

    /// Wie viel Prozent kälter `range` war als `comparison`, nach Gradtagen.
    /// Positiv heißt kälter. `nil`, wenn eine Seite fehlt oder ohne Heizen ist.
    public static func colderPercent(_ range: DayRange, than comparison: DayRange,
                                     station: String, table: DegreeDayTable) -> Decimal? {
        guard let g = table.sum(over: range, station: station),
              let gv = table.sum(over: comparison, station: station),
              gv >= minimumDegreeDaysPerDay * Decimal(comparison.spanInDays) else { return nil }
        // Auf die Tage bezogen: Ein Februar mit 28 Tagen gegen einen mit 29
        // wäre sonst schon „3 % wärmer“, ohne dass es wärmer war.
        let jeTag = g / Decimal(range.spanInDays)
        let jeTagV = gv / Decimal(comparison.spanInDays)
        return (jeTag / jeTagV - 1) * 100
    }
}

// MARK: - Heizsignatur

/// Verbrauch = Sockel × Tage + k × Gradtage, aus den eigenen Ablesungen.
///
/// `k` sagt, was ein Gradtag in diesem Haus kostet, unabhängig vom Winter.
/// Daraus folgt die Heizlast, die das Wechsel-Paket für die Größe einer
/// Wärmepumpe braucht. Gerechnet wird erst mit Sommer und Winter in den
/// Daten: Aus Wintermonaten allein lassen sich Sockel und Heizen nicht
/// trennen, die Gerade kippt beliebig.
public struct HeatingSignature: Hashable, Sendable {

    /// Verbrauch je Tag ohne Heizen, in der Einheit der Proben.
    public let basePerDay: Decimal
    /// Verbrauch je Gradtag, in der Einheit der Proben.
    public let perDegreeDay: Decimal
    public let sampleCount: Int

    public static let minimumSamples = 6

    /// Kleinste Quadrate über alle Zeiträume, beide Größen nicht negativ.
    public static func fit(_ samples: [(range: DayRange, amount: Decimal)],
                           station: String, table: DegreeDayTable) -> HeatingSignature? {
        var zeilen: [(t: Double, g: Double, y: Double)] = []
        for s in samples where s.range.spanInDays > 0 {
            guard let g = table.sum(over: s.range, station: station) else { continue }
            zeilen.append((Double(s.range.spanInDays), dbl(g), dbl(s.amount)))
        }
        guard zeilen.count >= minimumSamples else { return nil }
        let jeTag = zeilen.map { $0.g / $0.t }
        // Sommer: kaum Gradtage. Winter: kräftig. Ohne beides ist der Sockel
        // nicht vom Heizen zu trennen.
        guard jeTag.contains(where: { $0 < 1 }), jeTag.contains(where: { $0 > 8 }) else { return nil }

        var stt = 0.0, sgg = 0.0, stg = 0.0, sty = 0.0, sgy = 0.0
        for z in zeilen {
            stt += z.t * z.t; sgg += z.g * z.g; stg += z.t * z.g
            sty += z.t * z.y; sgy += z.g * z.y
        }
        let det = stt * sgg - stg * stg
        guard det > 0 else { return nil }
        var a = (sty * sgg - sgy * stg) / det
        var k = (sgy * stt - sty * stg) / det
        // Randlösungen statt negativer Werte: Ein negativer Sockel hieße, das
        // Haus erzeuge im Sommer Gas.
        if a < 0 { a = 0; k = sgy / sgg }
        if k < 0 { k = 0; a = sty / stt }
        guard k > 0 else { return nil }
        return HeatingSignature(basePerDay: rund(a), perDegreeDay: rund(k), sampleCount: zeilen.count)
    }

    /// Heizlast in kW aus `k` in kWh je Gradtag.
    ///
    /// k × Wirkungsgrad ist die Wärme je Kelvin und Tag; durch 24 Stunden
    /// wird es eine Leistung je Kelvin, mal der Abstand von 20 °C zur
    /// Normaußentemperatur des Orts (DIN/TS 12831-1).
    public func heatLoadKilowatts(efficiency: Decimal, designOutdoorCelsius: Decimal) -> Decimal {
        perDegreeDay * efficiency / 24 * (20 - designOutdoorCelsius)
    }

    private static func dbl(_ d: Decimal) -> Double { NSDecimalNumber(decimal: d).doubleValue }
    private static func rund(_ x: Double) -> Decimal { Decimal((x * 1000).rounded()) / 1000 }
}

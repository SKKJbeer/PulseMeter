import Foundation

/// Wechsel-Paket: Wie groß muss die Wärmepumpe ungefähr sein?
///
/// **Eine Schätzung, keine Berechnung.** Aus dem gemessenen Verbrauch der
/// alten Heizung und dem Wetter am Ort wird ein Bereich für die Heizleistung
/// an sehr kalten Tagen geschätzt. Die Heizlast nach DIN EN 12831 rechnet der
/// Fachbetrieb Raum für Raum, und nur die gilt für Auswahl, Einbau und
/// Förderung. Jeder Text, der aus diesem Typ kommt, sagt das (Gründer,
/// 6. Dezember 2026: „nur kalkulierte Schätzwerte … nur als Hilfe“).
///
/// **Rechenweg** (Konzept `docs/konzepte/wechsel-paket.md`, Methodik):
/// 1. Brennstoff je Zeitraum in kWh gegen Heizgradtage über 15 °C:
///    `B = a·Tage + b·HGT15` (``HeatingSignature``).
/// 2. Wärmeverlust je Kelvin `H = b·η / 24` in kW/K.
/// 3. Bereich von `H(η−d)·(15 − θe)` bis `H(η+d)·(20 − θe)`: unten mit den
///    freien Gewinnen, wie sie in den Messungen stecken, oben ohne sie, wie
///    die Norm rechnet; dazu die Unsicherheit des Nutzungsgrads.
/// 4. Zur Kontrolle die Tabellenmethode: Wärme im Jahr durch 1.500 bis
///    1.800 Volllaststunden.
public struct HeatLoadEstimate: Hashable, Sendable {

    // MARK: Fragen an den Nutzer

    /// Wie alt die Heizung ist. Statt nach dem Nutzungsgrad zu fragen, den
    /// niemand kennt.
    public enum BoilerAge: String, Hashable, Sendable, CaseIterable {
        case younger15, older, unknown

        /// Nutzungsgrad, bei Gas auf den Brennwert, bei Öl auf den Heizwert.
        public var efficiency: Decimal {
            switch self {
            case .younger15: return Decimal(string: "0.90")!
            case .older:     return Decimal(string: "0.78")!
            case .unknown:   return Decimal(string: "0.85")!
            }
        }

        /// Wer es nicht weiß, bekommt einen breiteren Bereich statt einer
        /// erfundenen Genauigkeit.
        public var spread: Decimal {
            self == .unknown ? Decimal(string: "0.08")! : Decimal(string: "0.05")!
        }

        public var label: String {
            switch self {
            case .younger15: return "Jünger als 15 Jahre"
            case .older:     return "Älter"
            case .unknown:   return "Weiß nicht"
            }
        }
    }

    public struct Answers: Hashable, Sendable {
        public var boilerAge: BoilerAge
        /// Heizt ein Kaminofen, Heizlüfter oder Klimagerät mit?
        public var extraHeater: Bool
        /// Bleiben Räume heute kalt, die später warm sein sollen?
        public var coldRooms: Bool

        public init(boilerAge: BoilerAge = .younger15, extraHeater: Bool = false, coldRooms: Bool = false) {
            self.boilerAge = boilerAge
            self.extraHeater = extraHeater
            self.coldRooms = coldRooms
        }
    }

    /// Woher die Temperatur sehr kalter Tage kommt.
    public enum DesignSource: Hashable, Sendable {
        /// Aus DWD-Tagesmitteln an dieser Station abgeleitet.
        case derived(station: String, kilometres: Int)
        /// Vom Nutzer eingetragen, etwa aus dem Angebot.
        case entered
    }

    // MARK: Ergebnis

    public enum Reliability: Hashable, Sendable {
        /// Mindestens zwölf Monate mit Sommer und Winter, Gerade trifft gut.
        case fairlyReliable
        /// Zu wenige Monate oder die Monate passen nicht gut zusammen.
        case uncertain
        /// Ein Ofen heizt mit oder Räume bleiben kalt: Der Verbrauch zeigt
        /// weniger, als das Haus später braucht.
        case likelyTooLow

        /// Ein Wort, keine Zahl (Konzept, Grundsatz 4).
        public var word: String {
            switch self {
            case .fairlyReliable: return "Ziemlich verlässlich"
            case .uncertain:      return "Noch unsicher"
            case .likelyTooLow:   return "Eher zu niedrig"
            }
        }
    }

    public let signature: HeatingSignature
    public let answers: Answers
    /// Temperatur sehr kalter Tage in °C.
    public let designOutdoor: Decimal
    public let designSource: DesignSource
    /// Wärmeverlust je Kelvin bei mittlerem Nutzungsgrad, kW/K.
    public let lossPerKelvin: Decimal
    /// Ungerundete Grenzen in kW.
    public let lower: Decimal
    public let upper: Decimal
    /// Brennstoff in einem Jahr mit mittlerem Wetter, kWh.
    public let annualFuel: Decimal
    /// Wärme in einem Jahr mit mittlerem Wetter, kWh (Brennstoff × η).
    public let annualHeat: Decimal
    public let reliability: Reliability
    /// Ob die kWh aus einer angenommenen Umrechnung stammen (kein Brennwert
    /// im Tarif). Steht dann unter „Für Fachleute“.
    public let conversionAssumed: Bool

    /// Bereich, auf halbe kW gerundet. So steht er auf dem Bildschirm, in der
    /// Mappe und in der Angebotsprüfung, damit alle dieselbe Zahl nennen.
    public var displayLower: Decimal { Self.half(lower) }
    public var displayUpper: Decimal { Self.half(upper) }

    /// Tabellenmethode, nur zur Kontrolle: Wärme im Jahr durch 1.800 bis
    /// 1.500 Volllaststunden (teilsaniertes Haus).
    public var tableMethod: (lower: Decimal, upper: Decimal) {
        (annualHeat / 1800, annualHeat / 1500)
    }

    /// Mittlere Jahresarbeitszahl von Luft-Wärmepumpen in Bestandshäusern,
    /// Fraunhofer ISE „WP-QS im Bestand“ (Feldtest, 2025).
    public static let typicalSeasonalPerformance = Decimal(string: "3.4")!

    /// Strom einer durchschnittlichen Wärmepumpe im Jahr, Bereich in kWh.
    public var heatPumpElectricity: (lower: Decimal, upper: Decimal) {
        let d = answers.boilerAge.spread
        let mitte = annualHeat / answers.boilerAge.efficiency
        return (mitte * (answers.boilerAge.efficiency - d) / Self.typicalSeasonalPerformance,
                mitte * (answers.boilerAge.efficiency + d) / Self.typicalSeasonalPerformance)
    }

    /// Stromkosten im Jahr, Bereich in Euro, auf 100 € gerundet.
    public func electricityCost(pricePerKWh: Decimal) -> (lower: Decimal, upper: Decimal) {
        let s = heatPumpElectricity
        return (Self.hundred(s.lower * pricePerKWh), Self.hundred(s.upper * pricePerKWh))
    }

    // MARK: Rechnen

    public enum Outcome: Hashable, Sendable {
        case estimated(HeatLoadEstimate)
        /// Für Monate fehlen Ablesungen oder Wetter, oder Sommer/Winter fehlt.
        case notEnoughReadings(monthsWithData: Int)
        /// Die Wettertabelle hat keine Heiztage oder keinen Wert für sehr
        /// kalte Tage an einer Station in der Nähe.
        case weatherMissing
    }

    /// Mindestens so viele Monate, und zwölf für „ziemlich verlässlich“.
    public static let reliableSamples = 12
    public static let reliableRSquared = Decimal(string: "0.9")!

    /// - Parameters:
    ///   - samples: Brennstoff je Zeitraum in kWh, aus eigenen Ablesungen.
    ///   - design: Temperatur sehr kalter Tage, falls der Nutzer sie
    ///     eingetragen hat; sonst aus der Tabelle.
    public static func estimate(samples: [(range: DayRange, amount: Decimal)],
                                station: String, kilometres: Int,
                                table: DegreeDayTable, answers: Answers,
                                design: Decimal? = nil,
                                designFallback: [(station: String, kilometres: Int)] = [],
                                conversionAssumed: Bool = false) -> Outcome {
        guard table.hasHeatingDays else { return .weatherMissing }
        let quelle: DesignSource
        let theta: Decimal
        // Jüngere Stationen haben keine Reihe ab 1995 und damit keinen Wert
        // für sehr kalte Tage. Dann gilt die nächste Station, die einen hat;
        // die Entfernung steht dabei, damit die Ansicht sie nennen kann.
        let kandidaten = [(station: station, kilometres: kilometres)] + designFallback
        if let design {
            theta = design; quelle = .entered
        } else if let k = kandidaten.first(where: { table.designTemperature(station: $0.station) != nil }),
                  let t = table.designTemperature(station: k.station) {
            theta = t; quelle = .derived(station: k.station, kilometres: k.kilometres)
        } else {
            return .weatherMissing
        }
        guard let s = HeatingSignature.fit(samples, station: station, table: table, basis: .heatingDegreeDays15),
              let jahrHGT = meanYearHGT15(station: station, table: table) else {
            return .notEnoughReadings(monthsWithData: samples.filter { $0.range.spanInDays > 0 }.count)
        }
        let eta = answers.boilerAge.efficiency, d = answers.boilerAge.spread
        let h = { (e: Decimal) in s.perDegreeDay * e / 24 }
        let unten = h(eta - d) * (15 - theta)
        let oben = h(Swift.min(eta + d, Decimal(string: "0.99")!)) * (20 - theta)
        let brennstoff = s.basePerDay * 365 + s.perDegreeDay * jahrHGT

        let verlaesslich: Reliability
        if answers.extraHeater || answers.coldRooms {
            verlaesslich = .likelyTooLow
        } else if s.sampleCount >= reliableSamples, s.summerSamples >= 2, s.winterSamples >= 2,
                  s.rSquared >= reliableRSquared {
            verlaesslich = .fairlyReliable
        } else {
            verlaesslich = .uncertain
        }
        return .estimated(HeatLoadEstimate(
            signature: s, answers: answers, designOutdoor: theta, designSource: quelle,
            lossPerKelvin: h(eta), lower: unten, upper: oben,
            annualFuel: brennstoff, annualHeat: brennstoff * eta,
            reliability: verlaesslich, conversionAssumed: conversionAssumed))
    }

    /// HGT15 in einem mittleren Jahr: aus den vollständigen Kalenderjahren
    /// der Tabelle gemittelt. Ein einzelner milder Winter macht das Jahr
    /// sonst zu klein.
    static func meanYearHGT15(station: String, table: DegreeDayTable) -> Decimal? {
        var summe = Decimal(0), jahre = 0
        let erstes = table.firstMonth.month == 1 ? table.firstMonth.year : table.firstMonth.year + 1
        let letztes = table.lastMonth.month == 12 ? table.lastMonth.year : table.lastMonth.year - 1
        guard erstes <= letztes else { return nil }
        for jahr in erstes...letztes {
            guard let r = DayRange(start: CalendarDay(year: jahr, month: 1, day: 1)!,
                                   end: CalendarDay(year: jahr + 1, month: 1, day: 1)!) else { continue }
            if let h = table.heatingDegreeDays15(over: r, station: station) {
                summe += h; jahre += 1
            }
        }
        return jahre > 0 ? summe / Decimal(jahre) : nil
    }

    static func half(_ x: Decimal) -> Decimal {
        Decimal((HeatingSignature.dbl(x) * 2).rounded()) / 2
    }

    /// Auf 100 gerundet, für Euro und kWh im Jahr.
    public static func hundred(_ x: Decimal) -> Decimal {
        Decimal((HeatingSignature.dbl(x) / 100).rounded() * 100)
    }

    // MARK: Zeiträume aus Ablesungen

    /// Die Zeiträume zwischen eigenen Ablesungen, mit Verbrauch in kWh.
    ///
    /// **Ablesung zu Ablesung, nicht Kalendermonat.** Wer vierteljährlich
    /// abliest, hat keinen einzigen Monat, der auf eigenen Ablesungen ruht;
    /// die Zeiträume dazwischen sind trotzdem gemessen. Die Ausgleichsgerade
    /// teilt jeden Zeitraum nach Tagen auf die Monate auf.
    ///
    /// Zu kurze Abstände werden mit dem nächsten zusammengelegt (ein Tag
    /// enthält kaum Wetter, aber eine Ablesung mit Tippfehler zählte voll),
    /// zu lange verworfen (ein Jahr am Stück sagt nichts über Sommer und
    /// Winter). Nur die letzten `years` Jahre: Ein Haus ändert sich.
    public static func samples(meteringPoint: MeteringPoint, readings: [Reading],
                               kWhPerUnit: Decimal, today: CalendarDay,
                               years: Int = 3, minDays: Int = 20, maxDays: Int = 100)
        -> [(range: DayRange, amount: Decimal)] {
        let draws = Set(meteringPoint.registers.filter { $0.direction == .consumption }.map(\.id))
        let grenze = today.adding(days: -365 * years)
        let tage = Array(Set(readings.filter { draws.contains($0.registerID) }.map(\.day)))
            .filter { $0 >= grenze && $0 <= today }
            .sorted()
        var aus: [(range: DayRange, amount: Decimal)] = []
        var start = tage.first
        for tag in tage.dropFirst() {
            guard let a = start, let r = DayRange(start: a, end: tag) else { continue }
            if r.spanInDays < minDays { continue }
            start = tag
            guard r.spanInDays <= maxDays else { continue }
            let c = ConsumptionEngine.consumption(meteringPoint: meteringPoint, readings: readings, in: r)
            guard c.isComplete, c.restsOnOwnReadings, c.quantity.value >= 0 else { continue }
            aus.append((r, c.quantity.value * kWhPerUnit))
        }
        return aus
    }

    // MARK: Brennstoff in kWh

    /// Wie viele kWh eine Einheit am Zähler ist, und ob das angenommen ist.
    ///
    /// Gas mit Umrechnung aus dem Tarif ist gemessen (Zustandszahl und
    /// Brennwert stehen auf der Rechnung). Gas ohne Umrechnung nimmt die
    /// üblichen Werte, Heizöl ist immer eine Annahme (Produktprinzip 7).
    /// `nil` für Einheiten, die kein Brennstoff sind.
    public static func kWhPerUnit(_ unit: MeasurementUnit,
                                  conversion: GasConversion?) -> (factor: Decimal, assumed: Bool)? {
        switch unit {
        case .kilowattHour: return (1, false)
        case .megawattHour: return (1000, false)
        case .cubicMetre:
            if let c = conversion { return (c.stateNumber * c.calorificValue, false) }
            let t = GasConversion.typical
            return (t.stateNumber * t.calorificValue, true)
        case .litre:
            if let c = conversion { return (EnergyDisplay.kWhPerLitre(c), true) }
            return (EnergyDisplay.typicalHeatingOilKWhPerLitre, true)
        default:
            return nil
        }
    }

    // MARK: Sätze

    /// Der Satz vorn auf dem Ergebnis, immer mit „geschätzt“.
    public var headline: String {
        "Geschätzt braucht dein Haus an sehr kalten Tagen etwa \(Self.kw(displayLower)) bis \(Self.kw(displayUpper)) kW Heizleistung."
    }

    /// Der Satz zur Verlässlichkeit.
    public var reliabilityReason: String {
        switch reliability {
        case .likelyTooLow:
            return answers.extraHeater
                ? "Weil noch etwas anderes mitheizt, braucht dein Haus wahrscheinlich mehr, als die Ablesungen zeigen."
                : "Räume, die du heute nicht heizt, brauchen später zusätzlich Wärme."
        case .fairlyReliable:
            return "Deine Ablesungen über \(signature.sampleCount) Monate, mit Sommer und Winter, passen gut zusammen."
        case .uncertain:
            return signature.sampleCount < Self.reliableSamples
                ? "Mit jedem Monat, den du abliest, wird die Schätzung genauer."
                : "Deine Monate passen nicht gut zusammen. Vielleicht fehlt eine Ablesung oder das Haus stand zeitweise leer."
        }
    }

    /// Zahl mit Komma, eine Nachkommastelle nur wenn nötig („9“, „9,5“).
    public static func kw(_ x: Decimal) -> String {
        let d = HeatingSignature.dbl(x)
        let ganz = d.rounded() == d
        return ganz ? String(Int(d)) : String(format: "%.1f", d).replacingOccurrences(of: ".", with: ",")
    }
}

// MARK: - Angebot gegenprüfen

/// Vergleicht Zahlen aus einem Angebot mit der Schätzung.
///
/// **Kein Urteil über den Betrieb.** Jede Antwort ist „Passt zu unserer
/// Schätzung“ oder „Frag nach“ mit einer fertigen, höflichen Frage. Ob ein
/// Angebot gut ist, sagt die Prüfung nicht; berechnen und festlegen muss das
/// der Fachbetrieb.
public enum OfferCheck {

    public struct Offer: Hashable, Sendable {
        public var kilowatts: Decimal?
        public var electricityKWh: Decimal?
        public var seasonalPerformance: Decimal?
        public var heatKWh: Decimal?
        public init(kilowatts: Decimal? = nil, electricityKWh: Decimal? = nil,
                    seasonalPerformance: Decimal? = nil, heatKWh: Decimal? = nil) {
            self.kilowatts = kilowatts
            self.electricityKWh = electricityKWh
            self.seasonalPerformance = seasonalPerformance
            self.heatKWh = heatKWh
        }
    }

    public enum Verdict: String, Hashable, Sendable {
        case fits, askAbout
        public var label: String { self == .fits ? "Passt" : "Frag nach" }
    }

    public struct Finding: Hashable, Sendable {
        public let verdict: Verdict
        public let text: String
        /// Die Frage zum Vorlesen, nur bei „Frag nach“.
        public let question: String?
    }

    /// Ab 15 % über oder unter dem Bereich: nachfragen.
    public static let tolerance = Decimal(string: "0.15")!
    /// Jahresarbeitszahl über dem Feldmittel plus 0,5: nachfragen.
    public static let performanceMargin = Decimal(string: "0.5")!

    public static func check(_ offer: Offer, against e: HeatLoadEstimate) -> [Finding] {
        let lo = e.displayLower, hi = e.displayUpper
        let bereich = "\(HeatLoadEstimate.kw(lo)) bis \(HeatLoadEstimate.kw(hi)) kW"
        let waerme = HeatLoadEstimate.hundred(e.annualHeat)
        var aus: [Finding] = []

        if let kw = offer.kilowatts, kw > 0 {
            let k = HeatLoadEstimate.kw(kw)
            if kw > hi * (1 + tolerance) {
                aus.append(Finding(verdict: .askAbout,
                    text: "Das Angebot rechnet mit \(k) kW. Das ist deutlich mehr als unsere Schätzung aus deinem Verbrauch (\(bereich)). Eine zu große Wärmepumpe schaltet oft an und aus und braucht dann mehr Strom.",
                    question: "Aus meinem Verbrauch geschätzt komme ich auf etwa \(bereich). Wie kommen Sie auf \(k) kW?"))
            } else if kw < lo * (1 - tolerance) {
                aus.append(Finding(verdict: .askAbout,
                    text: "Das Angebot rechnet mit \(k) kW. Das ist weniger als unsere Schätzung aus deinem Verbrauch (\(bereich)). An sehr kalten Tagen müsste dann öfter der elektrische Heizstab helfen.",
                    question: "Aus meinem Verbrauch geschätzt komme ich auf etwa \(bereich). Reichen \(k) kW an sehr kalten Tagen, und wie oft läuft dann der Heizstab?"))
            } else {
                aus.append(Finding(verdict: .fits, text: "\(k) kW passen zu unserer Schätzung.", question: nil))
            }
        }

        if let strom = offer.electricityKWh, strom > 0 {
            let jaz = offer.seasonalPerformance ?? HeatLoadEstimate.typicalSeasonalPerformance
            let soll = (offer.heatKWh ?? e.annualHeat) / jaz
            let s = zahl(strom)
            if strom < soll * (1 - Decimal(string: "0.2")!) {
                aus.append(Finding(verdict: .askAbout,
                    text: "\(s) kWh Strom im Jahr sind wenig für dein Haus. Mit einer durchschnittlichen Wärmepumpe wären es nach unserer Schätzung eher \(zahl(HeatLoadEstimate.hundred(soll))) kWh.",
                    question: "Sie rechnen mit \(s) kWh Strom im Jahr. Mein Haus braucht geschätzt etwa \(zahl(waerme)) kWh Wärme. Mit welchen Annahmen kommen Sie auf den Stromverbrauch?"))
            } else {
                aus.append(Finding(verdict: .fits, text: "\(s) kWh Strom im Jahr passen zu unserer Schätzung.", question: nil))
            }
        }

        if let w = offer.heatKWh, w > 0, e.annualHeat > 0 {
            let abweichung = abs(w / e.annualHeat - 1)
            if abweichung > tolerance {
                aus.append(Finding(verdict: .askAbout,
                    text: "Das Angebot geht von \(zahl(w)) kWh Wärme im Jahr aus, aus deinem Verbrauch geschätzt sind es etwa \(zahl(waerme)) kWh.",
                    question: "Aus meinem gemessenen Verbrauch geschätzt brauche ich etwa \(zahl(waerme)) kWh Wärme im Jahr. Von welchem Wert gehen Sie aus?"))
            }
        }

        if let jaz = offer.seasonalPerformance, jaz > HeatLoadEstimate.typicalSeasonalPerformance + performanceMargin {
            let j = HeatLoadEstimate.kw(jaz)
            aus.append(Finding(verdict: .askAbout,
                text: "Die versprochene Jahresarbeitszahl \(j) liegt über dem, was Wärmepumpen in Bestandshäusern im Feldtest im Schnitt erreichen (3,4).",
                question: "Unter welchen Annahmen erreicht die Anlage eine Jahresarbeitszahl von \(j), insbesondere bei welcher Vorlauftemperatur?"))
        }
        return aus
    }

    /// Ganze Zahl mit Tausenderpunkt.
    static func zahl(_ x: Decimal) -> String {
        let n = Int(HeatingSignature.dbl(x).rounded())
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "de_DE")
        return f.string(from: NSNumber(value: n)) ?? String(n)
    }
}

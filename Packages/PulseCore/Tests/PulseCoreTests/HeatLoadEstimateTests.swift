import Foundation
import XCTest
@testable import PulseCore

/// Wechsel-Paket (0.186.0): Schätzung der Heizleistung, Verlässlichkeit,
/// Angebotsprüfung. Konzept: docs/konzepte/wechsel-paket.md, Methodik.
final class HeatLoadEstimateTests: XCTestCase {

    /// Gradtage und Heiztage je Kalendermonat, drei gleiche Jahre 2023 bis 2025.
    static let g: [Double] = [600, 520, 450, 280, 120, 10, 0, 5, 70, 250, 420, 560]
    static let h: [Double] = [31, 28, 31, 25, 12, 2, 0, 1, 8, 28, 30, 31]

    static func json(heiztage: Bool = true, auslegung: String = "[-12.0]") -> String {
        let monate = (0..<36).map { "[\(g[$0 % 12])]" }.joined(separator: ",")
        let tage = (0..<36).map { "[\(h[$0 % 12])]" }.joined(separator: ",")
        let mittel = g.map { String($0) }.joined(separator: ",")
        return """
        {"version":1,"stand":"2025-12","erster":"2023-01","quelle":"Test",
         "stationen":[{"id":"00433","name":"Berlin-Tempelhof","lat":52.47,"lon":13.4,"hoehe":48}],
         "monate":[\(monate)],"mittel":[[\(mittel)]]
         \(heiztage ? ",\"heiztage\":[\(tage)]" : "")
         \(auslegung.isEmpty ? "" : ",\"auslegung\":\(auslegung)")}
        """
    }

    func table(_ text: String = HeatLoadEstimateTests.json()) throws -> DegreeDayTable {
        try DegreeDayTable.decode(Data(text.utf8))
    }

    /// Haus mit Sockel 5 kWh/Tag und 10 kWh je Kelvin-Tag unter 15 °C.
    func samples(_ t: DegreeDayTable, months: Int = 36, from start: CalendarDay = day(2023, 1, 1),
                 noise: Bool = false) -> [(range: DayRange, amount: Decimal)] {
        var aus: [(range: DayRange, amount: Decimal)] = []
        var a = start
        for k in 0..<months {
            let e = a.endOfMonth.adding(days: 1)
            let r = span(a, e)
            let hgt = t.heatingDegreeDays15(over: r, station: "00433")!
            var y = 5 * Decimal(r.spanInDays) + 10 * hgt
            if noise { y *= (k % 2 == 0 ? dec("1.35") : dec("0.65")) }
            aus.append((r, y))
            a = e
        }
        return aus
    }

    func estimate(_ t: DegreeDayTable, _ s: [(range: DayRange, amount: Decimal)],
                  _ answers: HeatLoadEstimate.Answers = .init(), design: Decimal? = nil) throws -> HeatLoadEstimate {
        let o = HeatLoadEstimate.estimate(samples: s, station: "00433", kilometres: 3, table: t,
                                          answers: answers, design: design)
        guard case .estimated(let e) = o else { XCTFail("keine Schätzung: \(o)"); throw XCTSkip() }
        return e
    }

    // MARK: Tabelle

    func testReadsHeatingDaysAndDesignTemperature() throws {
        let t = try table()
        XCTAssertTrue(t.hasHeatingDays)
        XCTAssertEqual(t.heatingDays(station: "00433", month: .init(year: 2024, month: 4)!), 25)
        XCTAssertEqual(t.designTemperature(station: "00433"), -12)
        // April: 280 − 5 × 25 = 155
        XCTAssertEqual(t.heatingDegreeDays15(over: span(day(2024, 4, 1), day(2024, 5, 1)), station: "00433"), 155)
    }

    func testOlderFilesWithoutHeatingDaysStillLoad() throws {
        let t = try table(Self.json(heiztage: false, auslegung: ""))
        XCTAssertFalse(t.hasHeatingDays)
        XCTAssertNil(t.designTemperature(station: "00433"))
        XCTAssertEqual(HeatLoadEstimate.estimate(samples: samples(try table()), station: "00433", kilometres: 3,
                                                 table: t, answers: .init()), .weatherMissing)
    }

    func testRejectsBrokenHeatingDaysAndDesignValues() {
        XCTAssertThrowsError(try DegreeDayTable.decode(Data(Self.json(auslegung: "[-12.0, -10]").utf8)))
        XCTAssertThrowsError(try DegreeDayTable.decode(Data(Self.json(auslegung: "[-80]").utf8)))
        let kaputt = Self.json().replacingOccurrences(of: "[31.0]", with: "[40.0]")
        XCTAssertNotEqual(kaputt, Self.json())
        XCTAssertThrowsError(try DegreeDayTable.decode(Data(kaputt.utf8)))
    }

    // MARK: Schätzung

    /// H = 10 × 0,9 / 24 = 0,375 kW/K. Unten 0,375 × 0,85/0,9 × 27 ≈ 9,6 kW,
    /// oben 0,375 × 0,95/0,9 × 32 ≈ 12,7 kW.
    func testRecoversHouseAndRange() throws {
        let t = try table()
        let e = try estimate(t, samples(t))
        assertClose(e.signature.perDegreeDay, 10, accuracy: 0.01)
        assertClose(e.signature.basePerDay, 5, accuracy: 0.05)
        assertClose(e.lossPerKelvin, 0.375, accuracy: 0.001)
        assertClose(e.lower, 0.375 * 0.85 / 0.9 * 27, accuracy: 0.01)
        assertClose(e.upper, 0.375 * 0.95 / 0.9 * 32, accuracy: 0.01)
        XCTAssertEqual(e.displayLower, dec("9.5"))
        XCTAssertEqual(e.displayUpper, dec("12.5"))
        XCTAssertEqual(e.reliability, .fairlyReliable)
        XCTAssertEqual(e.designSource, .derived(station: "00433", kilometres: 3))
        // Jahr: 5 × 365 + 10 × HGT15 im Jahr
        let hgtJahr = zip(Self.g, Self.h).reduce(0.0) { $0 + max(0, $1.0 - 5 * $1.1) }
        assertClose(e.annualFuel, 5 * 365 + 10 * hgtJahr, accuracy: 1)
        assertClose(e.annualHeat, (5 * 365 + 10 * hgtJahr) * 0.9, accuracy: 1)
    }

    /// Der Befund aus dem Konzept: Steigung gegen G20/15 mal (20 − θe)
    /// unterschätzt. Die neue Rechnung liegt mit ihrer unteren Grenze darüber.
    func testOldBasisUnderestimates() throws {
        let t = try table()
        let alt = try XCTUnwrap(HeatingSignature.fit(samples(t), station: "00433", table: t, basis: .degreeDays))
        let altKW = approx(alt.perDegreeDay) * 0.9 / 24 * 32
        let e = try estimate(t, samples(t))
        XCTAssertLessThan(altKW, approx(e.lower), "G20/15-Steigung × (20 − θe) liegt unter dem Bereich")
    }

    func testAnswersChangeRangeAndReliability() throws {
        let t = try table()
        let s = samples(t)
        let jung = try estimate(t, s)
        let alt = try estimate(t, s, .init(boilerAge: .older))
        XCTAssertLessThan(approx(alt.upper), approx(jung.upper), "Alter Kessel: weniger Wärme aus demselben Gas")
        let weissNicht = try estimate(t, s, .init(boilerAge: .unknown))
        XCTAssertGreaterThan(approx(weissNicht.upper - weissNicht.lower), approx(jung.upper - jung.lower) * 0.9,
                             "„Weiß nicht“ gibt einen breiten Bereich")
        XCTAssertEqual(try estimate(t, s, .init(extraHeater: true)).reliability, .likelyTooLow)
        XCTAssertEqual(try estimate(t, s, .init(coldRooms: true)).reliability, .likelyTooLow)
    }

    func testFewOrScatteredMonthsAreUncertain() throws {
        let t = try table()
        // Neun Monate ab Mai: Sommer und Winter dabei, aber unter zwölf.
        XCTAssertEqual(try estimate(t, samples(t, months: 9, from: day(2024, 5, 1))).reliability, .uncertain)
        XCTAssertEqual(try estimate(t, samples(t, noise: true)).reliability, .uncertain)
    }

    func testNotEnoughReadingsWithoutSummer() throws {
        let t = try table()
        let winter = samples(t, months: 5, from: day(2024, 11, 1))
        XCTAssertEqual(HeatLoadEstimate.estimate(samples: winter, station: "00433", kilometres: 3,
                                                 table: t, answers: .init()),
                       .notEnoughReadings(monthsWithData: 5))
    }

    func testEnteredDesignTemperatureWins() throws {
        let t = try table()
        let e = try estimate(t, samples(t), design: -16)
        XCTAssertEqual(e.designSource, .entered)
        XCTAssertEqual(e.designOutdoor, -16)
        let ohne = try table(Self.json(auslegung: "[null]"))
        XCTAssertEqual(HeatLoadEstimate.estimate(samples: samples(t), station: "00433", kilometres: 3,
                                                 table: ohne, answers: .init()), .weatherMissing)
        XCTAssertNoThrow(try estimate(ohne, samples(t), design: -12))
    }

    /// Gründer, 6. Dezember 2026: Jede Zahl ist als Schätzung erkennbar.
    func testHeadlineAlwaysSaysEstimated() throws {
        let t = try table()
        let e = try estimate(t, samples(t))
        XCTAssertEqual(e.headline, "Geschätzt braucht dein Haus an sehr kalten Tagen etwa 9,5 bis 12,5 kW Heizleistung.")
        for a in [HeatLoadEstimate.Answers(), .init(extraHeater: true), .init(coldRooms: true)] {
            XCTAssertFalse(try estimate(t, samples(t), a).reliabilityReason.isEmpty)
        }
    }

    func testElectricityCostIsARangeInEuro() throws {
        let t = try table()
        let e = try estimate(t, samples(t))
        let k = e.electricityCost(pricePerKWh: dec("0.30"))
        XCTAssertLessThan(approx(k.lower), approx(k.upper))
        // Mitte: Wärme / 3,4 × 0,30
        let mitte = approx(e.annualHeat) / 3.4 * 0.30
        XCTAssertLessThan(approx(k.lower), mitte + 100)
        XCTAssertGreaterThan(approx(k.upper), mitte - 100)
        XCTAssertEqual(approx(k.lower).truncatingRemainder(dividingBy: 100), 0)
    }

    // MARK: Angebot

    func testOfferCheck() throws {
        let t = try table()
        let e = try estimate(t, samples(t))
        let zuGross = OfferCheck.check(.init(kilowatts: 16), against: e)
        XCTAssertEqual(zuGross.map(\.verdict), [.askAbout])
        XCTAssertTrue(zuGross[0].text.contains("unsere Schätzung"))
        XCTAssertTrue(zuGross[0].question!.contains("geschätzt"))
        XCTAssertEqual(OfferCheck.check(.init(kilowatts: 11), against: e).map(\.verdict), [.fits])
        XCTAssertEqual(OfferCheck.check(.init(kilowatts: 7), against: e).map(\.verdict), [.askAbout])
        // Grenze: 15 % über 12,5 = 14,375
        XCTAssertEqual(OfferCheck.check(.init(kilowatts: dec("14.3")), against: e).map(\.verdict), [.fits])
        XCTAssertEqual(OfferCheck.check(.init(kilowatts: dec("14.5")), against: e).map(\.verdict), [.askAbout])

        let soll = approx(e.annualHeat) / 3.4
        XCTAssertEqual(OfferCheck.check(.init(electricityKWh: Decimal(soll * 0.5)), against: e).map(\.verdict), [.askAbout])
        XCTAssertEqual(OfferCheck.check(.init(electricityKWh: Decimal(soll)), against: e).map(\.verdict), [.fits])
        XCTAssertEqual(OfferCheck.check(.init(seasonalPerformance: dec("4.5")), against: e).map(\.verdict), [.askAbout])
        XCTAssertEqual(OfferCheck.check(.init(seasonalPerformance: dec("3.5")), against: e), [])
        XCTAssertEqual(OfferCheck.check(.init(heatKWh: e.annualHeat * 2), against: e).map(\.verdict), [.askAbout])
        XCTAssertEqual(OfferCheck.check(.init(), against: e), [])
        for f in OfferCheck.check(.init(kilowatts: 16, electricityKWh: 1000, seasonalPerformance: 5, heatKWh: 1),
                                  against: e) {
            XCTAssertEqual(f.verdict == .askAbout, f.question != nil)
        }
    }

    func testFuelUnitsBecomeKilowattHours() {
        let gas = HeatLoadEstimate.kWhPerUnit(.cubicMetre, conversion: GasConversion(stateNumber: 1, calorificValue: 11))
        XCTAssertEqual(gas?.factor, 11)
        XCTAssertEqual(gas?.assumed, false)
        let gasOhne = HeatLoadEstimate.kWhPerUnit(.cubicMetre, conversion: nil)
        XCTAssertEqual(gasOhne?.assumed, true)
        XCTAssertEqual(gasOhne?.factor, Decimal(string: "9.975"))
        let oel = HeatLoadEstimate.kWhPerUnit(.litre, conversion: nil)
        XCTAssertEqual(oel?.factor, 10)
        XCTAssertEqual(oel?.assumed, true)
        XCTAssertNil(HeatLoadEstimate.kWhPerUnit(.hour, conversion: nil))
    }

    /// Eine junge Station ohne Reihe ab 1995: Der Wert für sehr kalte Tage
    /// kommt von der nächsten Station, die einen hat, mit deren Entfernung.
    func testColdDayValueFallsBackToNextStation() throws {
        let monate = (0..<36).map { "[\(Self.g[$0 % 12]),\(Self.g[$0 % 12])]" }.joined(separator: ",")
        let tage = (0..<36).map { "[\(Self.h[$0 % 12]),\(Self.h[$0 % 12])]" }.joined(separator: ",")
        let mittel = Self.g.map { String($0) }.joined(separator: ",")
        let text = """
        {"version":1,"stand":"2025-12","erster":"2023-01","quelle":"Test",
         "stationen":[{"id":"09999","name":"Jung","lat":52.5,"lon":13.4,"hoehe":40},
                      {"id":"00433","name":"Berlin-Tempelhof","lat":52.47,"lon":13.4,"hoehe":48}],
         "monate":[\(monate)],"mittel":[[\(mittel)],[\(mittel)]],
         "heiztage":[\(tage)],"auslegung":[null,-12.0]}
        """
        let t = try table(text)
        let ohne = HeatLoadEstimate.estimate(samples: samples(t), station: "09999", kilometres: 2,
                                             table: t, answers: .init())
        XCTAssertEqual(ohne, .weatherMissing)
        guard case .estimated(let e) = HeatLoadEstimate.estimate(
            samples: samples(t), station: "09999", kilometres: 2, table: t, answers: .init(),
            designFallback: [(station: "00433", kilometres: 9)]) else { return XCTFail() }
        XCTAssertEqual(e.designSource, .derived(station: "00433", kilometres: 9))
        XCTAssertEqual(e.designOutdoor, -12)
    }

    /// Vierteljährlich abgelesen: Die Zeiträume dazwischen zählen, ein
    /// zweiter Stand am selben Wochenende wird mit dem nächsten zusammengelegt,
    /// und eine Lücke über ein halbes Jahr fällt heraus.
    func testSamplesRunFromReadingToReading() {
        let werk = Register(label: "Gas", unit: .cubicMetre, integerDigits: 5, fractionDigits: 3)
        let gas = MeteringPoint(propertyID: Fixture.property.id, name: "Gas", kind: .gas, registers: [werk])
        let tage = [day(2025, 1, 1), day(2025, 4, 1), day(2025, 4, 3), day(2025, 7, 1),
                    day(2026, 2, 1), day(2026, 5, 1)]
        let staende: [Decimal] = [1000, 1600, 1610, 1800, 2900, 3300]
        let readings = zip(tage, staende).enumerated().map { k, p in
            Reading(registerID: werk.id, day: p.0, value: p.1, createdAt: Date(timeIntervalSince1970: TimeInterval(k)))
        }
        let s = HeatLoadEstimate.samples(meteringPoint: gas, readings: readings, kWhPerUnit: 10,
                                         today: day(2026, 6, 1))
        XCTAssertEqual(s.map(\.range.start), [day(2025, 1, 1), day(2025, 4, 1), day(2026, 2, 1)])
        XCTAssertEqual(s.map(\.amount), [6000, 2000, 4000])
    }

    /// Eine neuere Datei ohne Heiztage ersetzt keine mit.
    func testTableWithoutHeatingDaysNeverReplacesOneWith() throws {
        let mit = try table()
        let ohne = try table(Self.json(heiztage: false, auslegung: ""))
        XCTAssertFalse(ohne.mayReplace(mit))
        XCTAssertTrue(mit.mayReplace(ohne))
        XCTAssertTrue(mit.mayReplace(mit))
    }
}

import Foundation
import XCTest
@testable import PulseCore

/// 1.10 „Heizung im Blick“: Gradtage, Bereinigung, Heizsignatur.
/// Konzept: docs/konzepte/1.10-wetter-heizmonate.md, Abschnitt 4.4 und 4.8.
final class DegreeDaysTests: XCTestCase {

    /// Berlin-Tempelhof (00433), echte DWD-Werte 2025 und Januar/Februar 2026;
    /// dazu eine zweite Station mit einer Lücke im Februar 2025.
    static let json = """
    {"version":1,"stand":"2026-02","abgerufen":"2026-03-04","erster":"2025-01",
     "quelle":"Deutscher Wetterdienst (DWD), Monatsgradtage nach VDI 3807, CC BY 4.0",
     "verfahren":"Raumtemperatur 20 °C, Heizgrenze 15 °C","mittelZeitraum":["2016–2025"],
     "stationen":[{"id":"00433","name":"Berlin-Tempelhof","lat":52.47,"lon":13.4,"hoehe":48},
                  {"id":"01420","name":"Frankfurt/Main","lat":50.03,"lon":8.52,"hoehe":100}],
     "monate":[[524.7,480],[512.3,null],[399.7,350],[213.4,190],[165.2,140],[5.4,3],
               [0.0,0],[17.0,10],[72.5,60],[290.9,250],[428.6,390],[507.9,470],
               [671.6,589.9],[525.2,480]],
     "mittel":[[544.9,462.0,427.7,280.2,127.7,9.8,1.1,5.5,70.1,249.0,411.3,495.0],
               [500,430,390,250,110,8,1,4,60,220,380,460]]}
    """

    func table(_ text: String = DegreeDaysTests.json) throws -> DegreeDayTable {
        try DegreeDayTable.decode(Data(text.utf8))
    }

    // MARK: Tabelle

    func testReadsValuesAndMeans() throws {
        let t = try table()
        XCTAssertEqual(t.stations.count, 2)
        XCTAssertEqual(t.station("00433")?.name, "Berlin-Tempelhof")
        XCTAssertEqual(t.value(station: "00433", month: .init(year: 2026, month: 1)!), dec("671.6"))
        XCTAssertEqual(t.mean(station: "00433", calendarMonth: 1), dec("544.9"))
        XCTAssertNil(t.value(station: "01420", month: .init(year: 2025, month: 2)!), "null bleibt fehlend")
        XCTAssertNil(t.value(station: "00433", month: .init(year: 2026, month: 3)!), "nach dem Stand")
        XCTAssertNil(t.value(station: "99999", month: .init(year: 2026, month: 1)!))
    }

    func testRejectsBrokenFiles() {
        func rejects(_ alt: String, _ neu: String, line: UInt = #line) {
            let kaputt = Self.json.replacingOccurrences(of: alt, with: neu)
            XCTAssertNotEqual(kaputt, Self.json, "Ersetzung griff nicht", line: line)
            XCTAssertThrowsError(try DegreeDayTable.decode(Data(kaputt.utf8)), line: line)
        }
        rejects("[524.7,480]", "[-3,480]")                 // negativ
        rejects("[524.7,480]", "[5000,480]")               // zu groß
        rejects("\"id\":\"01420\"", "\"id\":\"00433\"")   // doppelt
        rejects("[524.7,480]", "[524.7]")                  // Zeile zu kurz
        rejects("\"stand\":\"2026-02\"", "\"stand\":\"2026-03\"")  // Monate passen nicht
        rejects("\"version\":1", "\"version\":2")
        rejects("\"id\":\"01420\"", "\"id\":\"1420\"")     // Kennung nicht fünfstellig
        rejects("[500,430,390", "[500,430")                // Mittel nicht zwölf
        XCTAssertThrowsError(try DegreeDayTable.decode(Data("kein json".utf8)))
    }

    // MARK: Summen

    func testSumIsHalfOpenAcrossMonths() throws {
        let t = try table()
        // Ganzer Januar: 1.1. bis 1.2., halboffen → genau der Monatswert.
        XCTAssertEqual(t.sum(over: span(day(2026, 1, 1), day(2026, 2, 1)), station: "00433"), dec("671.6"))
        // 16.1. bis 16.2.: 16/31 Januar + 15/28 Februar.
        let teil = try XCTUnwrap(t.sum(over: span(day(2026, 1, 16), day(2026, 2, 16)), station: "00433"))
        assertClose(teil, 671.6 * 16 / 31 + 525.2 * 15 / 28, accuracy: 0.001)
        // Das Ende zählt nicht: bis 2.2. ist ein Februartag mehr als bis 1.2.
        let bis2 = try XCTUnwrap(t.sum(over: span(day(2026, 1, 1), day(2026, 2, 2)), station: "00433"))
        assertClose(bis2, 671.6 + 525.2 / 28, accuracy: 0.001)
    }

    /// Resilienz: Fehlt ein Monat, sagt die App, ob er unterwegs ist oder
    /// verspätet. Bis zum 9. des Folgemonats unterwegs, ab dem 10. verspätet.
    func testGapSaysWhetherAMonthIsOnItsWayOrLate() throws {
        let t = try table()   // Stand Februar 2026
        let maerz = DegreeDayTable.Month(year: 2026, month: 3)!
        XCTAssertNil(t.gap(for: .init(year: 2026, month: 2)!, today: day(2026, 3, 5)))
        XCTAssertEqual(t.gap(for: maerz, today: day(2026, 3, 20)),
                       .notYetReleased(expected: day(2026, 4, 4)))
        XCTAssertEqual(t.gap(for: maerz, today: day(2026, 4, 9)),
                       .notYetReleased(expected: day(2026, 4, 4)))
        XCTAssertEqual(t.gap(for: maerz, today: day(2026, 4, 10)),
                       .missing(lastMonth: .init(year: 2026, month: 2)!))
        XCTAssertEqual(DegreeDayTable.expectedRelease(of: .init(year: 2026, month: 12)!), day(2027, 1, 4))
    }

    /// Eine geladene Datei ersetzt die vorhandene nur, wenn sie nicht weniger weiß.
    func testNewTableNeverGoesBackwards() throws {
        let t = try table()
        XCTAssertTrue(t.mayReplace(nil))
        XCTAssertTrue(t.mayReplace(t))
        let aelter = try table("""
        {"version":1,"stand":"2026-01","erster":"2025-01","quelle":"DWD",
         "stationen":[{"id":"00433","name":"Berlin-Tempelhof","lat":52.47,"lon":13.4,"hoehe":48},
                      {"id":"01420","name":"Frankfurt/Main","lat":50.03,"lon":8.52,"hoehe":100}],
         "monate":[[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1]],
         "mittel":[[1,1,1,1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1,1,1,1]]}
        """)
        XCTAssertFalse(aelter.mayReplace(t), "älterer Stand")
        XCTAssertTrue(t.mayReplace(aelter))
        let eineStation = try table("""
        {"version":1,"stand":"2026-02","erster":"2025-01","quelle":"DWD",
         "stationen":[{"id":"00433","name":"Berlin-Tempelhof","lat":52.47,"lon":13.4,"hoehe":48}],
         "monate":[[1],[1],[1],[1],[1],[1],[1],[1],[1],[1],[1],[1],[1],[1]],
         "mittel":[[1,1,1,1,1,1,1,1,1,1,1,1]]}
        """)
        XCTAssertEqual(eineStation.stations.count, 1)
        XCTAssertFalse(eineStation.mayReplace(t), "die Hälfte der Stationen fehlt")
    }

    func testMissingMonthGivesNoSum() throws {
        let t = try table()
        XCTAssertNil(t.sum(over: span(day(2025, 1, 15), day(2025, 3, 15)), station: "01420"))
        XCTAssertNotNil(t.sum(over: span(day(2025, 3, 1), day(2025, 4, 1)), station: "01420"))
        XCTAssertNil(t.sum(over: span(day(2026, 2, 1), day(2026, 3, 2)), station: "00433"), "März fehlt noch")
    }

    // MARK: Bereinigen

    /// Das Beispiel aus Abschnitt 1 des Konzepts: Januar 2026 2.550 kWh mit
    /// 300 kWh Sockel, Januar 2025 2.100 kWh. Bei gleichem Wetter 2 % weniger.
    func testConceptExampleIsTwoPercentLess() throws {
        let t = try table()
        let jan26 = span(day(2026, 1, 1), day(2026, 2, 1))
        let jan25 = span(day(2025, 1, 1), day(2025, 2, 1))
        let sockel = WeatherAdjustment.BaseLoad.measured(perDay: dec("300") / 31)
        guard case .adjusted(let r) = WeatherAdjustment.adjust(2550, over: jan26, toWeatherOf: jan25,
                                                                baseLoad: sockel, station: "00433", table: t)
        else { return XCTFail("keine Bereinigung") }
        assertClose(r.adjusted, 300 + 2250 * 524.7 / 671.6, accuracy: 0.01)
        XCTAssertEqual(approx(r.adjusted).rounded(), 2058)
        let prozent = (approx(r.adjusted) / 2100 - 1) * 100
        XCTAssertEqual(prozent.rounded(), -2)
        // Ohne Sockel wäre es falsch und größer: 2.550 × 524,7/671,6 = 1.992 → −5 %.
        XCTAssertNotEqual(approx(r.adjusted).rounded(), (2550 * 524.7 / 671.6).rounded())
    }

    func testSameStationOnBothSides() throws {
        // Die Station ist EIN Parameter. Wird sie gewechselt, ändern sich beide
        // Gradtagsummen, das Verhältnis bleibt in sich stimmig.
        let t = try table()
        let jan26 = span(day(2026, 1, 1), day(2026, 2, 1))
        let jan25 = span(day(2025, 1, 1), day(2025, 2, 1))
        guard case .adjusted(let f) = WeatherAdjustment.adjust(1000, over: jan26, toWeatherOf: jan25,
                                                                baseLoad: .measured(perDay: 0), station: "01420", table: t)
        else { return XCTFail() }
        XCTAssertEqual(f.degreeDays, dec("589.9"))
        XCTAssertEqual(f.comparisonDegreeDays, 480)
        assertClose(f.adjusted, 1000 * 480 / 589.9, accuracy: 0.001)
    }

    func testMissingWeatherAndSummerAreNotAdjusted() throws {
        let t = try table()
        let feb25 = span(day(2025, 2, 1), day(2025, 3, 1))
        let feb26 = span(day(2026, 2, 1), day(2026, 3, 1))
        XCTAssertEqual(WeatherAdjustment.adjust(900, over: feb26, toWeatherOf: feb25, baseLoad: .measured(perDay: 5),
                                                station: "01420", table: t), .weatherMissing)
        let jun = span(day(2025, 6, 1), day(2025, 7, 1))
        let jul = span(day(2025, 7, 1), day(2025, 8, 1))
        XCTAssertEqual(WeatherAdjustment.adjust(200, over: jun, toWeatherOf: jul, baseLoad: .measured(perDay: 5),
                                                station: "00433", table: t), .hardlyHeated)
    }

    func testAssumedBaseLoadIsMarked() throws {
        let t = try table()
        let jan26 = span(day(2026, 1, 1), day(2026, 2, 1))
        let jan25 = span(day(2025, 1, 1), day(2025, 2, 1))
        let sockel = WeatherAdjustment.baseLoad(from: [(jan25, 2100)])
        XCTAssertTrue(sockel.isAssumed, "nur Winter → Annahme")
        guard case .adjusted(let r) = WeatherAdjustment.adjust(2550, over: jan26, toWeatherOf: jan25,
                                                                baseLoad: sockel, station: "00433", table: t)
        else { return XCTFail() }
        XCTAssertTrue(r.baseLoad.isAssumed)
        XCTAssertLessThan(r.adjusted, 2550)
        XCTAssertGreaterThan(r.adjusted, 2550 * dec("524.7") / dec("671.6"))
    }

    func testMeasuredBaseLoadOnlyFromWholeSummerPeriods() {
        let juni = span(day(2025, 6, 1), day(2025, 7, 1))
        let juli = span(day(2025, 7, 1), day(2025, 8, 1))
        let maiJuni = span(day(2025, 5, 10), day(2025, 6, 20))
        XCTAssertEqual(WeatherAdjustment.baseLoad(from: [(juni, 300), (juli, 310)]), .measured(perDay: dec("610") / 61))
        // Mai zählt nicht: Da wird noch geheizt.
        XCTAssertTrue(WeatherAdjustment.baseLoad(from: [(maiJuni, 900)]).isAssumed)
        // Zu kurz.
        XCTAssertTrue(WeatherAdjustment.baseLoad(from: [(span(day(2025, 7, 1), day(2025, 7, 15)), 140)]).isAssumed)
    }

    func testOnlyHeatingMetersFollowTheWeather() {
        XCTAssertTrue(WeatherAdjustment.applies(to: .gas, heatPump: false))
        XCTAssertTrue(WeatherAdjustment.applies(to: .heatingOil, heatPump: false))
        XCTAssertTrue(WeatherAdjustment.applies(to: .districtHeating, heatPump: false))
        XCTAssertTrue(WeatherAdjustment.applies(to: .electricity, heatPump: true))
        XCTAssertFalse(WeatherAdjustment.applies(to: .electricity, heatPump: false))
        XCTAssertFalse(WeatherAdjustment.applies(to: .water, heatPump: false))
        XCTAssertFalse(WeatherAdjustment.applies(to: .hotWater, heatPump: false))
        XCTAssertFalse(WeatherAdjustment.applies(to: .solarProduction, heatPump: false))
    }

    func testColderPercent() throws {
        let t = try table()
        let jan26 = span(day(2026, 1, 1), day(2026, 2, 1))
        let jan25 = span(day(2025, 1, 1), day(2025, 2, 1))
        let p = try XCTUnwrap(WeatherAdjustment.colderPercent(jan26, than: jan25, station: "00433", table: t))
        XCTAssertEqual(approx(p).rounded(), 28)
        let umgekehrt = try XCTUnwrap(WeatherAdjustment.colderPercent(jan25, than: jan26, station: "00433", table: t))
        XCTAssertEqual(approx(umgekehrt).rounded(), -22)
        XCTAssertNil(WeatherAdjustment.colderPercent(jan26, than: span(day(2025, 7, 1), day(2025, 8, 1)),
                                                     station: "00433", table: t), "Juli heizt nicht")
    }

    // MARK: Heizsignatur

    /// Erzeugte Ablesungen aus Sockel 8 kWh/Tag und k = 3,5 kWh/Gradtag:
    /// Die Gerade muss beides wiederfinden.
    func testSignatureRecoversBaseAndSlope() throws {
        let t = try table()
        var proben: [(range: DayRange, amount: Decimal)] = []
        var start = day(2025, 1, 1)
        while start < day(2026, 3, 1) {
            let ende = start.endOfMonth.adding(days: 1)
            let r = span(start, ende)
            let g = t.sum(over: r, station: "00433")!
            proben.append((r, 8 * Decimal(r.spanInDays) + dec("3.5") * g))
            start = ende
        }
        let s = try XCTUnwrap(HeatingSignature.fit(proben, station: "00433", table: t))
        assertClose(s.basePerDay, 8, accuracy: 0.01)
        assertClose(s.perDegreeDay, 3.5, accuracy: 0.001)
        XCTAssertEqual(s.sampleCount, 14)
        // 3,5 kWh/Gradtag × 0,9 / 24 × (20 − (−14)) ≈ 4,5 kW
        assertClose(s.heatLoadKilowatts(efficiency: dec("0.9"), designOutdoorCelsius: -14), 3.5 * 0.9 / 24 * 34, accuracy: 0.01)
    }

    func testSignatureNeedsSummerAndWinter() throws {
        let t = try table()
        let winter = [(1, 2), (2, 3), (3, 4), (10, 11), (11, 12)].map { a, b in
            (range: span(day(2025, a, 1), day(2025, b, 1)), amount: Decimal(1000))
        } + [(range: span(day(2025, 12, 1), day(2026, 1, 1)), amount: Decimal(1100))]
        XCTAssertNil(HeatingSignature.fit(winter, station: "00433", table: t))
        XCTAssertNil(HeatingSignature.fit(Array(winter.prefix(3)), station: "00433", table: t), "zu wenige")
    }

    // MARK: Postleitzahl

    func testPostcodeIndex() throws {
        let json = #"{"version":1,"stand":"2026-10","plz":{"10115":[["00433",7],["00403",11],["00420",12]]}}"#
        let i = try PostcodeIndex.decode(Data(json.utf8))
        XCTAssertEqual(i.candidates(for: " 10115 ").first, .init(stationID: "00433", kilometres: 7))
        XCTAssertEqual(i.candidates(for: "1011"), [])
        XCTAssertEqual(i.candidates(for: "99999"), [])
        XCTAssertNil(PostcodeIndex.normalized("10a15"))
        XCTAssertThrowsError(try PostcodeIndex.decode(Data(#"{"version":1,"plz":{"123":[["00433",7]]}}"#.utf8)))
    }

    /// Die echte Datei aus der Website-Leitung muss sich lesen lassen. Sie
    /// liegt im Repository, die App bekommt sie ins Bündel.
    func testRealFilesFromPipeline() throws {
        let wurzel = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let ordner = wurzel.appendingPathComponent("docs/website/wetter")
        guard let g = try? Data(contentsOf: ordner.appendingPathComponent("gradtage-v1.json")),
              let p = try? Data(contentsOf: ordner.appendingPathComponent("plz-v1.json"))
        else { throw XCTSkip("Wetterdateien nicht gefunden") }
        let t = try DegreeDayTable.decode(g)
        let i = try PostcodeIndex.decode(p)
        XCTAssertGreaterThan(t.stations.count, 400)
        XCTAssertGreaterThan(i.count, 8000)
        XCTAssertEqual(t.value(station: "00433", month: .init(year: 2026, month: 1)!), dec("671.6"))
        for c in i.candidates(for: "80331") { XCTAssertNotNil(t.station(c.stationID), c.stationID) }
    }
}

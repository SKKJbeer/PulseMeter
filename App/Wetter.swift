import Foundation
import Observation
import PulseCore

/// Die Gradtage des Deutschen Wetterdienstes für „Heizung im Blick“ (1.10).
///
/// **Die erste eigene Netzverbindung der App, und deshalb eng gefasst**
/// (Konzept 4.6, vom Gründer am 29. November entschieden): geladen wird nur,
/// wenn am Haus eine Postleitzahl steht, nur eine Datei für alle
/// (`zaehlora.de/wetter/gradtage-v1.json`), ohne Kennung, ohne Cookie, ohne
/// Zwischenspeicher, höchstens einmal am Tag und nur, wenn ein neuer Monat
/// fällig sein kann. Die Postleitzahl selbst verlässt das Gerät nie; welche
/// Station zu ihr gehört, steht in der Tabelle im Bündel.
///
/// **Ohne Netz geht es auch.** Im Bündel liegt der Stand vom Bau. Wer das
/// Laden in den Einstellungen ausschaltet, rechnet damit, und die Zeile sagt,
/// bis wann das Wetter reicht.
@MainActor
@Observable
final class Wetter {

    private(set) var tabelle: DegreeDayTable?
    private(set) var orte: PostcodeIndex?

    /// Ein Schalter im Zähler-Tab. Aus heißt: null Anfragen.
    private(set) var ladenErlaubt: Bool

    func erlaubeLaden(_ an: Bool) {
        ladenErlaubt = an
        speicher.set(an, forKey: Self.schluesselErlaubt)
    }

    static let adresse = URL(string: "https://zaehlora.de/wetter/gradtage-v1.json")!
    private static let schluesselErlaubt = "wetter-laden"
    private static let schluesselVersuch = "wetter-letzter-versuch"
    private static let schluesselEtag = "wetter-etag"

    private let speicher: UserDefaults
    private let sitzung: URLSession
    private var laeuft = false

    init(bundle: Bundle = .main, speicher: UserDefaults = .standard, sitzung: URLSession? = nil) {
        self.speicher = speicher
        self.ladenErlaubt = speicher.object(forKey: Self.schluesselErlaubt) as? Bool ?? true
        self.sitzung = sitzung ?? Self.kurzlebigeSitzung()
        let imBuendel = bundle.url(forResource: "gradtage-v1", withExtension: "json", subdirectory: "wetter")
            .flatMap { try? Data(contentsOf: $0) }
            .flatMap { try? DegreeDayTable.decode($0) }
        let geladen = (try? Data(contentsOf: Self.ablage)).flatMap { try? DegreeDayTable.decode($0) }
        // Die jüngere gewinnt. Nach einem App-Update kann das Bündel neuer
        // sein als die Datei, die vor Wochen geladen wurde.
        switch (imBuendel, geladen) {
        case let (b?, g?): tabelle = g.lastMonth > b.lastMonth ? g : b
        case let (b, g): tabelle = g ?? b
        }
        orte = bundle.url(forResource: "plz-v1", withExtension: "json", subdirectory: "wetter")
            .flatMap { try? Data(contentsOf: $0) }
            .flatMap { try? PostcodeIndex.decode($0) }
    }

    /// Ohne Cookies, ohne Zwischenspeicher, kurze Frist. Nichts, woran sich
    /// eine Anfrage wiedererkennen ließe.
    private static func kurzlebigeSitzung() -> URLSession {
        let c = URLSessionConfiguration.ephemeral
        c.httpCookieStorage = nil
        c.httpShouldSetCookies = false
        c.urlCache = nil
        c.requestCachePolicy = .reloadIgnoringLocalCacheData
        c.timeoutIntervalForRequest = 15
        c.timeoutIntervalForResource = 15
        c.waitsForConnectivity = false
        return URLSession(configuration: c)
    }

    /// Application Support, aus der Sicherung ausgenommen: Die Datei lässt
    /// sich jederzeit neu laden und gehört weder in iCloud noch ins Backup.
    private static var ablage: URL {
        let ordner = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                    appropriateFor: nil, create: true))
            ?? FileManager.default.temporaryDirectory
        return ordner.appendingPathComponent("Wetter", isDirectory: true)
            .appendingPathComponent("gradtage-v1.json")
    }

    /// Die nächste Station mit Werten in der Tabelle, und wie weit sie weg ist.
    ///
    /// Die erste der drei Kandidaten, die in der Tabelle steht. Fällt eine
    /// Station aus, rückt die nächste nach, und zwar für beide Seiten eines
    /// Vergleichs zugleich, weil es nur diese eine Wahl gibt.
    func station(fuer postleitzahl: String?) -> (station: DegreeDayTable.Station, km: Int)? {
        guard let postleitzahl, let tabelle, let orte else { return nil }
        for k in orte.candidates(for: postleitzahl) {
            if let s = tabelle.station(k.stationID) { return (s, k.kilometres) }
        }
        return nil
    }

    /// Lädt eine neuere Tabelle, wenn alles dafür spricht. Sonst nichts.
    func aktualisieren(postleitzahl: String?, heute: Date = Date()) async {
        guard ladenErlaubt, !laeuft, let postleitzahl, PostcodeIndex.normalized(postleitzahl) != nil else { return }
        // Mit Beispieldaten (Oberflächentests, Bildschirmfotos) geht nichts
        // hinaus: Ein Test, der vom Netz abhängt, prüft das Netz.
        guard !Startschalter.einerVon("-pulse-reset", "-pulse-empty") else { return }
        guard sollLaden(heute: heute) else { return }
        laeuft = true
        defer { laeuft = false }
        speicher.set(heute.timeIntervalSince1970, forKey: Self.schluesselVersuch)

        var anfrage = URLRequest(url: Self.adresse)
        anfrage.httpShouldHandleCookies = false
        if let etag = speicher.string(forKey: Self.schluesselEtag) {
            anfrage.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }
        guard let ergebnis = try? await sitzung.data(for: anfrage),
              let http = ergebnis.1 as? HTTPURLResponse, http.statusCode == 200 else { return }
        let daten = ergebnis.0
        guard daten.count < 3_000_000, let neu = try? DegreeDayTable.decode(daten) else { return }
        if let alt = tabelle, neu.lastMonth < alt.lastMonth { return }
        tabelle = neu
        if let etag = http.value(forHTTPHeaderField: "ETag") { speicher.set(etag, forKey: Self.schluesselEtag) }
        let ziel = Self.ablage
        try? FileManager.default.createDirectory(at: ziel.deletingLastPathComponent(), withIntermediateDirectories: true)
        if (try? daten.write(to: ziel, options: .atomic)) != nil {
            var werte = URLResourceValues()
            werte.isExcludedFromBackup = true
            var ziel = ziel
            try? ziel.setResourceValues(werte)
        }
    }

    /// Höchstens einmal am Tag, und nur, wenn der Vormonat noch fehlt und der
    /// DWD ihn schon haben kann (er erscheint um den 3. des Folgemonats).
    func sollLaden(heute: Date) -> Bool {
        let zuletzt = speicher.double(forKey: Self.schluesselVersuch)
        if zuletzt > 0, heute.timeIntervalSince1970 - zuletzt < 20 * 3600 { return false }
        let tag = CalendarDay.containing(heute, in: .current)
        let vormonat = DegreeDayTable.Month(containing: tag.startOfMonth.adding(days: -1))
        guard let stand = tabelle?.lastMonth else { return true }
        if stand >= vormonat { return false }
        // Vor dem 4. fehlt meist nur der Vormonat, und der ist noch nicht da.
        let vorvormonat = DegreeDayTable.Month(containing: tag.startOfMonth.adding(days: -1).startOfMonth.adding(days: -1))
        return tag.day >= 4 || stand < vorvormonat
    }
}

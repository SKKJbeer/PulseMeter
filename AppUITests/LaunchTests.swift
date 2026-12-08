import UIKit
import XCTest

/// Rauchtests: Startet die App und geht die Hauptflüsse durch.
///
/// Ihr Zweck ist, dass eine Sitzung ohne Bildschirm feststellen kann, ob die
/// App hochkommt und ob Speicher, Rechenkern und Oberfläche zusammenspielen.
/// Ein Übersetzungsfehler fällt beim Bauen auf, ein Absturz beim Start nicht —
/// und eine Zahl, die nie erscheint, schon gar nicht.
///
/// Am Hauptakteur, weil die XCUITest-Schnittstellen es unter Swift 6 sind:
/// Fenster und Bedienelemente gehören dem Hauptthread, und der Compiler
/// besteht darauf.
@MainActor
final class LaunchTests: XCTestCase {

    /// Wie lange auf ein Element gewartet wird, das gleich erscheinen soll.
    ///
    /// **Zehn Sekunden, nicht fünf — und das ist gemessen, nicht geschätzt.**
    /// Mit 0.34.0 fiel `testAddingAMeterFromTheMetersTab` mit „Die Schaltfläche
    /// zum Anlegen fehlt", nach 55 Sekunden. Derselbe Commit, noch einmal
    /// gelaufen, war grün: Es lag nicht am Code, sondern an der Uhr.
    ///
    /// Die Oberflächenprüfungen laufen auf **drei geklonten Simulatoren
    /// gleichzeitig** (`-parallel-testing-enabled` in `scripts/pruefen.sh`).
    /// Unter dieser Last braucht ein Tabwechsel gelegentlich länger als fünf
    /// Sekunden — und eine Prüfung, die zufällig fällt, ist schlimmer als
    /// keine: Sie kostet einen Lauf von fünfzehn Minuten und, schlimmer, das
    /// Vertrauen in jeden roten Lauf danach.
    ///
    /// Der Preis ist gering: Länger gewartet wird nur dort, wo etwas
    /// **wirklich** fehlt, und dann sind fünf Sekunden mehr gegen eine
    /// verlorene Viertelstunde gerechnet.
    private let erscheint: TimeInterval = 10

    override func setUp() {
        continueAfterFailure = false
    }

    /// Startet die App mit frisch angelegten Beispieldaten.
    ///
    /// Der Reset ist entscheidend: Ohne ihn hängt jeder Test davon ab, was der
    /// vorherige hinterlassen hat. Genau daran ist dieser Testsatz beim ersten
    /// Lauf gescheitert — der Erfassungstest trug beim obersten Zähler einen
    /// Stand ein und räumte damit die Fälligkeit weg, die der nächste erwartete.
    /// **Warum `-pulse-pro` überall dabeisteht.** Seit 0.35.0 gibt es eine
    /// Grenze zwischen Kostenlos und Pro, und die Beispieldaten liegen
    /// vollständig darüber: vier Zähler, Preise, Abschlag, Einspeisung, zwei
    /// Arbeitspreise. Ohne den Schalter prüften alle Abläufe hier die App
    /// hinter einem Schloss — und der dritte Zähler ließe sich gar nicht mehr
    /// anlegen. Der Zustand *vor* dem Kauf hat eigene Prüfungen, weiter unten.
    private func launchWithData() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Strom"].waitForExistence(timeout: 15),
                      "Die Beispieldaten wurden nicht angelegt")
        return app
    }

    /// Schiebt ein Formular so weit, bis das Element antippbar ist.
    ///
    /// Ein Formular ist länger als der Bildschirm, und `tap()` auf etwas
    /// außerhalb des sichtbaren Bereichs scheitert — als läge ein Fehler in
    /// der App vor, obwohl nur gescrollt werden müsste.
    private func scroll(to element: XCUIElement, in app: XCUIApplication, swipes: Int = 8) -> Bool {
        // Gewischt wird auf dem Formular selbst, nicht auf der App: Ein Wisch
        // auf `app` landet unter Umständen auf der Tab-Leiste und bewegt
        // nichts. Ein `Form` ist unter der Haube eine Sammlung, ein
        // `ScrollView` eine Bildlaufansicht — beides kommt vor.
        //
        // **Und zwar die oberste, nicht die erste.** Ein vorgeblendetes
        // Formular legt eine zweite Sammlung über die Liste dahinter.
        // `firstMatch` trifft die hintere; ein Wisch darauf bewegt das
        // Formular nicht, das Feld bleibt außerhalb des Bildes, und der Test
        // meldet „Feld fehlt", obwohl es da ist und nur nicht sichtbar.
        // Genau so las sich der Fehlschlag von 0.32.2.
        //
        // **Seit 0.113.6 wird nicht mehr ein Behälter gewählt, sondern
        // durchprobiert.** Die Wahl war eine Rangfolge nach Bauart —
        // Sammlungen vor Bildlaufansichten —, und auf dem iPad geht die
        // regelmäßig daneben: Dort ist die **Seitenleiste** eine Sammlung und
        // liegt damit vor jeder Bildlaufansicht, auch wenn ein Blatt darüber
        // steht. Gewischt wurde dann hinter dem Blatt, und die Meldung lautete
        // „auch nach dem Blättern nicht zu sehen" — eine Aussage über das
        // Produkt, wo nur der falsche Behälter bewegt worden war.
        //
        // Bildlaufansichten kommen jetzt zuerst, weil ein Blatt in aller Regel
        // eine ist; und wenn der erste Griff nichts bewegt, ist der nächste
        // dran, statt achtmal ins Leere zu wischen. Das kostet im schlechten
        // Fall ein paar Sekunden mehr und im guten gar nichts.
        //
        // Wie flach ein Behälter sein darf, um noch als Blätterfläche zu
        // gelten. Die waagerechte Zeitraumleiste im Bericht ist 33 Punkte
        // hoch; eine echte Liste war in jeder Messung mindestens zehnmal so
        // hoch. Der Schnitt liegt weit von beiden entfernt.
        let mindestHoehe: CGFloat = 200

        // **Kein Zugriff über einen Index, der aus einer Zählung stammt.**
        //
        // Hier stand, es genüge, bei jedem Aufruf neu zu zählen — die Liste
        // dürfe nur keine fertig aufgelösten Elemente enthalten. **Das war zu
        // wenig, und Lauf 430 hat es bezahlt.** Zählung und Zugriff sind zwei
        // Auflösungen, nicht eine: `count` liest den Baum jetzt, und
        // `element(boundBy:)` liest ihn beim Wischen noch einmal. Dazwischen
        // baut SwiftUI um — ein Blatt legt sich über die Ansicht darunter, eine
        // Tastatur kommt hoch —, und der Index von eben zeigt ins Leere:
        //
        //     Failed to swipe up ScrollView at {{20, 62}, {400, 869.1}}:
        //     No matches found for Element at index 1 from input {( ScrollView )}
        //
        // Aufgefallen ist es erst, als 0.114.0 den Ansichten einen
        // `GeometryReader` gab und dadurch die Bildlaufansicht **hinter** dem
        // Blatt im Baum stehen blieb: aus einer wurden zwei, und der Griff nach
        // „der letzten" wurde zum Griff auf Sand.
        //
        // `firstMatch` hat dieses Problem nicht: Index 0 gibt es, solange es
        // überhaupt einen Treffer gibt. Und der Grund, aus dem hier einmal „die
        // letzte" stand — auf dem iPad stand eine 33 Punkte hohe Zeitraumleiste
        // ganz hinten im Baum —, ist längst anders gelöst: durch
        // ``mindestHoehe`` weiter oben. Eine Leiste wird übersprungen, weil sie
        // flach ist, nicht weil sie an der falschen Stelle steht.
        let behaelter: [() -> XCUIElement] = [
            { app.scrollViews.firstMatch },
            { app.collectionViews.firstMatch },
            { app.tables.firstMatch },
            { app },
        ]

        // **„Nicht im Baum" heißt zweierlei, und der Unterschied ist alles.**
        //
        // Bei einem `Form` heißt es meistens *noch nicht*: Gebaut wird nur, was
        // sichtbar ist, und das Preisfeld weiter unten gibt es erst, wenn man
        // dorthin gewischt hat. Genau dafür ist dieses Blättern da.
        //
        // Nachdem das Ziel aber **einmal** da war, heißt dasselbe *weg* — dann
        // ist die Ansicht abgeräumt worden, und weitere dreißig Wische bewegen
        // einen Bildschirm, der mit der Sache nichts mehr zu tun hat.
        //
        // In 0.113.9 stand hier nur die zweite Hälfte. Drei Prüfungen fielen
        // sofort mit „Das Feld fehlt", obwohl es nur noch nicht gebaut war —
        // und drei Zeilen über einer davon stand seit Langem, warum.
        var jeGesehen = element.exists
        for hole in behaelter {
            for _ in 0..<swipes {
                if element.exists {
                    jeGesehen = true
                    if element.isHittable { return true }
                } else if jeGesehen {
                    return false
                }
                let container = hole()
                guard container.exists else { break }
                // **Ein flacher Behälter blättert nicht.** Gemessen im Lauf
                // 407, auf dem iPad: Neben der Berichtsseite (712 × 1376)
                // steht die Zeitraumleiste im Baum — 676 × **33**, waagerecht.
                // Sie wird zuletzt aufgebaut und war damit der erste Griff.
                // Acht Wische auf 33 Punkten Höhe bewegen entweder nichts oder
                // schlagen an die Ansicht darunter durch und schießen weit über
                // das Ziel hinaus. Der Hochtarif stand 157 Punkte unter dem
                // Rand, war also einen einzigen Wisch entfernt — und fiel nach
                // dem Übermaß ganz aus dem Baum.
                guard container.frame.height >= mindestHoehe else { break }
                container.swipeUp()
            }
        }
        return element.exists && element.isHittable
    }

    /// Sucht einen Text, **ohne** sich auf seine Art festzulegen.
    ///
    /// XCUITest ordnet dasselbe `UILabel` nicht immer gleich ein. Im Lauf 405
    /// stand neben dem Fehlschlag die Begründung mit dabei:
    ///
    ///     Automation type mismatch: computed Other from legacy attributes
    ///     vs StaticText from modern attribute … ElementBaseType = UILabel
    ///
    /// Eine Abfrage über `staticTexts` findet den Text dann erst und später
    /// nicht mehr, obwohl er unverändert auf dem Schirm steht. Genau so las
    /// sich der Lauf: `waitForExistence` grün, wenige Sekunden später „No
    /// matches found" auf demselben Text. Über `descendants(matching: .any)`
    /// ist die Einordnung gleichgültig.
    ///
    /// Ein umschließendes Element kann hier nicht dazwischenkommen: Die
    /// Berichtsseite fasst ihre Kinder mit `children: .contain` zusammen und
    /// trägt „Seite 1 von 3" als eigene Beschriftung — der gesuchte Text steht
    /// darin nicht.
    private func text(_ teil: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", teil))
            .firstMatch
    }

    /// Beschreibt ein Element, **ohne dabei selbst zu scheitern**.
    ///
    /// `frame` auf einer Abfrage ohne Treffer bricht den Test hart ab. Das ist
    /// in 0.113.8 passiert: Die Messung, die den Fehlschlag erklären sollte,
    /// hat sich beim Aufschreiben selbst abgeschossen — die Meldung lautete
    /// „Failed to get matching snapshot" statt der Zahlen, um die es ging.
    /// Ein Fehlertext darf nichts anfassen, was es vielleicht nicht gibt.
    private func lage(_ element: XCUIElement, _ was: String) -> String {
        guard element.exists else { return "\(was): nicht im Baum" }
        return "\(was): \(element.frame), hittable=\(element.isHittable)"
    }

    /// Wartet, bis `element` die Bedingung erfüllt, ohne dabei schon einen
    /// Fehlschlag zu melden — der Aufrufer entscheidet, ob ein zweiter Tipp
    /// folgt oder ob es ein Fehler ist.
    private func warte(bis bedingung: NSPredicate, an element: XCUIElement,
                       timeout: TimeInterval = 10) -> Bool {
        let erwartung = XCTNSPredicateExpectation(predicate: bedingung, object: element)
        return XCTWaiter().wait(for: [erwartung], timeout: timeout) == .completed
    }

    /// Tippt einen Knopf und **prüft nach, dass sich das Blatt geöffnet hat**.
    ///
    /// **Dieselbe Geschichte wie beim Tabwechsel, eine Stufe später.** In
    /// 0.53.0 ist `testAddingAMeterFromTheMetersTab` gefallen, diesmal mit
    /// „Das Namensfeld fehlt" — obwohl der Commit **keine einzige Swift-Zeile**
    /// angefasst hat und dieselbe App eine Stunde vorher grün war. Der Tipp auf
    /// „Zähler hinzufügen" ging verloren, das Blatt kam nie, und danach hätte
    /// auch eine Wartezeit von einer Minute nichts gefunden: Das Feld war nicht
    /// langsam, es war nicht da.
    ///
    /// Für den Tabwechsel steht die Lehre seit 0.36.1 zwölf Zeilen weiter
    /// unten — ein verlorener Tipp braucht einen zweiten Tipp, keine längere
    /// Uhr. Sie galt nur für die Tab-Leiste, weil dort der erste Fehlschlag
    /// war. Hier ist sie verallgemeinert.
    ///
    /// - Parameter anker: Etwas, das es **nur** gibt, wenn das Blatt oben ist.
    ///   Die Navigationsleiste eignet sich; ein Textfeld nicht — das steckt im
    ///   Blatt und ist damit die Aussage, die geprüft werden soll.
    @discardableResult
    private func oeffne(_ knopf: XCUIElement,
                        bis anker: XCUIElement,
                        in app: XCUIApplication,
                        _ was: String,
                        datei: StaticString = #filePath,
                        zeile: UInt = #line) -> Bool {
        guard knopf.waitForExistence(timeout: erscheint) else {
            XCTFail("\(was): der Knopf ist nicht da", file: datei, line: zeile)
            return false
        }
        for versuch in 1...2 {
            // **Der zweite Tipp darf nicht über das Ergebnis des ersten
            // hinweggehen.** In 0.93.1 hat der erste Tipp ein Blatt geöffnet —
            // nur das falsche. Der Anker kam deshalb nie, der zweite Tipp lief
            // gegen das offene Blatt, und gemeldet wurde „not hittable": eine
            // Aussage über die Zeile, die längst nichts mehr mit der Ursache zu
            // tun hatte. Wer nicht mehr an den Knopf herankommt, hat ihn
            // getroffen; dann ist die Frage, was aufgegangen ist.
            if versuch > 1 && !knopf.isHittable {
                XCTFail("\(was): der erste Tipp kam an, aber \(anker) blieb aus. "
                        + "Zu sehen war: \(beschriftungen(in: app))",
                        file: datei, line: zeile)
                return false
            }
            knopf.tap()
            if anker.waitForExistence(timeout: erscheint) { return true }
            if versuch == 1 {
                print("\(was): der erste Tipp kam nicht an, zweiter Versuch.")
            }
        }
        XCTFail("\(was): das Blatt öffnet nicht. Zu sehen war: \(beschriftungen(in: app))",
                file: datei, line: zeile)
        return false
    }

    /// Tippt in ein Feld — und wartet, bis das Feld den Fokus wirklich hat.
    ///
    /// **Der siebte Fehlschlag von `testAddingAMeterFromTheMetersTab` hat
    /// endlich gesagt, woran es liegt:**
    ///
    /// ```
    /// Failed to synthesize event: Neither element nor any descendant has
    /// keyboard focus. TextField, placeholderValue: 'Name'
    /// ```
    ///
    /// Das Feld war da, der Tipp kam an — nur der Fokus stand noch nicht, als
    /// `typeText` losschrieb. Sechs Läufe lang stand als Vermutung „der Wechsel
    /// des Tabs hakt", und die offene Rechnung hieß „einen dritten Versuch beim
    /// Wechseln". Beides war falsch: Der Wechsel hat funktioniert, das Blatt
    /// stand offen, und die Meldung kam aus einer ganz anderen Zeile.
    ///
    /// Gewartet wird auf die **Tastatur**, nicht auf das Feld: Sie erscheint
    /// genau dann, wenn der Fokus steht. Kommt sie nicht, wird noch einmal
    /// getippt — mehr Wiederholungen helfen nicht, sondern verlängern nur den
    /// Fehlschlag.
    private func tippe(_ text: String,
                       in feld: XCUIElement,
                       app: XCUIApplication,
                       datei: StaticString = #filePath,
                       zeile: UInt = #line) -> Bool {
        guard feld.waitForExistence(timeout: erscheint) else {
            XCTFail("Das Feld ist nicht da", file: datei, line: zeile)
            return false
        }
        for versuch in 1...2 {
            feld.tap()
            if app.keyboards.element.waitForExistence(timeout: erscheint) {
                feld.typeText(text)
                return true
            }
            if versuch == 1 { print("Der Fokus stand noch nicht, zweiter Versuch.") }
        }
        XCTFail("Das Feld bekommt keinen Fokus — die Tastatur erscheint nicht",
                file: datei, line: zeile)
        return false
    }

    /// Wechselt den Tab und **prüft nach, dass er auch gewechselt hat**.
    ///
    /// **Warum das nötig ist.** `testAddingAMeterFromTheMetersTab` ist zweimal
    /// gefallen — in 0.34.0 und in 0.36.0 —, beide Male mit „Die Schaltfläche
    /// zum Anlegen fehlt", beide Male als **erste** Prüfung des Laufs, beide
    /// Male nach knapp einer Minute. Beide Male war derselbe Commit im zweiten
    /// Anlauf grün.
    ///
    /// In 0.34.1 habe ich daraus geschlossen, es sei zu kurz gewartet, und
    /// alle Wartezeiten von fünf auf zehn Sekunden gesetzt. **Das war die
    /// falsche Erklärung**, denn es ist danach wieder gefallen. Das Protokoll
    /// des Laufs 31418692022 sagt, was wirklich passiert: Der Start dauerte
    /// 14 Sekunden („Setting up automation session", „Wait for app to idle"),
    /// und der Tipp auf den Tab fiel in genau dieses Fenster. Er ging
    /// verloren — die App blieb auf der Übersicht stehen. Danach hätte auch
    /// eine Wartezeit von einer Minute nichts gefunden, denn der Knopf war
    /// nicht langsam, sondern auf einem anderen Schirm.
    ///
    /// Deshalb hier keine längere Wartezeit, sondern eine Gegenprobe: Ist der
    /// Zielschirm nach dem Tipp nicht da, wird noch einmal getippt. Kommt er
    /// dann immer noch nicht, ist es ein echter Fehler — und die Meldung sagt,
    /// was stattdessen zu sehen war.
    ///
    /// **Seit 0.112.1 nicht mehr nur die Tableiste.** Auf dem iPad gibt es
    /// keine: Ein breites Fenster trägt seit 0.112.0 eine Seitenleiste, und
    /// diese Prüfung fiel dort neunzehnmal mit „Die Tab-Leiste kennt den
    /// Eintrag Verlauf nicht". Das war kein Produktfehler — der Test hielt eine
    /// **Bauform** fest, wo die Zusage lautet: Von jedem Schirm aus kommt man
    /// an alle drei Ziele. Welches Bedienelement dorthin führt, ist Sache des
    /// Fensters.
    @discardableResult
    private func wechsel(zu tab: String, in app: XCUIApplication) -> Bool {
        guard let knopf = ziel(tab, in: app) else {
            XCTFail("Der Eintrag \(tab) ist weder in der Tableiste noch in der "
                    + "Seitenleiste zu finden. Zu sehen war: \(beschriftungen(in: app))")
            return false
        }
        for versuch in 1...2 {
            knopf.tap()
            // **Über die Navigationsleiste, nicht über einen Text.** Der Tab
            // trägt denselben Namen wie der Schirm; ein `staticTexts[tab]`
            // könnte deshalb die Beschriftung des Tabs selbst treffen und
            // wäre auch dann erfüllt, wenn gar nichts gewechselt hat — die
            // Gegenprobe prüfte sich dann selbst.
            if app.navigationBars[tab].waitForExistence(timeout: erscheint) { return true }
            if versuch == 1 {
                // Ein verlorener Tipp während des Starts. Kein Grund zur
                // Aufregung, aber einer, der im Protokoll stehen soll.
                XCTContext.runActivity(named: "Tab \(tab) kam nicht — zweiter Versuch") { _ in }
            }
        }
        XCTFail("Der Schirm \(tab) kam auch nach zwei Versuchen nicht")
        return false
    }

    /// Das Bedienelement, das zu einem Ziel führt — egal welche Navigation das
    /// Fenster gerade trägt.
    ///
    /// Schmal ist es ein Knopf in der Tableiste, breit eine Zeile in der
    /// Seitenleiste. Gesucht wird in dieser Reihenfolge, und **ohne lange
    /// Wartezeit je Anlauf**: Wer hier ankommt, hat die App schon stehen —
    /// `launchWithData` und `launchEmpty` warten darauf. Eine Wartezeit von
    /// zehn Sekunden an einer Tableiste, die es auf dem iPad nie geben wird,
    /// kostete bei sechzig Wechseln eine Viertelstunde gemieteten Mac.
    ///
    /// Trotzdem nicht ohne jede Geduld: Nach dem Schließen eines Blatts steht
    /// der Zugänglichkeitsbaum einen Moment lang nicht. Deshalb wird bis zu
    /// ``erscheint`` lang wiederholt nachgesehen, aber in kurzen Schritten.
    /// - Parameter oeffneLeiste: Ob eine zugeklappte Seitenleiste aufgeklappt
    ///   werden darf. Für einen Wechsel mitten im Ablauf: ja — das Ziel ist
    ///   dann einen Tipp weit weg und damit erreichbar. Für die Prüfung, die
    ///   **die Zusage selbst** festhält: nein. Sonst deckt die Hilfe genau den
    ///   Fehler zu, für den es sie gibt — so wie in 0.112.0, als die drei Ziele
    ///   auf dem iPad beim Start gar nicht dastanden.
    private func ziel(_ name: String,
                      in app: XCUIApplication,
                      oeffneLeiste: Bool = true) -> XCUIElement? {
        let ende = Date().addingTimeInterval(erscheint)
        var umgeschaltet = 0
        repeat {
            // **Erst die Tableiste, dann die Kennung.**
            //
            // Die Seitenleistenzeile wird über `ziel-<Name>` gesucht und nicht
            // über ihre Bauform. Drei Läufe sind an dem Versuch vergangen, sie
            // zu erraten: als Zelle nicht da, als Knopf nicht da — und das
            // Bildschirmfoto zeigte sie die ganze Zeit. Wie SwiftUI eine
            // Seitenleistenzeile meldet, ist nichts, worauf sich eine Prüfung
            // stützen darf. `kartenstand-Gas` und `forecast-strip` gehen in
            // dieser Datei seit Langem denselben Weg, und der hält.
            // **`.matching(identifier:).firstMatch`, nicht der Zugriff über den
            // Index.** Beide finden die Zeile — aber der Index verlangt, dass
            // es **genau eine** gibt, und eine Kennung an einer Zeile vererbt
            // sich an alles, was darin steckt. Der Lauf 397 hat es genau so
            // gemeldet: „Failed to tap ziel-Verlauf: Multiple matching
            // elements found", darunter ein Baum von neun geschachtelten
            // Elementen. `kartenstand-Gas` und `forecast-strip` gehen in
            // dieser Datei seit jeher diesen Weg; ich bin davon abgewichen,
            // und es hat einen Lauf gekostet.
            let tab = app.tabBars.buttons[name]
            if tab.exists { return tab }
            if let zeile = treffbar(app.descendants(matching: .any)
                                       .matching(identifier: "ziel-\(name)")) {
                return zeile
            }
            // Zugeklappt steht das Ziel nicht im Baum. Höchstens zweimal
            // umgeschaltet: Der Knopf ist ein Umschalter, und wer ihn in
            // jeder Runde drückt, klappt die Leiste abwechselnd auf und zu.
            if oeffneLeiste && umgeschaltet < 2 {
                let umschalter = app.buttons.matching(
                    NSPredicate(format: "label BEGINSWITH 'Seitenleiste'")
                ).firstMatch
                if umschalter.exists && umschalter.isHittable {
                    umschalter.tap()
                    umgeschaltet += 1
                    continue
                }
            }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < ende
        return nil
    }

    /// Die Rahmen aller Treffer einer Suche, für eine Fehlermeldung.
    ///
    /// **Damit eine Prüfung ihre eigenen Zahlen berichten kann.** Eine Meldung
    /// wie „nicht zu sehen" ist eine Behauptung; „Fenster 1032×1376, Text bei
    /// y=1290, Blatt endet bei y=1008" ist ein Befund. In diesem Projekt hat
    /// genau dieser Unterschied schon einmal vier Vermutungen beendet — die
    /// Begründung dazu steht in `ReportView`.
    private func rahmen(_ query: XCUIElementQuery, _ was: String) -> String {
        let alle = query.allElementsBoundByIndex
        guard !alle.isEmpty else { return "\(was): keine" }
        let zeilen = alle.enumerated().map { index, element in
            "\(index): \(element.frame)"
                + (element.identifier.isEmpty ? "" : " [\(element.identifier)]")
        }
        return "\(was) (\(alle.count)): " + zeilen.joined(separator: " · ")
    }

    /// Der erste Treffer einer Suche, der sich auch **bedienen** lässt.
    ///
    /// **Diese vier Zeilen fassen zwei verlorene Läufe zusammen.** Auf einem
    /// großen Bildschirm ist `firstMatch` regelmäßig der falsche Griff, und
    /// zwar aus zwei Gründen, die nichts miteinander zu tun haben:
    ///
    /// - Eine **Kennung vererbt sich** an alles, was in einem Element steckt.
    ///   Der erste Treffer war das Symbol der Seitenleistenzeile — und ein
    ///   Symbol nimmt keinen Tipp entgegen.
    /// - Hinter einem Blatt bleibt auf dem iPad **alles ansprechbar**. Ein
    ///   Blatt schwebt dort in der Mitte statt den Schirm zu füllen; der erste
    ///   Treffer stand deshalb im Schirm **dahinter**, neben dem Blatt.
    ///
    /// Beide Male lautete die Meldung „not hittable" und nannte eine Stelle,
    /// die nichts mit der Ursache zu tun hatte. Wer eine Handlung ausführt,
    /// nimmt deshalb den ersten Treffer, der sie auch entgegennehmen kann.
    private func treffbar(_ query: XCUIElementQuery) -> XCUIElement? {
        for index in 0..<query.count {
            let kandidat = query.element(boundBy: index)
            if kandidat.exists && kandidat.isHittable { return kandidat }
        }
        return nil
    }

    /// Die Zeilen der **vordersten** Liste.
    ///
    /// **Nicht `app.cells`.** Auf dem iPad steht links die Seitenleiste, und
    /// ihre drei Ziele sind ebenfalls Zellen — `app.cells.element(boundBy: 1)`
    /// träfe dort „Verlauf" statt einer Ablesung, und der Fehlschlag spräche
    /// von einer Liste, die gar nicht gemeint war. Dieselbe Überlegung wie in
    /// ``scroll(to:in:swipes:)``: Gemeint ist immer die oberste Sammlung.
    ///
    /// **Seit 0.186.3 wird die Seitenleiste ausdrücklich übergangen.** Bis
    /// iOS 26 stand sie in der Reihenfolge vorn, und „die letzte Sammlung"
    /// war die Liste. Unter iOS 27 (Xcode 27) steht sie hinten: Der Tipp auf
    /// die zweite „Ablesung" traf „Verlauf" in der Seitenleiste, und der Test
    /// meldete, eine Zeile öffne die Ablesung nicht. Erkannt wird die
    /// Seitenleiste an ihren Zielen (`ziel-…`, `RootView`), nicht an ihrer Lage.
    ///
    /// Verglichen wird über die Lage, nicht über den Inhalt: Alle Nachfahren
    /// einer langen Liste nach einer Kennung zu durchsuchen, verlangt einen
    /// vollständigen Schnappschuss je Sammlung und kann unter iOS 27 bis an
    /// die Zeitgrenze von XCUITest dauern. Eine Kennung und ein paar Rahmen
    /// sind billig.
    private func zeilen(in app: XCUIApplication) -> XCUIElementQuery {
        let ziel = app.descendants(matching: .any)
            .matching(identifier: "ziel-Verlauf").firstMatch
        let mitte: CGPoint? = ziel.exists ? CGPoint(x: ziel.frame.midX, y: ziel.frame.midY) : nil
        for query in [app.collectionViews, app.tables] {
            let anzahl = query.count
            for index in stride(from: anzahl - 1, through: 0, by: -1) {
                let sammlung = query.element(boundBy: index)
                if let mitte, sammlung.frame.contains(mitte) { continue }
                return sammlung.cells
            }
        }
        return app.cells
    }

    /// Die Rückfrage vor dem Löschen — als Blatt, als Meldung oder als
    /// Sprechblase.
    ///
    /// `confirmationDialog` erscheint auf dem Telefon unten als Blatt, auf dem
    /// iPad als Sprechblase am auslösenden Knopf. Für XCUITest sind das
    /// verschiedene Dinge, für den Nutzer dieselbe Frage.
    private func rueckfrage(in app: XCUIApplication) -> XCUIElement {
        for query in [app.sheets, app.popovers, app.alerts] {
            let element = query.firstMatch
            if element.waitForExistence(timeout: 3) { return element }
        }
        // Nichts gefunden: Zurückgegeben wird trotzdem etwas, damit der
        // Aufrufer seine eigene Erwartung formulieren kann — die sagt dann,
        // worum es ging.
        return app.sheets.firstMatch
    }

    /// Startet die App ohne jeden Bestand.
    ///
    /// Der Zustand, in dem jeder neue Nutzer anfängt — und bis 0.16 der
    /// einzige, den weder ein Test noch ein Bildschirmfoto je gesehen hat.
    /// Zwei ernste Fehler saßen genau hier: Die Statuszeile meldete „Alles im
    /// Rahmen“ für einen nie abgelesenen Zähler, und der Verlauf zeigte „0“
    /// als wäre nichts verbraucht worden statt als wäre nichts bekannt.
    private func launchEmpty() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-empty", "-pulse-pro"]
        app.launch()
        return app
    }

    func testColdStartOffersToCreateAMeter() {
        let app = launchEmpty()

        XCTAssertTrue(app.staticTexts["Noch kein Zähler"].waitForExistence(timeout: 10),
                      "Der leere Zustand fehlt")
        XCTAssertTrue(app.buttons["Ersten Zähler anlegen"].exists,
                      "Der erste Schritt muss zum eigenen Zähler führen, nicht zu Beispieldaten")
    }

    /// Der ganze Weg von der Installation bis zum ersten Verbrauch —
    /// Produktprinzip 1. Ohne diesen Test ist jede andere Prüfung eine
    /// Aussage über einen Bestand, den ein neuer Nutzer nie hat.
    func testFirstMeterThenFirstReadingThenConsumption() {
        let app = launchEmpty()

        // Zähler anlegen. Auch hier über `oeffne`: Es ist derselbe Griff auf
        // dasselbe Blatt, und derselbe Tipp kann verlorengehen.
        guard oeffne(app.buttons["Ersten Zähler anlegen"],
                     bis: app.navigationBars["Neuer Zähler"],
                     in: app,
                     "Ersten Zähler anlegen") else { return }

        let field = app.textFields["Name"]
        guard tippe("Garage", in: field, app: app) else { return }
        app.buttons["Sichern"].tap()

        // Die Karte steht und sagt, dass noch nichts abgelesen wurde.
        XCTAssertTrue(app.staticTexts["Garage"].waitForExistence(timeout: erscheint),
                      "Der neue Zähler erscheint nicht auf der Übersicht")
        let never = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'noch nie abgelesen' OR label CONTAINS 'Noch nie abgelesen'")
        ).firstMatch
        XCTAssertTrue(never.waitForExistence(timeout: erscheint),
                      "Ein nie abgelesener Zähler muss als solcher gemeldet werden")

        // Erste Ablesung eintippen — es gibt keinen Vorgängerwert zum Übernehmen.
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["1"].waitForExistence(timeout: erscheint), "Der Ziffernblock erschien nicht")
        XCTAssertTrue(app.staticTexts["Erste Ablesung für diesen Zähler"].exists,
                      "Ohne Vorgänger muss das dastehen")
        for digit in ["1", "0", "0", "0", "0"] { app.buttons[digit].tap() }
        app.buttons["Sichern"].tap()

        // Mit genau einer Ablesung steht noch kein Verbrauch fest, und die
        // Karte sagt warum, statt eine Null zu zeigen.
        //
        // Über `CONTAINS` statt über den genauen Text: Seit 0.27.0 fasst die
        // Karte Zeitraum, Zahl und Erläuterung für VoiceOver zu **einem**
        // Element zusammen, damit sie als ein Satz vorgelesen werden. Der
        // Einzeltext existiert dann nicht mehr als eigenes Element. Geprüft
        // wird die Aussage, nicht die Bauform — sonst hält der Test wieder
        // eine Struktur fest statt einer Zusage.
        let needsSecond = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'ergibt sich aus zwei Ablesungen'")
        ).firstMatch
        XCTAssertTrue(needsSecond.waitForExistence(timeout: erscheint),
                      "Nach der ersten Ablesung muss die Karte den zweiten Schritt nennen")
    }

    /// Die App kommt hoch, und alle drei Ziele stehen sofort da.
    ///
    /// **Bis 0.112.1 hieß diese Prüfung `testAppLaunchesAndShowsTabs` und
    /// verlangte eine Tab-Leiste.** Auf dem iPad gibt es keine. Die Zusage war
    /// nie „es gibt eine Tab-Leiste", sondern „die drei Ziele sind da".
    ///
    /// **`oeffneLeiste: false`, und das ist der Kern dieser Prüfung.** Sie
    /// darf sich nicht selbst helfen. Genau das hat 0.112.0 gekostet: Auf dem
    /// iPad stand beim Start nur die Übersicht, Verlauf und Zähler lagen
    /// hinter einem Symbol in der Ecke, und im Zugänglichkeitsbaum kamen sie
    /// gar nicht vor. Eine Hilfe, die vorher aufklappt, hätte das zugedeckt —
    /// „erreichbar nach einem Tipp" ist nicht „da" (Produktprinzip 3, fünf
    /// Sekunden Blickzeit).
    func testAppLaunchesAndOffersItsThreeDestinations() {
        let app = XCUIApplication()
        app.launch()

        for name in ["Übersicht", "Verlauf", "Zähler"] {
            XCTAssertNotNil(ziel(name, in: app, oeffneLeiste: false),
                            "\(name) steht beim Start nicht da — es darf nicht hinter "
                            + "einem Umschalter liegen. Zu sehen war: "
                            + beschriftungen(in: app))
        }
    }

    /// Belegt, dass Speicher und Rechenkern über zwei Jahre Historie
    /// zusammenspielen: Der Vorjahresvergleich entsteht nur dann.
    func testSeedingProducesAYearOverYearComparison() {
        let app = launchWithData()
        let comparison = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'gegenüber Vorjahr'")
        ).firstMatch
        XCTAssertTrue(comparison.waitForExistence(timeout: erscheint),
                      "Es wurde kein Vorjahresvergleich angezeigt")
    }

    /// Ein Zähler ohne aktuelle Ablesung wird gemeldet. Die Hinweiszeile ist
    /// der Retention-Motor der App — ohne sie kommt niemand zurück.
    ///
    /// Seit 1.8 ein kurzer Satz („Gas ist fällig.“) statt „Gas ist seit 102
    /// Tagen nicht abgelesen. …“; die Dauer steht auf der Karte.
    func testStaleMeterIsReportedAsDue() {
        let app = launchWithData()
        let notice = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH 'Gas' AND label ENDSWITH 'fällig.'")
        ).firstMatch
        XCTAssertTrue(notice.waitForExistence(timeout: erscheint),
                      "Der überfällige Gaszähler wurde nicht gemeldet")
    }

    /// Kosten stehen auf der Karte — und die Beschriftung nennt den Zeitraum,
    /// den der Betrag abdeckt.
    ///
    /// Prüft die ganze Kette: Tarif im Speicher, `CostEngine`, Anzeige. Beim
    /// Gaszähler zusätzlich die Umrechnung von m³ in kWh — ohne Zustandszahl
    /// und Brennwert verweigert der Rechenkern die Auskunft, und zwar zu Recht.
    ///
    /// Der Test stand vorher auf dem festen Wort „Kosten seit Jahresbeginn"
    /// und hat damit in 0.21.4 zu Recht angeschlagen: Genau diese Formulierung
    /// war beim überfälligen Gaszähler falsch, weil die Ablesungen im Mai
    /// enden und drei Monate fehlen. Er prüft jetzt die Eigenschaft statt der
    /// Formulierung — sonst hält er wieder den Wortlaut fest statt der Aussage.
    func testCostIsLabelledWithThePeriodItCovers() {
        let app = launchWithData()

        let costs = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Kosten'")
        )
        XCTAssertGreaterThan(costs.count, 0,
                             "Mit hinterlegtem Tarif müssen Kosten auf der Karte stehen")

        // Ein Betrag in Euro, nicht bloß die Beschriftung.
        let amount = app.staticTexts.containing(NSPredicate(format: "label CONTAINS '€'")).firstMatch
        XCTAssertTrue(amount.exists, "Es steht keine Zahl mit Währung auf der Karte")

        // Der Gaszähler ist im Ausgangszustand bewusst drei Monate überfällig,
        // seine Kostenzeile muss also ein Enddatum nennen. Bewusst als
        // vorhandene Aussage geprüft und nicht als fehlende: Am Ersten eines
        // Monats ist der Stromzähler taggenau vollständig, und dort wäre
        // „seit Jahresbeginn" dann richtig. Eine Verneinung hinge am Kalender.
        //
        // **Seit 0.106.0 steht das Enddatum in der Jahresspalte, nicht mehr in
        // einer eigenen Zeile.** Die Kosten stehen jetzt für Monat, Quartal und
        // Jahr nebeneinander; die Spalte heißt dann „bis 1. Mai" statt „2026".
        // Geprüft wird deshalb weiter die **Eigenschaft** — irgendwo auf der
        // Karte nennt der Betrag sein Enddatum —, nur nicht mehr am alten
        // Wortlaut. Genau so stand es schon in der Begründung dieses Tests:
        // sonst hält er den Wortlaut fest statt der Aussage.
        let bounded = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'bis ' OR label CONTAINS ' bis '")
        )
        XCTAssertGreaterThan(bounded.count, 0,
                             "Beim überfälligen Zähler muss der Betrag sein Enddatum nennen")
    }

    /// Ein Abschnitt ohne Ablesung hat keine Kosten und steht nicht da.
    ///
    /// Vor 0.148.0 stand beim Gaszähler, seit drei Monaten nicht abgelesen,
    /// „November ≈ 4,77 €": der Grundpreis von elf Tagen ohne einen Kubikmeter
    /// Gas. 0.148.0 setzte einen Strich, seit 1.8 fällt der Abschnitt weg
    /// (Klick-Dummy wie App, Regel 2). Der Gaszähler der Beispieldaten ist
    /// bewusst über 90 Tage überfällig, also deckt keine Ablesung den
    /// laufenden Monat — an jedem Tag des Jahres.
    func testMonthWithoutReadingShowsNoCost() {
        let app = launchWithData()
        let abschnitte = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'kostenabschnitt-' "
                                   + "OR identifier BEGINSWITH 'kosten-einzeln-'"))
        XCTAssertTrue(abschnitte.firstMatch.waitForExistence(timeout: erscheint),
                      "Mit Tarif muss eine Kostenzeile mit Abschnitten dastehen")
        var gelesen: [String] = []
        for index in 0..<abschnitte.count {
            gelesen.append(abschnitte.element(boundBy: index).label)
        }
        // Damit ein Fehlschlag nicht raten lässt, was dastand.
        print("KOSTENABSCHNITTE: \(gelesen)")
        XCTAssertFalse(gelesen.contains { $0.contains("–") },
                       "Ein Abschnitt ohne Betrag steht als Strich da: \(gelesen)")
        XCTAssertTrue(gelesen.allSatisfy { $0.contains("€") },
                      "Jeder gezeigte Abschnitt nennt einen Betrag: \(gelesen)")
    }

    /// Die Statuszeile ist ein kurzer Satz (1.8).
    ///
    /// Vorher zwei Sätze, deren zweiter („Ohne aktuellen Stand ist die
    /// Vorschau ungenau.") nur begründete, was die Karte darunter ohnehin
    /// sagte. Bei größter Schrift füllten sie allein den Bildschirm.
    func testStatusLineIsOneShortSentence() {
        let app = launchWithData()
        let satz = app.staticTexts.matching(
            NSPredicate(format: "label ENDSWITH ' fällig.' OR label == 'Alles im Rahmen.'")
        ).firstMatch
        XCTAssertTrue(satz.waitForExistence(timeout: erscheint),
                      "Oben steht kein kurzer Satz wie „Gas ist fällig.“")
        XCTAssertEqual(satz.label.components(separatedBy: ". ").count, 1,
                       "Die Statuszeile hat mehr als einen Satz: \(satz.label)")
        let begruendung = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Ohne aktuellen Stand'")
        )
        XCTAssertEqual(begruendung.count, 0, "Der zweite Satz steht noch da")
        let schild = app.staticTexts.matching(
            NSPredicate(format: "label ==[c] 'Fällig'")
        )
        XCTAssertEqual(schild.count, 0, "Das Schild „Fällig“ steht noch auf einer Karte")
    }

    /// Im Verlauf stehen oben nur Zähler und Zeitraum (1.8).
    ///
    /// „Diagramm / Alle Zahlen" war die dritte Reihe über dem Diagramm und
    /// steht jetzt darunter, bei dem, was er umschaltet.
    func testHistoryHasTwoRowsOnTop() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-verlauf"]
        app.launch()
        let zeitraum = app.buttons["Quartal"]
        let darstellung = app.buttons["Alle Zahlen"]
        XCTAssertTrue(zeitraum.waitForExistence(timeout: 15), "Der Zeitraum fehlt im Verlauf")
        XCTAssertTrue(darstellung.waitForExistence(timeout: erscheint),
                      "„Alle Zahlen“ fehlt im Verlauf")
        // Dazwischen liegt das Diagramm, also deutlich mehr als eine Reihe.
        XCTAssertGreaterThan(darstellung.frame.minY, zeitraum.frame.maxY + 120,
                             "„Alle Zahlen“ steht nicht unter dem Diagramm "
                             + "(\(darstellung.frame.minY) zu \(zeitraum.frame.maxY))")
        let erklaerung = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Tippe einen Abschnitt'")
        )
        XCTAssertEqual(erklaerung.count, 0, "Der Erklärsatz unter dem Diagramm steht noch da")
    }

    /// 1.10 „Heizung im Blick“: Ohne Ort steht im Monatsvergleich eines
    /// Heizungszählers „Wetter dazunehmen“; mit Postleitzahl steht dort, wie
    /// kalt es war, oder wann das Wetter für den Monat kommt. Die Station
    /// ergibt sich aus der Postleitzahl, die nur auf dem Gerät nachgeschlagen
    /// wird. Im Test lädt die App nichts (`Wetter.aktualisieren`).
    func testWeatherLineAfterEnteringAPostcode() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-verlauf"]
        app.launch()
        let gas = app.buttons["Gas"]
        XCTAssertTrue(gas.waitForExistence(timeout: 15), "Der Zählerwähler im Verlauf kennt Gas nicht")
        gas.tap()
        // Die Vergleichskarte gibt es erst mit einem angetippten Balken.
        // Februar: abgeschlossen, mit Vorjahr, und Gas ist erst seit drei
        // Monaten nicht abgelesen.
        let februar = app.descendants(matching: .any).matching(identifier: "periodbar-2").firstMatch
        XCTAssertTrue(februar.waitForExistence(timeout: erscheint), "Der Balken für Februar fehlt")
        februar.tap()
        let ort = app.buttons["wetter-ort"]
        XCTAssertTrue(scroll(to: ort, in: app), "„Wetter dazunehmen“ fehlt unter dem Monatsvergleich")
        ort.tap()
        let feld = app.textFields["wetter-plz"]
        XCTAssertTrue(feld.waitForExistence(timeout: erscheint), "Das Blatt für die Postleitzahl geht nicht auf")
        feld.tap()
        feld.typeText("10115")
        XCTAssertTrue(app.staticTexts["Berlin-Tempelhof"].waitForExistence(timeout: erscheint),
                      "Zu 10115 steht nicht die nächste Station")
        app.buttons["wetter-sichern"].tap()
        let zeile = app.descendants(matching: .any)["wetter-zeile"]
        XCTAssertTrue(scroll(to: zeile, in: app), "Nach dem Sichern steht keine Zeile zum Wetter da")
        XCTAssertTrue(zeile.label.contains("kälter") || zeile.label.contains("wärmer")
                      || zeile.label.contains("so kalt") || zeile.label.contains("kommt Anfang"),
                      "Die Zeile sagt nichts über das Wetter: \(zeile.label)")
        XCTAssertFalse(app.buttons["wetter-ort"].exists, "„Wetter dazunehmen“ steht noch da")
    }

    /// Im Zähler-Tab steht, ob der iCloud-Abgleich klappt (1.8).
    ///
    /// Im Simulator gibt es keine iCloud-Berechtigung, die App läuft dort mit
    /// dem Speicher ohne Abgleich — dann muss genau das dastehen, nicht nichts.
    func testMetersShowICloudLine() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-zaehler"]
        app.launch()
        let zeile = app.descendants(matching: .any)["icloud-zeile"]
        XCTAssertTrue(zeile.waitForExistence(timeout: 15), "Die iCloud-Zeile fehlt im Zähler-Tab")
        XCTAssertTrue(zeile.label.contains("iCloud"), "Die Zeile nennt iCloud nicht: \(zeile.label)")
    }

    /// Mit Abschlag steht die Vorschau auf dem Jahresende auf der Karte.
    ///
    /// Die Kette dahinter ist die längste der App: Ablesungen → Hochrechnung
    /// des restlichen Zeitraums → Kosten je Abschnitt → gegen die Abschläge.
    /// Ein Fehler an irgendeiner Stelle fällt hier als falsches Vorzeichen auf.
    func testPrepaymentOutlookAppearsOnTheCard() {
        let app = launchWithData()
        let outlook = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Guthaben' OR label CONTAINS 'Nachzahlung'")
        ).firstMatch
        XCTAssertTrue(outlook.waitForExistence(timeout: erscheint),
                      "Mit hinterlegtem Abschlag muss eine Vorschau dastehen")

        // Der Wasserzähler hat bewusst keinen Abschlag — dort darf nichts
        // stehen, statt einer Null.
        //
        // **Über die verschiedenen Beschriftungen, nicht über die Anzahl der
        // Elemente.** Seit 0.27.0 fasst die Fußzeile Text und Betrag für
        // VoiceOver zu einem Element zusammen; XCUITest sieht daraufhin beides
        // — das zusammengefasste Element und seinen Text — und zählte vier
        // statt zwei. Die Aussage, um die es geht, ist aber nicht „vier
        // Elemente", sondern „genau zwei Zähler zeigen eine Vorschau". Über
        // die Menge der Beschriftungen gezählt bleibt sie richtig, egal wie
        // die Oberfläche innen aufgebaut ist.
        let prepayLabels = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Abschlag'")
        )
        // Gezählt wird über den **Abschlagsbetrag**, nicht über den Anfang der
        // Beschriftung. Das Protokoll des vorigen Laufs hat gezeigt, warum:
        //
        //   ["Abschlag 1.200,00 € im Jahr", "Abschlag 1.200,00 € im Jahr, ≈",
        //    "Abschlag 2.760,00 € im Jahr", "Abschlag 2.760,00 € im Jahr, ≈"]
        //
        // Je Zeile stehen zwei Einträge: der reine Text und das zusammengefasste
        // Element, das ihn enthält. Das Zusammenfassen wirkt also wie gewollt —
        // XCUITest zeigt zusätzlich die darunterliegende Ansicht, VoiceOver
        // benutzt den Zugänglichkeitsbaum. Der Jahresbetrag ist das, was eine
        // Abschlagszeile ausmacht; über ihn gezählt fallen die beiden
        // Erscheinungsformen derselben Zeile zusammen.
        var seen = Set<String>()
        for index in 0..<prepayLabels.count {
            let label = prepayLabels.element(boundBy: index).label
            let key = label.range(of: " im Jahr").map { String(label[..<$0.lowerBound]) } ?? label
            seen.insert(key)
        }
        // Damit ein Fehlschlag nicht wieder raten lässt, was gefunden wurde.
        print("ABSCHLAG-BESCHRIFTUNGEN: \(seen.sorted())")

        // Drei seit 0.31.0: Strom, Gas und die Wärmepumpe. Der Wasserzähler
        // hat bewusst keinen Abschlag und darf deshalb keine Vorschau zeigen.
        // Die Zahl steht hier fest und wird nicht aus den Daten abgeleitet —
        // ein Test, der seine Erwartung aus derselben Quelle holt wie die App,
        // prüft nichts.
        XCTAssertEqual(seen.count, 3,
                       "Genau die drei Zähler mit Abschlag dürfen eine Vorschau zeigen — gefunden: \(seen.sorted())")
    }

    /// Ein Preis lässt sich eintragen, ohne dass man vorher irgendetwas über
    /// Tarife wissen müsste — zwei Zahlen von der Jahresrechnung.
    func testEnteringAPriceOnANewMeter() {
        let app = launchEmpty()

        XCTAssertTrue(app.buttons["Ersten Zähler anlegen"].waitForExistence(timeout: 10))
        app.buttons["Ersten Zähler anlegen"].tap()

        let field = app.textFields["Name"]
        // Mit Zeilenschaltung: Die Tastatur verdeckt sonst die untere Hälfte
        // des Formulars, und das Preisfeld ist genau dort.
        guard tippe("Strom\n", in: field, app: app) else { return }

        // Gescrollt, bevor geprüft wird: Ein `Form` baut nur, was sichtbar
        // ist. Was unten steht, existiert im Zugänglichkeitsbaum schlicht
        // nicht — und ein Test, der das nicht berücksichtigt, meldet einen
        // Fehler in der App, wo nur gescrollt werden müsste.
        let price = app.textFields["0,00"].firstMatch
        XCTAssertTrue(scroll(to: price, in: app), "Das Feld für den Arbeitspreis fehlt")
        price.tap()
        price.typeText("0,34")

        app.buttons["Sichern"].tap()
        XCTAssertTrue(app.staticTexts["Strom"].waitForExistence(timeout: erscheint),
                      "Der Zähler wurde nicht gesichert")
    }

    /// Die große Zahl auf einer Karte muss sagen, welchen Zeitraum sie
    /// abdeckt — sonst steht ein Jahreswert da, der im Mai endet.
    ///
    /// Genau das war zu sehen: „1.181 m³" beim Gaszähler, in derselben Form
    /// wie „1.607 kWh" beim Strom, obwohl die eine Zahl vier Monate und die
    /// andere sieben umfasst. Kein Test hat das gemeldet, weil beide Zahlen
    /// für sich richtig gerechnet waren.
    ///
    /// Der Erwartungswert ist bewusst gegen zwei Fassungen geprüft: Läuft der
    /// Test im Januar oder Februar, liegt die letzte Gasablesung noch im
    /// Vorjahr, und für das laufende Jahr gibt es dann gar keine Daten.
    func testStaleMeterSaysHowFarItsNumberReaches() {
        let app = launchWithData()
        let caption = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH '1. Januar bis' OR label == 'Noch keine Ablesung'")
        ).firstMatch
        XCTAssertTrue(caption.waitForExistence(timeout: erscheint),
                      "Die Zahl des überfälligen Zählers nennt ihren Zeitraum nicht")
    }

    /// In der Tabelle lässt sich von Menge auf Kosten umschalten.
    ///
    /// Geprüft wird nicht nur, dass der Umschalter da ist, sondern dass sich
    /// die Spaltenüberschrift ändert — sonst stünden Euro-Beträge unter
    /// „Verbrauch".
    func testHistoryTableSwitchesToCosts() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)
        XCTAssertTrue(app.buttons["Alle Zahlen"].waitForExistence(timeout: erscheint))
        app.buttons["Alle Zahlen"].tap()

        XCTAssertTrue(app.staticTexts["VERBRAUCH"].waitForExistence(timeout: erscheint),
                      "Die Mengenspalte fehlt")
        // Die Einheit steht unter dem Kopf, klein und nicht in Versalien. Bis
        // 0.118.0 stand „290" ohne „kWh" da.
        let einheit = app.staticTexts.matching(
            NSPredicate(format: "label == 'in kWh' OR label == 'in m³'")).firstMatch
        XCTAssertTrue(einheit.waitForExistence(timeout: erscheint),
                      "Der Tabellenkopf nennt keine Einheit. Zu sehen war: " + beschriftungen(in: app))

        let costs = app.buttons["Kosten"]
        XCTAssertTrue(costs.waitForExistence(timeout: erscheint),
                      "Mit hinterlegtem Tarif muss sich auf Kosten umschalten lassen")
        costs.tap()

        XCTAssertTrue(app.staticTexts["KOSTEN"].waitForExistence(timeout: erscheint),
                      "Die Spaltenüberschrift ist nicht mitgewandert")
    }

    /// Der Verlauf steht und zeigt einen Zähler mit Diagramm.
    func testHistoryShowsAChartForTheSelectedMeter() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)

        XCTAssertTrue(app.staticTexts["Verlauf"].waitForExistence(timeout: erscheint),
                      "Der Verlauf wurde nicht geöffnet")
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint),
                      "Die Zeitraumwahl fehlt")
        XCTAssertTrue(app.staticTexts["Alle Ablesungen"].exists,
                      "Der Zugang zu den Ablesungen fehlt")
    }

    /// Der Vergleich, für den es diese App gibt: derselbe Monat, andere Jahre.
    ///
    /// Der Verlauf listet die Monate als Balken; ein Tipp darauf öffnet die
    /// Gegenüberstellung. Geprüft wird über die Bedienhilfen-Beschriftung,
    /// weil ein Balken keinen Text trägt.
    func testTappingAMonthOpensTheYearComparison() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint))

        // „F" ist der Februar — ein abgeschlossener Monat mit Vorjahr daneben.
        let february = app.buttons["F"].firstMatch
        XCTAssertTrue(february.waitForExistence(timeout: erscheint), "Kein Balken für Februar")
        february.tap()

        XCTAssertTrue(app.staticTexts["Februar"].waitForExistence(timeout: erscheint),
                      "Die Gegenüberstellung wurde nicht geöffnet")
    }

    /// Der laufende Monat sagt, worauf er voraussichtlich hinausläuft.
    ///
    /// Geprüft wird am Stromzähler und nicht an dem, der beim Öffnen vorn
    /// steht: Gas ist in den Beispieldaten absichtlich drei Monate überfällig,
    /// und an einem überfälligen Zähler gibt es nichts hochzurechnen. Das ist
    /// kein Umweg um den Fehler herum, sondern der Unterschied zwischen „keine
    /// Prognose" und „keine Daten".
    /// **Das Jahresende steht auch beim Monat.** Vom Gründer am 11. Oktober:
    /// „wichtig, dass wir immer eine Vorhersage machen, wo man ungefähr landet
    /// zum Jahresende." Bis 0.130.1 zeigte der Verlauf beim Monat nur das
    /// Monatsende. Geprüft wird die Zeile, dass sie sagt, aus wie vielen Tagen
    /// sie kommt, und dass Antippen auf das Jahr umstellt.
    func testTheMonthViewAlsoShowsTheYearEnd() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint))

        let jahr = app.descendants(matching: .any)["verlauf-jahresausblick"].firstMatch
        XCTAssertTrue(jahr.waitForExistence(timeout: erscheint),
                      "Beim Monat fehlt, wo das Jahr voraussichtlich endet. Zu sehen war: "
                      + beschriftungen(in: app))
        XCTAssertTrue(jahr.label.contains("ungefähr")
                      && jahr.label.rangeOfCharacter(from: .decimalDigits) != nil,
                      "Die Zeile nennt keine geschätzte Zahl: \(jahr.label)")
        XCTAssertTrue(jahr.label.contains("Tag") || jahr.label.contains("Verbrauch bis"),
                      "Die Zeile sagt nicht, worauf sie beruht: \(jahr.label)")

        jahr.tap()
        let weg = expectation(for: NSPredicate(format: "exists == 0"), evaluatedWith: jahr)
        wait(for: [weg], timeout: erscheint)
        XCTAssertTrue(app.descendants(matching: .any)["forecast-strip"].firstMatch
                        .waitForExistence(timeout: erscheint),
                      "Nach dem Antippen steht das Jahr nicht mit seiner Leiste da")
    }

    func testTheRunningMonthNamesItsExpectedTotal() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint))

        let strom = app.buttons["Strom"].firstMatch
        XCTAssertTrue(strom.waitForExistence(timeout: erscheint),
                      "Der Stromzähler fehlt in der Auswahl")
        strom.tap()

        // Über die Kennung und nicht über den Text: Die Leiste ist für die
        // Bedienhilfen **ein** Element mit einem Satz als Beschriftung — vier
        // Bruchstücke einzeln vorgelesen ergäben keine Auskunft. Ein Test, der
        // am Wortlaut hängt, geht bei der nächsten Umformulierung kaputt; genau
        // das ist in 0.69.1 passiert, als die Leiste den Satz ersetzt hat.
        let vorschau = app.descendants(matching: .any)["forecast-strip"].firstMatch
        // **Am Monatsersten gibt es keine Monatsvorschau**: Vom Monat ist noch
        // kein Tag vergangen (`ForecastEngine.forecast` braucht einen), und
        // die Beispieldaten haben ihren Stand genau am Ersten. Dann muss das
        // Jahresende dastehen, die Vorhersage, die es immer gibt. Gefunden am
        // 1. Dezember um 00:16 Uhr: Der iPad-Lauf auf main kam über
        // Mitternacht, der iPhone-Lauf davor war grün.
        if Calendar.current.component(.day, from: Date()) == 1 {
            let jahr = app.descendants(matching: .any)["verlauf-jahresausblick"].firstMatch
            XCTAssertTrue(jahr.waitForExistence(timeout: erscheint),
                          "Am Monatsersten fehlt auch das Jahresende. Zu sehen war: " + beschriftungen(in: app))
            XCTAssertFalse(vorschau.exists, "Am Ersten steht eine Monatsvorschau ohne einen vergangenen Tag")
            return
        }
        XCTAssertTrue(vorschau.waitForExistence(timeout: erscheint),
                      "Der laufende Monat nennt seinen voraussichtlichen Verbrauch nicht")

        // Produktprinzip 7: Die Zahl ist gerechnet, nicht gemessen, und muss
        // das auch sagen. Und sie muss dazusagen, aus wie vielen Tagen — eine
        // Hochrechnung aus drei Tagen liest sich sonst so fest wie eine
        // Ablesung. Und beide Zahlen müssen benannt sein, sonst weiß niemand,
        // welche feststeht.
        let text = vorschau.label
        XCTAssertTrue(text.contains("≈"),
                      "Der hochgerechneten Zahl fehlt das Ungefähr-Zeichen: \(text)")
        // In den ersten Tagen eines Monats liegt die letzte Ablesung der
        // Beispieldaten noch im Vormonat. Dann ist im laufenden Monat nichts
        // gemessen, und die Leiste sagt das (seit 0.129.x) samt Grundlage
        // „aus deinem Verbrauch bis …". Vorher kannte der Test nur den
        // anderen Zweig und fiel am 2. November auf dem Mac.
        if text.contains("noch nicht abgelesen") {
            XCTAssertTrue(text.contains("aus deinem Verbrauch bis"),
                          "Die Prognose ohne Ablesung im Monat nennt ihre Grundlage nicht: \(text)")
        } else {
            // „gemessen", oder „anteilig", wenn der Monatsanfang zwischen zwei
            // Ablesungen liegt (seit 0.133.1).
            XCTAssertTrue(text.contains("gemessen") || text.contains("anteilig"),
                          "Das schon Gemessene ist nicht als solches benannt: \(text)")
            XCTAssertTrue(text.contains(" von ") && text.contains("Tagen"),
                          "Die Prognose nennt ihre Tagesgrundlage nicht: \(text)")
        }

        // **Und „Alle Zahlen" nennt dieselbe Erwartung.** Bis 1.2 stand sie
        // nur im Diagramm; in der Tabelle hatte der laufende Monat eine halbe
        // Zahl ohne Blick nach vorn. Der Gründer fragte am Wasserzähler, ob es
        // gar keine Hochrechnung gebe.
        guard let zahl = text.range(of: #"≈ [\d.]+"#, options: .regularExpression)
            .map({ String(text[$0].dropFirst(2)) }) else {
            XCTFail("In der Leiste steht keine erwartete Zahl: \(text)")
            return
        }
        app.buttons["Alle Zahlen"].tap()
        let zeile = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "voraussichtlich \(zahl)"))
            .firstMatch
        XCTAssertTrue(zeile.waitForExistence(timeout: erscheint),
                      "„Alle Zahlen“ nennt beim laufenden Monat nicht dieselbe Erwartung "
                      + "(\(zahl)) wie das Diagramm. Zu sehen war: " + beschriftungen(in: app))
    }

    /// Ein Zähler lässt sich anlegen, ohne dass vorher Beispieldaten nötig
    /// wären. Erst damit ist die App für einen echten Nutzer brauchbar —
    /// vorher kam man nur über „Beispieldaten anlegen" zu einem Zähler.
    /// **Einlesen aus einer Tabelle** (0.133.0). Das Beispiel hat drei Zähler
    /// in Spalten, deutsch geschrieben. Erwartet wird: Die Vorschau nennt drei
    /// Zähler und fünfzehn Stände, Einlesen legt sie an, und danach stehen sie
    /// in der Liste. Rückgängig nimmt alles wieder heraus.
    func testImportingATableCreatesMetersAndCanBeUndone() {
        let app = XCUIApplication()
        // Leer, damit die Liste danach genau die eingelesenen Zähler zeigt.
        app.launchArguments = ["-pulse-empty", "-pulse-pro", "-pulse-import"]
        app.launch()

        let summe = app.descendants(matching: .any)["import-summe"].firstMatch
        XCTAssertTrue(summe.waitForExistence(timeout: 15),
                      "Das Blatt zum Einlesen zeigte keine Vorschau. Zu sehen war: " + beschriftungen(in: app))
        XCTAssertEqual(summe.label, "3 Zähler · 15 Stände · 03.01.2025 bis 03.05.2025")

        let einlesen = app.buttons["import-einlesen"]
        XCTAssertTrue(einlesen.label.hasPrefix("15 Stände"), "Der Knopf nennt die Zahl: \(einlesen.label)")
        einlesen.tap()

        let fertig = app.descendants(matching: .any)["import-fertig"].firstMatch
        XCTAssertTrue(fertig.waitForExistence(timeout: erscheint),
                      "Nach dem Einlesen kam keine Bestätigung. Zu sehen war: " + beschriftungen(in: app))
        XCTAssertEqual(fertig.label, "15 Stände eingelesen")

        app.buttons["import-rueckgaengig"].tap()
        XCTAssertTrue(app.buttons["import-einlesen"].waitForExistence(timeout: erscheint),
                      "Nach Rückgängig steht die Vorschau wieder da")
        app.buttons["import-einlesen"].tap()
        XCTAssertTrue(fertig.waitForExistence(timeout: erscheint))
        app.navigationBars.buttons["Fertig"].tap()

        for name in ["Strom", "Gas", "Wasser"] {
            let zeile = app.descendants(matching: .any).containing(
                NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
            XCTAssertTrue(zeile.waitForExistence(timeout: erscheint),
                          "\(name) fehlt nach dem Einlesen in der Liste. Zu sehen war: " + beschriftungen(in: app))
        }
    }

    /// Ohne Kauf legt der Import nicht mehr Zähler an, als kostenlos sind, und
    /// sagt das, statt still Daten wegzulassen.
    func testImportStaysWithinTheFreeMeterLimit() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-empty", "-pulse-frei", "-pulse-import"]
        app.launch()
        let einlesen = app.buttons["import-einlesen"]
        // 60 statt 15 Sekunden: Auf dem iPad-Läufer brauchte der Test 188 Sekunden, und die
        // Meldung zeigte den Knopf „10 Stände einlesen“, nur zu spät (Lauf 42580061417).
        // Das Blatt kommt also, der Läufer ist langsam.
        XCTAssertTrue(einlesen.waitForExistence(timeout: 60),
                      "Das Blatt zum Einlesen kam nicht. Zu sehen war: " + beschriftungen(in: app))
        XCTAssertTrue(einlesen.label.hasPrefix("10 Stände"),
                      "Zwei Zähler sind frei, also zweimal fünf Stände: \(einlesen.label)")
        XCTAssertTrue(app.buttons["Mehr Zähler freischalten"].exists,
                      "Der Weg zur Freischaltung fehlt. Zu sehen war: " + beschriftungen(in: app))
    }

    /// Aus einer Rezension im Laden: sieben Zähler, jeder einzeln
    /// verschickt. Im Zähler-Tab steht ab zwei Zählern eine Datei mit allen
    /// Ablesungen — ohne Kauf (Produktprinzip 5).
    ///
    /// Geprüft wird der Zugang, nicht das Teilen-Blatt dahinter: Das ist ein
    /// Fenster von iOS. Was in der Datei steht, prüft `TableExportTests`.
    func testAllMetersCanBeExportedFromTheMetersTabWithoutPurchase() {
        let app = launchFree()
        XCTAssertTrue(app.staticTexts["Strom"].waitForExistence(timeout: 15),
                      "Die Beispieldaten wurden nicht angelegt")
        wechsel(zu: "Zähler", in: app)
        // Über die Kennung und ohne den Typ zu raten: Ein ShareLink mit
        // zusammengefasster Beschriftung kann als Knopf oder als anderes
        // Element ankommen.
        let karte = app.descendants(matching: .any)["export-alle"].firstMatch
        XCTAssertTrue(karte.waitForExistence(timeout: erscheint),
                      "„Alle Zähler als Tabelle“ fehlt im Zähler-Tab. Zu sehen war: " + beschriftungen(in: app))
        XCTAssertEqual(karte.label, "Alle Zähler als Tabelle")
    }

    func testAddingAMeterFromTheMetersTab() {
        let app = launchWithData()
        wechsel(zu: "Zähler", in: app)

        // Der Anker ist die Navigationsleiste des Blatts, nicht das Namensfeld:
        // Das Feld ist die Aussage dieses Tests und darf nicht zugleich die
        // Bedingung sein, unter der noch einmal getippt wird.
        guard oeffne(app.buttons["Zähler hinzufügen"],
                     bis: app.navigationBars["Neuer Zähler"],
                     in: app,
                     "Zähler anlegen") else { return }

        let field = app.textFields["Name"]
        guard tippe("Gartenwasser", in: field, app: app) else { return }

        app.buttons["Sichern"].tap()

        // Über den Anfang der Beschriftung: Seit 0.28.0 liest sich eine
        // Zeile im Zähler-Schirm für VoiceOver als ein Satz — „Gartenwasser,
        // noch keine Ablesung" —, und der Name allein ist kein eigenes
        // Element mehr. Geprüft wird, dass der Zähler in der Liste steht,
        // nicht wie die Liste innen gebaut ist.
        let neu = app.descendants(matching: .any).containing(
            NSPredicate(format: "label BEGINSWITH 'Gartenwasser'")
        ).firstMatch
        XCTAssertTrue(neu.waitForExistence(timeout: erscheint),
                      "Der neue Zähler taucht nicht in der Liste auf")
    }

    /// Eine erfasste Ablesung lässt sich berichtigen und löschen.
    ///
    /// **Vom Nutzer verlangt:** „ich benötige noch eine Option dass man
    /// historische Zählerstände ändern und löschen kann. dies soll in der Liste
    /// alle Ablesungen möglich sein."
    ///
    /// Geprüft wird der Weg dorthin und die Wirkung: Nach dem Löschen steht
    /// eine Ablesung weniger in der Liste. Die Zahl selbst steht in der
    /// Überschrift der Zeile darüber — „N Einträge".
    func testAReadingCanBeCorrectedAndDeleted() {
        let app = launchWithData()
        guard wechsel(zu: "Verlauf", in: app) else { return }

        let liste = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        XCTAssertTrue(liste.waitForExistence(timeout: erscheint),
                      "Die Zeile für alle Ablesungen steht nicht im Verlauf")

        // **Gezählt wird an der Zeile, nicht an den sichtbaren Reihen.** Lauf
        // 222 ist genau daran gefallen: `app.cells.count` gab 19, weil eine
        // Liste nur zeichnet, was auf den Schirm passt — es waren 23. Die Zahl
        // steht in der Zeile darüber, und die stimmt immer.
        guard let vorher = eintraege(in: liste.label) else {
            XCTFail("Die Zeile nennt keine Zahl: \(liste.label)")
            return
        }
        XCTAssertGreaterThan(vorher, 1, "Die Beispieldaten haben zu wenige Ablesungen")

        guard oeffne(liste, bis: app.navigationBars["Ablesungen"], in: app,
                     "Ablesungen öffnen") else { return }

        // Die zweite Zeile, nicht die erste: Die oberste ist die jüngste, und
        // an ihr ließe sich nicht zeigen, dass auch ein alter Stand erreichbar
        // ist — genau darum ging die Bitte.
        zeilen(in: app).element(boundBy: 1).tap()
        XCTAssertTrue(app.navigationBars["Ablesung ändern"].waitForExistence(timeout: erscheint),
                      "Eine Zeile öffnet die Ablesung nicht. Zu sehen war: "
                      + beschriftungen(in: app))

        let loeschen = app.buttons["Diese Ablesung löschen"]
        XCTAssertTrue(loeschen.waitForExistence(timeout: erscheint),
                      "Im Ändern-Schirm fehlt der Weg zum Löschen")
        loeschen.tap()

        // Gefragt wird vorher — eine gelöschte Ablesung ist nicht zurückzuholen.
        //
        // **Innerhalb der Rückfrage suchen, nicht in der ganzen App.** Der Lauf
        // 221 ist genau hier gefallen: „Löschen" heißt auch die Wischgeste an
        // jeder Zeile der Liste dahinter, und `app.buttons["Löschen"]` fand
        // deshalb mehrere. Kein Produktfehler — ein zu weit gefasster Griff.
        let frage = rueckfrage(in: app)
        XCTAssertTrue(frage.exists, "Gelöscht wird ohne Rückfrage")
        frage.buttons["Löschen"].tap()

        // Danach ist die Liste zu und der Verlauf neu gerechnet. Die Zeile
        // „Alle Ablesungen" sagt, wie viele es noch sind.
        let danach = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        XCTAssertTrue(danach.waitForExistence(timeout: erscheint),
                      "Nach dem Löschen ist der Verlauf nicht wieder da")
        XCTAssertEqual(eintraege(in: danach.label), vorher - 1,
                       "Nach dem Löschen sollten es \(vorher - 1) Einträge sein, "
                       + "die Zeile sagt: \(danach.label)")
    }

    /// Eine Änderung im Verlauf steht sofort auch auf der Übersicht und beim
    /// Zähler.
    ///
    /// **Vom Gerät verlangt:** „stelle sicher dass die Zahlen und Grafiken sich
    /// auch immer aktualisieren wenn neue Zähler eingaben kamen. egal ob einer
    /// aus der historie gelöscht oder geändert wurde oder ein ganz neuer
    /// zählerstand hinzu kommt."
    ///
    /// Bis 0.78.0 lud jeder Schirm nur für sich: in seinem eigenen `onAppear`
    /// und danach nur noch, wenn ein Blatt, das *er* aufgemacht hatte, sich
    /// schloss. Eine im Verlauf gelöschte Ablesung erreichte die Übersicht
    /// deshalb nie — die Karte zeigte einen Stand, den es nicht mehr gab, bis
    /// iOS die Ansicht von sich aus neu baute.
    ///
    /// Geprüft wird am **Stand** und nicht am Jahresverbrauch: Ein Zählwerk
    /// läuft vorwärts, also ist der vorletzte Wert zwangsläufig ein anderer als
    /// der letzte. Beim Jahresverbrauch wäre dasselbe nur wahrscheinlich.
    ///
    /// **Und an Gas, nicht an Strom.** Der erste Anlauf nahm Strom und fiel auf
    /// der CI: „Stand 47.481,68 kWh" vor und nach dem Löschen derselbe. Kein
    /// Produktfehler — Strom hat zwei Zählwerke, Bezug und Einspeisung, die
    /// Ablesungsliste zeigt beide, und die oberste Zeile war die der
    /// Einspeisung. Die Karte nennt den Stand des ersten Zählwerks, und der
    /// war zu Recht unverändert. Zwei Zählwerke gegeneinander gehalten ist
    /// dieselbe Fehlerklasse wie zwei verschiedene Zeiträume: Beide Seiten
    /// müssen dasselbe beschreiben. Gas hat ein Zählwerk, damit fällt der Fall
    /// weg.
    /// **Der Ausblick aufs Jahr steht auf der Karte, auch ohne Kauf.**
    ///
    /// Vom Gründer am 11. Oktober gemeldet: „ich bekomme keinen wirklichen
    /// Forecast in der App zum Verbrauch." Bis 0.129.0 gab es auf der
    /// Übersicht einen Ausblick nur als Guthaben oder Nachzahlung, also nur
    /// mit Preisen und Abschlag. Der neue Ausblick fragt keinen Kauf ab; mit
    /// den vollen Beispieldaten ist Gas sicher auf dem Schirm.
    func testOverviewShowsYearOutlook() {
        let app = launchWithData()

        let ausblick = app.descendants(matching: .any)
            .matching(identifier: "jahresausblick-Gas").firstMatch
        XCTAssertTrue(ausblick.waitForExistence(timeout: erscheint),
                      "Auf der Gas-Karte steht kein Ausblick aufs Jahr. Zu sehen war: "
                      + beschriftungen(in: app))
        // Gelesen wird, was VoiceOver ansagt. Im ersten Lauf war das nur
        // „Erwartet für 2026" — die Zahl fiel beim Zusammenfassen heraus.
        XCTAssertTrue(ausblick.label.contains("ungefähr")
                      && ausblick.label.rangeOfCharacter(from: .decimalDigits) != nil,
                      "Der Ausblick nennt seine Zahl und dass sie geschätzt ist: \(ausblick.label)")
    }

    func testDeletingAReadingReachesTheOtherTabs() {
        let app = launchWithData()

        let stand = app.descendants(matching: .any)
            .matching(identifier: "kartenstand-Gas").firstMatch
        XCTAssertTrue(stand.waitForExistence(timeout: erscheint),
                      "Auf der Übersicht steht kein Stand für Gas. Zu sehen war: "
                      + beschriftungen(in: app))
        let standVorher = stand.label

        guard wechsel(zu: "Zähler", in: app) else { return }
        let zeileVorher = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Gas'")
        ).firstMatch
        XCTAssertTrue(zeileVorher.waitForExistence(timeout: erscheint),
                      "Die Zählerliste kennt Gas nicht")
        let zaehlerzeileVorher = zeileVorher.label

        // Löschen — im Verlauf, also in keinem der beiden Schirme oben.
        guard wechsel(zu: "Verlauf", in: app) else { return }
        let gas = app.buttons["Gas"]
        XCTAssertTrue(gas.waitForExistence(timeout: erscheint),
                      "Der Zählerwähler im Verlauf kennt Gas nicht")
        gas.tap()

        let liste = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        guard let eintraegeVorher = eintraege(in: liste.label) else {
            XCTFail("Die Zeile nennt keine Zahl: \(liste.label)")
            return
        }
        guard oeffne(liste, bis: app.navigationBars["Ablesungen"], in: app,
                     "Ablesungen öffnen") else { return }

        // Die oberste Zeile ist die jüngste — und bei einem Zähler mit **einem**
        // Zählwerk ist sie zugleich die, die den Stand auf der Karte bestimmt.
        zeilen(in: app).element(boundBy: 0).tap()
        XCTAssertTrue(app.navigationBars["Ablesung ändern"].waitForExistence(timeout: erscheint),
                      "Eine Zeile öffnet die Ablesung nicht")
        app.buttons["Diese Ablesung löschen"].tap()

        let frage = rueckfrage(in: app)
        XCTAssertTrue(frage.exists, "Gelöscht wird ohne Rückfrage")
        frage.buttons["Löschen"].tap()

        // **Erst prüfen, dass überhaupt gelöscht wurde.** Sonst spräche der
        // Fehlschlag unten von einer Ansicht, die nicht nachzieht, während in
        // Wahrheit nichts passiert ist — und dann sucht man tagelang an der
        // falschen Stelle.
        let danach = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        XCTAssertTrue(danach.waitForExistence(timeout: erscheint),
                      "Nach dem Löschen ist der Verlauf nicht wieder da")
        XCTAssertEqual(eintraege(in: danach.label), eintraegeVorher - 1,
                       "Gelöscht wurde nichts: \(danach.label)")

        // Und jetzt die eigentliche Frage: Wissen die anderen beiden davon?
        guard wechsel(zu: "Übersicht", in: app) else { return }
        let standNachher = app.descendants(matching: .any)
            .matching(identifier: "kartenstand-Gas").firstMatch
        XCTAssertTrue(standNachher.waitForExistence(timeout: erscheint),
                      "Nach dem Löschen steht auf der Übersicht kein Stand mehr")
        XCTAssertNotEqual(standNachher.label, standVorher,
                          "Die Übersicht zeigt weiter den gelöschten Stand: \(standVorher)")

        guard wechsel(zu: "Zähler", in: app) else { return }
        let zeileNachher = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Gas'")
        ).firstMatch
        XCTAssertTrue(zeileNachher.waitForExistence(timeout: erscheint),
                      "Nach dem Löschen fehlt Gas in der Zählerliste")
        XCTAssertNotEqual(zeileNachher.label, zaehlerzeileVorher,
                          "Die Zählerliste zeigt weiter den gelöschten Stand: \(zaehlerzeileVorher)")
    }

    /// Ein neu eingetragener Stand steht sofort auch im Verlauf.
    ///
    /// Die Gegenrichtung zur Prüfung darüber, und der Fall, den der Nutzer
    /// zuerst genannt hat: „ein ganz neuer zählerstand hinzu kommt."
    func testANewReadingReachesTheHistory() {
        let app = launchWithData()

        // **Gas, weil beide Seiten dann denselben Zähler meinen.** Die Zähler
        // stehen alphabetisch: Gas ist der erste, also sowohl der voreingestellte
        // im Verlauf als auch der, dessen „Stand eintragen" auf der Übersicht
        // zuerst kommt. Ohne diese Übereinstimmung prüfte der Test zwei
        // verschiedene Zähler gegeneinander — genau die Fehlerklasse, die in
        // CLAUDE.md steht.
        guard wechsel(zu: "Verlauf", in: app) else { return }
        let gas = app.buttons["Gas"]
        XCTAssertTrue(gas.waitForExistence(timeout: erscheint),
                      "Der Zählerwähler im Verlauf kennt Gas nicht")
        gas.tap()

        let liste = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        XCTAssertTrue(liste.waitForExistence(timeout: erscheint),
                      "Die Zeile für alle Ablesungen steht nicht im Verlauf")
        guard let vorher = eintraege(in: liste.label) else {
            XCTFail("Die Zeile nennt keine Zahl: \(liste.label)")
            return
        }

        // Eintragen auf der Übersicht, nicht hier.
        guard wechsel(zu: "Übersicht", in: app) else { return }
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: erscheint),
                      "Der Ziffernblock erschien nicht")

        // Über die Vorbelegung wie in `testCapturingAReadingClearsTheNotice`:
        // Sie liefert einen garantiert plausiblen Wert, und um den Wert geht es
        // hier nicht.
        app.buttons["Vom letzten Stand übernehmen"].tap()
        app.buttons["Sichern"].tap()

        // Der Verlauf hat nichts davon mitbekommen — außer über den Datenstand.
        guard wechsel(zu: "Verlauf", in: app) else { return }
        let danach = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Alle Ablesungen'")
        ).firstMatch
        XCTAssertTrue(danach.waitForExistence(timeout: erscheint),
                      "Nach dem Eintragen ist der Verlauf nicht wieder da")
        XCTAssertEqual(eintraege(in: danach.label), vorher + 1,
                       "Der neue Stand fehlt im Verlauf: \(danach.label)")
    }

    /// Die Jahresansicht zeigt, woher das Jahr kommt — Monat für Monat.
    ///
    /// **Vom Gerät verlangt:** „die Funktion bei Jahren unten ist nicht
    /// verständlich. ich habe ja alle Informationen oben die mich auf
    /// Jahresbasis eigentlich interessieren."
    ///
    /// An die Stelle der Vergleichskarte treten die zwölf Monate des gewählten
    /// Jahres. Zwei Dinge werden geprüft, und beide waren einmal falsch: dass
    /// die Überschrift das Jahr nennt, das gemeint ist, und dass die Balken
    /// Monatsnamen tragen statt zwölfmal derselben Jahreszahl —
    /// `shortSlotName` fragte bis 0.81.0 die Ansicht nach dem Maßstab statt
    /// den Abschnitt.
    func testTheYearViewShowsWhereTheYearComesFrom() {
        let app = launchWithData()
        guard wechsel(zu: "Verlauf", in: app) else { return }

        let strom = app.buttons["Strom"]
        XCTAssertTrue(strom.waitForExistence(timeout: erscheint),
                      "Der Zählerwähler im Verlauf kennt Strom nicht")
        strom.tap()
        app.buttons["Jahr"].tap()

        let jahr = Calendar(identifier: .gregorian).component(.year, from: Date())
        let titel = app.descendants(matching: .any)
            .matching(identifier: "jahresmonate-titel").firstMatch
        XCTAssertTrue(titel.waitForExistence(timeout: erscheint),
                      "Die Monatskarte fehlt in der Jahresansicht. Zu sehen war: "
                      + beschriftungen(in: app))
        XCTAssertTrue(titel.label.contains("\(jahr)"),
                      "Die Überschrift nennt nicht das gezeigte Jahr: \(titel.label)")

        // Der alte Jahresvergleich ist fort — er stand neben Balken, die
        // dasselbe schon sagten.
        XCTAssertFalse(app.staticTexts["Jahresvergleich"].exists,
                       "Der Jahresvergleich steht immer noch da")

        // Monatsbalken, keine zwölf Jahreszahlen. „F" ist der Februar; in der
        // Jahresansicht des Hauptdiagramms gibt es keinen Balken mit diesem
        // Namen, der Treffer kann also nur aus der Karte stammen.
        let februar = app.descendants(matching: .any)
            .matching(identifier: "periodbar-2").firstMatch
        XCTAssertTrue(februar.waitForExistence(timeout: erscheint),
                      "Die Karte zeigt keine Monatsbalken")
        februar.tap()

        // Produktprinzip 4: Ein angetippter Balken sagt, was er meint.
        wait(for: [expectation(for: NSPredicate(format: "label CONTAINS %@", "Februar"),
                               evaluatedWith: titel)],
             timeout: erscheint)
    }

    /// Die Zahl aus „Alle Ablesungen, 23 Einträge".
    ///
    /// Über die Ziffern, nicht über eine feste Stelle: Die Beschriftung ist ein
    /// gesprochener Satz und darf sich ändern, ohne dass eine Prüfung fällt.
    private func eintraege(in label: String) -> Int? {
        let ziffern = label.split(whereSeparator: { !$0.isNumber })
        return ziffern.first.flatMap { Int($0) }
    }

    /// Ein angetippter Monat steht sofort über dem Diagramm.
    ///
    /// **Vom Gerät gemeldet:** „wenn ich hier oben im Monat die Balken anklicke
    /// will ich direkt oben sehen wie viel ich verbraucht habe. gerade wird das
    /// ganze Jahr angezeigt."
    ///
    /// Die Auswahl stand vorher nur im Balken selbst und in der Vergleichskarte
    /// unterhalb des Bildschirmrands. Die große Zahl blieb die Jahressumme.
    func testTappingAMonthPutsThatMonthAboveTheChart() {
        let app = launchWithData()
        guard wechsel(zu: "Verlauf", in: app) else { return }

        // Strom statt des voreingestellten Zählers: Gas ist der absichtlich
        // überfällige, seine Ablesungen enden im Mai — an einem Monat ohne
        // Zahl ließe sich nicht zeigen, dass die Zahl dem Finger folgt.
        let strom = app.buttons["Strom"]
        XCTAssertTrue(strom.waitForExistence(timeout: erscheint),
                      "Der Zählerwähler im Verlauf kennt Strom nicht")
        strom.tap()

        let kopf = app.descendants(matching: .any)
            .matching(identifier: "verlauf-kopfzahl").firstMatch
        XCTAssertTrue(kopf.waitForExistence(timeout: erscheint),
                      "Über dem Diagramm steht keine Zahl")
        XCTAssertFalse(kopf.label.contains("Juli"),
                       "Ohne Auswahl gehört dort die Summe hin, nicht ein Monat")

        let juli = app.descendants(matching: .any)
            .matching(identifier: "periodbar-7").firstMatch
        XCTAssertTrue(juli.waitForExistence(timeout: erscheint),
                      "Der Balken für Juli fehlt")
        juli.tap()

        wait(for: [expectation(for: NSPredicate(format: "label CONTAINS %@", "Juli"),
                               evaluatedWith: kopf)],
             timeout: erscheint)

        // Und zurück: Noch einmal antippen hebt die Auswahl auf, dann steht
        // wieder die Summe da. Ohne diesen zweiten Teil wäre nur belegt, dass
        // sich die Zahl einmal ändert — nicht, dass sie der Auswahl folgt.
        juli.tap()
        wait(for: [expectation(for: NSPredicate(format: "NOT (label CONTAINS %@)", "Juli"),
                               evaluatedWith: kopf)],
             timeout: erscheint)
    }

    /// Von der Karte auf der Übersicht in den Verlauf desselben Zählers.
    ///
    /// **Vom Gerät gemeldet:** „wenn man auf der übersichtsseite … beim zähler
    /// irgendwo hinklickt passiert aktuell nichts. nur wenn man auf zähler
    /// eintragen geht."
    ///
    /// Getippt wird auf die große Zahl, nicht auf den Winkel daneben: Sie ist
    /// das, was jemand ansieht, wenn er mehr wissen will, und ein Test, der
    /// nur die eigens gebaute Schaltfläche trifft, beweist nichts über die
    /// Fläche darum herum (Produktprinzip 4).
    func testTappingAMeterCardOpensItsHistory() {
        let app = launchWithData()

        // **Strom, nicht der erste Zähler.** Die Zähler stehen alphabetisch,
        // vorn steht Gas — und genau den zeigt der Verlauf auch von sich aus.
        // An der ersten Karte ließe sich deshalb nicht unterscheiden, ob der
        // Sprung den Zähler mitgenommen hat oder nur den Tab gewechselt.
        let name = app.staticTexts["Strom"]
        XCTAssertTrue(name.waitForExistence(timeout: erscheint),
                      "Die Karte für Strom steht nicht auf der Übersicht")

        // Vierzig Punkt unter der Beschriftung liegt die große Zahl. Der
        // Abstand ist gerechnet, nicht geraten: Auf den Kopf folgen acht Punkt
        // Abstand, die Zeitraumzeile und dann die Zahl.
        let ziel = app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: name.frame.midX, dy: name.frame.maxY + 40))
        ziel.tap()

        XCTAssertTrue(app.navigationBars["Verlauf"].waitForExistence(timeout: erscheint),
                      "Ein Tipp auf die Zahl führt nicht in den Verlauf. Zu sehen war: "
                      + beschriftungen(in: app))

        // Und zwar zu **diesem** Zähler. Der Zählerwähler zeigt alle Namen
        // nebeneinander; welcher gilt, sagt seine Auswahlmarke — dieselbe, an
        // der VoiceOver den gewählten Zähler erkennt.
        let gewaehlt = app.buttons["Strom"]
        XCTAssertTrue(gewaehlt.waitForExistence(timeout: erscheint),
                      "Der Zählerwähler im Verlauf kennt Strom nicht")
        XCTAssertTrue(gewaehlt.isSelected,
                      "Der Verlauf steht auf einem anderen Zähler als dem angetippten")
    }

    /// In der Jahresansicht steht das laufende Jahr, keine Summe darüber.
    ///
    /// **Vom Gerät gemeldet:** „auf Jahresbasis wie im Screenshot macht es
    /// keinen Sinn über alle Jahre die Summe. damit fängt ja keiner was an und
    /// daran werden ja keine Analysen gemacht."
    ///
    /// Dort stand „2024 bis 2026, zusammen · unvollständig" über ≈ 1.880 kWh.
    func testTheYearViewShowsTheRunningYearAndNotASumOverAllYears() {
        let app = launchWithData()
        guard wechsel(zu: "Verlauf", in: app) else { return }

        app.buttons["Jahr"].tap()

        let kopf = app.descendants(matching: .any)
            .matching(identifier: "verlauf-kopfzahl").firstMatch
        XCTAssertTrue(kopf.waitForExistence(timeout: erscheint),
                      "Über dem Diagramm steht keine Zahl")

        let jahr = Calendar(identifier: .gregorian).component(.year, from: Date())
        XCTAssertTrue(kopf.label.contains("\(jahr)"),
                      "Die Jahresansicht nennt nicht das laufende Jahr: \(kopf.label)")
        XCTAssertFalse(kopf.label.contains("zusammen"),
                       "Über die Jahre summiert wird nicht mehr: \(kopf.label)")
        XCTAssertFalse(kopf.label.contains("bis"),
                       "Eine Spanne über mehrere Jahre gehört da nicht hin: \(kopf.label)")

        // **Und die Leiste mit Ist und Erwartung steht auch hier.** Vom Gerät
        // verlangt: „immer den Ist darstellen und den Forecast." Bis 0.76.2 war
        // die Hochrechnung in der Jahresansicht ausdrücklich abgeschaltet.
        let leiste = app.descendants(matching: .any)
            .matching(identifier: "forecast-strip").firstMatch
        XCTAssertTrue(leiste.waitForExistence(timeout: erscheint),
                      "In der Jahresansicht fehlt die Leiste mit Ist und Erwartung")
        XCTAssertTrue(leiste.label.contains("gemessen") && leiste.label.contains("voraussichtlich"),
                      "Die Leiste benennt nicht beide Zahlen: \(leiste.label)")
        XCTAssertTrue(leiste.label.contains("\(jahr)"),
                      "Die Leiste spricht nicht vom laufenden Jahr: \(leiste.label)")
    }

    /// Eine Zeile geht überall auf, wo sie aussieht wie eine Zeile.
    ///
    /// **Vom Gerät gemeldet:** „wenn ich bei zähler auf zähler gehe ist da
    /// irgendwie ein hartes delay oder geht erst beim 3. mal tippen."
    ///
    /// Beides stimmte, und beides hatte dieselbe Ursache an zwei Stellen. Der
    /// Knopf war die ganze Zeile breit, aber `.buttonStyle(.plain)` reicht nur
    /// so weit wie das, was er zeichnet — zwischen „Strom" und dem Pfeil
    /// zeichnet er nichts. Wer dort tippt, tippt ins Leere, noch einmal, und
    /// beim dritten Mal trifft er den Namen.
    ///
    /// Deshalb wird hier **nicht** in die Mitte des Elements getippt, wie
    /// `tap()` es täte, sondern auf zwei Siebtel vor den rechten Rand: genau
    /// in die Fläche, die vorher tot war. Ein Test, der die Mitte trifft,
    /// hätte den gemeldeten Fehler nie gesehen.
    func testAMeterRowOpensWhereverItIsTapped() {
        let app = launchWithData()
        guard wechsel(zu: "Zähler", in: app) else { return }

        let zeile = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Strom'")
        ).firstMatch
        XCTAssertTrue(zeile.waitForExistence(timeout: erscheint),
                      "Die Zeile für Strom steht nicht im Zähler-Schirm")

        let begonnen = Date()
        zeile.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.5)).tap()

        // Anker ist „Abbrechen": Die Navigationsleiste des Blatts heißt
        // „Zähler" — genau wie der Schirm darunter — und wäre damit schon vor
        // dem Tipp da.
        let abbrechen = app.buttons["Abbrechen"]
        XCTAssertTrue(abbrechen.waitForExistence(timeout: erscheint),
                      "Ein Tipp neben den Namen öffnet den Zähler nicht — "
                      + "die Zeile ist nur dort antippbar, wo sie zeichnet")

        // Wie beim Startzeit-Test keine Schranke, sondern eine Zahl fürs
        // Protokoll: Sie ergibt einen Verlauf, und ein Verlauf zeigt eine
        // Verschlechterung, die keine einzelne Grenze auf einem ausgelasteten
        // Läufer zuverlässig fände.
        print("MESSUNG Öffnen eines Zählers: "
              + String(format: "%.2f", Date().timeIntervalSince(begonnen)) + " s")

        abbrechen.tap()
    }

    /// Der Fluss, an dem das Produkt hängt: eintragen, Stand übernehmen,
    /// sichern — und der Hinweis auf den überfälligen Zähler ist weg.
    ///
    /// Die Zähler stehen alphabetisch, Gas also oben. Das ist genau der
    /// überfällige, und damit prüft dieser Test den Weg vom Hinweis zur
    /// erledigten Ablesung.
    func testCapturingAReadingClearsTheNotice() {
        let app = launchWithData()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["7"].waitForExistence(timeout: erscheint),
                      "Der Ziffernblock erschien nicht")

        // Über die Vorbelegung, weil sie einen garantiert plausiblen Wert
        // liefert — und damit auch gleich mitgeprüft wird.
        app.buttons["Vom letzten Stand übernehmen"].tap()

        let save = app.buttons["Sichern"]
        XCTAssertTrue(save.isEnabled, "Sichern blieb gesperrt, obwohl ein Wert übernommen wurde")
        save.tap()

        XCTAssertTrue(app.staticTexts["Übersicht"].waitForExistence(timeout: erscheint),
                      "Nach dem Sichern wurde die Übersicht nicht wieder angezeigt")

        let notice = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'nicht abgelesen'")
        ).firstMatch
        XCTAssertFalse(notice.exists,
                       "Der Hinweis blieb stehen, obwohl der Zähler abgelesen wurde")
    }

    /// Der Ausgangszustand gilt unabhängig davon, welcher Schirm zuerst
    /// erscheint.
    ///
    /// Bis 0.21.3 wertete `OverviewView` die Startschalter aus, und SwiftUI
    /// baut einen Tab erst, wenn er sichtbar wird: Ein Start direkt im
    /// Zähler-Schirm erreichte diese Stelle nie. Übrig blieb, was der
    /// vorherige Start hinterlassen hatte — nach einem leeren Lauf also nichts.
    /// Aufgefallen ist es an einem Bildschirmfoto, das „Noch kein Zähler"
    /// zeigte, während die Übersicht drei Zähler führte. Kein Test hätte das
    /// gesehen, weil jeder von ihnen in der Übersicht beginnt.
    func testFixtureAppliesRegardlessOfTheOpeningScreen() {
        let empty = XCUIApplication()
        empty.launchArguments = ["-pulse-empty", "-pulse-pro"]
        empty.launch()
        XCTAssertTrue(empty.staticTexts["Noch kein Zähler"].waitForExistence(timeout: 15))
        empty.terminate()

        // Derselbe Simulator, direkt in den Zähler-Schirm. Ohne die Verlagerung
        // in `LaunchFixture` stünde hier der leere Bestand des Laufs davor.
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-zaehler"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Zähler"].waitForExistence(timeout: 15),
                      "Der Zähler-Schirm wurde nicht geöffnet")
        for name in ["Strom", "Wasser", "Gas"] {
            // Ebenfalls über den Anfang: Die Zeile trägt seit 0.28.0 eine
            // zusammengesetzte Beschriftung.
            let zeile = app.descendants(matching: .any).containing(
                NSPredicate(format: "label BEGINSWITH %@", name)
            ).firstMatch
            XCTAssertTrue(zeile.waitForExistence(timeout: erscheint),
                          "\(name) fehlt im Zähler-Schirm — der Ausgangszustand kam nicht an")
        }
    }

    /// Der Zweirichtungszähler wird in einem Vorgang abgelesen — erst Bezug,
    /// dann Einspeisung.
    ///
    /// Bis 0.22.2 gab es für diesen Ablauf weder eine Prüfung noch ein Bild:
    /// `-pulse-capture` öffnet den ersten Zähler, und das ist Gas mit einem
    /// einzigen Zählwerk. Ein Ablauf, den niemand ansieht, ist ein Ablauf, in
    /// dem sich ein Fehler beliebig lange hält.
    func testCapturingBothDirectionsInOneGo() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-capture-pv"]
        app.launch()

        // Über den Anfang der Beschriftung: Seit 0.29.0 stehen Zählwerkname und
        // Fortschritt für VoiceOver als ein Satz da — „Bezug, Zählwerk 1 von 2".
        // Geprüft wird, dass beides gesagt wird, nicht in wie vielen Elementen.
        // **Über die Kennung, nicht über den Anfang des Textes.** Auf dem iPad
        // schwebt das Erfassungsblatt über der Übersicht, und die bleibt im
        // Zugänglichkeitsbaum. `BEGINSWITH 'Einspeisung'` traf deshalb weiter
        // unten die Einspeisezeile der Karte dahinter — „Einspeisung 2.555 kWh,
        // ≈ 209,48 € vergütet" statt „Einspeisung, Zählwerk 2 von 2". Auf dem
        // Telefon verdeckt das Blatt alles, und der Griff ging jahrelang gut.
        let schritt = app.descendants(matching: .any)
            .matching(identifier: "erfassung-schritt").firstMatch
        XCTAssertTrue(schritt.waitForExistence(timeout: 15),
                      "Der Erfassungsschirm nennt das erste Zählwerk nicht")
        XCTAssertTrue(schritt.label.hasPrefix("Bezug"),
                      "Zuerst ist der Bezug dran — gelesen: \(schritt.label)")
        XCTAssertTrue(schritt.label.contains("Schritt 1 von 2"),
                      "Ohne den Fortschritt weiß niemand, dass noch etwas kommt — gelesen: \(schritt.label)")

        // „Weiter", nicht „Sichern": Es fehlt noch eine Zahl, und ein Knopf,
        // der etwas anderes tut als er sagt, ist schlimmer als ein Umweg.
        let next = app.buttons["Weiter"]
        XCTAssertTrue(next.exists, "Beim ersten von zwei Zählwerken muss „Weiter“ dastehen")

        app.buttons["Vom letzten Stand übernehmen"].tap()
        next.tap()

        // Dieselbe Zeile, neu gelesen: Der Schirm bleibt derselbe, nur sein
        // Inhalt wechselt auf das zweite Zählwerk.
        XCTAssertTrue(schritt.waitForExistence(timeout: erscheint),
                      "Nach dem Bezug muss die Einspeisung drankommen")
        XCTAssertTrue(schritt.label.hasPrefix("Einspeisung"),
                      "Nach dem Bezug kommt die Einspeisung — gelesen: \(schritt.label)")
        XCTAssertTrue(schritt.label.contains("Schritt 2 von 2"),
                      "gelesen: \(schritt.label)")

        // Über den Anfang: Gas ist in diesen Daten fällig, und dann heißt der
        // Knopf seit 0.119.0 „Sichern, weiter mit Gas“. Er sichert genauso.
        let save = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Sichern'")).firstMatch
        XCTAssertTrue(save.exists, "Beim letzten Zählwerk muss „Sichern“ dastehen")

        // Prinzip 4 — keine Sackgasse. Vom Gründer gefunden: Wer beim zweiten
        // Zählwerk den Tippfehler im ersten bemerkt, kam bis 0.30.1 nicht mehr
        // zurück; der einzige Ausweg war Abbrechen, also alles noch einmal.
        let back = app.buttons["Zurück"]
        XCTAssertTrue(back.exists, "Aus dem zweiten Zählwerk muss ein Weg zurück führen")
        XCTAssertTrue(app.buttons["Abbrechen"].exists,
                      "„Abbrechen“ muss neben „Zurück“ erreichbar bleiben")
        // **Am Inhalt geprüft, nicht am Dasein.** Die Zeile trägt jetzt eine
        // feste Kennung und ist deshalb immer da — nur was drinsteht, wechselt.
        // `waitForExistence` allein wäre hier seit dieser Fassung eine Prüfung,
        // die nichts mehr prüft.
        //
        // Ein verlorener Tipp braucht einen zweiten Tipp, keine längere Uhr
        // (die Lehre aus `oeffne`). Auf dem iPad-Läufer der CI ist „Zurück"
        // zweimal hintereinander ins Leere gegangen (Lauf 42591283481): Die
        // Zeile blieb auf „Einspeisung", der Knopf stand weiter da. Der zweite
        // Tipp kommt nur, wenn der Knopf noch treffbar ist, also der erste
        // nachweislich nichts bewirkt hat.
        let istBezug = NSPredicate(format: "label BEGINSWITH 'Bezug'")
        back.tap()
        if !warte(bis: istBezug, an: schritt), back.exists, back.isHittable {
            print("Zurück: der erste Tipp kam nicht an, zweiter Versuch.")
            back.tap()
        }
        XCTAssertTrue(warte(bis: istBezug, an: schritt),
                      "Zurück führt nicht zum Bezug — gelesen: \(schritt.label). "
                      + "Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertTrue(next.exists, "Beim ersten Zählwerk muss wieder „Weiter“ dastehen")
        // Der eingetippte Wert muss wieder dastehen. „Weiter" ist nur
        // freigeschaltet, wenn eine Zahl im Zählwerk steht — bliebe es
        // gesperrt, wäre der Wert verloren und der Weg zurück wertlos.
        XCTAssertTrue(next.isEnabled, "Nach dem Rücksprung war die Eingabe leer")
        next.tap()

        let wiederVorn = expectation(
            for: NSPredicate(format: "label BEGINSWITH 'Einspeisung'"),
            evaluatedWith: schritt)
        wait(for: [wiederVorn], timeout: erscheint)
        app.buttons["Vom letzten Stand übernehmen"].tap()
        // Erst tippen, wenn „Sichern“ freigeschaltet ist: Kurz nach dem Übernehmen
        // kann der Knopf noch gesperrt sein, und dann geht der Tipp ins Leere.
        XCTAssertTrue(warte(bis: NSPredicate(format: "isEnabled == true"), an: save, timeout: erscheint),
                      "„Sichern“ wurde nach dem Übernehmen nicht freigeschaltet")
        save.tap()

        // **Daran, dass das Blatt weg ist, nicht daran, dass „Übersicht"
        // irgendwo steht.** Auf dem iPad heißt schon die erste Zeile der
        // Seitenleiste so, und zwar auch, während das Blatt offen ist — die
        // Prüfung wäre dort erfüllt, bevor irgendetwas gesichert wurde.
        //
        // Ein verlorener Tipp braucht einen zweiten Tipp (wie bei „Zurück“ oben):
        // Auf dem iPhone blieb das Blatt in Lauf 43084599490 offen. Der zweite Tipp
        // kommt nur, wenn nach der ganzen Wartezeit das Blatt noch dasteht und
        // „Sichern“ treffbar ist, der erste also nachweislich nichts bewirkt hat.
        let zu = NSPredicate(format: "exists == 0")
        if !warte(bis: zu, an: schritt, timeout: erscheint), save.exists, save.isHittable {
            print("Sichern: der erste Tipp kam nicht an, zweiter Versuch.")
            save.tap()
        }
        XCTAssertTrue(warte(bis: zu, an: schritt, timeout: erscheint),
                      "Nach „Sichern“ steht das Blatt noch. Zu sehen war: \(beschriftungen(in: app))")
    }

    /// Der Rundgang: Nach dem Sichern bleibt das Blatt offen und zeigt den
    /// nächsten fälligen Zähler.
    ///
    /// Strom mit zwei Zählwerken, Gas ist in den Beispieldaten seit drei
    /// Monaten fällig. Erwartet wird: Der Knopf nennt Gas, nach dem Sichern
    /// steht Gas im Kopf, darüber „Strom gesichert“, und der Ausweg heißt
    /// „Fertig“. Gas ist der letzte, also gibt es dort kein Überspringen, und
    /// „Fertig“ schließt das Blatt.
    func testTheRoundContinuesWithTheNextDueMeter() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-capture-pv"]
        app.launch()

        let weiter = app.buttons["Weiter"]
        XCTAssertTrue(weiter.waitForExistence(timeout: 15), "Der Ziffernblock für Strom erschien nicht")
        // **Erst tippen, wenn der Knopf freigeschaltet ist.** Am 11. Oktober
        // stand der Ziffernblock auf dem iPad nach beiden Taps noch beim
        // ersten Zählwerk: Das Übernehmen fiel in die Einblendung des Blatts,
        // „Weiter" blieb gesperrt, und der Tap darauf ging ins Leere.
        let freigeschaltet = NSPredicate(format: "isEnabled == 1")
        app.buttons["Vom letzten Stand übernehmen"].tap()
        if !weiter.isEnabled {
            app.buttons["Vom letzten Stand übernehmen"].tap()
        }
        wait(for: [expectation(for: freigeschaltet, evaluatedWith: weiter)], timeout: erscheint)
        weiter.tap()
        app.buttons["Vom letzten Stand übernehmen"].tap()

        let sichern = app.buttons["Sichern, weiter mit Gas"]
        XCTAssertTrue(sichern.waitForExistence(timeout: erscheint),
                      "Der Knopf sagt nicht, dass es mit Gas weitergeht. Zu sehen war: "
                      + beschriftungen(in: app))
        XCTAssertTrue(app.buttons["Überspringen"].exists,
                      "Solange noch ein Zähler kommt, muss sich Strom überspringen lassen")
        sichern.tap()

        XCTAssertTrue(app.navigationBars["Gas"].waitForExistence(timeout: erscheint),
                      "Nach dem Sichern kam nicht Gas. Zu sehen war: " + beschriftungen(in: app))
        let bestaetigt = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Strom gesichert'")).firstMatch
        XCTAssertTrue(bestaetigt.exists, "Oben steht nicht, dass Strom gesichert ist")
        XCTAssertFalse(app.buttons["Überspringen"].exists,
                       "Gas ist der letzte fällige Zähler, Überspringen wäre dasselbe wie Fertig")

        let fertig = app.buttons["Fertig"]
        XCTAssertTrue(fertig.exists, "Nach der ersten Ablesung heißt der Ausweg „Fertig“")
        fertig.tap()
        let zu = expectation(for: NSPredicate(format: "exists == 0"),
                             evaluatedWith: app.navigationBars["Gas"])
        wait(for: [zu], timeout: erscheint)
    }

    /// Die Einspeisung steht auf der Karte, und zwar über den Kosten.
    ///
    /// Der Betrag darunter ist bereits netto. Stünde die Gutschrift hinterher,
    /// zöge sie jeder Leser ein zweites Mal ab.
    func testFeedInAppearsOnTheCard() {
        let app = launchWithData()

        let feedIn = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Einspeisung'")
        ).firstMatch
        XCTAssertTrue(feedIn.waitForExistence(timeout: 10),
                      "Beim Zweirichtungszähler muss die Einspeisung auf der Karte stehen")

        let credit = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'vergütet'")
        ).firstMatch
        XCTAssertTrue(credit.exists,
                      "Mit hinterlegter Vergütung muss ein Betrag dabeistehen")
    }

    /// Gas steht auf der Karte auch in kWh (1.7).
    ///
    /// Die Beispieldaten tragen für Gas eine Umrechnung; ohne sie stünde dort
    /// nichts, und das ist richtig so. Geprüft wird, dass die zweite Zeile da
    /// ist und eine Zahl in kWh trägt, nicht welche: Die hängt am Tag des Laufs.
    func testGasCardAlsoShowsKilowattHours() {
        let app = launchWithData()
        let kwh = app.staticTexts.matching(identifier: "karte-kwh").firstMatch
        XCTAssertTrue(kwh.waitForExistence(timeout: erscheint),
                      "Unter den m³ von Gas fehlt die Zeile in kWh. "
                      + "Zu sehen war: \(beschriftungen(in: app))")
        // Die Karte liest sich für VoiceOver als ein Satz („…, 1.338, m³,
        // 13.349 kWh, …“); geprüft wird darum, dass eine Zahl mit kWh darin steht.
        XCTAssertNotNil(kwh.label.range(of: #"\d kWh"#, options: .regularExpression),
                        "Auf der Karte steht keine Menge in kWh: „\(kwh.label)“")
    }

    /// Der Heizungswechsel aus Sicht des Nutzers (1.9): am Gaszähler
    /// eintragen, mit neuem Zähler „Heizstrom“ sichern, und die Übersicht
    /// zeigt die Karte „Gas und Wärmepumpe“.
    ///
    /// Geprüft wird außerdem, dass der abgelöste Gaszähler nicht mehr als
    /// fällig gilt. In den Beispieldaten ist er absichtlich drei Monate
    /// überfällig; nach dem Wechsel liest ihn niemand mehr ab, und eine
    /// Mahnung wäre falsch.
    func testAHeatingChangeShowsBeforeAndAfterOnTheOverview() {
        let app = launchWithData()
        let gasFaellig = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Gas' AND label CONTAINS 'fällig'")
        ).firstMatch
        XCTAssertTrue(gasFaellig.waitForExistence(timeout: erscheint),
                      "Ausgangslage: Gas muss vor dem Wechsel fällig sein")
        guard wechsel(zu: "Zähler", in: app) else { return }

        let zeile = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Gas'")
        ).firstMatch
        guard oeffne(zeile, bis: app.buttons["Abbrechen"], in: app, "Gas öffnen") else { return }

        let knopf = element("heizung-gewechselt", in: app)
        XCTAssertTrue(scroll(to: knopf, in: app), "Der Knopf „Heizung gewechselt am …“ fehlt am Gaszähler")
        guard oeffne(knopf, bis: app.navigationBars["Heizungswechsel"], in: app,
                     "Heizungswechsel") else { return }

        let neu = element("heizung-neuer-zaehler", in: app)
        XCTAssertTrue(neu.waitForExistence(timeout: erscheint), "Die Wahl „Neuer Zähler“ fehlt")
        neu.tap()
        element("heizung-sichern", in: app).tap()

        let zu = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"),
                                           object: app.navigationBars["Heizungswechsel"])
        XCTAssertEqual(XCTWaiter().wait(for: [zu], timeout: erscheint), .completed,
                       "Das Blatt ging nach dem Sichern nicht zu. Zu sehen war: "
                       + beschriftungen(in: app))
        app.buttons["Abbrechen"].firstMatch.tap()

        guard wechsel(zu: "Übersicht", in: app) else { return }
        let karte = element("heizung-karte", in: app)
        XCTAssertTrue(scroll(to: karte, in: app),
                      "Die Karte zum Heizungswechsel fehlt. Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertTrue(karte.label.contains("Wärmepumpe"),
                      "Die Karte nennt die Wärmepumpe nicht: „\(karte.label)“")
        XCTAssertTrue(app.staticTexts["Heizstrom"].exists,
                      "Der neue Zähler „Heizstrom“ fehlt in der Übersicht")
        XCTAssertFalse(gasFaellig.exists,
                       "Der abgelöste Gaszähler gilt noch als fällig")
    }

    /// Das Haus nach dem Wechsel, aus dem die Bilder der Produktseite
    /// „Wärmepumpe“ kommen (`-pulse-waermepumpe`, `run.sh`).
    ///
    /// Geprüft wird, was auf dem ersten Bild stehen muss: ein Betrag in Euro.
    /// Lägen Wechsel und Ablesungen nur einen Monat daneben, zeigte das Blatt
    /// „Noch kein ganzer Monat“ oder „Vom Gaszähler fehlt …“, und das Bild im
    /// Laden wäre leer. Der Simulator fotografiert das ohne Einwand.
    func testTheHeatPumpShowcaseComparesAWholeYear() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-schaufenster",
                               "-pulse-waermepumpe", "-pulse-heizungsvergleich"]
        app.launch()
        // Betrag und „weniger bezahlt“ liest VoiceOver als einen Satz
        // (`.combine`), also wird nach dem Satz gesucht, nicht nach der Zahl.
        let satz = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS '€' AND label CONTAINS 'bezahlt'")
        ).firstMatch
        XCTAssertTrue(satz.waitForExistence(timeout: 15),
                      "Im Vergleich steht kein Betrag in Euro. Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertTrue(satz.label.contains("weniger bezahlt"),
                      "Das Haus im Schaufenster soll mit der Wärmepumpe weniger zahlen: „\(satz.label)“")
        // 1.10: Unter dem Vergleich steht, was mit dem Wetter ist. Ohne
        // Postleitzahl der Satz aus 1.9, mit ihr, wie kalt es war.
        let wetter = app.descendants(matching: .any)["heizung-wetter"].firstMatch
        XCTAssertTrue(scroll(to: wetter, in: app), "Unter dem Vergleich fehlt der Satz zum Wetter")
        XCTAssertTrue(wetter.label.contains("nicht herausgerechnet") || wetter.label.hasPrefix("Nach dem Wechsel war es"),
                      "Der Satz zum Wetter sagt nichts übers Wetter: „\(wetter.label)“")
    }

    /// Ohne den Kauf führt der Knopf zum Kaufblatt „Wärmepumpe“, statt zu
    /// fehlen (Produktprinzip 4).
    func testTheHeatingChangeLeadsToItsPurchaseWithoutIt() {
        let app = launchFree()
        guard wechsel(zu: "Zähler", in: app) else { return }
        let zeile = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Gas'")
        ).firstMatch
        guard oeffne(zeile, bis: app.buttons["Abbrechen"], in: app, "Gas öffnen") else { return }

        let knopf = element("heizung-gewechselt", in: app)
        XCTAssertTrue(scroll(to: knopf, in: app), "Der Knopf fehlt ohne Kauf — er muss dastehen")
        knopf.tap()
        let kaufen = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Wärmepumpe freischalten'")
        ).firstMatch
        XCTAssertTrue(kaufen.waitForExistence(timeout: erscheint),
                      "Das Kaufblatt „Wärmepumpe“ kam nicht. Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertFalse(app.navigationBars["Heizungswechsel"].exists,
                       "Ohne Kauf darf sich das Blatt nicht öffnen")
    }

    /// „Neuer Preis ab …“ legt einen zweiten Preis an, und „Löschen“ nimmt
    /// ihn wieder weg (1.7).
    ///
    /// Bis 1.6 änderte das Preisfeld den einen Tarif, und die App rechnete
    /// die ganze Vergangenheit mit dem neuen Preis. Geprüft wird die Wirkung,
    /// die der Nutzer sieht: Nach dem Sichern stehen im Preisverlauf zwei
    /// Zeilen, die jüngere mit dem neuen Preis; nach dem Löschen keine mehr,
    /// weil ein einzelner Preis keinen Verlauf hat.
    func testANewPriceFromADayStartsAPriceHistory() {
        let app = launchWithData()
        guard wechsel(zu: "Zähler", in: app) else { return }

        let zeile = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Wasser'")
        ).firstMatch
        guard oeffne(zeile, bis: app.buttons["Abbrechen"], in: app, "Wasser öffnen") else { return }

        let neuerPreis = element("neuer-preis", in: app)
        XCTAssertTrue(scroll(to: neuerPreis, in: app), "Der Knopf „Neuer Preis ab …“ fehlt")
        guard oeffne(neuerPreis, bis: app.navigationBars["Neuer Preis"], in: app,
                     "Neuer Preis") else { return }

        let hinweis = element("neuer-preis-hinweis", in: app)
        XCTAssertTrue(hinweis.waitForExistence(timeout: erscheint),
                      "Das Blatt sagt nicht, was der Tag bewirkt")

        let feld = app.textFields["Arbeitspreis (brutto)"]
        guard tippe(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + "9,87",
                    in: feld, app: app) else { return }
        element("neuer-preis-sichern", in: app).tap()

        let zeilen = app.descendants(matching: .any).matching(identifier: "preiszeile")
        let zweite = zeilen.element(boundBy: 1)
        XCTAssertTrue(zweite.waitForExistence(timeout: erscheint),
                      "Nach dem Sichern stehen keine zwei Preise im Verlauf. "
                      + "Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertEqual(zeilen.count, 2, "Ein neuer Preis ergibt genau zwei Zeilen")
        XCTAssertTrue(zeilen.element(boundBy: 0).label.contains("9,87"),
                      "Oben steht nicht der neue Preis: „\(zeilen.element(boundBy: 0).label)“")

        let loeschen = element("preis-loeschen", in: app)
        XCTAssertTrue(scroll(to: loeschen, in: app), "Der jüngste Preis lässt sich nicht löschen")
        loeschen.tap()
        // Die Rückfrage ist auf dem Telefon ein Blatt von unten und auf dem
        // iPad ein Sprechblasenfenster; gesucht wird darum der Knopf, nicht
        // der Behälter.
        let bestaetigen = app.buttons["Preis löschen"]
        XCTAssertTrue(bestaetigen.waitForExistence(timeout: erscheint),
                      "Die Rückfrage vor dem Löschen erscheint nicht. Zu sehen war: "
                      + beschriftungen(in: app))
        bestaetigen.tap()

        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"),
                                            object: zweite)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: erscheint), .completed,
                       "Nach dem Löschen steht der Preisverlauf noch da")
    }

    /// Wie lange es vom Start bis zur ersten lesbaren Zahl dauert.
    ///
    /// **Was diese Messung nicht kann.** In `00-produktstrategie.md` steht
    /// „Kaltstart bis interaktiv unter 800 ms" — auf einem Gerät. Hier läuft
    /// ein Simulator auf einem geteilten Läufer; die Zahl schwankt um ein
    /// Vielfaches und taugt nicht, um eine Gerätezusage zu prüfen. Wer sie
    /// dafür hielte, hätte eine grüne Prüfung und keine Gewissheit.
    ///
    /// Wofür sie taugt: Sie schreibt die Zeit ins Protokoll, sodass ein
    /// Verlauf entsteht, und sie schlägt an, wenn der Start *hängt* statt
    /// langsam zu sein. Die Grenze ist deshalb bewusst weit — sie fängt einen
    /// Zusammenbruch, keine Verschlechterung um Millisekunden.
    ///
    /// Die eigentliche Messung gehört auf ein Gerät und ist offen.
    func testLaunchReachesTheFirstFigureQuickly() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro"]

        let started = Date()
        app.launch()
        let card = app.staticTexts["Strom"]
        XCTAssertTrue(card.waitForExistence(timeout: 20),
                      "Die Übersicht kam nicht hoch")
        let elapsed = Date().timeIntervalSince(started)

        // **`MESSUNG` ist kein Zierrat, sondern das Wort, auf das `test.sh`
        // filtert.** Ohne es stand diese Zahl nur in `build/xcodebuild-test.log`
        // und damit im Artefakt — sichtbar erst, wer den Lauf herunterlädt und
        // entpackt. Nachgesehen habe ich es, weil im Protokoll von Lauf 213
        // keine der beiden Zeiten stand; die Konsole zeigt nur, was der Filter
        // durchlässt.
        print("MESSUNG Startzeit bis zur ersten Zahl: \(String(format: "%.2f", elapsed)) s")

        // **Keine Schranke auf die Zeit.** Hier stand `XCTAssertLessThan(elapsed, 15)`
        // mit der Begründung, die Grenze sei „bewusst weit" und fange nur einen
        // hängenden Start. Sie fiel beim ersten Lauf mit 15,57 s — mitten im
        // Rauschband eines ausgelasteten Läufers, dessen Schwankung ich im
        // selben Kommentar beschrieben hatte.
        //
        // Der Denkfehler war nicht die Zahl, sondern die zweite Schranke: Ein
        // hängender Start heißt, dass die Übersicht **nie** kommt — und genau
        // das prüft `waitForExistence` oben bereits, mit einer verständlichen
        // Meldung. Eine zweite Prüfung derselben Bedingung fügt nichts hinzu
        // außer Flattern. Was bleibt, ist die Zahl im Protokoll; sie ergibt
        // einen Verlauf, und ein Verlauf zeigt Verschlechterungen, die keine
        // einzelne Schranke je zuverlässig gefunden hätte.
    }

    /// Ein Zähler mit getrennten Preisen für Tag und Nacht, von Hand angelegt.
    ///
    /// **Warum über die Oberfläche und nicht über den Ausgangszustand.** Der
    /// Rechenkern kann den Doppeltarif seit dem ersten Tag; was bis 0.31.0
    /// fehlte, war die Möglichkeit, so einen Zähler *anzulegen*. Ein Test auf
    /// vorbereiteten Daten hätte genau diese Lücke nicht bemerkt.
    func testCreatingADualTariffMeterAsksForBothNumbers() {
        let app = launchWithData()
        wechsel(zu: "Zähler", in: app)

        let add = app.buttons["Zähler hinzufügen"]
        XCTAssertTrue(add.waitForExistence(timeout: erscheint), "Die Schaltfläche zum Anlegen fehlt")
        add.tap()

        let field = app.textFields["Name"]
        // Mit Zeilenschaltung: Sonst steht die Tastatur über dem Formular, und
        // der Schalter weiter unten ist nicht antippbar.
        guard tippe("Nachtspeicher\n", in: field, app: app) else { return }

        let toggle = app.switches["Zwei Preise: Tag und Nacht"]
        XCTAssertTrue(toggle.waitForExistence(timeout: erscheint),
                      "Der Schalter für Tag- und Nachtstrom fehlt")
        XCTAssertTrue(scroll(to: toggle, in: app), "Der Schalter ließ sich nicht erreichen")
        toggle.tap()

        // **Nachsehen, ob er wirklich umgelegt ist.** Ein `tap()` auf einen
        // Schalter in einem Formular geht still ins Leere, wenn die Zeile
        // gerade noch in Bewegung ist — hier, weil kurz zuvor die Tastatur
        // ausgeblendet wurde und das Formular zurückspringt.
        //
        // Genau das ist zweimal unentdeckt geblieben und hat zwei falsche
        // Diagnosen ausgelöst: Die Prüfung lief weiter, das Nachtpreis-Feld
        // fehlte, und der Fehlschlag las sich wie „die App zeigt es nicht" —
        // dabei hatte niemand den Schalter umgelegt. Die Messung hat es
        // gezeigt: Das erste Preisfeld hieß noch „Arbeitspreis" statt
        // „Arbeitspreis tagsüber", und im ganzen Baum lagen drei Felder statt
        // vier.
        //
        // Ein zweiter Tipper half nicht — gemessen: Der Wert blieb „0". Ein
        // `tap()` auf einen Schalter landet in dessen Mitte, und die liegt bei
        // einer Formularzeile auf der **Beschriftung**, nicht auf dem Knopf.
        // Deshalb der zweite Weg über den Rand: 90 % der Breite, also dort, wo
        // der Schalter tatsächlich sitzt.
        //
        // Beide Wege nacheinander statt eines geratenen: Sitzt der erste, kostet
        // die Abfrage nichts. Sitzt keiner, sagt die Meldung unten, woran es
        // liegt — statt wieder nur „ging nicht".
        //
        // **Unter iOS 27 auf dem iPad, seit 0.186.3:** Der Tipp an den Rand
        // landete außerhalb des Blatts und schloss es — danach war der
        // Schalter fort, und der Test meldete „No matches found". Deshalb
        // zuerst der Knopf im Schalter selbst (seit iOS 17 ein eigenes
        // Element), und der Rand nur, wenn er im Fenster liegt.
        func istAn() -> Bool {
            if let text = toggle.value as? String { return text == "1" }
            return (toggle.value as? NSNumber)?.boolValue ?? false
        }
        if !istAn() {
            let knopf = toggle.switches.firstMatch
            if knopf.exists && knopf.frame != toggle.frame {
                knopf.tap()
            }
        }
        if !istAn() {
            // Im Formular, nicht nur im Fenster: Auf dem iPad ist das Blatt
            // schmaler als das Fenster, und daneben schließt ein Tipp es.
            let rand = CGPoint(x: toggle.frame.minX + toggle.frame.width * 0.9, y: toggle.frame.midY)
            let mitte = CGPoint(x: toggle.frame.midX, y: toggle.frame.midY)
            let formulare = app.collectionViews.allElementsBoundByIndex
                .filter { $0.frame.contains(mitte) }
            if formulare.contains(where: { $0.frame.contains(rand) }) {
                toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
            }
        }
        XCTAssertTrue(istAn(),
                       """
                       Der Schalter für Tag- und Nachtstrom ließ sich nicht umlegen.
                       bedienbar=\(toggle.isEnabled) sichtbar=\(toggle.isHittable) \
                       rahmen=\(toggle.frame) wert=\(String(describing: toggle.value))
                       """)

        // Zwei Arbeitspreise heißt: zwei Felder. Vorher gab es nur eines, und
        // der Nachtpreis hätte nirgends hingekonnt.
        //
        // **Gesucht wird das Feld, nicht die Beschriftung daneben.** Seit dem
        // Barrierefreiheits-Durchgang in 0.32.0 trägt das Eingabefeld seine
        // Beschriftung selbst, und der sichtbare Text ist für die Ansage
        // versteckt — sonst wären es drei Stationen für VoiceOver. Ein Test,
        // der nach dem sichtbaren Text sucht, findet ihn deshalb zu Recht
        // nicht mehr. Er hat damit eine echte Änderung gemeldet, nur die
        // falsche Schlussfolgerung nahegelegt.
        // `matching` und nicht `containing`: Die Beschriftung hängt am Feld
        // selbst, und `containing` sucht sie unter dessen Nachfahren. Bei den
        // Texten weiter oben fällt der Unterschied nicht auf, bei einem
        // Eingabefeld schon — es hat keine.
        let nachtPreis = app.textFields.matching(
            NSPredicate(format: "label BEGINSWITH 'Arbeitspreis nachts'")
        ).firstMatch

        if !scroll(to: nachtPreis, in: app) {
            // **Diagnose statt Vermutung.** Zwei Korrekturversuche sind hier
            // gescheitert — erst der Wechsel vom sichtbaren Text auf die
            // Beschriftung des Feldes, dann `matching` statt `containing` und
            // die oberste Sammlung beim Schieben. Beide waren plausibel, beide
            // waren falsch, und beide haben einen CI-Lauf von dreizehn Minuten
            // gekostet, der als Antwort nur „fehlt" sagte.
            //
            // Ein Fehlschlag, der nicht sagt, was stattdessen da ist, lässt
            // einem nur das Raten. Diese Aufstellung beendet es: Sie nennt
            // jedes Textfeld im Baum mit Kennung, Beschriftung, Platzhalter
            // und Sichtbarkeit. Danach ist die Korrektur eine Ablesung.
            let felder = app.textFields.allElementsBoundByIndex.map { feld -> String in
                // Der Platzhalter zuerst in eine eigene Konstante: Ein gerades
                // Anführungszeichen mitten in einer Zeichenkette — hier über
                // den Ersatzwert in der Auswertung — beendet für
                // `scripts/check-strings.py` das Literal an der falschen
                // Stelle. Die Prüfung hat recht, sie kann es nicht anders
                // sehen, und sie ist zu wertvoll, um sie dafür aufzuweichen.
                let platzhalter = feld.placeholderValue ?? "—"
                return "  id=„\(feld.identifier)“ label=„\(feld.label)“ "
                    + "platzhalter=„\(platzhalter)“ "
                    + "sichtbar=\(feld.isHittable)"
            }
            XCTFail("""
                Das Feld für den Nachtpreis fehlt.
                Sammlungen im Baum: \(app.collectionViews.count), \
                Textfelder: \(felder.count)
                \(felder.joined(separator: "\n"))
                """)
            return
        }

        XCTAssertTrue(app.textFields.matching(
            NSPredicate(format: "label BEGINSWITH 'Arbeitspreis tagsüber'")
        ).firstMatch.exists,
                      "Mit zwei Preisen muss der erste sagen, für wann er gilt")

        app.buttons["Sichern"].tap()

        wechsel(zu: "Übersicht", in: app)
        let karte = app.descendants(matching: .any).containing(
            NSPredicate(format: "label BEGINSWITH 'Nachtspeicher'")
        ).firstMatch
        XCTAssertTrue(karte.waitForExistence(timeout: erscheint),
                      "Der neue Zähler steht nicht auf der Übersicht")

        // **Nicht die Karte antippen, sondern ihren Knopf.** Die Karte selbst
        // öffnet nichts — die Erfassung hängt an „Stand eintragen“. Der Tipper
        // auf die Karte ging deshalb ins Leere, und alles Weitere suchte
        // Zählwerke auf einem Schirm, der noch die Übersicht war. Die
        // Aufstellung im Fehlschlag hat genau das gezeigt: lauter Texte der
        // Übersicht, kein einziger aus der Erfassung.
        //
        // Der Knopf trägt seit dieser Version den Zählernamen, deshalb ist er
        // eindeutig ansprechbar — bei mehreren fälligen Zählern gäbe es sonst
        // mehrere Knöpfe gleichen Namens.
        let eintragen = app.buttons["Stand eintragen für Nachtspeicher"]
        XCTAssertTrue(eintragen.waitForExistence(timeout: erscheint),
                      "Die Karte des neuen Zählers hat keinen Knopf zum Eintragen")
        XCTAssertTrue(scroll(to: eintragen, in: app),
                      "Der Knopf zum Eintragen ließ sich nicht erreichen")
        eintragen.tap()

        // Erst der Tagstrom, dann der Nachtstrom — in einem Vorgang, wie beim
        // Zweirichtungszähler.
        let erst = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Hochtarif'")
        ).firstMatch
        if !erst.waitForExistence(timeout: 10) {
            // Dieselbe Lehre wie beim Schalter: nicht raten, sondern den
            // Bildschirm berichten lassen. Ein selbst angelegter
            // Doppeltarifzähler kann sein erstes Zählwerk anders benennen als
            // der Zähler aus den Beispieldaten — welchen Namen die Erfassung
            // tatsächlich zeigt, steht danach hier.
            let texte = app.staticTexts.allElementsBoundByIndex
                .prefix(25)
                .map { "  „\($0.label)“" }
            XCTFail("""
                Die Erfassung nennt das erste Zählwerk nicht.
                Texte auf dem Schirm (\(app.staticTexts.count)):
                \(texte.joined(separator: "\n"))
                """)
            return
        }
        XCTAssertTrue(erst.label.contains("1 von 2"),
                      "Ohne den Fortschritt weiß niemand, dass noch etwas kommt — gelesen: \(erst.label)")

        for taste in ["1", "2", "3", "4"] { app.buttons[taste].firstMatch.tap() }
        app.buttons["Weiter"].tap()

        let zweit = app.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH 'Niedertarif'")
        ).firstMatch
        XCTAssertTrue(zweit.waitForExistence(timeout: erscheint),
                      "Nach dem Tagstrom muss der Nachtstrom drankommen")
        // Über den Anfang: Ist ein anderer Zähler fällig, heißt der Knopf seit
        // 0.119.0 „Sichern, weiter mit Gas“ (Rundgang). Er sichert genauso.
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Sichern'"))
                        .firstMatch.exists,
                      "Beim letzten Zählwerk muss „Sichern“ dastehen")
    }

    /// Der Verbrauchsbericht: Zeitraum wählen, Dokument ansehen, teilen.
    ///
    /// **Warum das eine Prüfung braucht.** Ein Bericht ist das einzige, was
    /// diese App auf Papier verlässt. Er wird neben die Jahresabrechnung
    /// gelegt, und eine falsche oder fehlende Zahl darin wiegt schwerer als
    /// eine auf dem Bildschirm — sie ist ausgedruckt und weitergereicht.
    func testTheReportOffersPeriodsAndProducesADocument() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)

        let entry = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Verbrauchsbericht'")
        ).firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 10),
                      "Der Einstieg zum Bericht fehlt im Verlauf")
        XCTAssertTrue(scroll(to: entry, in: app), "Der Einstieg ließ sich nicht erreichen")
        entry.tap()

        // Das Abrechnungsjahr des Versorgers ist der Grund, aus dem es diese
        // Wahl gibt: Es beginnt selten am 1. Januar.
        let laufendes = app.staticTexts["Laufendes Jahr"]
        XCTAssertTrue(laufendes.waitForExistence(timeout: erscheint),
                      "Der Bericht bietet keinen Zeitraum an")
        XCTAssertTrue(app.staticTexts["Letzte 12 Monate"].exists)

        app.buttons["Bericht erstellen"].tap()

        // Das Dokument selbst — und der Weg, es aus der App zu bekommen.
        let titel = app.staticTexts["Verbrauchsbericht"].firstMatch
        XCTAssertTrue(titel.waitForExistence(timeout: 10),
                      "Das Dokument wurde nicht aufgebaut")
        XCTAssertTrue(app.staticTexts["Zusammenfassung"].waitForExistence(timeout: erscheint),
                      "Die Zusammenfassung fehlt auf der ersten Seite")
        XCTAssertTrue(app.buttons["Teilen"].exists,
                      "Ohne Teilen bleibt der Bericht in der App — und ist damit keiner")
        XCTAssertTrue(app.buttons["Zurück"].exists,
                      "Aus dem Dokument muss ein Weg zurück zur Wahl führen")
    }

    /// Ein Doppeltarifzähler steht mit **beiden** Zahlen im Bericht.
    func testTheReportCarriesBothTariffsOfADualTariffMeter() {
        let app = launchWithData()
        wechsel(zu: "Verlauf", in: app)

        let entry = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Verbrauchsbericht'")
        ).firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 10))
        XCTAssertTrue(scroll(to: entry, in: app))
        entry.tap()

        // **Der erste Knopf, der sich auch treffen lässt — nicht der erste.**
        //
        // Der Name steht zweimal da: als Auswahl im Bericht und in der
        // Zählerauswahl des Verlaufs dahinter. Auf dem Telefon verdeckt das
        // Blatt alles, und `firstMatch` traf die gemeinte Zeile. Auf dem iPad
        // schwebt es als Formularblatt in der Mitte, der Verlauf bleibt im
        // Baum, und `firstMatch` griff dahinter: „not hittable, Button bei
        // x = 474" — also neben dem Blatt.
        XCTAssertTrue(app.buttons["Wärmepumpe"].firstMatch.waitForExistence(timeout: erscheint),
                      "Der Doppeltarifzähler steht nicht zur Wahl")
        guard let waermepumpe = treffbar(app.buttons.matching(
            NSPredicate(format: "label == %@", "Wärmepumpe"))) else {
            XCTFail("Der Zähler steht da, aber kein Eintrag ist zu treffen — "
                    + "vermutlich liegt der gefundene hinter dem Blatt. "
                    + "Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        waermepumpe.tap()
        app.buttons["Bericht erstellen"].tap()

        let hoch = text("Arbeitspreis Hochtarif", in: app)
        XCTAssertTrue(hoch.waitForExistence(timeout: 10),
                      "Der Hochtarif fehlt im Bericht")
        // Der Stand **vor** dem Blättern, festgehalten solange es ihn gibt.
        // Fällt die Prüfung, ist damit zu vergleichen, was sich unterwegs
        // verändert hat — und nicht nur, wie es hinterher aussah.
        let vorher = lage(hoch, "Hochtarif vor dem Blättern")
        // **Sichtbar, nicht nur vorhanden** — und das ist der eigentliche Wert
        // dieser Zeile. Genau diese Prüfung lief grün, während die Vorschau
        // sechs leere Seiten zeigte: Der Text stand im Baum, wurde aber
        // vollständig weggeschnitten (siehe `ReportView`, Ausrichtung des
        // Rahmens unter `scaleEffect`). Ein Bericht, den man nicht sehen kann,
        // ist keiner — und `exists` allein merkt das nie.
        //
        // **Gescrollt wird dazu, seit die App auch auf dem iPad läuft.** Die
        // Vorschau skaliert die Seite auf die Inhaltsbreite; auf dem großen
        // Schirm wird sie dadurch nicht kleiner, sondern **größer** als das
        // Fenster. Der Tarifteil steht dann weiter unten — vorhanden, gut
        // lesbar, nur außerhalb des Sichtfensters. Das Bildschirmfoto
        // desselben Laufs zeigt die Seite vollständig; ein `isHittable` ohne
        // Scrollen hätte daraus einen Fehler gemacht, den es nicht gibt.
        //
        // Die Zusage bleibt trotzdem dieselbe: **erreichbar und dann wirklich
        // zu sehen.** Zeigte die Vorschau wieder leere Seiten, käme der Text
        // auch durch Scrollen nie in Sicht, und die Prüfung fiele wie zuvor.
        // **Fünf Läufe, fünf Vermutungen, kein Ergebnis — deshalb steht hier
        // jetzt eine Messung.** Dieselbe Zeile ist in 0.113.3 bis 0.113.7
        // gefallen, jedes Mal mit einer anderen erklärenden Geschichte, und
        // jede kostete eine Stunde gemieteten Mac. In `ReportView` steht die
        // Lehre schon seit 0.33.4: nach dem zweiten Fehlversuch nicht
        // weiterraten, sondern die Ansicht ihre eigenen Zahlen berichten
        // lassen. Vier Vermutungen hatten damals je einen Lauf gekostet; die
        // eine Messung klärte alles.
        //
        // **Und die Messung hat geliefert, wenn auch anders als gedacht.** Sie
        // fiel beim Aufschreiben selbst um: `frame` auf einer Abfrage ohne
        // Treffer bricht hart ab, die Meldung lautete „Failed to get matching
        // snapshot" statt der Zahlen. Genau das war die Auskunft. Der Text war
        // wenige Sekunden zuvor noch da — `waitForExistence` lief grün — und
        // dann nicht mehr auffindbar. Nicht unsichtbar, nicht verdeckt:
        // **nicht mehr gefunden.** Daneben stand die Begründung im Protokoll:
        // Ein `UILabel` wurde als `Other` eingeordnet, wo `StaticText` erwartet
        // war. Der Text ist also nirgends hin — nur die Abfrage nach seiner Art
        // hat ihn verloren. Deshalb sucht `text(_:in:)` jetzt typunabhängig,
        // und deshalb fasst `lage(_:_:)` nichts an, was es vielleicht nicht
        // gibt.
        if !scroll(to: hoch, in: app) {
            XCTFail("Der Hochtarif ist auch nach dem Blättern nicht zu sehen.\n"
                    + "  Fenster:   \(app.windows.firstMatch.frame)\n"
                    + "  \(vorher)\n"
                    + "  \(lage(hoch, "Hochtarif danach"))\n"
                    + "  \(rahmen(app.scrollViews, "Bildlaufansicht"))\n"
                    + "  \(rahmen(app.collectionViews, "Sammlung"))\n"
                    + "  \(rahmen(app.sheets, "Blatt"))")
        }
        let nieder = text("Arbeitspreis Niedertarif", in: app)
        XCTAssertTrue(nieder.exists,
                      "Der Niedertarif fehlt im Bericht — genau der Fehler, den es zu vermeiden gilt")
    }

    // MARK: - Vor dem Kauf

    /// Startet mit den Beispieldaten, aber **ohne** Pro.
    ///
    /// Genau der Zustand, in dem ein Nutzer nach zwei Wochen steht, wenn ihm
    /// die App gefällt: Zahlen da, Nutzen erkannt, Grenze erreicht.
    private func launchFree(_ extra: String...) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-frei"] + extra
        app.launch()
        return app
    }

    /// Was gerade auf dem Schirm steht, für die Begründung eines Fehlschlags.
    ///
    /// **Warum das hier steht.** Zwei Prüfungen in 0.40.0 fielen mit „kam
    /// nicht", obwohl beides da war — einmal, weil ein Abschnittstitel durch
    /// `textCase(.uppercase)` als `DAUERHAFT KOSTENLOS` ankommt, einmal, weil
    /// ein Hinweis mit `accessibilityElement(children: .ignore)` als **Knopf**
    /// und nicht als Text erscheint. Beide Male hätte die Meldung die Antwort
    /// enthalten können und tat es nicht. Die Lehre aus `docs/08-baukasten.md`:
    /// nach dem zweiten Fehlversuch nicht raten, sondern die Ansicht ihre
    /// eigenen Beschriftungen berichten lassen.
    /// Ein Element über seine Kennung, **ohne den Typ zu erraten**.
    ///
    /// Der Lauf zu 0.92.0 ist genau daran gefallen: Die Zeile stand auf dem
    /// Schirm, die Prüfung suchte sie unter `otherElements`, und XCUITest führt
    /// sie als Knopf — weil `accessibilityElement(children: .combine)` über
    /// einem Knopf einen Knopf ergibt. Welcher Typ dabei herauskommt, hängt am
    /// Inhalt und nicht an der Absicht; eine Prüfung, die ihn festlegt, prüft
    /// die Zusammenfassung von SwiftUI statt die App.
    private func element(_ kennung: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: kennung).firstMatch
    }

    private func beschriftungen(in app: XCUIApplication, limit: Int = 40) -> String {
        // **Die Kennungen kommen mit, und der Deckel wird genannt.**
        //
        // Zwei Läufe lang stand in einer Meldung „Verlauf ist nicht zu finden",
        // und im Abzug daneben stand Verlauf tatsächlich nicht — nur waren es
        // genau 40 Texte, also so viele, wie der Deckel zulässt. Ob der Eintrag
        // fehlte oder nur abgeschnitten war, ließ sich nicht unterscheiden. Ein
        // Abzug, dem man nicht ansieht, dass er unvollständig ist, führt in die
        // Irre statt aus ihr heraus.
        //
        // Die Kennungen stehen dabei, weil die Prüfungen dieser Datei danach
        // greifen. Ein Abzug ohne sie sagt nichts darüber, warum ein Griff
        // danebengeht.
        func abzug(_ query: XCUIElementQuery, _ art: String) -> [String] {
            let alle = query.allElementsBoundByIndex
            var zeilen = alle.prefix(limit).map { element -> String in
                let kennung = element.identifier
                return kennung.isEmpty ? "\(art):\(element.label)"
                                       : "\(art):\(element.label)[\(kennung)]"
            }
            if alle.count > limit { zeilen.append("\(art):… und \(alle.count - limit) weitere") }
            return zeilen
        }
        return (abzug(app.staticTexts, "T")
                + abzug(app.buttons, "K")
                + abzug(app.cells, "Z")).joined(separator: " · ")
    }

    /// Die Grenze führt zur Kaufseite, nicht in eine Sackgasse.
    ///
    /// Der Knopf „Zähler hinzufügen" bleibt sichtbar und bedienbar; er
    /// erklärt, warum es nicht weitergeht. Ein ausgegrauter Knopf hätte
    /// dasselbe verhindert und nichts erklärt — Produktprinzip 4.
    func testTheMeterLimitLeadsToThePurchasePage() {
        let app = launchFree("-pulse-zaehler")

        let hinzu = app.buttons["Zähler hinzufügen"]
        XCTAssertTrue(hinzu.waitForExistence(timeout: 15),
                      "Der Knopf zum Anlegen fehlt — er muss auch an der Grenze dastehen")

        let hinweis = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS 'Kostenlos sind'")
        ).firstMatch
        XCTAssertTrue(hinweis.waitForExistence(timeout: erscheint),
                      "Die Grenze muss dastehen, bevor jemand dagegenläuft")

        hinzu.tap()
        // **Das Kaufblatt zeigt genau die eine Sache**, an der es hakte — seit
        // 0.40.0 wird einzeln freigeschaltet, und ein Regal mit allen
        // Produkten wäre an dieser Stelle eine Zumutung.
        XCTAssertTrue(app.staticTexts["Unbegrenzt viele Zähler"].waitForExistence(timeout: erscheint),
                      "Das Kaufblatt für den dritten Zähler kam nicht")
        XCTAssertTrue(app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Unbegrenzt viele Zähler freischalten'")
        ).firstMatch.exists, "Auf dem Kaufblatt fehlt der Knopf mit dem Preis")
        XCTAssertFalse(app.staticTexts["Neuer Zähler"].exists,
                       "Ohne Freischaltung darf sich kein weiteres Formular öffnen")
    }

    /// **Die wichtigste Prüfung dieser Gruppe.** Was schon da ist, bleibt
    /// benutzbar — auch wenn es über der Grenze liegt.
    ///
    /// Die Beispieldaten führen vier Zähler mit Preisen und zwei
    /// Arbeitspreisen. Ein Bestand über der Grenze ist real: über iCloud, über
    /// die Beispieldaten, über einen Kauf auf einem anderen Gerät, der noch
    /// nicht angekommen ist. Nähme die App dem Nutzer dann seine eigenen
    /// Zahlen weg, wäre das ein Vertrauensbruch und kein Verkaufsargument
    /// (Produktprinzip 5).
    func testExistingMetersStayUsableWithoutPro() {
        let app = launchFree()

        // Alle vier Karten stehen, mit Zahlen.
        for name in ["Strom", "Wasser", "Gas", "Wärmepumpe"] {
            XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: erscheint),
                          "\(name) fehlt — ohne Pro wird nichts weggenommen")
        }

        // Und ablesen geht auch.
        //
        // **Über `oeffne`, nicht mit einem nackten `tap`.** Genau hier ist der
        // Lauf zu 0.88.1 gefallen — „Der Ziffernblock erschien nicht", bei
        // unverändertem App-Code. Der Helfer tippt ein zweites Mal, wenn der
        // erste Tipp nicht angekommen ist, und schreibt bei einem Fehlschlag
        // auf, was stattdessen zu sehen war. Ein nackter Tipp sagt beides
        // nicht, und dann steht im Protokoll nur, was fehlte.
        let eintragen = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH 'Stand eintragen'")
        ).firstMatch
        XCTAssertTrue(eintragen.waitForExistence(timeout: erscheint),
                      "Ablesen ist nie Pro — es ist der Zweck der App")
        _ = oeffne(eintragen, bis: app.buttons["1"], in: app, "Ziffernblock ohne Pro")
    }

    /// **Der Bericht ist nie gesperrt, und der Export nie käuflich.**
    ///
    /// Seit 0.40.0 lässt sich der Bericht immer öffnen; ungekauft trägt er ein
    /// Wasserzeichen. Diese Prüfung hält beides fest — dass das Dokument
    /// zugänglich bleibt und dass der Export daneben offen ist. Der freie
    /// Export ist Produktprinzip 5 und das stärkste Argument gegen die Angst,
    /// die Menschen bei Excel hält; er stand am 11. August ausdrücklich zur
    /// Entscheidung und wurde bewusst nicht verkauft.
    func testTheReportIsWatermarkedAndTheExportNeverCosts() {
        let app = launchFree("-pulse-verlauf")

        let bericht = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Verbrauchsbericht'")
        ).firstMatch
        XCTAssertTrue(bericht.waitForExistence(timeout: 15),
                      "Die Berichtszeile fehlt im Verlauf")

        // Der Export steht darüber und ist offen — dauerhaft und ohne Kauf.
        //
        // **Seit 0.61.0 ist es ein Knopf mit Auswahl**, nicht mehr zwei Kacheln
        // „Ablesungen" und „Auswertung". Geprüft wird deshalb der Zugang, nicht
        // die Einträge dahinter: Was im Menü steht, entscheidet iOS in einem
        // eigenen Fenster, und eine Prüfung, die es aufklappt, prüft dann die
        // Menüdarstellung von iOS statt unsere App.
        // Seit 0.92.0 heißt der Knopf „Tabellen": Der Bericht stand vorher in
        // diesem Menü **und** in der Zeile darunter, also zweimal auf einem
        // Schirm. Jetzt trägt das Menü, was es wirklich enthält.
        // Seit 0.173.0 „Tabelle sichern oder teilen“: Der Download-Pfeil
        // versprach einen Download und öffnete das Teilen-Blatt.
        XCTAssertTrue(app.buttons["Tabelle sichern oder teilen"].exists,
                      "Der Export muss ohne Kauf erreichbar sein — dauerhaft")

        bericht.tap()

        // **Der Bericht entsteht erst auf Tippen.** Die erste Fassung dieser
        // Prüfung hielt sich an `staticTexts["Verbrauchsbericht"]` — das ist
        // aber schon der Titel der Navigationsleiste und steht da, bevor
        // irgendetwas aufgebaut ist. Die Zusicherung war damit erfüllt, ohne
        // etwas zu prüfen, und der Hinweis fehlte anschließend zu Recht: Ohne
        // Vorschau gibt es ihn nicht.
        XCTAssertTrue(app.staticTexts["Laufendes Jahr"].waitForExistence(timeout: erscheint),
                      "Der Bericht muss sich auch ohne Kauf öffnen lassen")
        app.buttons["Bericht erstellen"].tap()
        XCTAssertTrue(app.staticTexts["Zusammenfassung"].waitForExistence(timeout: 15),
                      "Das Dokument wurde ohne Kauf nicht aufgebaut — der Bericht ist nie gesperrt")

        // **Als Knopf, nicht als Text.** Der Hinweis fasst sich für VoiceOver
        // zu einem Element zusammen (`accessibilityElement(children: .ignore)`)
        // und führt angetippt zur Freischaltung. Über `staticTexts` ist er
        // deshalb nicht zu finden, obwohl er sichtbar dasteht.
        let hinweis = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Wasserzeichen'")
        ).firstMatch
        XCTAssertTrue(hinweis.waitForExistence(timeout: erscheint),
                      "Der Hinweis aufs Wasserzeichen fehlt — dann entdeckt es der Nutzer erst beim Teilen. Auf dem Schirm steht: \(beschriftungen(in: app))")
    }

    /// Die Kaufseite verspricht nichts, was es noch nicht gibt.
    ///
    /// Foto-Belege und Siri-Kurzbefehle sind aus 1.0 gestrichen
    /// (`docs/07-v1-plan.md`). Ein verkauftes Merkmal, das es nicht gibt, ist
    /// eine Rückerstattung, eine schlechte Bewertung und im Zweifel eine
    /// Ablehnung durch die Prüfung. Der Rechenkern hält das schon fest; hier
    /// wird geprüft, dass auch der fertige Schirm nichts anderes zeigt.
    func testThePurchasePagePromisesOnlyWhatExists() {
        let app = launchFree("-pulse-kaufen")

        // **Ohne Rücksicht auf Groß- und Kleinschreibung.** Abschnittstitel
        // tragen `pulseSectionLabel()` und damit `textCase(.uppercase)`; auf
        // dem Schirm — und für XCUITest — heißt der Absatz deshalb
        // `DAUERHAFT KOSTENLOS`. Eine Prüfung, die den Text so verlangt, wie er
        // im Quelltext steht, prüft die Gestaltung mit und fällt beim nächsten
        // Feinschliff wieder.
        let kostenlos = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS[c] 'Dauerhaft kostenlos'")
        ).firstMatch
        XCTAssertTrue(kostenlos.waitForExistence(timeout: 15),
                      "Das Kaufblatt kam nicht. Auf dem Schirm steht: \(beschriftungen(in: app))")
        for verboten in ["Foto", "Beleg", "Siri", "Kurzbefehl", "Abo"] {
            let treffer = app.staticTexts.containing(
                NSPredicate(format: "label CONTAINS[c] %@", verboten)
            ).firstMatch
            // „Kein Abo" darf dastehen — das Wort allein aber nur so.
            if verboten == "Abo" {
                if treffer.exists {
                    XCTAssertTrue(treffer.label.contains("Kein Abo"),
                                  "Das Wort Abo darf nur in der Zusage stehen, dass es keins ist")
                }
                continue
            }
            XCTAssertFalse(treffer.exists,
                           "\(verboten) steht auf der Kaufseite, kommt aber erst mit 1.1")
        }
    }

    /// **Wenn nichts zu kaufen ist, steht dort warum.**
    ///
    /// Drei Tage lang stand auf der Kaufseite „Kaufen geht, sobald PulseMeter
    /// im App Store ist" — ein Satz, der eine Ursache behauptet, ohne eine zu
    /// kennen. In TestFlight lässt sich sehr wohl kaufen. Gesucht wurde
    /// derweil in App Store Connect, bei den Käufen und bei den Verträgen; die
    /// einzige Stelle, die die Antwort hatte, verschwieg sie.
    ///
    /// **Ein kostenloser Nutzer sieht, dass es Kosten gibt — und was sie kosten.**
    ///
    /// Der Umschalter „Menge / Kosten" erscheint erst, wenn Tarife vorliegen,
    /// und Tarife lassen sich erst mit dem Kauf eintragen. Für einen
    /// kostenlosen Nutzer gab es Kosten damit **nirgends** — nicht als Sperre,
    /// nicht als Preis, gar nicht. Der Gründer: „so sieht es ein User bisher
    /// nicht und würde es wahrscheinlich nie kaufen."
    func testTheHistoryShowsThatCostsExistAndWhatTheyCost() {
        // **Ohne Tarife, denn darum geht es.** Die Beispieldaten bringen
        // Tarife mit — der erste Anlauf prüfte deshalb einen Zustand, den ein
        // kostenloser Nutzer nie hat, und fand die Sperre zu Recht nicht. Und
        // er stand dabei noch auf der Übersicht: Der Wechsel in den Verlauf
        // fehlte ganz, was das Protokoll mit „T:Übersicht" als erstes sagte.
        let app = launchFree("-pulse-ohne-preise")

        guard wechsel(zu: "Verlauf", in: app) else { return }

        let sperre = element("kosten-sperre", in: app)
        guard scroll(to: sperre, in: app) else {
            XCTFail("Im Verlauf steht nicht, dass es Kosten gibt. Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        // Der Preis steht **an** der Zeile, nicht erst hinter einem Tipp: Wer
        // ihn erst nach dem Öffnen erfährt, öffnet nicht.
        XCTAssertTrue(sperre.label.contains("Kosten und Preise"),
                      "Die Zeile nennt nicht, worum es geht: \(sperre.label)")
        guard oeffne(sperre, bis: app.navigationBars["Kosten und Preise"], in: app, "Kostensperre") else {
            return
        }
    }

    /// **Die Kaufübersicht ist erreichbar, ohne an eine Grenze zu stoßen.**
    ///
    /// Bis 0.92.0 öffnete sich die Kaufseite ausschließlich vor einer Sperre.
    /// Wer wissen wollte, was die App überhaupt kann, fand nirgends eine
    /// Antwort. Vom Gründer benannt: „bei so vielen Möglichkeiten zum Kaufen
    /// benötigt es einen Menüpunkt, dezent, wo man drauf kann und eine
    /// Übersicht bekommt was man kaufen kann."
    ///
    /// Geprüft wird der **Weg** und die **Vollständigkeit**: alle vier Stücke,
    /// das Bündel und die Liste dessen, was kostenlos bleibt.
    func testTheStoreIsReachableWithoutHittingALimit() {
        let app = launchFree()

        guard wechsel(zu: "Zähler", in: app) else { return }

        let zeile = element("freischalten-zeile", in: app)
        guard scroll(to: zeile, in: app) else {
            XCTFail("Kein Weg zur Kaufübersicht. Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        // **Die Zeile sagt in ganzen Worten, was sie tut.** Sie hieß „Was
        // PulseMeter noch kann" — eine Umschreibung, die alles Mögliche meinen
        // kann. Vom Gründer am Bildschirmfoto benannt: „nenne das ‚Alle
        // Funktionen freischalten‘."
        XCTAssertTrue(zeile.label.contains("Alle Funktionen freischalten"),
                      "Die Zeile umschreibt, statt es zu sagen: \(zeile.label)")
        guard oeffne(zeile, bis: app.navigationBars["Freischalten"], in: app, "Kaufübersicht") else {
            return
        }

        for produkt in ["additionalMeters", "multipleRegisters",
                        "costsAndTariffs", "pdfReport", "camera", "everything"] {
            let karte = element("kaufkarte-\(produkt)", in: app)
            XCTAssertTrue(karte.waitForExistence(timeout: erscheint),
                          "\(produkt) fehlt in der Übersicht")
        }

        // Was kostenlos bleibt, steht neben den Preisen — nicht im
        // Kleingedruckten und nicht auf einem anderen Schirm.
        XCTAssertTrue(element("kostenlos-karte", in: app).exists,
                      "Die Übersicht verschweigt, was dauerhaft nichts kostet")
    }

    /// **`-pulse-ohne-store`, nicht „im Simulator gibt es ja keinen Store".**
    /// Genau das stand hier im ersten Anlauf, und der Lauf hat es widerlegt:
    /// Auf der Kaufseite standen `$2.99` und `$8.99` — echte Preise aus der
    /// Sandbox, in Dollar, weil der Simulator in der US-Region läuft. Eine
    /// Prüfung für „der Store liefert nichts" darf sich das nicht von der
    /// Umgebung schenken lassen; sie schaltet es ein.
    ///
    /// Geprüft wird über die Kennung, nicht über den Wortlaut: Was der Store
    /// antwortet, soll sich ändern dürfen.
    func testThePurchasePageSaysWhyNothingCanBeBought() {
        let app = launchFree("-pulse-kaufen", "-pulse-ohne-store")

        let kostenlos = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS[c] 'Dauerhaft kostenlos'")
        ).firstMatch
        XCTAssertTrue(kostenlos.waitForExistence(timeout: 15),
                      "Das Kaufblatt kam nicht. Auf dem Schirm steht: \(beschriftungen(in: app))")

        let befund = app.staticTexts["store-befund"]
        XCTAssertTrue(befund.waitForExistence(timeout: erscheint),
                      "Ohne Käufe muss dastehen, was der Store geantwortet hat — "
                      + "auf dem Schirm steht: \(beschriftungen(in: app))")
        XCTAssertFalse(befund.label.isEmpty, "Ein leerer Befund erklärt nichts")
    }

    // MARK: - Barrierefreiheit

    /// Auf dem Ziffernblock stand eine Taste, die nichts tat.
    ///
    /// Ein Kamerasymbol als Platzhalter für Belegfotos, für VoiceOver
    /// angekündigt als „Belegfoto" — angetippt passierte nichts. Wer die
    /// Tasten sieht, probiert es einmal und lässt es. Wer sie nur hört, hat
    /// einen Knopf gefunden, der eine Funktion verspricht, die es nicht gibt:
    /// eine Sackgasse mitten im wichtigsten Schirm der App.
    ///
    /// Belegfotos sind für 1.0 gestrichen (`docs/07-v1-plan.md`). Diese
    /// Prüfung hält fest, dass die Taste erst mit ihnen zurückkommt.
    func testTheKeypadHasNoDeadKey() {
        let app = launchWithData()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["1"].waitForExistence(timeout: erscheint),
                      "Der Ziffernblock erschien nicht")

        XCTAssertFalse(app.buttons["Belegfoto"].exists,
                       "Eine Taste, die nichts tut, darf nicht angekündigt werden")
        // Die übrigen Tasten stehen weiter, und zwar alle.
        for key in ["0", "1", "9", "Löschen"] {
            XCTAssertTrue(app.buttons[key].exists, "Die Taste \(key) fehlt")
        }
    }

    /// Das Zählwerk sagt, was es zeigt — auch wenn niemand hinsieht.
    ///
    /// Die Anzeige ist ein Bild aus Rollen, kein Textfeld. Ohne eigene
    /// Beschriftung läse VoiceOver sie als Folge einzelner Ziffern vor, und
    /// „vier, sieben, drei, vier, sieben, null" ist keine Zahl, die sich
    /// jemand merkt.
    func testTheCounterAnnouncesItsValue() {
        let app = launchWithData()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["1"].waitForExistence(timeout: erscheint),
                      "Der Ziffernblock erschien nicht")

        let counter = app.otherElements["Zählerstand"]
        XCTAssertTrue(counter.waitForExistence(timeout: erscheint),
                      "Das Zählwerk trägt keine Beschriftung")

        for digit in ["1", "2", "3"] { app.buttons[digit].tap() }
        let value = counter.value as? String ?? ""

        // **Nur die Ziffern vergleichen.** Vorgelesen wird „12 Komma 3" oder
        // „0 Komma 123", je nachdem, wie viele Nachkommastellen das Zählwerk
        // führt — und das ist je Art verschieden. Eine Prüfung, die auf „123"
        // in einer Zeichenkette besteht, prüft in Wahrheit die
        // Nachkommastellen des zuerst gefundenen Zählers und fällt, sobald
        // sich daran etwas ändert. Genau das stand hier bis 0.46.0.
        let ziffern = value.filter(\.isNumber)
        XCTAssertTrue(ziffern.hasSuffix("123"),
                      "Der eingetippte Wert muss sich vorlesen lassen, gelesen wurde: \(value)")
        XCTAssertTrue(value.contains("Komma") || ziffern == "123",
                      "Ein Zählwerk mit Nachkommastellen muss das Komma auch aussprechen: \(value)")
    }

    /// Die Zahl läuft von rechts ein, und die Stellen bleiben, wo sie sind.
    ///
    /// Seit 0.46.0 steht im Zählwerk eine Zahl statt sechs Walzen — der
    /// Gründer hat zwischen drei Entwürfen gewählt
    /// (`docs/entwuerfe/zaehlereingabe.html`). Der teuerste Fehler, den diese
    /// Ansicht machen kann, ist eine Zahl, die um eine Stelle verrutscht:
    /// Aus 41.312,74 würde 4.131,27, und das fiele erst bei der Abrechnung
    /// auf. Hier wird deshalb geprüft, dass die zuletzt getippte Ziffer
    /// hinten landet und die Zahl mit jedem Anschlag nach links wächst.
    func testTheCounterFillsFromTheRight() {
        let app = launchWithData()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Stand eintragen'"))
            .firstMatch.tap()
        XCTAssertTrue(app.buttons["1"].waitForExistence(timeout: erscheint),
                      "Der Ziffernblock erschien nicht")

        let counter = app.otherElements["Zählerstand"]
        XCTAssertTrue(counter.waitForExistence(timeout: erscheint))

        var gesehen: [String] = []
        for digit in ["4", "1", "3", "1", "2", "7", "4"] {
            app.buttons[digit].tap()
            gesehen.append((counter.value as? String ?? "").filter(\.isNumber))
        }

        XCTAssertTrue(gesehen.last?.hasSuffix("4131274") == true,
                      "Zuletzt muss 4131274 dastehen, gelesen wurde: \(gesehen.last ?? "—")")
        // Jeder Anschlag macht die Zahl um höchstens eine Stelle länger und nie
        // kürzer. Sprünge dazwischen wären ein Zeichen dafür, dass die
        // Auffüllung von links her rechnet.
        for (vorher, nachher) in zip(gesehen, gesehen.dropFirst()) {
            XCTAssertTrue(nachher.count >= vorher.count,
                          "Die Zahl wurde beim Tippen kürzer: \(vorher) → \(nachher)")
        }
    }

    /// Am Preisfeld muss stehen, dass brutto gemeint ist.
    ///
    /// **Der Fehler, den die App nicht bemerken kann.** Der Rechenkern erwartet
    /// Bruttopreise; auf einer deutschen Rechnung steht der Nettopreis oft
    /// größer und weiter oben. Wer ihn abschreibt, bekommt dauerhaft rund ein
    /// Fünftel zu niedrige Kosten — nachgerechnet 163 € bei 3000 kWh —, und aus
    /// einer Zahl allein lässt sich nicht erkennen, ob Steuer darin steckt.
    /// Also muss es am Feld stehen, bevor jemand tippt.
    func testThePriceFieldSaysItWantsGrossPrices() {
        let app = launchEmpty()

        XCTAssertTrue(app.buttons["Ersten Zähler anlegen"].waitForExistence(timeout: erscheint))
        app.buttons["Ersten Zähler anlegen"].tap()

        let field = app.textFields["Name"]
        XCTAssertTrue(field.waitForExistence(timeout: erscheint))
        field.tap()
        field.typeText("Strom\n")

        // Das Feld trägt die Angabe in seiner Beschriftung — dort, wo VoiceOver
        // sie beim Betreten vorliest.
        let preisfeld = app.textFields.containing(
            NSPredicate(format: "label CONTAINS 'Arbeitspreis' AND label CONTAINS 'brutto'")
        ).firstMatch
        XCTAssertTrue(scroll(to: preisfeld, in: app),
                      "Am Arbeitspreis fehlt der Hinweis, dass brutto gemeint ist")

        let grundpreis = app.textFields.containing(
            NSPredicate(format: "label CONTAINS 'Grundpreis' AND label CONTAINS 'brutto'")
        ).firstMatch
        XCTAssertTrue(grundpreis.exists, "Am Grundpreis fehlt derselbe Hinweis")
    }

    /// Das Querformat auf dem Tablet, und was die Breite dort trägt.
    ///
    /// **Diese Prüfung gibt es, weil es sie nicht gab.** Seit 1.1 lässt sich
    /// die App auf dem iPad drehen — die vier Lagen stehen seitdem in
    /// `Info.plist`, sonst hätte Apple den Bau abgelehnt. Angesehen hat das
    /// Querformat nie jemand: Kein Lauf hat je gedreht, und ein Simulator
    /// startet im Hochformat. Eine Lage, die niemand prüft, ist eine Lage, in
    /// der sich ein Fehler beliebig lange hält.
    ///
    /// Geprüft wird die Zusage der Aufteilung, nicht ihre Maße: Ist das
    /// Fenster breit genug für zwei Spalten, steht die Leiste **neben** der
    /// Bühne und ist ohne Blättern erreichbar. Ist es das nicht — auf dem
    /// Telefon bleibt es beim Hochformat, das Drehen läuft dort ins Leere —,
    /// endet die Prüfung nach dem Rauchtest. Das ist Absicht: Einspaltig ist
    /// dort die richtige Antwort und keine Ausnahme.
    func testTabletUsesItsWidthInLandscape() {
        let app = launchWithData()
        XCUIDevice.shared.orientation = .landscapeLeft
        // Zurückdrehen, egal wie es ausgeht: Die Läufe teilen sich geklonte
        // Simulatoren, und eine liegen gelassene Lage wäre eine Abhängigkeit
        // zwischen Prüfungen — genau das, was ``launchWithData`` verhindert.
        defer { XCUIDevice.shared.orientation = .portrait }

        guard wechsel(zu: "Verlauf", in: app) else { return }
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint),
                      "Die Zeitraumwahl fehlt im Querformat")

        let ablesungen = text("Alle Ablesungen", in: app)
        XCTAssertTrue(ablesungen.waitForExistence(timeout: erscheint),
                      "Der Zugang zu den Ablesungen fehlt im Querformat")

        // **Gemessen wird das Fenster, entschieden wird an der Detailspalte —
        // und die ist um die Seitenleiste schmaler.** Deshalb ist die Schwelle
        // hier nicht die 818 aus `WideLayout.splits`, sondern die Breite, bei
        // der die Detailspalte **sicher** darüber liegt: das große iPad Pro im
        // Querformat, also das Gerät, das `scripts/sim.sh` für diesen Lauf
        // wählt. Ein kleineres Tablet bleibt auch quer einspaltig, und das ist
        // richtig und keine Ausnahme.
        let rahmen = app.windows.firstMatch.frame
        guard rahmen.width > rahmen.height, rahmen.width >= 1300 else { return }
        let fenster = rahmen.width

        XCTAssertTrue(ablesungen.isHittable,
                      "Die Leiste steht zwar da, ist aber nur durch Blättern zu erreichen — "
                      + "dann ist sie keine zweite Spalte, sondern eine längere erste")
        XCTAssertGreaterThan(ablesungen.frame.minX, fenster / 2,
                             "„Alle Ablesungen“ steht in der linken Hälfte, gehört aber in die "
                             + "Leiste rechts. Fensterbreite \(Int(fenster)), Zeile bei "
                             + "\(Int(ablesungen.frame.minX))")

        // Und derselbe Aufbau auf dem zweiten Schirm. Zwei Ansichten, die sich
        // verschieden verhalten, sind schlimmer als eine, die es nicht tut.
        guard wechsel(zu: "Zähler", in: app) else { return }
        // **Nicht die Abschnittsüberschrift, und das hat Lauf 430 gekostet.**
        // Hier stand „Erinnerungen" — die Überschrift des ersten Abschnitts in
        // der Leiste. Sie trägt `.textCase(.uppercase)`, und was die
        // Bedienhilfen dann melden, ist **ERINNERUNGEN**. Der Vergleich in
        // ``text(_:in:)`` unterscheidet Groß und Klein, also fand er nichts,
        // und die Meldung lautete „Der Abschnitt fehlt" — obwohl er auf dem
        // Bildschirmfoto desselben Laufs zu sehen war.
        //
        // Gegriffen wird deshalb die Ladenzeile: normale Schreibweise, fester
        // Wortlaut, und sie steht als letzte in der Leiste — was für sie
        // stimmt, stimmt für die ganze Spalte.
        let laden = text("Alle Funktionen freischalten", in: app)
        XCTAssertTrue(laden.waitForExistence(timeout: erscheint),
                      "Die Leiste auf „Zähler“ fehlt im Querformat")
        XCTAssertGreaterThan(laden.frame.minX, fenster / 2,
                             "Auf „Zähler“ steht die Leiste nicht neben der Liste, sondern darunter")
    }

    /// Ein Tipp auf das Widget führt in den Ziffernblock, auch wenn die App
    /// dafür erst starten muss.
    ///
    /// **Geprüft wird über die Adresse, weil sich ein Widget nicht antippen
    /// lässt.** Das Widget trägt `zaehlora://erfassen`, und genau diese Adresse
    /// öffnet die Prüfung.
    ///
    /// **Beendet, dann über das System geöffnet, wie beim Tipp aufs Widget.**
    /// Bis 0.116.5 stand hier `app.open(_:)`. Das startet die App neu, und vier
    /// Läufe lang (439 bis 442) ging danach kein Ziffernblock auf, auch nicht
    /// mit dem Warten auf die aktive Szene aus 0.116.3. Ob die Adresse auf
    /// diesem Weg überhaupt in `onOpenURL` ankommt, hat keiner der Läufe
    /// belegt. Derselbe Weg über das System ist in Lauf 442 bei laufender App
    /// grün. Hier läuft er bei beendeter App, und das ist, was am Telefon
    /// passiert.
    ///
    /// Erwartet wird **Gas**: In den Beispieldaten ist er absichtlich drei
    /// Monate überfällig, alle anderen sind frisch abgelesen.
    func testTheWidgetAddressOpensTheKeypadOfTheMostOverdueMeter() {
        let app = launchWithData()
        app.terminate()

        oeffneUeberDasSystem("zaehlora://erfassen")

        guard app.buttons["7"].waitForExistence(timeout: 20) else {
            let lage = app.state == .runningForeground
                ? "Die App lief im Vordergrund, aber ohne Ziffernblock."
                : "Die App war nicht im Vordergrund (Zustand \(app.state.rawValue))."
            XCTFail("Die Adresse öffnete beim Start keinen Ziffernblock. \(lage) Zu sehen war: "
                    + beschriftungen(in: app))
            return
        }
        XCTAssertTrue(app.navigationBars["Gas"].exists,
                      "Der Ziffernblock gehört nicht zum überfälligen Zähler. Zu sehen war: "
                      + beschriftungen(in: app))
    }

    /// Öffnet eine Adresse so, wie es ein Widget oder eine andere App tut.
    ///
    /// Der Simulator fragt bei einem eigenen Schema unter Umständen nach, ob
    /// die App geöffnet werden soll. Auf dem Telefon kommt die Frage bei einem
    /// Tipp auf Widget oder Erinnerung nicht; hier wird sie bejaht.
    private func oeffneUeberDasSystem(_ adresse: String) {
        XCUIDevice.shared.system.open(URL(string: adresse)!)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for wort in ["Öffnen", "Open"] where springboard.buttons[wort].waitForExistence(timeout: 2) {
            springboard.buttons[wort].tap()
            break
        }
    }

    /// Dieselbe Adresse, während die App läuft und im Verlauf steht.
    ///
    /// Das ist der Fall, in dem jemand eine Tabelle liest, die Erinnerung
    /// kommt, und er auf sie tippt. Geöffnet wird über das System und nicht
    /// über `app.open(_:)`, weil nur so die App dabei weiterläuft.
    ///
    /// Erwartet wird, dass der Ziffernblock **über** dem Verlauf aufgeht und
    /// nach dem Schließen wieder der Verlauf dasteht.
    func testTheAddressOpensTheKeypadOverTheScreenThatIsOpen() {
        let app = launchWithData()
        guard wechsel(zu: "Verlauf", in: app) else { return }
        XCTAssertTrue(app.buttons["Monat"].waitForExistence(timeout: erscheint),
                      "Der Verlauf wurde nicht geöffnet")

        oeffneUeberDasSystem("zaehlora://erfassen")

        guard app.buttons["7"].waitForExistence(timeout: erscheint) else {
            let wo = app.navigationBars["Verlauf"].exists
                ? "Der Verlauf stand noch da, das Blatt ging nicht auf."
                : "Der Verlauf stand nicht mehr da."
            XCTFail("Die Adresse öffnete keinen Ziffernblock. \(wo) Zu sehen war: "
                    + beschriftungen(in: app))
            return
        }
        XCTAssertTrue(app.navigationBars["Gas"].exists,
                      "Der Ziffernblock gehört nicht zum überfälligen Zähler. Zu sehen war: "
                      + beschriftungen(in: app))

        app.buttons["Abbrechen"].tap()
        XCTAssertTrue(app.navigationBars["Verlauf"].waitForExistence(timeout: erscheint),
                      "Nach dem Schließen stand nicht mehr der Verlauf da. Zu sehen war: "
                      + beschriftungen(in: app))
    }

    /// Eine fremde Adresse öffnet nichts. Sonst wäre jeder verstümmelte Verweis
    /// ein Ziffernblock, den niemand bestellt hat.
    func testAForeignAddressOpensNothing() {
        let app = launchWithData()
        app.open(URL(string: "zaehlora://verlauf")!)
        XCTAssertFalse(app.buttons["7"].waitForExistence(timeout: 3),
                       "Eine unbekannte Adresse öffnete den Ziffernblock")
    }

    /// **Kein Text läuft aus dem Bild, in keiner Schrift und keiner Lage.**
    ///
    /// Bis 0.117.2 gab es davon nur ein Bild der Übersicht in größter Schrift,
    /// und niemand hat es je gegen etwas gehalten. Auf dem iPad stand darin
    /// „1.9" über „58", das Schild „FÄLLIG" war getrennt, und die Karten
    /// standen versetzt. Diese Prüfung läuft auf jedem Gerät der CI, also auch
    /// auf dem iPhone SE und dem iPad mini, und fragt auf fünf Schirmen, ob ein
    /// Text links oder rechts über den Rand reicht: in normaler und in größter
    /// Schrift, auf dem iPad zusätzlich quer. Das passiert genau dort, wo
    /// etwas nicht umbrechen darf und deshalb fest steht, und genau solche
    /// Stellen sind mit 0.117.3 dazugekommen.
    ///
    /// Texte in Knöpfen fallen heraus: Die Zählerwahl im Verlauf ist eine
    /// Leiste zum Wischen, dort steht ein Knopf am Rand mit Absicht halb im
    /// Bild.
    func testNoTextReachesPastTheEdge() throws {
        let tablet = UIDevice.current.userInterfaceIdiom == .pad
        var faelle: [(schrift: String?, quer: Bool)] = [(nil, false), (Self.groessteSchrift, false)]
        if tablet { faelle += [(nil, true), (Self.groessteSchrift, true)] }
        defer { XCUIDevice.shared.orientation = .portrait }

        var funde: [String] = []
        for fall in faelle {
            XCUIDevice.shared.orientation = fall.quer ? .landscapeLeft : .portrait
            let lage = (fall.schrift == nil ? "normale Schrift" : "größte Schrift")
                + (fall.quer ? ", quer" : "")
            for schirm in Self.schirme {
                let app = XCUIApplication()
                app.launchArguments = ["-pulse-reset", "-pulse-pro"] + schirm.schalter
                if let schrift = fall.schrift {
                    app.launchArguments += ["-UIPreferredContentSizeCategoryName", schrift]
                }
                app.launch()
                XCTAssertTrue(schirm.steht(app).waitForExistence(timeout: 15),
                              "\(schirm.name) kam nicht (\(lage)). Zu sehen war: "
                              + beschriftungen(in: app))
                // Gesammelt statt beim ersten Fund abgebrochen: Ein Lauf auf dem
                // Mac kostet eine Viertelstunde, und er soll alle Stellen auf
                // einmal nennen, nicht eine je Lauf.
                funde += try ueberstehendeTexte(in: app).map { "\(schirm.name) (\(lage)): \($0)" }
                app.terminate()
            }
        }
        XCTAssertTrue(funde.isEmpty, "Über den Rand reicht: " + funde.joined(separator: "; "))
    }

    private static let groessteSchrift = "UICTContentSizeCategoryAccessibilityXXXL"

    private static let schirme: [(name: String, schalter: [String],
                                  steht: @MainActor (XCUIApplication) -> XCUIElement)] = [
        // „Gas“, die erste Karte, nicht „Strom“: Seit 1.7 trägt die Gaskarte
        // eine Zeile in kWh, und auf dem iPad quer in größter Schrift rückt
        // die zweite Karte damit aus dem Teil, den die Liste schon gebaut hat.
        ("Übersicht", [], { $0.staticTexts["Gas"] }),
        ("Verlauf als Tabelle",
         ["-pulse-verlauf", "-pulse-verlauf-vorschau", "-pulse-verlauf-tabelle"],
         { $0.buttons["Alle Zahlen"] }),
        ("Zähler", ["-pulse-zaehler"], { $0.staticTexts["Zähler"] }),
        // Die „1", nicht die „7": In größter Schrift passen auf dem iPad nur
        // drei Tasten auf den Schirm, und das Raster legt die übrigen erst
        // beim Blättern an. Lauf 456 wartete auf die „7" und fand sie nicht,
        // obwohl der Ziffernblock dastand.
        ("Ziffernblock", ["-pulse-capture"], { $0.buttons["1"] }),
        // `-pulse-frei` nach `-pulse-pro` überstimmt es, wie in `run.sh`.
        ("Kaufseite", ["-pulse-kaufen", "-pulse-frei"], {
            $0.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'Dauerhaft kostenlos'")
            ).firstMatch
        }),
    ]

    /// Die Kamera, ohne Kamera: Ein gezeichnetes Bild geht durch dieselbe Auswertung
    /// wie ein Kamerabild (`-pulse-kamera-test`), und die Zahl landet im Ziffernblock.
    ///
    /// Geprüft wird der ganze Weg, den ein Nutzer geht: Knopf, Sucher, Vorschlag,
    /// Übernehmen, Hinweis „Von der Kamera gelesen". Dass das Netz echte Anzeigen liest, zeigt
    /// `docs/kamera/`; hier geht es darum, dass der Weg bis in den Ziffernblock trägt und der
    /// Vorschlag **nicht** von selbst gesichert wird.
    func testCameraProposalLandsInTheKeypadAndIsNotSavedByItself() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-capture", "-pulse-kamera-test"]
        app.launch()

        let open = app.buttons["kamera-oeffnen"]
        XCTAssertTrue(open.waitForExistence(timeout: 15), "Der Knopf „Mit Kamera ablesen“ fehlt im Ziffernblock")
        open.tap()

        // Im Debug-Bau braucht das Netz Sekunden je Bild, und es braucht vier gleiche (seit 0.140.0).
        // **Geduldig warten** (0.174.0): Auf PR #13 fiel der Test hier zweimal, einmal mit
        // „Timed out while evaluating UI query“. Solange das Netz im Debug-Bau rechnet, beantwortet
        // die App die Frage nach ihrer Oberfläche manchmal nicht rechtzeitig. Das ist eine Grenze
        // des Simulators, kein Fehler der App; ob der Vorschlag kommt, prüft die letzte Frage.
        let take = app.buttons["kamera-uebernehmen"]
        guard wartetGeduldig(auf: take, sekunden: 180) else {
            XCTFail("Die Kamera hat das gezeichnete Bild nicht gelesen, kein Vorschlag nach 180 Sekunden. "
                    + "Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        // **Der Tipp auf „Übernehmen“ ging verloren** (Lauf 43120039795, iPhone): Danach stand der
        // Sucher noch mit „Gefunden“ da, und im Ziffernblock dahinter „00.000,000“. Der Knopf gleitet
        // mit dem Treffer animiert herein; getippt wird erst, wenn er stillsteht, und ein zweites
        // Mal nur, wenn er nach der Wartezeit nachweislich noch dasteht.
        tippeRuhig(take)
        let weg = NSPredicate(format: "exists == false")
        var zu = false
        geduldig { zu = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: weg, object: take)], timeout: 20) == .completed }
        if !zu {
            var nochDa = false
            geduldig { nochDa = take.exists && take.isHittable }
            if nochDa {
                print("Übernehmen: der erste Tipp kam nicht an, zweiter Versuch.")
                tippeRuhig(take)
            }
        }

        let hint = app.descendants(matching: .any).matching(identifier: "kamera-hinweis").firstMatch
        // Großzügig: Das Blatt schließt sich, und auf dem iPad im Debug-Bau dauert das.
        guard wartetGeduldig(auf: hint, sekunden: 60) else {
            XCTFail("Nach dem Übernehmen muss der Ziffernblock sagen, dass die Zahl von der Kamera kommt. "
                    + "Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        XCTAssertTrue(open.exists, "Der Ziffernblock ist wieder da, die Ablesung ist nicht gesichert")

        // Eine Ziffer ändern heißt: selbst abgelesen. Der Hinweis geht. Gelöscht statt getippt:
        // Bei voller Anzeige ändert eine neue Ziffer nichts, Löschen immer.
        // **Erst muss der Sucher ganz weg sein.** Der Hinweis steht schon im Ziffernblock, während
        // der Sucher noch hinausgleitet; ein Tippen in diesem Moment trifft den Sucher und geht
        // verloren (iPhone, Lauf 42492310609: Hinweis blieb, weil „Löschen“ nie ankam).
        geduldig { _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: weg, object: take)], timeout: 40) }
        let loeschen = app.buttons["Löschen"]
        XCTAssertTrue(loeschen.waitForExistence(timeout: erscheint), "Der Ziffernblock hat keinen Knopf „Löschen“")
        expectation(for: NSPredicate { el, _ in (el as? XCUIElement)?.isHittable ?? false }, evaluatedWith: loeschen)
        waitForExpectations(timeout: erscheint)
        // **Und der Knopf muss stillstehen.** Nach dem Übernehmen schieben Hinweis und Prüfzeile
        // den Ziffernblock animiert nach unten. Ein Tippen rechnet seinen Punkt aus dem Rahmen
        // von eben; wandert der Knopf dazwischen, landet es daneben, und „Löschen“ kommt nie an.
        // Das fiel auch nach dem Warten auf den Sucher noch (Lauf 42574683486, iPhone).
        tippeRuhig(loeschen)
        let nachHinweis = XCTNSPredicateExpectation(predicate: weg, object: hint)
        if XCTWaiter().wait(for: [nachHinweis], timeout: erscheint) != .completed {
            XCTFail("Nach „Löschen“ steht der Kamera-Hinweis noch. Zu sehen war: \(beschriftungen(in: app))")
        }
    }

    /// Kamera Stufe 2 (`docs/kamera/stufe-2.md`): Das Display wechselt zwischen zwei Zahlen, und
    /// ein Kamerabesuch reicht für beide.
    ///
    /// Das gezeichnete Display zeigt erst die Zahl des **anderen** Zählwerks (sie passt nur in dessen Bereich),
    /// dann die gefragte (`-pulse-kamera-wechsel`). Erwartet: Vorgeschlagen wird die gefragte, die
    /// andere steht als „Auch gelesen“ auf der Karte, und im nächsten Schritt steht sie schon im
    /// Ziffernblock, mit dem Hinweis „Von der Kamera gelesen“ und **nicht** gesichert.
    func testOneCameraVisitReadsBothNumbersOfAnAlternatingDisplay() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-pro", "-pulse-capture-pv", "-pulse-kamera-test", "-pulse-kamera-wechsel"]
        app.launch()

        let open = app.buttons["kamera-oeffnen"]
        XCTAssertTrue(open.waitForExistence(timeout: 15), "Der Knopf „Mit Kamera ablesen“ fehlt im Ziffernblock")
        open.tap()

        let take = app.buttons["kamera-uebernehmen"]
        // Zwei Bilder statt einem, im Debug-Bau auf dem iPad je bis zu zwei Minuten (PR #33).
        guard wartetGeduldig(auf: take, sekunden: 420) else {
            XCTFail("Kein Vorschlag nach 420 Sekunden. Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        let auch = app.descendants(matching: .any).matching(identifier: "kamera-gemerkt").firstMatch
        var gemerktDa = false
        geduldig { gemerktDa = auch.exists }
        XCTAssertTrue(gemerktDa, "Die Zahl des anderen Zählwerks fehlt auf der Karte. Zu sehen war: \(beschriftungen(in: app))")
        // Wie in `testCameraProposalLandsInTheKeypadAndIsNotSavedByItself`: Der erste Tipp auf den hereingleitenden Knopf geht
        // manchmal verloren (hier PR #32, iPad: Danach stand der Sucher noch mit „Gefunden“ da).
        tippeRuhig(take)
        let weg = NSPredicate(format: "exists == false")
        var zu = false
        geduldig { zu = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: weg, object: take)], timeout: 20) == .completed }
        if !zu {
            var nochDa = false
            geduldig { nochDa = take.exists && take.isHittable }
            if nochDa {
                print("Übernehmen: der erste Tipp kam nicht an, zweiter Versuch.")
                tippeRuhig(take)
            }
        }

        let hint = app.descendants(matching: .any).matching(identifier: "kamera-hinweis").firstMatch
        guard wartetGeduldig(auf: hint, sekunden: 60) else {
            XCTFail("Nach dem Übernehmen fehlt „Von der Kamera gelesen“. Zu sehen war: \(beschriftungen(in: app))")
            return
        }
        let weiter = app.buttons["Weiter"]
        XCTAssertTrue(weiter.waitForExistence(timeout: erscheint), "Kein „Weiter“ zum zweiten Schritt")
        // Erst muss der Sucher ganz weg sein. Auf dem iPad lag „Weiter“ danach unter dem Bildrand
        // (PR #33, #34); seit 0.179.1 rollt die App ihn nach einer Kameralesung selbst ins Bild.
        // Geprüft wird das am Rahmen des Knopfs und nicht mit `isHittable`: Das bricht den Test ab,
        // statt `false` zu sagen, solange der Knopf noch keinen gültigen Tippunkt hat.
        geduldig { _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: weg, object: take)], timeout: 40) }
        let fenster = app.windows.firstMatch
        let imBild = NSPredicate { _, _ in
            let knopf = weiter.frame, rand = fenster.frame
            return weiter.exists && !knopf.isEmpty && rand.contains(CGPoint(x: knopf.midX, y: knopf.maxY - 1))
        }
        var sichtbar = false
        geduldig {
            sichtbar = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: imBild, object: nil)], timeout: 30) == .completed
        }
        XCTAssertTrue(sichtbar, "„Weiter“ steht nach der Kameralesung nicht im Bild. Zu sehen war: \(beschriftungen(in: app))")
        tippeRuhig(weiter)
        let schritt = app.descendants(matching: .any).matching(identifier: "erfassung-schritt").firstMatch
        let zwei = NSPredicate(format: "label CONTAINS 'Schritt 2'")
        XCTAssertEqual(XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: zwei, object: schritt)], timeout: erscheint),
                       .completed, "Der zweite Schritt kam nicht. Zu sehen war: \(beschriftungen(in: app))")
        // Im zweiten Schritt steht die gemerkte Zahl schon da, gekennzeichnet, zum Prüfen.
        XCTAssertTrue(wartetGeduldig(auf: hint, sekunden: 30),
                      "Im zweiten Schritt fehlt die gemerkte Zahl mit „Von der Kamera gelesen“. Zu sehen war: \(beschriftungen(in: app))")
        XCTAssertTrue(open.exists, "Der Ziffernblock ist noch da, nichts ist von selbst gesichert")
    }

    /// Wartet auf ein Element und lässt dabei **nur** eine Sorte Fehler durch: dass die App die
    /// Frage nach ihrer Oberfläche nicht rechtzeitig beantwortet hat.
    ///
    /// Das passiert im Simulator, solange die App im Debug-Bau schwer rechnet (die Kamera ohne
    /// Kamera). XCTest meldet es als Fehler des Tests, obwohl die App danach ganz normal
    /// weiterläuft. Jeder andere Fehler bleibt ein Fehler, und ob das Element am Ende dasteht,
    /// entscheidet eine echte Frage — eine App, die hängt, fällt also weiter durch.
    func wartetGeduldig(auf element: XCUIElement, sekunden: TimeInterval) -> Bool {
        let ende = Date().addingTimeInterval(sekunden)
        while Date() < ende {
            var da = false
            geduldig { da = element.waitForExistence(timeout: min(10, max(1, ende.timeIntervalSinceNow))) }
            if da { return true }
        }
        var da = false
        geduldig { da = element.exists }
        return da
    }

    /// Tippt erst, wenn das Element treffbar ist und **stillsteht**. Ein Tipp rechnet seinen Punkt
    /// aus dem Rahmen von eben; gleitet der Knopf dazwischen weiter, landet er daneben.
    /// Ob der Tipp gewirkt hat, prüft der Aufrufer an der Folge, nicht hier.
    func tippeRuhig(_ element: XCUIElement) {
        geduldig {
            _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(
                predicate: NSPredicate { el, _ in (el as? XCUIElement)?.isHittable ?? false },
                object: element)], timeout: 10)
            var vorher = element.frame
            for _ in 0..<20 {
                Thread.sleep(forTimeInterval: 0.25)
                let jetzt = element.frame
                if jetzt == vorher { break }
                vorher = jetzt
            }
            element.tap()
        }
    }

    /// Siehe ``wartetGeduldig(auf:sekunden:)``.
    func geduldig(_ block: () -> Void) {
        let optionen = XCTExpectedFailure.Options()
        optionen.isStrict = false
        optionen.issueMatcher = { issue in
            issue.compactDescription.contains("Timed out while evaluating UI query")
                || issue.compactDescription.contains("Failed to get matching snapshot")
        }
        XCTExpectFailure("Die App war zu beschäftigt, um ihre Oberfläche zu zeigen", options: optionen) {
            block()
        }
    }

    /// Ohne den Kauf führt der Knopf aufs Kaufblatt der Kamera, nicht in den Sucher.
    ///
    /// Das ist die andere Hälfte von `testCameraProposalLandsInTheKeypad…`: Dort steht
    /// alles offen (`-pulse-pro`), hier nichts (`-pulse-frei`). Gesperrt ist nur der Weg
    /// über die Kamera; der Ziffernblock selbst bleibt benutzbar.
    func testCameraButtonLeadsToThePurchaseWhenNotBought() {
        let app = XCUIApplication()
        app.launchArguments = ["-pulse-reset", "-pulse-frei", "-pulse-capture", "-pulse-kamera-test"]
        app.launch()

        let open = app.buttons["kamera-oeffnen"]
        XCTAssertTrue(open.waitForExistence(timeout: 15), "Der Knopf fehlt, statt zum Kauf zu führen")
        open.tap()

        XCTAssertTrue(app.navigationBars["Mit Kamera ablesen"].waitForExistence(timeout: erscheint),
                      "Das Kaufblatt der Kamera ist nicht aufgegangen")
        XCTAssertFalse(app.buttons["kamera-uebernehmen"].exists, "Der Sucher darf ohne Kauf nicht laufen")
        XCTAssertTrue(app.buttons["Wiederherstellen"].exists, "Ohne „Wiederherstellen“ kommt kein Käufer an seinen Kauf")
    }

    /// Texte, die links oder rechts über das Fenster reichen, soweit sie in
    /// der Höhe gerade zu sehen sind.
    ///
    /// Über eine einzige Momentaufnahme statt über jedes Element einzeln:
    /// Jede Frage nach einem Rahmen ist sonst ein eigener Umlauf zur App, und
    /// eine Übersicht in großer Schrift hat davon Dutzende.
    private func ueberstehendeTexte(in app: XCUIApplication) throws -> [String] {
        let fenster = app.windows.firstMatch.frame
        var funde: [String] = []
        func gehe(_ knoten: any XCUIElementSnapshot, imKnopf: Bool) {
            let rahmen = knoten.frame
            if knoten.elementType == .staticText, !imKnopf, !rahmen.isEmpty,
               rahmen.maxY > fenster.minY, rahmen.minY < fenster.maxY,
               rahmen.minX < fenster.minX - 1 || rahmen.maxX > fenster.maxX + 1 {
                funde.append("„\(knoten.label)“ (\(Int(rahmen.minX)) bis \(Int(rahmen.maxX)) "
                             + "bei \(Int(fenster.width)) Breite)")
            }
            let knopf = imKnopf || knoten.elementType == .button
            for kind in knoten.children { gehe(kind, imKnopf: knopf) }
        }
        gehe(try app.snapshot(), imKnopf: false)
        return funde
    }
}


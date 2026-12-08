import XCTest
@testable import PulseCore

/// Die Grenze zwischen Kostenlos und Gekauft.
///
/// Seit 0.40.0 wird **einzeln** freigeschaltet: sechs Stücke zu ein paar Euro
/// und ein Bündel. Diese Prüfungen sind die Beschreibung des Modells — eine
/// Grenze, die nur in einem Dokument steht, verrutscht beim ersten Umbau.
final class AccessPolicyTests: XCTestCase {

    private let nothing = AccessPolicy(.none)
    private let all = AccessPolicy(.everything)

    // MARK: - Zähler

    func testFreeAllowsExactlyTwoMeters() {
        XCTAssertTrue(nothing.canAddMeter(existingCount: 0), "Der erste Zähler ist kostenlos")
        XCTAssertTrue(nothing.canAddMeter(existingCount: 1), "Der zweite auch")
        XCTAssertFalse(nothing.canAddMeter(existingCount: 2), "Der dritte ist die Grenze")
    }

    /// Wer nur die Zähler freischaltet, bekommt die Zähler — und sonst nichts.
    /// Das ist der ganze Sinn der Einzelkäufe.
    func testBuyingOneThingUnlocksOnlyThatThing() {
        let policy = AccessPolicy(Entitlement([.additionalMeters]))
        XCTAssertTrue(policy.canAddMeter(existingCount: 9))
        XCTAssertFalse(policy.allows(.costsAndTariffs))
        XCTAssertFalse(policy.allows(.pdfReport))
        XCTAssertFalse(policy.allows(.multipleRegisters))
    }

    /// Das Bündel schaltet alles frei, ohne dass die einzelnen Kennungen im
    /// Bestand liegen müssen. Sonst müsste jeder Kauf des Bündels fünf
    /// Einträge schreiben — und ein vergessener wäre ein bezahltes, aber
    /// gesperrtes Merkmal.
    func testTheBundleUnlocksEverythingWithoutListingIt() {
        let policy = AccessPolicy(Entitlement([.everything]))
        for product in ProductID.individually {
            XCTAssertTrue(policy.allows(product), "\(product) muss im Bündel enthalten sein")
        }
        XCTAssertTrue(policy.canAddMeter(existingCount: 99))
        XCTAssertFalse(policy.reportIsWatermarked)
    }

    func testRemainingCountsDown() {
        XCTAssertEqual(nothing.remainingMeters(existingCount: 0), 2)
        XCTAssertEqual(nothing.remainingMeters(existingCount: 1), 1)
        XCTAssertEqual(nothing.remainingMeters(existingCount: 2), 0)
        XCTAssertNil(all.remainingMeters(existingCount: 7),
                     "Ohne Grenze gibt es keinen Rest, der sich nennen ließe")
    }

    /// Ein Bestand über der Grenze ist möglich — über die Beispieldaten und
    /// über iCloud. „Noch −1 frei" wäre dann keine Auskunft, sondern ein
    /// Fehler auf dem Schirm.
    func testRemainingNeverGoesNegative() {
        XCTAssertEqual(nothing.remainingMeters(existingCount: 4), 0)
        XCTAssertEqual(nothing.remainingMeters(existingCount: 99), 0)
    }

    // MARK: - Die Regel, auf die es ankommt

    /// **Was schon da ist, bleibt.** Die Grenze greift beim Anlegen, nie beim
    /// Benutzen. Andernfalls nähme ein Wechsel des Kaufzustands dem Nutzer
    /// seine eigenen Zahlen weg — Produktprinzip 5.
    func testExistingDataStaysUsableBeyondTheLimit() {
        XCTAssertTrue(nothing.canUse(existingMeterCount: 4))
        XCTAssertTrue(nothing.canUse(existingMeterCount: 99))
        XCTAssertFalse(nothing.canAddMeter(existingCount: 4),
                       "Benutzen ja, einen weiteren anlegen nein")
    }

    /// **Der Bericht ist nie gesperrt.** Ungekauft trägt er ein Wasserzeichen;
    /// ansehen, blättern und drucken lässt er sich immer. Das ist ehrlicher
    /// als eine Sperre — man sieht vorher, was man bekommt.
    func testTheReportIsWatermarkedButNeverLocked() {
        XCTAssertTrue(nothing.reportIsWatermarked)
        XCTAssertFalse(AccessPolicy(Entitlement([.pdfReport])).reportIsWatermarked)
        XCTAssertFalse(all.reportIsWatermarked)
    }

    // MARK: - Der Export

    /// Der Export steht in **keinem** Produkt. Diese Prüfung ist die Bremse
    /// gegen den Tag, an dem jemand ihn „auch noch" verkauft: Er ist
    /// Produktprinzip 5 und das stärkste Argument gegen die Angst, die
    /// Menschen bei Excel hält.
    ///
    /// Die Frage stand am 11. August ausdrücklich zur Entscheidung — drei Euro
    /// für den CSV-Export — und wurde bewusst verneint.
    func testExportIsNeverForSale() {
        for product in ProductID.allCases {
            let text = (product.rawValue + product.title + product.explanation).lowercased()
            XCTAssertFalse(text.contains("export"), "Der CSV-Export bleibt dauerhaft kostenlos")
            XCTAssertFalse(text.contains("csv"), "Der CSV-Export bleibt dauerhaft kostenlos")
            XCTAssertFalse(text.contains("tabelle"), "Der CSV-Export bleibt dauerhaft kostenlos")
        }
    }

    /// Und die Ablesungen selbst sind ebenfalls unverkäuflich — weder Anzahl
    /// noch Historie.
    func testReadingsAndHistoryAreNeverForSale() {
        for product in ProductID.allCases {
            let text = (product.rawValue + product.title).lowercased()
            XCTAssertFalse(text.contains("ablesung"))
            XCTAssertFalse(text.contains("historie"))
            XCTAssertFalse(text.contains("reading"))
        }
    }

    // MARK: - Preise und Kennungen

    /// Das Bündel muss billiger sein als die Summe, sonst ist es keins.
    func testTheBundleIsCheaperThanBuyingEverythingSeparately() {
        let einzeln = ProductID.individually.reduce(Decimal(0)) { $0 + $1.suggestedPrice }
        XCTAssertGreaterThan(approx(einzeln), approx(ProductID.everything.suggestedPrice),
                             "Ein Bündel, das nicht spart, kauft niemand")
        // Und zwar spürbar. Gerechnet: fünfmal 1,99 plus einmal 0,99 = 10,94 €
        // einzeln gegen 4,99 € im Bündel — **54 %** (vor der Kamera 44 %). Die
        // Schranke steht bei 20 %, nicht bei 25: Die Preise hat der Gründer
        // gesetzt, und eine Prüfung, die seine Entscheidung überstimmt, ist
        // keine Prüfung, sondern eine Meinung. Nach oben bei 60 %: Mit einem
        // siebten Stück zu 1,99 € wäre die Grenze erreicht, und dann ist das
        // Gespräch über den Bündelpreis fällig, nicht über diese Zahl.
        let ersparnis = 1 - approx(ProductID.everything.suggestedPrice) / approx(einzeln)
        XCTAssertGreaterThan(ersparnis, 0.20)
        XCTAssertLessThan(ersparnis, 0.60, "Ein zu billiges Bündel entwertet die Einzelkäufe")
        // Seit 1.9: 0,99 + 5 × 1,99 + 4,99 = 15,93 € gegen 7,99 €, 50 %.
        // Seit 1.10 mit „Heizung im Blick“: 0,99 + 6 × 1,99 + 4,99 = 17,92 €
        // gegen 7,99 €, 55 %. Das Bündel bleibt (Gründer, 29. November).
        XCTAssertEqual(approx(einzeln), 17.92, accuracy: 0.001,
                       "Die Summe steht so in Doku und Kaufseite (04-monetarisierung.md)")
    }

    /// Jedes Stück kostet ein paar Euro, keines mehr.
    ///
    /// Der Grund für die Umstellung: Ein einzelner Kauf über fünfzehn Euro ist
    /// eine Entscheidung, die man vertagt. Drei Euro sind ein Tipp.
    func testEveryPieceCostsAFewEuros() {
        for product in ProductID.individually {
            // **Bis 0.100.0 stand hier „größer als 0,99".** Dann bekamen die
            // Erinnerungen genau diesen Preis, und die Prüfung fiel — zu Recht,
            // sie hat eine bewusste Untergrenze verteidigt. Die Grenze bleibt
            // dieselbe Zahl, nur ist sie jetzt erlaubt statt verboten:
            // 0,99 € ist der billigste Preis, den der App Store kennt.
            XCTAssertGreaterThanOrEqual(approx(product.suggestedPrice), 0.99)
            XCTAssertLessThan(approx(product.suggestedPrice), 5,
                              "\(product) ist kein kleiner Kauf mehr")
        }
    }

    /// Erinnerungen sind gesperrt, bis sie gekauft sind — einzeln oder im Bündel.
    ///
    /// **Warum das eine eigene Prüfung bekommt.** Sie waren bis 0.100.0
    /// kostenlos, und in drei Texten stand das ausdrücklich. Eine Leistung, die
    /// einmal frei war, rutscht bei der nächsten Änderung leicht wieder heraus:
    /// Es genügt, `canRemind` zu vergessen, und niemandem fällt etwas auf,
    /// weil nichts kaputtgeht — es wird nur nichts mehr verkauft.
    func testRemindersNeedTheirPurchase() {
        XCTAssertFalse(AccessPolicy(.none).canRemind,
                       "Ohne Kauf darf nichts geplant werden")
        XCTAssertTrue(AccessPolicy(Entitlement([.reminders])).canRemind)
        XCTAssertTrue(AccessPolicy(.everything).canRemind,
                      "Das Bündel schließt die Erinnerungen ein")
        XCTAssertFalse(AccessPolicy(Entitlement([.pdfReport])).canRemind,
                       "Ein anderer Kauf schaltet sie nicht mit frei")
    }

    /// Die Kamera ist ein eigener Kauf und im Bündel — und sperrt nur ihren Knopf.
    ///
    /// Der Gründer am 24. Oktober: „kamera soll auch 2€ kosten" und „dass kamera
    /// in dem 5€ paket ist". Geprüft wird alles, was dabei schiefgehen kann: Das
    /// Bündel vergisst sie, ein anderer Kauf schaltet sie mit frei, oder sie
    /// fehlt in der Liste, die die Kaufseite zeichnet.
    func testTheCameraIsItsOwnPurchaseAndPartOfTheBundle() {
        XCTAssertFalse(AccessPolicy(.none).canUseCamera, "Ohne Kauf führt der Knopf aufs Kaufblatt")
        XCTAssertTrue(AccessPolicy(Entitlement([.camera])).canUseCamera)
        XCTAssertTrue(AccessPolicy(.everything).canUseCamera, "Das Bündel schließt die Kamera ein")
        for product in ProductID.allCases where product != .camera && product != .everything {
            XCTAssertFalse(AccessPolicy(Entitlement([product])).canUseCamera,
                           "\(product) darf die Kamera nicht mit freischalten")
        }
        XCTAssertTrue(ProductID.individually.contains(.camera), "Ohne diese Zeile fehlt sie auf der Kaufseite")
        XCTAssertTrue(ProductID.everything.includes.contains(ProductID.camera.title),
                      "Das Bündel nennt die Kamera nicht")
        XCTAssertEqual(ProductID.camera.storeIdentifier, "de.karjoth.pulsemeter.camera",
                       "Diese Kennung steht in App Store Connect")
        XCTAssertEqual(approx(ProductID.camera.suggestedPrice), 1.99, accuracy: 0.001)
        // Gekauft heißt gespeichert: Ein Fall, der beim Lesen verschwindet, wäre
        // ein bezahlter, aber gesperrter Knopf nach dem nächsten Start.
        let zurueck = Entitlement(storageValue: Entitlement([.camera]).storageValue)
        XCTAssertTrue(zurueck.owns(.camera))
        XCTAssertFalse(zurueck.owns(.reminders))
    }

    /// Alles, was die Kamera nicht hat, bleibt auch ohne sie frei: Tippen,
    /// Ablesen, alles Gelesene. Sie sperrt einen Weg, nie Daten.
    func testWithoutTheCameraEverythingElseStaysOpen() {
        let policy = AccessPolicy(.none)
        XCTAssertTrue(policy.canAddMeter(existingCount: 0))
        XCTAssertTrue(policy.canUse(existingMeterCount: 99))
        XCTAssertFalse(policy.canUseCamera)
    }

    /// „Alle sechs zusammen" wird gezählt, nicht getippt. Die Kaufseite sagte
    /// einmal „Alle vier", als es fünf waren.
    func testTheCountWordFollowsTheList() {
        XCTAssertEqual(ProductID.individuallyCountWord, "acht")
        XCTAssertTrue(ProductID.everything.explanation.contains("Alle acht"))
    }

    /// „Wärmepumpe" (1.9): eigener Kauf zu 4,99 €, im Bündel zu 7,99 €, und
    /// kein anderer Kauf schaltet ihn mit frei.
    func testTheHeatPumpIsItsOwnPurchaseAndPartOfTheBundle() {
        XCTAssertFalse(AccessPolicy(.none).canCompareHeating)
        XCTAssertTrue(AccessPolicy(Entitlement([.heatPump])).canCompareHeating)
        XCTAssertTrue(AccessPolicy(.everything).canCompareHeating, "Auch wer das Bündel schon hat")
        for product in ProductID.allCases where product != .heatPump && product != .everything {
            XCTAssertFalse(AccessPolicy(Entitlement([product])).canCompareHeating,
                           "\(product) darf „Wärmepumpe“ nicht mit freischalten")
        }
        XCTAssertTrue(ProductID.everything.includes.contains("Wärmepumpe"))
        XCTAssertEqual(ProductID.heatPump.storeIdentifier, "de.karjoth.pulsemeter.heatpump")
        XCTAssertEqual(approx(ProductID.heatPump.suggestedPrice), 4.99, accuracy: 0.001)
        XCTAssertEqual(approx(ProductID.everything.suggestedPrice), 7.99, accuracy: 0.001)
        let zurueck = Entitlement(storageValue: Entitlement([.heatPump]).storageValue)
        XCTAssertTrue(zurueck.owns(.heatPump))
    }

    /// „Heizung im Blick“ (1.10): 1,99 €, im Bündel, und kein anderer Kauf
    /// schaltet die Zahl bei gleichem Wetter mit frei.
    func testHeatingInsightIsItsOwnPurchaseAndPartOfTheBundle() {
        XCTAssertFalse(AccessPolicy(.none).canSeeWeatherAdjusted)
        XCTAssertTrue(AccessPolicy(Entitlement([.heatingInsight])).canSeeWeatherAdjusted)
        XCTAssertTrue(AccessPolicy(.everything).canSeeWeatherAdjusted, "Auch wer das Bündel schon hat")
        for product in ProductID.allCases
        where product != .heatingInsight && product != .everything && product != .switchPackage {
            XCTAssertFalse(AccessPolicy(Entitlement([product])).canSeeWeatherAdjusted,
                           "\(product) darf „Heizung im Blick“ nicht mit freischalten")
        }
        XCTAssertTrue(ProductID.everything.includes.contains("Heizung im Blick"))
        XCTAssertEqual(ProductID.heatingInsight.storeIdentifier, "de.karjoth.pulsemeter.heatinginsight")
        XCTAssertEqual(approx(ProductID.heatingInsight.suggestedPrice), 1.99, accuracy: 0.001)
        XCTAssertTrue(ProductID.individually.contains(.heatingInsight))
    }

    /// Wechsel-Paket (0.186.0): 4,99 €, ein Extra außerhalb des Bündels, mit
    /// „Heizung im Blick“ inklusive. Entschieden vom Gründer am 6. Dezember 2026.
    func testSwitchPackageIsAnExtraOutsideTheBundle() {
        XCTAssertFalse(AccessPolicy(.none).canEstimateHeatLoad)
        XCTAssertTrue(AccessPolicy(Entitlement([.switchPackage])).canEstimateHeatLoad)
        XCTAssertFalse(AccessPolicy(.everything).canEstimateHeatLoad, "Nicht im Bündel")
        XCTAssertTrue(AccessPolicy(Entitlement([.switchPackage])).canSeeWeatherAdjusted,
                      "„Heizung im Blick“ ist enthalten")
        XCTAssertFalse(AccessPolicy(Entitlement([.switchPackage])).canCompareHeating)
        for product in ProductID.allCases where product != .switchPackage {
            XCTAssertFalse(AccessPolicy(Entitlement([product])).canEstimateHeatLoad,
                           "\(product) darf das Wechsel-Paket nicht mit freischalten")
        }
        XCTAssertFalse(ProductID.individually.contains(.switchPackage))
        XCTAssertFalse(ProductID.everything.includes.contains("Wechsel-Paket"))
        XCTAssertEqual(ProductID.switchPackage.storeIdentifier, "de.karjoth.pulsemeter.switchpackage")
        XCTAssertEqual(approx(ProductID.switchPackage.suggestedPrice), 4.99, accuracy: 0.001)
        let zurueck = Entitlement(storageValue: Entitlement([.switchPackage]).storageValue)
        XCTAssertTrue(zurueck.owns(.switchPackage))
        XCTAssertTrue(ProductID.switchPackage.explanation.contains("schätzt"))
        XCTAssertTrue(ProductID.switchPackage.explanation.contains("Fachbetrieb"))
    }

    /// Was als dauerhaft kostenlos beworben wird, darf kein Kauf sein.
    ///
    /// Die Liste stand einmal neben „Erinnerungen an fällige Ablesungen",
    /// während dieselbe Zeile zum Kauf wurde. Ein Versprechen und eine Sperre
    /// über derselben Sache ist der Fehler, den niemand bemerkt, weil beide
    /// Stellen für sich stimmen.
    func testNothingAdvertisedAsFreeIsAlsoForSale() {
        for zeile in ProductID.alwaysFree {
            for product in ProductID.allCases {
                XCTAssertNotEqual(zeile, product.title,
                                  "„\(zeile)“ steht als kostenlos und als Kauf")
            }
        }
    }

    /// **Stichpunkte, keine Absätze.** Vom Gründer verlangt: „nicht so viel
    /// Fließtext, sondern einfach nur die klaren Stichpunkte, was alles
    /// enthalten ist."
    ///
    /// Die Prüfung hält die Form, nicht den Wortlaut: höchstens drei Zeilen,
    /// jede kurz genug für eine Zeile auf einem Telefon, und keine, die mit
    /// einem Punkt endet — eine Aufzählung ist kein Satz.
    func testEveryProductListsWhatItContainsInShortLines() {
        for product in ProductID.allCases {
            let zeilen = product.includes
            XCTAssertFalse(zeilen.isEmpty, "\(product) sagt nicht, was enthalten ist")
            // **Das Bündel ist ausgenommen, und zwar begründet.** Es nennt
            // genau die Stücke, die es ersetzt — die Zahl steht also nicht zur
            // Wahl. Sie zu kürzen hieße, einen Kauf zu verschweigen, den
            // jemand mitbezahlt. Für die Einzelnen bleibt es bei vier.
            let grenze = product == .everything ? ProductID.individually.count : 4
            XCTAssertLessThanOrEqual(zeilen.count, grenze,
                                     "\(product) zählt mehr auf, als jemand überfliegt")
            for zeile in zeilen {
                XCTAssertFalse(zeile.isEmpty)
                XCTAssertLessThanOrEqual(zeile.count, 52,
                                         "Zu lang für eine Zeile: \(zeile)")
                XCTAssertFalse(zeile.hasSuffix("."), "Kein Satzpunkt in einer Liste: \(zeile)")
            }
        }
    }

    /// Das Bündel nennt genau die Stücke, die es ersetzt.
    ///
    /// Sonst steht dort eine Liste, die nicht mit dem übereinstimmt, was
    /// gekauft wird — und das merkt jemand erst nach dem Kauf.
    func testTheBundleListsExactlyThePiecesItReplaces() {
        XCTAssertEqual(ProductID.everything.includes,
                       ProductID.individually.map(\.title))
    }

    /// Was kostenlos bleibt, wird genannt — sonst bemerkt es niemand.
    ///
    /// Der Abgleich zwischen Geräten läuft von selbst und kostet nichts; er
    /// stand deshalb nirgends. Der Export ist Produktprinzip 5 und das
    /// stärkste Argument gegen die Angst, später nicht mehr an die eigenen
    /// Zahlen zu kommen.
    func testTheFreeListNamesSyncAndExport() {
        let frei = ProductID.alwaysFree.joined(separator: " ")
        XCTAssertTrue(frei.contains("iCloud"), "Der Abgleich gehört genannt")
        XCTAssertTrue(frei.contains("Export"), "Der freie Export ist Produktprinzip 5")
        XCTAssertFalse(ProductID.alwaysFree.contains { $0.count > 60 })
    }

    /// **Die Kennungen im Store dürfen sich nie ändern.** Ein umbenanntes
    /// Produkt ist für jeden, der es gekauft hat, ein verlorener Kauf — und
    /// eine Erstattung mit schlechter Bewertung obendrauf.
    func testStoreIdentifiersAreStableAndUnique() {
        var seen: Set<String> = []
        for product in ProductID.allCases {
            XCTAssertTrue(product.storeIdentifier.hasPrefix("de.karjoth.pulsemeter."))
            XCTAssertTrue(seen.insert(product.storeIdentifier).inserted,
                          "Zwei Produkte mit derselben Kennung")
        }
        XCTAssertEqual(ProductID.pdfReport.storeIdentifier, "de.karjoth.pulsemeter.pdfreport")
        XCTAssertEqual(ProductID.everything.storeIdentifier, "de.karjoth.pulsemeter.everything")
    }

    // MARK: - Sprache

    /// Jede Leistung braucht Worte, die auf der Kaufseite stehen können — und
    /// keine, die aus dem Datenmodell stammen (Produktprinzip 6).
    func testEveryProductSpeaksGerman() {
        let forbidden = ["Messstelle", "Zählwerk", "Register", "OBIS", "Entität",
                         "Datensatz", "Synchronisation"]
        for product in ProductID.allCases {
            XCTAssertFalse(product.title.isEmpty)
            XCTAssertFalse(product.explanation.isEmpty)
            XCTAssertNotEqual(product.title, product.rawValue,
                              "Der Bezeichner ist keine Beschriftung")
            for word in forbidden {
                XCTAssertFalse(product.title.contains(word), "\(word) gehört nicht auf den Schirm")
                XCTAssertFalse(product.explanation.contains(word), "\(word) gehört nicht auf den Schirm")
            }
        }
    }

    /// Zum Verkaufsstart gestrichen und deshalb auch nicht zu bewerben:
    /// Foto-Belege und Siri-Kurzbefehle kommen erst mit 1.1
    /// (docs/07-v1-plan.md).
    func testNothingIsPromisedThatDoesNotExistYet() {
        for product in ProductID.allCases {
            let text = product.title + " " + product.explanation
            XCTAssertFalse(text.localizedCaseInsensitiveContains("Foto"))
            XCTAssertFalse(text.localizedCaseInsensitiveContains("Beleg"))
            XCTAssertFalse(text.localizedCaseInsensitiveContains("Siri"))
            XCTAssertFalse(text.localizedCaseInsensitiveContains("Kurzbefehl"))
            XCTAssertFalse(text.localizedCaseInsensitiveContains("Abo"),
                           "Ein Abo kommt erst für Vermieter und wird hier nicht angedeutet")
        }
    }

    // MARK: - Speicherform

    /// Der Bestand wird gesichert und wieder gelesen. Ein umbenannter Fall
    /// wäre ein stiller Verlust bei jedem, der schon gekauft hat.
    func testEntitlementSurvivesStorage() {
        let bestand = Entitlement([.pdfReport, .additionalMeters])
        let zurueck = Entitlement(storageValue: bestand.storageValue)
        XCTAssertEqual(zurueck, bestand)
        XCTAssertTrue(zurueck.owns(.pdfReport))
        XCTAssertFalse(zurueck.owns(.costsAndTariffs))
    }

    /// Die Zeichenkette ist sortiert — sonst ergäbe derselbe Bestand mal die
    /// eine und mal die andere Form, und man sähe nicht, ob sich etwas
    /// geändert hat.
    func testStorageValueIsStable() {
        XCTAssertEqual(Entitlement([.pdfReport, .additionalMeters]).storageValue,
                       Entitlement([.additionalMeters, .pdfReport]).storageValue)
    }

    /// **Ein unbekannter Eintrag darf nicht den ganzen Bestand kosten.** Wer
    /// mit einer neueren Fassung etwas gekauft hat und die ältere startet,
    /// behält den Rest.
    func testUnknownEntriesAreSkippedNotFatal() {
        let bestand = Entitlement(storageValue: "pdfReport,zukunftsprodukt,additionalMeters")
        XCTAssertTrue(bestand.owns(.pdfReport))
        XCTAssertTrue(bestand.owns(.additionalMeters))
        XCTAssertEqual(bestand.owned.count, 2)
    }

    func testNothingOwnedIsTheStartingPoint() {
        XCTAssertFalse(Entitlement.none.ownsAnything)
        XCTAssertEqual(Entitlement(storageValue: "").owned, [])
    }

    /// Gründer, 8. Dezember 2026: noch klarer, dass es eine unverbindliche
    /// Schätzung ist und der Fachbetrieb festlegt.
    func testSwitchPackageSaysItIsAnUnbindingEstimate() {
        let text = ProductID.switchPackage.explanation
        XCTAssertTrue(text.contains("unverbindlich"))
        XCTAssertTrue(text.contains("Fachbetrieb"))
    }
}

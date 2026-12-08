import SwiftUI
import PulseCore
import PulseData
import PulseUI

// MARK: - Wechsel-Paket (0.186.0)
//
// Fünf Ansichten aus `docs/konzepte/wechsel-paket.md`, Abschnitt
// „Bildschirme“: Start, drei Fragen, Ergebnis, Angebot prüfen, Mappe.
//
// **Jede Zahl sagt „geschätzt“.** Gründer am 6. Dezember 2026: Das Paket ist
// eine Hilfe und ein Leitfaden für das Gespräch, keine Berechnung. Wie groß
// die Wärmepumpe sein muss, berechnet und legt der Fachbetrieb fest. Die Sätze
// mit Zahlen kommen deshalb aus `PulseCore` (`headline`, `OfferCheck`), wo
// Tests sie festhalten, und nicht aus dieser Datei.
//
// **Für Laien zuerst** (Gründer, ebenfalls 6. Dezember): vorn ein Satz, kein
// Fachwort außer „kW“. Rechenweg und Kennzahlen stehen unter „Wie kommt die
// Zahl zustande?“ und darin „Für Fachleute“.
//
// **Die Antworten bleiben auf dem Gerät** (`@AppStorage` je Zähler). Ein Feld
// am Haus bräuchte ein neues CloudKit-Schema und einen Deploy in der Konsole;
// drei Knöpfe, die man in zehn Sekunden neu drückt, sind das nicht wert.

/// Der Einstieg im Verlauf, nur bei Gas und Heizöl.
struct WechselPaketZeile: View {

    let oeffnen: () -> Void
    @Environment(Purchase.self) private var purchase

    /// Gas oder Öl, und nicht schon die Wärmepumpe.
    static func passt(_ meter: MeteringPoint) -> Bool {
        (meter.kind == .gas || meter.kind == .heatingOil) && !meter.measuresHeatPump
    }

    var body: some View {
        PulseCard {
            Button(action: oeffnen) {
                HStack(spacing: 10) {
                    Image(systemName: "heat.waves")
                        .accessibilityHidden(true)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(PulseColor.tintInk)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Wie groß muss die Wärmepumpe sein?")
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(PulseColor.ink)
                        Text("Geschätzt aus deinem Verbrauch, als Hilfe fürs Gespräch mit dem Fachbetrieb")
                            .font(PulseText.detail)
                            .foregroundStyle(PulseColor.inkTertiary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 8)
                    if !purchase.allows(.switchPackage) { PriceBadge(product: .switchPackage) }
                    Image(systemName: "chevron.right")
                        .accessibilityHidden(true)
                        .font(.system(.footnote, weight: .semibold))
                        .foregroundStyle(PulseColor.inkTertiary)
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .accessibilityIdentifier("wechsel-paket-zeile")
    }
}

/// Der Hinweis, der vorn steht, farbig hinterlegt (Konzept, Text 2).
private struct SchaetzHinweis: View {
    var body: some View {
        Text("Alle Zahlen hier sind unverbindliche Schätzungen aus deinen Ablesungen. Sie sind keine Planung, keine Beratung und keine rechtsverbindliche Auskunft, und sie sichern nichts zu. Wie groß deine Wärmepumpe sein muss, berechnet und legt allein der Fachbetrieb fest. Für unsere Schätzungen übernehmen wir keine Gewähr.")
            .font(PulseText.detail)
            .foregroundStyle(PulseColor.noticeInk)
            .fixedSize(horizontal: false, vertical: true)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PulseColor.noticeBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityIdentifier("wechsel-hinweis")
    }
}

struct WechselPaketSheet: View {

    let meter: MeteringPoint

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(Purchase.self) private var purchase
    @Environment(Wetter.self) private var wetter

    enum Schritt: Hashable { case fragen, ergebnis, angebot, mappe }

    @State private var pfad: [Schritt] = []
    @State private var kaufblatt: ProductID?
    @State private var ortBlatt = false
    @State private var mehrDazu = false

    @State private var haus: Property?
    @State private var proben: [(range: DayRange, amount: Decimal)] = []
    @State private var umrechnungAngenommen = false
    @State private var strompreis: Decimal = WechselPaketSheet.angenommenerStrompreis
    @State private var strompreisAngenommen = true
    @State private var angebotKW = ""
    @State private var angebotStrom = ""
    @State private var angebotJAZ = ""
    @State private var angebotWaerme = ""

    /// Die Felder bleiben Text, solange jemand tippt: Ein Feld, das bei „3,“
    /// schon zur Zahl 3 würde, nähme das Komma wieder weg.
    private var angebot: OfferCheck.Offer {
        OfferCheck.Offer(kilowatts: Self.lies(angebotKW), electricityKWh: Self.lies(angebotStrom),
                         seasonalPerformance: Self.lies(angebotJAZ), heatKWh: Self.lies(angebotWaerme))
    }

    static func lies(_ text: String) -> Decimal? {
        let t = text.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
        guard !t.isEmpty, let d = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")), d > 0 else { return nil }
        return d
    }

    @AppStorage private var alter: String
    @AppStorage private var ofen: Bool
    @AppStorage private var kalteRaeume: Bool
    /// Leer = aus der Wettertabelle. Für Fachleute änderbar, etwa auf den
    /// Wert aus dem Angebot.
    @AppStorage private var eigeneKaelte: String

    /// Ohne eigenen Stromtarif: ungefähr, was Haushaltsstrom Ende 2026 kostet.
    /// Steht dann als „angenommen“ neben den Euro.
    static let angenommenerStrompreis = Decimal(string: "0.30")!

    init(meter: MeteringPoint) {
        self.meter = meter
        let k = meter.id.uuidString
        _alter = AppStorage(wrappedValue: HeatLoadEstimate.BoilerAge.unknown.rawValue, "wechsel-alter-\(k)")
        _ofen = AppStorage(wrappedValue: false, "wechsel-ofen-\(k)")
        _kalteRaeume = AppStorage(wrappedValue: false, "wechsel-kalt-\(k)")
        _eigeneKaelte = AppStorage(wrappedValue: "", "wechsel-kaelte-\(k)")
    }

    private var antworten: HeatLoadEstimate.Answers {
        HeatLoadEstimate.Answers(boilerAge: HeatLoadEstimate.BoilerAge(rawValue: alter) ?? .unknown,
                                 extraHeater: ofen, coldRooms: kalteRaeume)
    }

    private var eingetrageneKaelte: Decimal? {
        let t = eigeneKaelte.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard let d = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")), d >= -35, d <= 5 else { return nil }
        return d
    }

    private var ergebnis: HeatLoadEstimate.Outcome? {
        let kandidaten = wetter.stationen(fuer: haus?.postalCode)
        guard let tabelle = wetter.tabelle, let erste = kandidaten.first else { return nil }
        return HeatLoadEstimate.estimate(
            samples: proben, station: erste.station.id, kilometres: erste.km,
            table: tabelle, answers: antworten, design: eingetrageneKaelte,
            designFallback: kandidaten.dropFirst().map { (station: $0.station.id, kilometres: $0.km) },
            conversionAssumed: umrechnungAngenommen)
    }

    private var schaetzung: HeatLoadEstimate? {
        if case .estimated(let e) = ergebnis { return e }
        return nil
    }

    var body: some View {
        NavigationStack(path: $pfad) {
            start
                .navigationDestination(for: Schritt.self) { schritt in
                    switch schritt {
                    case .fragen:   fragen
                    case .ergebnis: ergebnisAnsicht
                    case .angebot:  angebotAnsicht
                    case .mappe:    mappeAnsicht
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Fertig") { dismiss() }
                    }
                }
        }
        .sheet(item: $kaufblatt) { UnlockSheet(product: $0) }
        .sheet(isPresented: $ortBlatt) {
            if let haus { WetterOrtBlatt(property: haus, onSaved: laden) }
        }
        .onAppear(perform: laden)
    }

    // MARK: 1. Start

    private var start: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Wie groß muss deine Wärmepumpe sein?")
                    .font(.system(.title2, weight: .bold))
                    .foregroundStyle(PulseColor.ink)
                Text("Zählora schätzt es aus deinem \(brennstoff)verbrauch und dem Wetter an deinem Ort. Damit verstehst du Angebote besser und weißt, was du fragen kannst.")
                    .foregroundStyle(PulseColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                SchaetzHinweis()
                DisclosureGroup("Mehr dazu", isExpanded: $mehrDazu) {
                    VStack(alignment: .leading, spacing: 10) {
                        absatz("Was du hier bekommst",
                               "Eine Schätzung aus deinen eigenen Ablesungen und dem Wetter an deinem Ort. Sie zeigt einen Bereich von bis, weil der Verbrauch der alten Heizung nicht alles über dein Haus verrät.")
                        absatz("Was du hier nicht bekommst",
                               "Keine Heizlastberechnung, wie sie der Fachbetrieb macht, keine Planung, keine Beratung und keine Empfehlung für ein Gerät. Die Zahlen sind keine Zusage, wie groß deine Wärmepumpe sein muss oder was sie im Betrieb kostet. Für Auswahl, Einbau und Förderung zählt allein die Berechnung des Fachbetriebs.")
                        absatz("Wofür die Zahlen nicht taugen",
                               "Nicht als Grundlage für eine Bestellung, einen Vertrag oder einen Förderantrag. Dafür zählt allein die Berechnung des Fachbetriebs.")
                        absatz("Wie gut die Zahlen sind",
                               "So gut wie deine Ablesungen und Angaben. Fehlen Monate, heizt ein Kaminofen mit oder war das Haus zeitweise leer, liegt die Schätzung daneben. Die App sagt dir, wo sie unsicher ist.")
                    }
                    .padding(.top, 8)
                }
                .tint(PulseColor.tintInk)
                .accessibilityIdentifier("wechsel-mehr-dazu")

                hauptKnopf("Verstanden, los geht’s") {
                    if purchase.allows(.switchPackage) { pfad.append(.fragen) } else { kaufblatt = .switchPackage }
                }
                .accessibilityIdentifier("wechsel-los")
            }
            .padding(18)
        }
        .background(PulseColor.ground)
        .navigationTitle("Wechsel-Paket")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: 2. Drei Fragen

    private var fragen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                frage("Wie alt ist deine Heizung?",
                      HeatLoadEstimate.BoilerAge.allCases.map { ($0.label, $0.rawValue) },
                      gewaehlt: alter) { alter = $0 }
                frage("Heizt ein Kaminofen oder etwas anderes mit?",
                      [("Ja", "ja"), ("Nein", "nein")],
                      gewaehlt: ofen ? "ja" : "nein") { ofen = $0 == "ja" }
                frage("Gibt es Räume, die du heute nicht heizt, später aber warm haben willst?",
                      [("Ja", "ja"), ("Nein", "nein")],
                      gewaehlt: kalteRaeume ? "ja" : "nein") { kalteRaeume = $0 == "ja" }

                ortZeile

                hauptKnopf("Schätzen") { pfad.append(.ergebnis) }
                    .accessibilityIdentifier("wechsel-schaetzen")
            }
            .padding(18)
        }
        .background(PulseColor.ground)
        .navigationTitle("Drei Fragen")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Was die App weiß, fragt sie nicht: Der Ort kommt aus der Postleitzahl.
    @ViewBuilder
    private var ortZeile: some View {
        if let s = wetter.station(fuer: haus?.postalCode) {
            Text("Wetter von \(s.station.name), \(s.km) km entfernt.")
                .font(PulseText.caption)
                .foregroundStyle(PulseColor.inkTertiary)
        } else {
            Button {
                ortBlatt = true
            } label: {
                Label("Postleitzahl eintragen, damit Zählora das Wetter an deinem Ort kennt", systemImage: "mappin.and.ellipse")
                    .font(PulseText.detail)
            }
            .disabled(haus == nil)
            .accessibilityIdentifier("wechsel-ort")
        }
    }

    // MARK: 3. Ergebnis

    @ViewBuilder
    private var ergebnisAnsicht: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                switch ergebnis {
                case .estimated(let e)?:
                    ergebnisInhalt(e)
                case .notEnoughReadings(let n)?:
                    leer("Noch zu wenige Ablesungen",
                         n == 0
                         ? "Für die Schätzung braucht Zählora Ablesungen über mindestens einen Sommer und einen Winter, am besten einmal im Monat."
                         : "Zählora hat \(n) Zeiträume mit Ablesungen. Für die Schätzung braucht es mehr, mit Sommer und Winter, am besten einmal im Monat abgelesen.")
                case .weatherMissing?, nil:
                    leer("Das Wetter an deinem Ort fehlt noch",
                         "Trag die Postleitzahl ein. Dann lädt Zählora die Wetterwerte deiner Gegend.")
                    ortZeile
                }
            }
            .padding(18)
        }
        .background(PulseColor.ground)
        .navigationTitle("Ergebnis")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func ergebnisInhalt(_ e: HeatLoadEstimate) -> some View {
        PulseCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(e.headline)
                    .font(.system(.title3, weight: .semibold))
                    .foregroundStyle(PulseColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("wechsel-ergebnis-satz")
                Text("Eine unverbindliche Schätzung, keine Zusage. Die genaue Größe berechnet und legt allein der Fachbetrieb fest. Steht in einem Angebot eine ganz andere Zahl, frag nach.")
                    .font(PulseText.detail)
                    .foregroundStyle(PulseColor.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(15)
        }

        PulseCard {
            HStack(alignment: .top, spacing: 10) {
                Circle()
                    .fill(e.reliability == .fairlyReliable ? PulseColor.favourable : PulseColor.noticeInk)
                    .frame(width: 10, height: 10)
                    .padding(.top, 5)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(e.reliability.word)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(PulseColor.ink)
                    Text(e.reliabilityReason)
                        .font(PulseText.detail)
                        .foregroundStyle(PulseColor.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(15)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("wechsel-verlaesslich")

        PulseCard {
            VStack(alignment: .leading, spacing: 6) {
                let k = e.electricityCost(pricePerKWh: strompreis)
                Text("Strom für die Wärmepumpe kostet dich geschätzt \(WechselText.zahl(k.lower)) bis \(WechselText.zahl(k.upper)) € im Jahr.")
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(PulseColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(strompreisAngenommen
                     ? "Gerechnet mit angenommenen 30 Cent je kWh und einer durchschnittlichen Wärmepumpe. Was es wirklich kostet, hängt vom Gerät, vom Einbau und vom Winter ab."
                     : "Gerechnet mit deinem Strompreis aus Zählora und einer durchschnittlichen Wärmepumpe. Was es wirklich kostet, hängt vom Gerät, vom Einbau und vom Winter ab.")
                    .font(PulseText.caption)
                    .foregroundStyle(PulseColor.inkTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(15)
        }
        .accessibilityIdentifier("wechsel-stromkosten")

        wieZustande(e)

        hauptKnopf("Angebot gegenprüfen") { pfad.append(.angebot) }
            .accessibilityIdentifier("wechsel-angebot")
        zweitKnopf("Mappe für den Fachbetrieb") { pfad.append(.mappe) }
            .accessibilityIdentifier("wechsel-mappe")
    }

    /// Fünf Sätze für Neugierige, darin die Zahlen für Fachleute.
    private func wieZustande(_ e: HeatLoadEstimate) -> some View {
        DisclosureGroup("Wie kommt die Zahl zustande?") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Zählora nimmt deine Ablesungen und schaut, wie kalt es in diesen Wochen an deinem Ort war. Im Sommer heizt du nicht, da bleibt nur warmes Wasser. Im Winter steigt der Verbrauch mit jedem Grad, das es draußen kälter ist. Daraus schätzt Zählora, wie viel dein Haus an einem sehr kalten Tag in deiner Gegend braucht. Weil die alte Heizung nicht alles über dein Haus verrät, kommt ein Bereich heraus und keine einzelne Zahl.")
                    .fixedSize(horizontal: false, vertical: true)
                DisclosureGroup("Für Fachleute") {
                    VStack(alignment: .leading, spacing: 6) {
                        fachZeile("Zeiträume", "\(e.signature.sampleCount), davon \(e.signature.summerSamples) im Sommer und \(e.signature.winterSamples) im Winter")
                        fachZeile("Sockel", "\(WechselText.zahl(e.signature.basePerDay, stellen: 1)) kWh je Tag (Warmwasser, geschätzt)")
                        fachZeile("Steigung", "\(WechselText.zahl(e.signature.perDegreeDay, stellen: 1)) kWh je Kelvin und Tag, Heizgrenze 15 °C")
                        fachZeile("Bestimmtheitsmaß", WechselText.zahl(e.signature.rSquared, stellen: 2))
                        fachZeile("Nutzungsgrad angenommen", "\(WechselText.zahl(e.answers.boilerAge.efficiency * 100)) % ± \(WechselText.zahl(e.answers.boilerAge.spread * 100))")
                        fachZeile("Wärmeverlust geschätzt", "\(WechselText.zahl(e.lossPerKelvin * 1000)) W je Kelvin")
                        fachZeile("Sehr kalte Tage", kaelteQuelle(e))
                        fachZeile("Spanne", "Innen 15 bis 20 °C gegen \(WechselText.zahl(e.designOutdoor, stellen: 1)) °C: \(HeatLoadEstimate.kw(e.displayLower)) bis \(HeatLoadEstimate.kw(e.displayUpper)) kW")
                        fachZeile("Gegenprobe Tabellenmethode", "\(HeatLoadEstimate.kw(e.tableMethod.lower)) bis \(HeatLoadEstimate.kw(e.tableMethod.upper)) kW (Wärme je Jahr ÷ 1.800 bis 1.500 h)")
                        fachZeile("Brennstoff je Jahr", "\(WechselText.zahl(e.annualFuel)) kWh\(e.conversionAssumed ? ", Heizwert angenommen" : "")")
                        HStack {
                            Text("Eigener Wert für sehr kalte Tage")
                            Spacer()
                            TextField("°C", text: $eigeneKaelte)
                                .keyboardType(.numbersAndPunctuation)
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 70)
                                .accessibilityIdentifier("wechsel-eigene-kaelte")
                            Text("°C").foregroundStyle(PulseColor.inkTertiary)
                        }
                        Text("Keine Heizlastberechnung nach DIN EN 12831. Wetter: Deutscher Wetterdienst, CC BY 4.0; Wert für sehr kalte Tage von Zählora aus Tagesmitteln 1995 bis 2012 abgeleitet, kein amtlicher Normwert.")
                            .font(PulseText.caption)
                            .foregroundStyle(PulseColor.inkTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(PulseText.detail)
                    .padding(.top, 6)
                }
                .accessibilityIdentifier("wechsel-fachleute")
            }
            .font(PulseText.detail)
            .foregroundStyle(PulseColor.inkSecondary)
            .padding(.top, 8)
        }
        .tint(PulseColor.tintInk)
        .accessibilityIdentifier("wechsel-wie")
    }

    private func kaelteQuelle(_ e: HeatLoadEstimate) -> String {
        let grad = "\(WechselText.zahl(e.designOutdoor, stellen: 1)) °C"
        switch e.designSource {
        case .entered:
            return "\(grad), selbst eingetragen"
        case .derived(let id, let km):
            let name = wetter.tabelle?.station(id)?.name ?? id
            return "\(grad), aus Tagesmitteln von \(name) (\(km) km)"
        }
    }

    // MARK: 4. Angebot prüfen

    @ViewBuilder
    private var angebotAnsicht: some View {
        Form {
            if let e = schaetzung {
                Section {
                    zahlFeld("Heizleistung", einheit: "kW", wert: $angebotKW,
                             kennung: "wechsel-angebot-kw")
                    zahlFeld("Strom im Jahr", einheit: "kWh", wert: $angebotStrom,
                             kennung: "wechsel-angebot-strom")
                } header: {
                    Text("Aus dem Angebot")
                } footer: {
                    Text("Die Heizleistung steht meist bei „Heizlast“ oder „Leistung bei A−7/W35“, der Strom bei „Jahresstrombedarf“. Was nicht im Angebot steht, lässt du leer.")
                }

                Section("Weitere Zahlen aus dem Angebot") {
                    zahlFeld("Jahresarbeitszahl", einheit: "", wert: $angebotJAZ,
                             kennung: "wechsel-angebot-jaz")
                    zahlFeld("Wärme im Jahr", einheit: "kWh", wert: $angebotWaerme,
                             kennung: "wechsel-angebot-waerme")
                }

                let befunde = OfferCheck.check(angebot, against: e)
                if !befunde.isEmpty {
                    Section {
                        ForEach(Array(befunde.enumerated()), id: \.offset) { _, b in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(b.verdict.label)
                                    .font(.system(.subheadline, weight: .bold))
                                    .foregroundStyle(b.verdict == .fits ? PulseColor.favourable : PulseColor.noticeInk)
                                Text(b.text).fixedSize(horizontal: false, vertical: true)
                                if let q = b.question {
                                    Text("„\(q)“")
                                        .italic()
                                        .foregroundStyle(PulseColor.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    } header: {
                        Text("Gegen unsere Schätzung")
                    } footer: {
                        Text("Zählora vergleicht das Angebot nur mit seiner Schätzung. Ob ein Angebot gut ist, sagt es nicht. Berechnen und festlegen muss das der Fachbetrieb.")
                    }
                    .accessibilityIdentifier("wechsel-befunde")
                }
            }
        }
        .navigationTitle("Angebot prüfen")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func zahlFeld(_ titel: String, einheit: String, wert text: Binding<String>, kennung: String) -> some View {
        HStack {
            Text(titel)
            Spacer()
            TextField("leer", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 110)
                .accessibilityLabel("\(titel) \(einheit)")
                .accessibilityIdentifier(kennung)
            if !einheit.isEmpty {
                Text(einheit).foregroundStyle(PulseColor.inkTertiary).accessibilityHidden(true)
            }
        }
    }

    // MARK: 5. Mappe

    @ViewBuilder
    private var mappeAnsicht: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let e = schaetzung {
                    let mappe = WechselMappe(schaetzung: e, angebot: angebot, proben: proben,
                                             postleitzahl: haus?.postalCode, brennstoff: brennstoff,
                                             kaelte: kaelteQuelle(e), heute: Date())
                    Text("Drei Seiten für den Fachbetrieb: vorn das Wichtigste in einfachen Worten, dahinter deine Ablesungen, der Rechenweg und die Fragen aus dem Angebot. Name, Adresse und Telefon stehen nicht drin.")
                        .foregroundStyle(PulseColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    SchaetzHinweis()
                    WechselMappeSeite(mappe: mappe, seite: 0)
                        .frame(width: ReportPaper.pageWidth, height: ReportPaper.pageHeight)
                        .scaleEffect(0.5, anchor: .topLeading)
                        .frame(width: ReportPaper.pageWidth / 2, height: ReportPaper.pageHeight / 2, alignment: .topLeading)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(PulseColor.hairlineStrong))
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                    ShareLink(item: WechselMappeDatei(mappe: mappe),
                              preview: SharePreview(WechselMappeDatei.dateiname)) {
                        Label("Mappe teilen oder sichern", systemImage: "square.and.arrow.up")
                            .font(.system(.body, weight: .semibold))
                            .foregroundStyle(PulseColor.onAccent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(PulseColor.tint, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .accessibilityIdentifier("wechsel-mappe-teilen")
                }
            }
            .padding(18)
        }
        .background(PulseColor.ground)
        .navigationTitle("Mappe")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Bausteine

    private var brennstoff: String { meter.kind == .heatingOil ? "Heizöl" : "Gas" }

    private func absatz(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(titel).font(.system(.subheadline, weight: .semibold)).foregroundStyle(PulseColor.ink)
            Text(text).font(PulseText.detail).foregroundStyle(PulseColor.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func fachZeile(_ titel: String, _ wert: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(titel).font(PulseText.caption).foregroundStyle(PulseColor.inkTertiary)
            Text(wert).foregroundStyle(PulseColor.ink).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private func leer(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titel).font(.system(.headline)).foregroundStyle(PulseColor.ink)
            Text(text).foregroundStyle(PulseColor.inkSecondary).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityIdentifier("wechsel-leer")
    }

    /// Große Knöpfe: Die Fragen sollen auch mit zittriger Hand gehen.
    private func frage(_ titel: String, _ wahl: [(String, String)], gewaehlt: String,
                       setzen: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel)
                .font(.system(.headline))
                .foregroundStyle(PulseColor.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                ForEach(wahl.indices, id: \.self) { k in
                    let (text, wert) = wahl[k]
                    let an = wert == gewaehlt
                    Button { setzen(wert) } label: {
                        Text(text)
                            .font(.system(.body, weight: .semibold))
                            .foregroundStyle(an ? PulseColor.onAccent : PulseColor.ink)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(an ? PulseColor.tint : PulseColor.surface,
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(an ? .clear : PulseColor.hairlineStrong, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(an ? .isSelected : [])
                }
            }
        }
    }

    private func hauptKnopf(_ titel: String, _ tun: @escaping () -> Void) -> some View {
        Button(action: tun) {
            Text(titel)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(PulseColor.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(PulseColor.tint, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func zweitKnopf(_ titel: String, _ tun: @escaping () -> Void) -> some View {
        Button(action: tun) {
            Text(titel)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(PulseColor.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(PulseColor.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(PulseColor.hairlineStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: Daten

    private func laden() {
        let repository = PulseRepository(context: context)
        haus = (try? repository.properties())?.first { $0.id == meter.propertyID }
        let readings = (try? repository.readings(for: meter)) ?? []
        let tarife = (try? repository.tariffs(for: meter.id)) ?? []
        let einheit = meter.primaryRegister?.unit ?? meter.kind.defaultUnit
        let umrechnung = tarife.max(by: { $0.validFrom < $1.validFrom })?.gasConversion
        let faktor = HeatLoadEstimate.kWhPerUnit(einheit, conversion: umrechnung)
        umrechnungAngenommen = faktor?.assumed ?? true
        let heute = CalendarDay.containing(Date(), in: .current)
        proben = faktor.map {
            HeatLoadEstimate.samples(meteringPoint: meter, readings: readings,
                                     kWhPerUnit: $0.factor, today: heute)
        } ?? []

        // Strompreis: der jüngste Preis eines Stromzählers, der in kWh
        // abrechnet. Einspeisung zählt nicht, die Wärmepumpe bezieht.
        let strom = ((try? repository.meteringPoints()) ?? []).filter { $0.kind == .electricity }
        // In Schritten mit festen Typen: Als eine Kette mit Decimal-Literalen
        // brach der Compiler ab („unable to type-check … in reasonable time“).
        var preise: [Tariff] = []
        for zaehler in strom {
            let tarife: [Tariff] = (try? repository.tariffs(for: zaehler.id)) ?? []
            for t in tarife where t.billingUnit == .kilowattHour {
                let p: Decimal = t.pricePerUnit
                if p > Decimal(0) && p < Decimal(2) { preise.append(t) }
            }
        }
        if let p = preise.max(by: { $0.validFrom < $1.validFrom }) {
            strompreis = p.pricePerUnit; strompreisAngenommen = false
        } else {
            strompreis = Self.angenommenerStrompreis; strompreisAngenommen = true
        }
        Task { await wetter.aktualisieren(postleitzahl: haus?.postalCode) }
    }
}

/// Zahlen mit deutschem Komma und Tausenderpunkt, mit höchstens so vielen
/// Nachkommastellen wie nötig.
enum WechselText {
    static func zahl(_ wert: Decimal, stellen: Int = 0) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.numberStyle = .decimal
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = stellen
        return f.string(from: NSDecimalNumber(decimal: wert)) ?? "\(wert)"
    }
}

// MARK: - Mappe als PDF

/// Was in die Mappe kommt. Bewusst ohne Name, Adresse, E-Mail und Telefon
/// (Konzept, Abschnitt „Mappe“): Die Postleitzahl reicht für das Wetter.
struct WechselMappe: Sendable {
    let schaetzung: HeatLoadEstimate
    let angebot: OfferCheck.Offer
    let proben: [(range: DayRange, amount: Decimal)]
    let postleitzahl: String?
    let brennstoff: String
    let kaelte: String
    let heute: Date

    var datum: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateStyle = .long
        return f.string(from: heute)
    }

    /// Fragen aus der Gegenprobe, sonst die Standardfragen.
    var fragen: [String] {
        let aus = OfferCheck.check(angebot, against: schaetzung).compactMap(\.question)
        let bereich = "\(HeatLoadEstimate.kw(schaetzung.displayLower)) bis \(HeatLoadEstimate.kw(schaetzung.displayUpper)) kW"
        let standard = [
            "Aus meinem Verbrauch geschätzt komme ich auf etwa \(bereich). Mit welcher Heizlast rechnen Sie, und haben Sie sie raumweise berechnet?",
            "Mit welcher Vorlauftemperatur rechnen Sie an sehr kalten Tagen, und reichen meine Heizkörper dafür?",
            "Wie viele Stunden im Jahr läuft voraussichtlich der elektrische Heizstab?",
            "Unter welchen Annahmen ist die Jahresarbeitszahl gerechnet?"
        ]
        return aus + standard
    }

    static let fuss = "Unverbindliche Schätzung aus gemessenem Verbrauch, erstellt mit Zählora. Keine Heizlastberechnung nach DIN EN 12831, keine Planung, keine rechtsverbindliche Auskunft. Nur eine Hilfe; die Heizlast berechnet und legt allein der Fachbetrieb fest. Ohne Gewähr."
}

/// Eine A4-Seite der Mappe. Drei Seiten: auf einen Blick, Ablesungen und
/// Rechenweg, Fragen.
struct WechselMappeSeite: View {
    let mappe: WechselMappe
    let seite: Int

    static let seiten = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mappe für den Fachbetrieb").font(.system(size: 20, weight: .bold))
                Spacer()
                Text("Seite \(seite + 1) von \(Self.seiten)").font(.system(size: 9))
            }
            Text("Erstellt mit Zählora am \(mappe.datum)").font(.system(size: 9)).foregroundStyle(.secondary)
            Divider()
            switch seite {
            case 0: aufEinenBlick
            case 1: rechenweg
            default: fragenSeite
            }
            Spacer(minLength: 0)
            Divider()
            Text(WechselMappe.fuss).font(.system(size: 8)).foregroundStyle(.secondary)
        }
        .foregroundStyle(.black)
        .padding(40)
        .frame(width: ReportPaper.pageWidth, height: ReportPaper.pageHeight, alignment: .topLeading)
        .background(.white)
    }

    private var e: HeatLoadEstimate { mappe.schaetzung }

    private var aufEinenBlick: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(e.headline).font(.system(size: 15, weight: .semibold))
            zeile("Heizung bisher", "\(mappe.brennstoff), \(e.answers.boilerAge.label.lowercased())")
            if let plz = mappe.postleitzahl { zeile("Postleitzahl", plz) }
            zeile("Zeiträume mit Ablesungen", zeitraum)
            zeile("Wärme im Jahr, geschätzt", "etwa \(WechselText.zahl(HeatLoadEstimate.hundred(e.annualHeat))) kWh")
            zeile("Warmwasser, geschätzt", "etwa \(WechselText.zahl(e.signature.basePerDay * 365 * e.answers.boilerAge.efficiency)) kWh im Jahr")
            zeile("Verlässlichkeit", "\(e.reliability.word). \(e.reliabilityReason)")
            if e.answers.extraHeater { zeile("Hinweis", "Ein Kaminofen oder etwas anderes heizt mit.") }
            if e.answers.coldRooms { zeile("Hinweis", "Einige Räume werden heute nicht geheizt.") }
            Text("Diese Mappe fasst gemessene Verbräuche und eine daraus abgeleitete Schätzung der Heizlast zusammen. Grundlage sind die Ablesungen und Angaben der Bewohner und Monatswerte des Deutschen Wetterdienstes (CC BY 4.0). Die Schätzung ist keine Heizlastberechnung nach DIN EN 12831, keine Planung und keine rechtsverbindliche Auskunft; sie sichert keine Eigenschaft zu. Sie dient nur als Hilfe für das Gespräch. Heizlast und Größe der Wärmepumpe berechnet und legt allein der Fachbetrieb fest. Alle Angaben sind unverbindliche Schätzwerte, ohne Gewähr.")
                .font(.system(size: 10))
                .padding(10)
                .background(Color(white: 0.94))
        }
    }

    private var zeitraum: String {
        guard let a = mappe.proben.first?.range.start, let b = mappe.proben.last?.range.end else { return "keine" }
        return "\(mappe.proben.count), \(HeizungsText.tag(a)) bis \(HeizungsText.tag(b))"
    }

    private var rechenweg: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ablesungen").font(.system(size: 13, weight: .semibold))
            ForEach(Array(mappe.proben.suffix(24).enumerated()), id: \.offset) { _, p in
                HStack {
                    Text(HeizungsText.spanne(p.range)).font(.system(size: 9))
                    Spacer()
                    Text("\(WechselText.zahl(p.amount)) kWh").font(.system(size: 9).monospacedDigit())
                }
            }
            Text("Rechenweg").font(.system(size: 13, weight: .semibold)).padding(.top, 6)
            Group {
                Text("1. Verbrauch je Zeitraum in kWh\(e.conversionAssumed ? " (Heizwert angenommen)" : "").")
                Text("2. Ausgleichsgerade gegen Heizgradtage über 15 °C: Sockel \(WechselText.zahl(e.signature.basePerDay, stellen: 1)) kWh/Tag, Steigung \(WechselText.zahl(e.signature.perDegreeDay, stellen: 1)) kWh/(K·d), Bestimmtheitsmaß \(WechselText.zahl(e.signature.rSquared, stellen: 2)).")
                Text("3. Nutzungsgrad angenommen \(WechselText.zahl(e.answers.boilerAge.efficiency * 100)) % ± \(WechselText.zahl(e.answers.boilerAge.spread * 100)); Wärmeverlust geschätzt \(WechselText.zahl(e.lossPerKelvin * 1000)) W/K.")
                Text("4. Sehr kalte Tage: \(mappe.kaelte). Von Zählora aus DWD-Tagesmitteln 1995 bis 2012 abgeleitet, kein amtlicher Normwert.")
                Text("5. Spanne: Innen 15 bis 20 °C, ergibt \(HeatLoadEstimate.kw(e.displayLower)) bis \(HeatLoadEstimate.kw(e.displayUpper)) kW. Gegenprobe Tabellenmethode (Wärme ÷ 1.800 bis 1.500 h): \(HeatLoadEstimate.kw(e.tableMethod.lower)) bis \(HeatLoadEstimate.kw(e.tableMethod.upper)) kW.")
            }
            .font(.system(size: 10))
        }
    }

    private var fragenSeite: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Fragen an Sie").font(.system(size: 13, weight: .semibold))
            ForEach(Array(mappe.fragen.enumerated()), id: \.offset) { k, f in
                Text("\(k + 1). \(f)").font(.system(size: 11))
            }
        }
    }

    private func zeile(_ titel: String, _ wert: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(titel).font(.system(size: 9)).foregroundStyle(.secondary)
            Text(wert).font(.system(size: 11))
        }
    }
}

/// Die Mappe als Datei fürs Teilen-Blatt. Entsteht auf dem Gerät, erst wenn
/// jemand teilt.
struct WechselMappeDatei: Transferable, Sendable {
    let mappe: WechselMappe

    static let dateiname = "Zählora-Mappe-Wärmepumpe.pdf"

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .pdf) { datei in
            await MainActor.run { datei.pdf() }
        }
        .suggestedFileName(dateiname)
    }

    @MainActor
    func pdf() -> Data {
        let sammler = NSMutableData()
        guard let consumer = CGDataConsumer(data: sammler as CFMutableData) else { return Data() }
        var box = CGRect(x: 0, y: 0, width: ReportPaper.pageWidth, height: ReportPaper.pageHeight)
        guard let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { return Data() }
        for seite in 0..<WechselMappeSeite.seiten {
            let renderer = ImageRenderer(content: WechselMappeSeite(mappe: mappe, seite: seite))
            renderer.proposedSize = ProposedViewSize(width: ReportPaper.pageWidth, height: ReportPaper.pageHeight)
            renderer.render { _, zeichne in
                context.beginPDFPage(nil)
                zeichne(context)
                context.endPDFPage()
            }
        }
        context.closePDF()
        return sammler as Data
    }
}

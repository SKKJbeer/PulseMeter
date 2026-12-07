import SwiftUI
import SwiftData
import PulseCore
import PulseData
import PulseUI
import UniformTypeIdentifiers

/// Der Verlauf: ein Zähler, ein Zeitraum.
///
/// Bewusst kein Übersichtsschirm mit allen Zählern gleichzeitig — kWh und m³
/// lassen sich nicht addieren, und ein Diagramm, das es doch tut, ist eine
/// Lüge. Wer vergleichen will, wählt einen Zähler (docs/03-ux-konzept.md).
struct HistoryView: View {

    /// Ein Zähler, den die Übersicht hier sehen möchte.
    ///
    /// Wird beim Übernehmen auf `nil` gesetzt — der Wunsch gilt einmal. Sonst
    /// überschriebe er jede spätere eigene Wahl des Nutzers, sobald er den Tab
    /// wechselt.
    @Binding var zeige: MeteringPoint.ID?

    init(zeige: Binding<MeteringPoint.ID?> = .constant(nil)) {
        _zeige = zeige
    }

    @Environment(\.modelContext) private var context
    @Environment(Purchase.self) private var purchase
    @Environment(Datenstand.self) private var datenstand
    @Environment(Wetter.self) private var wetter

    /// Die zwölf Monate des gezeigten Jahres.
    struct Jahresmonate {
        let jahr: Int
        let spalten: [PeriodBars.Column]
        /// Ein Satz über die Verteilung — oder keiner, wenn es nichts zu
        /// verteilen gibt.
        let treiber: String?
    }

    @State private var meters: [MeteringPoint] = []

    /// Welcher Kauf auf dem Blatt steht — und `nil`, solange keins offen ist.
    ///
    /// **Vorher standen hier zwei Zustände nebeneinander**: ein Schalter „Blatt
    /// auf" und daneben ein Produkt, das der Tipp erst setzen musste. Beide
    /// wurden im selben Atemzug geschrieben, und das Blatt ging mit dem alten
    /// Produkt auf — mit dem Bericht, den hier niemand anbietet. Auf dem Schirm
    /// sah man den falschen Kauf, die Prüfung sah eine Leiste, die nie kam, und
    /// gemeldet hat sie am Ende etwas ganz anderes: Ihr zweiter Tipp lief gegen
    /// das offene Blatt und klang wie „die Zeile ist nicht antippbar".
    ///
    /// Ein Zustand kann nicht mit sich selbst aus dem Takt geraten. Der
    /// Prototyp hat es die ganze Zeit so gemacht — dort steht das Produkt am
    /// Knopf (`data-unlock`), nicht in einer Merkstelle daneben.
    @State private var paywallProdukt: ProductID?
    /// 1.10: Das Haus des gewählten Zählers, wegen seiner Postleitzahl.
    @State private var haus: Property?
    /// 1.10: Ganze Sommermonate, für den Verbrauch ohne Heizen.
    @State private var sommerMonate: [(range: DayRange, amount: Decimal)] = []
    @State private var ortBlatt = false
    @State private var wechselPaket = false
    @State private var selectedMeterID: MeteringPoint.ID?
    @State private var granularity: PeriodEngine.Granularity = .month
    @State private var buckets: [PeriodEngine.Bucket] = []
    @State private var previousYear: [PeriodEngine.Bucket] = []
    @State private var selectedSlot: Int?
    @State private var jahresmonate: Jahresmonate?
    /// Auswahl **innerhalb** der Monatskarte, unabhängig von der des
    /// Hauptdiagramms: Dort ist ein Jahr gewählt, hier ein Monat darin.
    @State private var monatWahl: Int?
    @State private var comparison: PeriodEngine.SlotComparison?
    @State private var readings: [Reading] = []
    @State private var showingReadings = false
    @State private var showingReport = false
    // Der Schalter nur für das Bild der Tabelle in großer Schrift. Ohne ihn
    // gab es davon keines, und die Tabelle ist die Stelle, an der eine feste
    // Spaltenbreite auf wachsende Schrift trifft.
    @State private var mode: Mode = Startschalter.gesetzt("-pulse-verlauf-tabelle") ? .table : .chart
    @State private var metric: Metric = .quantity
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    /// Die Wertspalte der Tabelle, mit der Schrift gewachsen. Bis 0.117.2
    /// stand sie fest auf 108 Punkt, während die Zahl darin mitwuchs.
    @ScaledMetric(relativeTo: .subheadline) private var wertspalte: CGFloat = 108
    @State private var tariffs: [Tariff] = []
    /// Kosten je Abschnitt, nach ``PeriodEngine/Bucket/id``.
    @State private var costs: [String: Money] = [:]
    @State private var problem: String?
    /// Der Bericht für den voreingestellten Zeitraum — gerechnet, nicht
    /// gezeichnet. Siehe ``recomputeReport``.
    @State private var bericht: ReportBuilder.Report?
    /// Was im laufenden Abschnitt voraussichtlich zusammenkommt. `nil`, sobald
    /// der Abschnitt abgeschlossen ist oder nichts vorliegt, worauf sich eine
    /// Hochrechnung stützen ließe.
    @State private var vorschau: ForecastEngine.Forecast?
    /// Was im ganzen Jahr voraussichtlich zusammenkommt, auch wenn Monat oder
    /// Quartal eingestellt ist. Beim Jahr ist es dieselbe Zahl wie
    /// ``vorschau`` und wird deshalb nicht noch einmal gezeigt.
    @State private var jahresvorschau: ForecastEngine.Forecast?

    /// Menge oder Geld.
    ///
    /// Nur in der Tabelle, nicht im Diagramm: Ein Balken, der mal kWh und mal
    /// Euro bedeutet, sieht in beiden Fällen gleich aus — die Verwechslung
    /// wäre eingebaut. In einer Tabelle steht die Einheit in der Kopfzeile.
    enum Metric: Hashable { case quantity, cost }

    /// Diagramm oder alle Zahlen.
    ///
    /// Die Tabelle ist ein Ziel, keine Eingangstür: Wer Verbrauch ernsthaft
    /// verfolgt, will irgendwann alle Zahlen nebeneinander — nur eben nicht
    /// beim Öffnen der App (docs/03-ux-konzept.md).
    enum Mode: Hashable { case chart, table }

    private var today: CalendarDay { CalendarDay.containing(Date(), in: .current) }
    private var meter: MeteringPoint? { meters.first { $0.id == selectedMeterID } }
    private var register: Register? { meter?.primaryRegister }
    private var accent: Color { PulseColor.resource(meter?.appearance.colorToken ?? "amber") }
    /// Dieselbe Farbe für Text. Eine Fläche darf leuchten, eine Zahl in
    /// Fußnotengröße muss lesbar bleiben.
    private var accentInk: Color { PulseColor.resourceInk(meter?.appearance.colorToken ?? "amber") }
    private var unit: String { register?.unit.symbol ?? "" }

    /// Namen der Zählwerke — nur bei einem Zähler, der mehr als eine Zahl
    /// führt. Sonst bleibt die Liste, wie sie war.
    private var registerLabels: [Register.ID: String] {
        guard let meter, meter.registers.count > 1 else { return [:] }
        return Dictionary(uniqueKeysWithValues: meter.registers.compactMap { register in
            register.label.map { (register.id, $0) }
        })
    }

    var body: some View {
        NavigationStack {
            // **Der `GeometryReader` misst das Fenster, nicht das Gerät.**
            //
            // Die Größenklasse reicht hier nicht: `.regular` sagt nur „kein
            // Telefon" und gilt für die 710 Punkte der Detailspalte im
            // Hochformat genauso wie für die 1050 im Querformat. In der einen
            // Lage lohnen zwei Spalten, in der anderen nicht. Die Begründung
            // im Ganzen steht bei ``WideLayout``.
            GeometryReader { geometrie in
                let breite = geometrie.size.width
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let problem {
                            StatusBanner(tone: .notice, message: AttributedString(problem))
                        } else if meters.isEmpty {
                            emptyState
                        } else {
                            // Die zwei Wähler bleiben quer über die ganze
                            // Breite: Sie gehören zu beiden Spalten, und eine
                            // Auswahl, die nur über der halben Ansicht steht,
                            // sieht aus, als gälte sie auch nur dort.
                            //
                            // **Oben nur Zähler und Zeitraum, seit 1.8.** „Diagramm
                            // / Alle Zahlen" war die dritte Reihe; jetzt steht er
                            // bei dem, was er umschaltet (``buehne``).
                            meterPicker
                            granularityPicker
                                .frame(maxWidth: WideLayout.controlWidth(breite) ?? .infinity,
                                       alignment: .leading)

                            if WideLayout.splits(breite) {
                                HStack(alignment: .top, spacing: WideLayout.gutter) {
                                    VStack(alignment: .leading, spacing: 16) {
                                        buehne(breite)
                                    }
                                    VStack(alignment: .leading, spacing: 16) {
                                        leiste
                                    }
                                    .frame(width: WideLayout.railWidth)
                                }
                            } else {
                                buehne(breite)
                                leiste
                            }
                        }
                    }
                    .padding(.horizontal, WideLayout.margin(breite))
                    .padding(.bottom, 28)
                }
                .background(PulseColor.ground)
                .navigationTitle("Verlauf")
                .onAppear {
                    load()
                    uebernimmWunsch()
                    // Nur für die Bildschirmfotos: `simctl` kann nicht tippen, und
                    // ein Dokument, das niemand ansieht, ist ein Dokument, in dem
                    // sich ein Fehler beliebig lange hält.
                    if Startschalter.gesetzt("-pulse-bericht") {
                        showingReport = true
                    }
                }
                // Beim ersten Mal ist der Verlauf noch gar nicht gebaut, dann
                // greift `onAppear`. Beim zweiten Mal steht er schon und bekommt
                // nur den neuen Wunsch — deshalb beide Wege.
                .onChange(of: zeige) { _, _ in uebernimmWunsch() }
                // Auch wenn die Änderung woanders passiert ist: Ein Stand, der auf
                // der Übersicht eingetragen wurde, gehört in dieselbe Reihe wie
                // einer aus der Ablesungsliste hier.
                .onChange(of: datenstand.version) { _, _ in load() }
                .sheet(isPresented: $showingReport) {
                    ReportView()
                }
                .sheet(isPresented: $showingReadings) {
                    ReadingsList(readings: readings, unit: unit,
                                 fractionDigits: register?.fractionDigits ?? 1,
                                 labels: registerLabels,
                                 meteringPoint: meter,
                                 onChanged: {
                                     // Neu laden statt nur neu rechnen: Die Liste
                                     // hat gerade den Bestand geändert, und
                                     // `readings` hängt an ihm. Über den Datenstand
                                     // und nicht mit `load()`, damit die Übersicht
                                     // und die Zählerliste dieselbe Meldung
                                     // bekommen.
                                     datenstand.geaendert()
                                 })
                }
                .sheet(item: $paywallProdukt) { produkt in
                    UnlockSheet(product: produkt)
                }
                .sheet(isPresented: $ortBlatt) {
                    if let haus {
                        WetterOrtBlatt(property: haus, onSaved: { datenstand.geaendert() })
                    }
                }
                .sheet(isPresented: $wechselPaket) {
                    if let meter { WechselPaketSheet(meter: meter) }
                }
            }
        }
    }

    // MARK: - Die zwei Spalten

    /// Die Bühne: das eine, wofür der Schirm da ist.
    ///
    /// Im Diagrammbetrieb das Diagramm und darunter, was den angetippten
    /// Abschnitt erklärt: in der Jahresansicht dessen Monate, sonst der
    /// Vergleich mit den Vorjahren.
    ///
    /// **Die Gegenüberstellung steht bei ihrem Diagramm und nicht in der
    /// Leiste.** Sie gehört zu dem Balken, den jemand gerade angetippt hat;
    /// eine Karte, die auf einen Tipp hin am anderen Rand des Fensters
    /// erscheint, wird nicht als Antwort darauf gelesen.
    @ViewBuilder
    private func buehne(_ breite: CGFloat) -> some View {
        if buckets.isEmpty {
            noHistoryYet
        } else if mode == .chart {
            chartCard(breite)
            modePicker
                .frame(maxWidth: WideLayout.controlWidth(breite) ?? .infinity, alignment: .leading)
            if granularity == .year {
                if let jahresmonate {
                    jahresmonateCard(jahresmonate, breite: breite)
                }
            } else if let comparison {
                comparisonCard(comparison)
            }
        } else {
            modePicker
                .frame(maxWidth: WideLayout.controlWidth(breite) ?? .infinity, alignment: .leading)
            if !tariffs.isEmpty { metricPicker }
            tableCard
        }
    }

    /// Die Leiste: alles, was das Diagramm begleitet.
    ///
    /// Zeilen aus einem Wort und einem Pfeil. Über die ganze Breite eines
    /// Tablets gezogen sahen sie aus wie ein Fehler im Aufbau; in 360 Punkten
    /// sehen sie aus wie eine Liste.
    ///
    /// Schmal steht dasselbe untereinander, und zwar in genau der Reihenfolge,
    /// die vorher galt — an der Abfolge ändert die Aufteilung nichts.
    @ViewBuilder
    private var leiste: some View {
        if !buckets.isEmpty { exportRow }
        kostenSperre
        reportRow
        // 0.186.0: Wechsel-Paket. Nur bei Gas und Heizöl, und dort, wo
        // jemand seinen Verbrauch ansieht: Aus genau diesem Verbrauch
        // entsteht die Schätzung.
        if let meter, WechselPaketZeile.passt(meter) {
            WechselPaketZeile { wechselPaket = true }
        }
        readingsRow
    }

    // MARK: - Bausteine

    private var emptyState: some View {
        PulseCard {
            VStack(spacing: 10) {
                Image(systemName: "chart.bar")
                    .accessibilityHidden(true)
                    .font(.system(size: 30))
                    .foregroundStyle(PulseColor.inkTertiary)
                Text("Noch nichts zu zeigen")
                    .font(PulseText.cardTitle)
                    .foregroundStyle(PulseColor.ink)
                Text("Sobald ein Zähler zweimal abgelesen wurde, entsteht hier ein Verlauf.")
                    .font(PulseText.detail)
                    .foregroundStyle(PulseColor.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(22)
            .frame(maxWidth: .infinity)
        }
    }

    /// Ein Zähler mit weniger als zwei Ablesungen hat keinen Verlauf.
    ///
    /// Vorher stand hier ein Diagramm ohne Balken und darüber „0 m³" — eine
    /// Zahl, die aussieht wie eine Messung und keine ist. Der Fall trat bis
    /// 0.16 nie auf, weil jeder Zähler mit zwei Jahren Historie angelegt
    /// wurde; für einen neuen Nutzer ist er der Normalfall.
    private var noHistoryYet: some View {
        PulseCard {
            VStack(spacing: 10) {
                Image(systemName: "chart.bar")
                    .accessibilityHidden(true)
                    .font(.system(size: 28))
                    .foregroundStyle(PulseColor.inkTertiary)
                Text(readings.isEmpty ? "Noch keine Ablesung" : "Erst eine Ablesung")
                    .font(PulseText.cardTitle)
                    .foregroundStyle(PulseColor.ink)
                Text(readings.isEmpty
                     ? "Trag den ersten Stand ein — auf der Übersicht."
                     : "Ein Verbrauch ergibt sich aus zwei Ablesungen. Sobald die zweite da ist, steht hier der Verlauf.")
                    .font(PulseText.detail)
                    .foregroundStyle(PulseColor.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(22)
            .frame(maxWidth: .infinity)
        }
    }

    private var meterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(meters) { point in
                    let chosen = point.id == selectedMeterID
                    let tint = PulseColor.resource(point.appearance.colorToken)
                    Button {
                        selectedMeterID = point.id
                        selectedSlot = nil
                        recompute()
                    } label: {
                        Text(point.name)
                            .font(.system(.subheadline, weight: .medium))
                            .foregroundStyle(chosen ? tint : PulseColor.inkSecondary)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 7)
                            .background(chosen ? tint.opacity(0.13) : PulseColor.surface, in: Capsule())
                            .overlay(
                                Capsule().stroke(chosen ? tint.opacity(0.4) : PulseColor.hairlineStrong,
                                                 lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    // Ohne diese Angabe liest VoiceOver alle Zähler gleich vor,
                    // und der gewählte ist nicht zu erkennen — die Farbe allein
                    // sagt niemandem etwas, der sie nicht sieht.
                    .accessibilityAddTraits(chosen ? [.isSelected] : [])
                }
            }
            .padding(.vertical, 1)
        }
        .accessibilityLabel("Zähler auswählen")
    }

    private var granularityPicker: some View {
        Picker("Zeitraum", selection: $granularity) {
            Text("Monat").tag(PeriodEngine.Granularity.month)
            Text("Quartal").tag(PeriodEngine.Granularity.quarter)
            Text("Jahr").tag(PeriodEngine.Granularity.year)
        }
        .pickerStyle(.segmented)
        .onChange(of: granularity) { _, _ in
            selectedSlot = nil
            recompute()
        }
    }

    private var modePicker: some View {
        Picker("Darstellung", selection: $mode) {
            Text("Diagramm").tag(Mode.chart)
            Text("Alle Zahlen").tag(Mode.table)
        }
        .pickerStyle(.segmented)
    }

    private var metricPicker: some View {
        Picker("Einheit", selection: $metric) {
            Text("Menge").tag(Metric.quantity)
            Text("Kosten").tag(Metric.cost)
        }
        .pickerStyle(.segmented)
    }

    private var tabelleGestapelt: Bool { schriftgroesse.isAccessibilitySize }

    private var tabellenEinheit: some View {
        Text("in \(unit)")
            .textCase(nil)
            .font(PulseText.caption)
    }

    private var abschnittName: String {
        switch granularity {
        case .month: return "Monat"
        case .quarter: return "Quartal"
        case .year: return "Jahr"
        }
    }

    private var tableCard: some View {
        PulseCard {
            VStack(spacing: 0) {
                // **Gestapelt eine Überschrift statt zwei.** Nebeneinander
                // bekam in größter Schrift jede Spalte die halbe Breite, und
                // auf dem iPhone SE stand „VER-" über „BRAUC" über „H"
                // (Lauf 455). Wenn der Wert unter dem Zeitraum steht, gibt es
                // keine Spalten mehr, die zu benennen wären; es gibt nur noch
                // die Frage, was die Zeilen zeigen.
                //
                // **Die Einheit steht darunter, nicht in Versalien.** Bis
                // 0.118.0 stand in der Tabelle „290" ohne „kWh", in keiner
                // Zeile und nicht im Kopf; der Entwurf sagte es in einem Satz
                // unter der Tabelle. Im Kopf gehört sie hin, aber ohne die
                // Großschreibung des Kopfes: Aus „kWh" würde sonst „KWH". Bei
                // Kosten steht das Euro schon an jeder Zahl.
                Group {
                    if tabelleGestapelt {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(metric == .cost ? "Kosten" : "Verbrauch") je \(abschnittName)")
                            if metric != .cost, !unit.isEmpty { tabellenEinheit }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        HStack(alignment: .bottom) {
                            Text("Zeitraum")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(metric == .cost ? "Kosten" : "Verbrauch")
                                if metric != .cost, !unit.isEmpty { tabellenEinheit }
                            }
                            .frame(width: wertspalte, alignment: .trailing)
                        }
                    }
                }
                .font(PulseText.sectionLabel)
                .foregroundStyle(PulseColor.inkTertiary)
                .textCase(.uppercase)
                // Eine Kopfzeile ist ein Satz über die Spalten, keine zwei
                // Wörter hintereinander.
                .accessibilityElement(children: .combine)
                .padding(.horizontal, 15)
                .padding(.top, 14)
                .padding(.bottom, 8)

                ForEach(buckets) { bucket in
                    Divider().overlay(PulseColor.hairline)
                    // **Bei sehr großer Schrift untereinander.** Eine Spalte,
                    // die mit der Schrift wächst, wäre in der größten Stufe
                    // über 300 Punkt breit, also breiter als der Platz auf
                    // einem iPhone SE. Dann steht der Wert unter dem Zeitraum.
                    let zeile = tabelleGestapelt
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                        : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
                    zeile {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(slotName(bucket))
                                .font(PulseText.detail)
                                .foregroundStyle(PulseColor.ink)
                            // Unvollständige Abschnitte werden benannt, nicht
                            // ausgelassen: Eine Zahl für einen halben Monat
                            // neben elf ganzen ist sonst nicht zu erkennen.
                            if bucket.hasData, !bucket.isComplete,
                               let covered = bucket.result.coveredRange {
                                Text("nur \(germanDate(covered.start)) bis \(germanDate(covered.end))")
                                    .font(PulseText.caption)
                                    .foregroundStyle(PulseColor.noticeInk)
                            }
                        }
                        if !tabelleGestapelt { Spacer(minLength: 8) }
                        VStack(alignment: tabelleGestapelt ? .leading : .trailing,
                               spacing: 2) {
                            Text(cellText(for: bucket))
                                .font(PulseText.detail)
                                .foregroundStyle(bucket.hasData ? PulseColor.ink : PulseColor.inkTertiary)
                            // **Dieselbe Erwartung wie im Diagramm.** Bis 1.2
                            // stand sie nur dort. Wer auf „Alle Zahlen"
                            // umschaltete, sah beim laufenden Monat eine
                            // halbe Zahl ohne Blick nach vorn, und der Gründer
                            // fragte am Wasserzähler, ob es gar keine
                            // Hochrechnung gebe. Eine Frage, auf die zwei
                            // Ansichten verschieden antworten, ist eine
                            // Sackgasse (Produktprinzip 4).
                            if let erwartet = erwartetMenge(for: bucket) {
                                Text("≈ \(erwartet) erwartet")
                                    .font(PulseText.caption)
                                    .foregroundStyle(PulseColor.inkSecondary)
                                    .accessibilityLabel("voraussichtlich \(erwartet) \(unit)")
                            }
                        }
                        .frame(width: tabelleGestapelt ? nil : wertspalte,
                               alignment: tabelleGestapelt ? .leading : .trailing)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 10)
                    // Als ein Satz: „Januar, nur 1. bis 15. Januar, 312 kWh".
                    // Getrennt vorgelesen steht der Hinweis auf den halben
                    // Monat neben der Zahl, ohne erkennbar dazuzugehören —
                    // und genau er ist der Grund, warum die Zahl kleiner ist.
                    .accessibilityElement(children: .combine)
                }

                Divider().overlay(PulseColor.ink)
                HStack {
                    Text(totalCaption)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(PulseColor.ink)
                    Spacer(minLength: 8)
                    Text(totalText)
                        .font(.system(.subheadline, weight: .bold))
                        .foregroundStyle(PulseColor.ink)
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 12)
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Produktprinzip 5 — Datenfreiheit. Der Export bleibt kostenlos, auch
    /// wenn später eine Bezahlschranke kommt.
    ///
    /// **Ein Knopf mit Auswahl statt zwei Kacheln.** Bis 0.61.0 standen hier
    /// „Ablesungen" und „Auswertung" nebeneinander — zwei gleich aussehende
    /// Felder ohne einen Satz dazu, und beim Antippen kam unerwartet ein
    /// Teilen-Blatt. Der Gründer beim ersten Gebrauch: „verstehe nicht, was
    /// dahinter ist". Produktprinzip 4 verlangt, dass sich jede Fläche
    /// erklärt; diese zwei taten es nicht.
    ///
    /// Jetzt sagt das Symbol, dass etwas herauskommt, und die Auswahl sagt
    /// **was** — mit Dateiart und einem Halbsatz, was drinsteht.
    private var exportRow: some View {
        Menu {
            ShareLink(item: ablesungenAusgabe,
                      preview: SharePreview(ablesungenAusgabe.dateiname)) {
                Label("Ablesungen als CSV", systemImage: "list.number")
            }
            ShareLink(item: auswertungAusgabe,
                      preview: SharePreview(auswertungAusgabe.dateiname)) {
                Label("Auswertung als CSV", systemImage: "tablecells")
            }
            // **Der Bericht steht hier nicht mehr.**
            //
            // Bis 0.62.2 öffnete dieses Menü den Berichtsschirm — der Gründer
            // damals: „gar kein Weg zur Datei". Die Antwort war, den Bericht
            // hier als fertige Datei anzubieten. Damit stand er an zwei Stellen
            // desselben Schirms, und der Gründer hat beim zweiten Hinsehen
            // genau das benannt: „das mit dem Bericht ist glaub doppelt, das
            // muss sauber an einer Stelle gemacht werden."
            //
            // Beide Einwände sind richtig, und sie widersprechen einander
            // nicht: Das Menü liefert **Tabellen**, der Bericht ist ein
            // **Dokument** mit Zeitraum und Vorschau und hat deshalb eine
            // eigene Zeile darunter. Das Menü heißt jetzt nach dem, was es
            // wirklich enthält.
        } label: {
            // **Teilen-Symbol statt Download-Pfeil** (0.173.0). Der Pfeil
            // versprach einen Download, es kam das Teilen-Blatt, und der
            // naheliegende Griff dort war Mail. Ein Käufer im Laden: „Warum
            // ist der CSV-Export nur tabellarisch in einer E-Mail
            // abgehängt?“ Der Knopf sagt jetzt beide Wege, die er hat.
            exportLabel("Tabelle sichern oder teilen", symbol: "square.and.arrow.up")
        }
        .accessibilityLabel("Tabelle sichern oder teilen")
        .accessibilityHint("Ablesungen oder Auswertung als CSV-Datei, zum Sichern in Dateien oder zum Verschicken. Der Verbrauchsbericht als PDF steht darunter")
    }

    /// **Was fehlt, steht da — mit seinem Preis.**
    ///
    /// Der Umschalter „Menge / Kosten" erscheint erst, wenn Tarife vorliegen,
    /// und Tarife lassen sich erst eintragen, wenn `costsAndTariffs` gekauft
    /// ist. Für einen kostenlosen Nutzer gab es Kosten damit **nirgends** —
    /// nicht als Sperre, nicht als Preis, gar nicht. Der Gründer: „so sieht es
    /// ein User bisher nicht und würde es wahrscheinlich nie kaufen."
    ///
    /// Dieselbe Antwort wie im Zählerformular seit 0.40.0, nur an der Stelle,
    /// an der Menschen wirklich sind: Versteckt man „Preise" ganz, vermisst
    /// sie niemand — und niemand kauft. Eine Zeile, kein Banner: Sie sagt, was
    /// es gibt und was es kostet, und verschwindet nach dem Kauf.
    @ViewBuilder
    private var kostenSperre: some View {
        if tariffs.isEmpty && !purchase.allows(.costsAndTariffs) && !buckets.isEmpty {
            PulseCard {
                ProLockRow(product: .costsAndTariffs) {
                    paywallProdukt = .costsAndTariffs
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 11)
            }
            .accessibilityIdentifier("kosten-sperre")
        }
    }

    /// Der Bericht steht unter dem Export und nicht daneben.
    ///
    /// Er ist kein dritter Export, sondern ein Dokument: Wer die Rechnung des
    /// Versorgers prüfen will, braucht Zeitraum und Zähler zur Wahl — und
    /// danach Papier, keine Tabelle.
    private var reportRow: some View {
        Button {
            // **Der Bericht ist nie gesperrt.** Seit 0.40.0 lässt er sich immer
            // öffnen; ungekauft trägt er ein Wasserzeichen. Das ist ehrlicher
            // als eine Sperre — man sieht vorher, was man bekommt, und zahlt
            // für das, was man weitergeben will.
            showingReport = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "doc.text")
                    .accessibilityHidden(true)
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(PulseColor.tintInk)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Verbrauchsbericht")
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(PulseColor.ink)
                    Text("Gestaltetes Dokument zum Prüfen der Jahresabrechnung")
                        .font(PulseText.detail)
                        .foregroundStyle(PulseColor.inkTertiary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                if purchase.reportIsWatermarked { PriceBadge(product: .pdfReport) }
                Image(systemName: "chevron.right")
                    .accessibilityHidden(true)
                    .font(.system(.footnote, weight: .semibold))
                    .foregroundStyle(PulseColor.inkTertiary)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PulseColor.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PulseColor.hairlineStrong, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        // Ohne diesen Zusatz sagte VoiceOver nur „Verbrauchsbericht,
        // gestaltetes Dokument…" — und führte auf die Kaufseite, ohne dass
        // vorher irgendwo das Wort Pro gefallen wäre.
        .accessibilityValue(purchase.reportIsWatermarked
                            ? "Mit Wasserzeichen, bis er freigeschaltet ist" : "")
        .accessibilityHint("Öffnet den Bericht")
    }

    private func exportLabel(_ text: String, symbol: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .accessibilityHidden(true)
            Text(text)
                .font(.system(.subheadline, weight: .semibold))
        }
            .foregroundStyle(PulseColor.tintInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(PulseColor.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PulseColor.hairlineStrong, lineWidth: 1)
            )
    }

    private func chartCard(_ breite: CGFloat) -> some View {
        PulseCard {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(headlineCaption)
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkTertiary)
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        // Dasselbe Zeichen wie überall sonst: gerechnet, nicht
                        // gemessen (Produktprinzip 7).
                        if headlineIsApproximate {
                            Text(verbatim: "≈")
                                .font(PulseText.unit)
                                .foregroundStyle(PulseColor.inkTertiary)
                                .accessibilityLabel("ungefähr")
                                .padding(.trailing, -2)
                        }
                        Text(headlineNumber)
                            .font(.system(.title, weight: .bold))
                            .foregroundStyle(PulseColor.ink)
                        if headlineHasValue {
                            Text(unit)
                                .font(PulseText.unit)
                                .foregroundStyle(PulseColor.inkSecondary)
                        }
                    }
                }
                .accessibilityIdentifier("verlauf-kopfzahl")
                // Als ein Satz: „Verbrauch 2026, 2.541 kWh". Getrennt
                // vorgelesen käme die Einheit als eigener Brocken nach der
                // Zahl — dieselbe Änderung wie auf der Übersichtskarte in
                // 0.27.0.
                .accessibilityElement(children: .combine)

                PeriodBars(columns: chartColumns, accent: accent,
                           selection: selectedSlot, unit: unit,
                           height: WideLayout.chartHeight(breite)) { slot in
                    selectedSlot = selectedSlot == slot ? nil : slot
                    recomputeComparison()
                    recomputeJahresmonate()
                }

                // Die Legende erklärt nur, was auch zu sehen ist. „2025"
                // entfällt in der Jahresansicht — dort ist das Vorjahr der
                // Balken daneben —, und „unvollständig" nur dann, wenn
                // wirklich ein Abschnitt angebrochen ist.
                HStack(spacing: 14) {
                    legendDot(color: accent, text: granularity == .year ? "Verbrauch" : "\(today.year)")
                    if granularity != .year {
                        legendLine(text: "\(today.year - 1)")
                    }
                    if chartColumns.contains(where: \.isPartial) {
                        legendDot(color: accent.opacity(0.4), text: "unvollständig")
                    }
                    // Die Schraffur heißt „hier wurde nichts abgelesen". Ohne
                    // Legende wäre das ein Muster, das man sich zusammenreimen
                    // muss — und ausgerechnet bei der Zahl, die keine Messung
                    // ist, darf nichts geraten werden.
                    if vorschau != nil, chartColumns.contains(where: { $0.projection != nil }) {
                        legendHatch(text: "erwartet")
                    }
                }
                .font(PulseText.caption)
                .foregroundStyle(PulseColor.inkTertiary)
                // Eine Legende erklärt Farben. Wer sie nicht sieht, braucht
                // die Erklärung nicht als drei einzelne Wörter vorgelesen —
                // die Balken darunter sagen ihren Wert selbst.
                .accessibilityElement(children: .combine)
                .accessibilityLabel(legendDescription)

                forecastLine
                jahresLine

                // „Tippe einen Abschnitt an …" stand hier bis 1.8 unter jedem
                // Diagramm. Die Vergleichskarte darunter zeigt schon, wohin
                // ein Tipp führt; ein Satz, der die Bedienung erklärt, ist
                // eine Beschriftung, die nicht stimmt (`selbstsprechend`).
                if selectedSlot != nil {
                    Text("Noch einmal antippen hebt die Auswahl auf")
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkTertiary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .padding(15)
        }
    }

    /// Der laufende Abschnitt als eigene Leiste unter dem Diagramm.
    ///
    /// **Warum nicht am Balken.** Drei Anläufe, die erwartete Menge im
    /// Jahresbild unterzubringen, sind an derselben Sache gescheitert: Ein
    /// Monatsbalken ist elf Punkte breit, die Zahl dreißig. Der Gründer hat
    /// alle drei abgelehnt und aus drei Vorschlägen diesen gewählt.
    ///
    /// Beide Zahlen stehen benannt nebeneinander — „es muss klar sein welche
    /// zahl fix schon ist und welche prognose für den laufenden monat ist" —,
    /// und die Leiste dazwischen zeigt, wie weit der Abschnitt ist.
    ///
    /// Die Grundlage steht ausgeschrieben („nach dem Verlauf deines
    /// Vorjahres"), weil sie den Unterschied zwischen einer Beobachtung an dir
    /// und einer Annahme über dich benennt — und den Text dafür liefert der
    /// Rechenkern, damit App, Bericht und Entwurf dieselben Wörter benutzen.
    @ViewBuilder
    private var forecastLine: some View {
        if let vorschau, vorschau.daysRemaining > 0 {
            let erwartet = "≈ \(number(vorschau.projected.value, digits: 0)) \(unit)"
            if let zuletzt = vorschau.lastReadingDay {
                // **Noch keine Ablesung im laufenden Abschnitt.** Die Leiste ist
                // dann ganz schraffiert: Gemessen ist darin nichts, die Zahl
                // rechts stammt aus dem Verbrauch davor — und die Zeile darunter
                // sagt, bis wann. Bis 0.129.0 stand hier gar nichts.
                let bis = "aus deinem Verbrauch bis \(germanDate(zuletzt))"
                ForecastStrip(
                    measured: "\(laufenderAbschnittName) noch nicht abgelesen",
                    expected: "\(erwartet) erwartet",
                    share: 0,
                    caption: "\(bis) · \(vorschau.method.explanation)",
                    accent: accent,
                    accentInk: accentInk,
                    spoken: "\(laufenderAbschnittName) noch nicht abgelesen, voraussichtlich \(erwartet) "
                        + "bis Ende \(laufenderAbschnittName), \(bis), \(vorschau.method.explanation)."
                )
            } else {
                let gemessen = "\(number(vorschau.actual.quantity.value, digits: 0)) \(unit)"
                let tage = "\(vorschau.daysElapsed) von "
                    + "\(vorschau.daysElapsed + vorschau.daysRemaining) Tagen"
                // **„Gemessen" nur, wenn es gemessen ist.** Liegt der
                // Monatsanfang zwischen zwei Ablesungen, ist auch der bisherige
                // Teil anteilig gerechnet, genau wie das Ende des Vormonats aus
                // derselben Spanne. Dort stand „≈“, hier „gemessen“, für zwei
                // Hälften derselben Ablesung.
                let istGemessen = vorschau.actual.confidence == .measured
                ForecastStrip(
                    measured: istGemessen ? "\(gemessen) gemessen" : "≈ \(gemessen) bisher, anteilig",
                    expected: "\(erwartet) erwartet",
                    // Anteil des Gemessenen an der Erwartung. Beides kommt aus
                    // derselben Rechnung, und die Prognose liegt nie unter dem Ist —
                    // die Leiste kann also nicht über ihr Ende hinauslaufen.
                    share: vorschau.projected.value > 0
                        ? double(vorschau.actual.quantity.value) / double(vorschau.projected.value)
                        : 0,
                    caption: "\(laufenderAbschnittName) · \(tage) · \(vorschau.method.explanation)",
                    accent: accent,
                    accentInk: accentInk,
                    spoken: (istGemessen ? "Bisher \(gemessen) gemessen" : "Bisher ungefähr \(gemessen), anteilig")
                        + ", voraussichtlich \(erwartet) "
                        + "bis Ende \(laufenderAbschnittName) — \(vorschau.method.explanation), "
                        + "gerechnet aus \(tage)."
                )
            }
        } else if vorschau == nil, !readings.isEmpty, !laufenderAbschnittName.isEmpty {
            // **Auch ohne Zahl ein Ausblick: was noch fehlt.** Mit einer
            // einzigen Ablesung gibt es keinen Verbrauch und damit nichts
            // hochzurechnen. Statt einer leeren Stelle steht dort der nächste
            // Schritt.
            Text("\(readings.count < 2 ? "Ab der zweiten" : "Mit der nächsten") Ablesung steht hier, "
                 + "was bis Ende \(laufenderAbschnittName) zu erwarten ist.")
                .font(PulseText.caption)
                .foregroundStyle(PulseColor.inkTertiary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("prognose-hinweis")
        }
    }

    /// Wo das Jahr voraussichtlich endet, unter der Leiste des laufenden
    /// Monats oder Quartals. Antippen stellt auf das Jahr um, dort steht die
    /// Zahl mit gemessenem Teil und Grundlage.
    @ViewBuilder
    private var jahresLine: some View {
        if let jahr = jahresvorschau, jahr.daysRemaining > 0 {
            let zahl = "\(number(jahr.projected.value, digits: 0)) \(unit)"
            // **Als fertiger Text, nicht als Text mit Platzhalter.**
            // `Text("… \(today.year)")` liest SwiftUI als übersetzbaren
            // Schlüssel und setzt die Zahl mit Tausenderzeichen: „Erwartet für
            // 2,026" stand so im Bildschirmfoto der CI vom 11. Oktober.
            let titel = "Erwartet für " + String(today.year)
            let ansage = "\(titel): ungefähr \(zahl). \(grundlage(jahr))"
            Button {
                granularity = .year
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(verbatim: titel)
                            .foregroundStyle(PulseColor.inkSecondary)
                        Spacer(minLength: 10)
                        HStack(spacing: 3) {
                            Text("≈ \(zahl)")
                                .font(.system(.subheadline, weight: .semibold))
                                .foregroundStyle(PulseColor.ink)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(PulseColor.inkTertiary)
                        }
                    }
                    .font(PulseText.detail)
                    Text(grundlage(jahr))
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: ansage))
            .accessibilityHint("Zeigt das ganze Jahr")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("verlauf-jahresausblick")
        }
    }

    /// Worauf eine Jahreszahl beruht, mit der Zahl der Tage, aus denen sie
    /// kommt. Eine Hochrechnung aus 30 Tagen ist eine andere Aussage als eine
    /// aus 280, und das soll man der Zeile ansehen (Produktprinzip 7).
    private func grundlage(_ f: ForecastEngine.Forecast) -> String {
        if let zuletzt = f.lastReadingDay {
            return "Aus deinem Verbrauch bis \(germanDate(zuletzt)), \(f.method.explanation)"
        }
        let tage = f.daysElapsed == 1 ? "1 Tag" : "\(f.daysElapsed) Tagen"
        return "Aus \(tage) hochgerechnet, \(f.method.explanation)"
    }

    /// „August" oder „3. Quartal" — der Abschnitt, in dem heute liegt.
    private var laufenderAbschnittName: String {
        guard let laufend = buckets.first(where: { $0.range.contains(today) }) else { return "" }
        return slotName(laufend)
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 10, height: 10)
                .accessibilityHidden(true)
            Text(text)
        }
    }

    /// Ein Feld Schraffur statt eines Farbklecks — dasselbe Muster wie im
    /// Balken, sonst erklärt die Legende etwas anderes, als im Bild steht.
    private func legendHatch(text: String) -> some View {
        HStack(spacing: 5) {
            HatchSwatch(color: accent).frame(width: 10, height: 10)
                .accessibilityHidden(true)
            Text(text)
        }
    }

    private func legendLine(text: String) -> some View {
        HStack(spacing: 5) {
            Rectangle().fill(PulseColor.inkTertiary).frame(width: 10, height: 2)
                .accessibilityHidden(true)
            Text(text)
        }
    }

    /// Was die Legende in einem Satz sagt.
    private var legendDescription: String {
        var parts = [granularity == .year ? "Balken zeigen den Verbrauch"
                                          : "Balken zeigen \(today.year)"]
        if granularity != .year { parts.append("die Linie \(today.year - 1)") }
        if chartColumns.contains(where: \.isPartial) {
            parts.append("blasse Balken sind unvollständige Abschnitte")
        }
        if chartColumns.contains(where: { $0.projection != nil }) {
            parts.append("die schraffierte Fläche ist die Erwartung für den laufenden Abschnitt")
        }
        return parts.joined(separator: ", ")
    }

    /// Woher das Jahr kommt — zwölf Monate, das Vorjahr als Marke dahinter.
    ///
    /// Die Begründung steht bei ``recomputeJahresmonate()``.
    private func jahresmonateCard(_ daten: Jahresmonate, breite: CGFloat) -> some View {
        PulseCard {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .firstTextBaseline) {
                    // Die Jahreszahl gehört in die Überschrift: In der
                    // Jahresansicht lässt sich ein anderes Jahr antippen, und
                    // dann zeigt diese Karte dessen Monate. „Woher das Jahr
                    // kommt" ließe offen, welches.
                    // **`String(...)` und nicht die nackte Zahl.** `Text` mit
                    // einer Zeichenkette *literal* baut daraus einen
                    // `LocalizedStringKey`, und der formatiert eine
                    // eingesetzte Ganzzahl nach Gebietsschema — auf der CI
                    // stand „Woher 2,026 kommt", auf einem deutschen Gerät
                    // stünde dort „2.026". Eine Jahreszahl ist keine Menge und
                    // bekommt keinen Tausendertrenner.
                    Text("Woher \(String(daten.jahr)) kommt")
                        .font(PulseText.cardTitle)
                        .foregroundStyle(PulseColor.ink)
                    Spacer(minLength: 8)
                    // Produktprinzip 4: Ein Balken, den man antippen kann, muss
                    // auch etwas sagen. Hier statt in einem Blatt — es ist eine
                    // Zahl, kein Schirm.
                    if let wahl = daten.spalten.first(where: { $0.id == monatWahl }),
                       let wert = wahl.value {
                        Text("\(Self.monthsLong[safe: wahl.id - 1] ?? "") · "
                             + "\(number(Decimal(wert), digits: 0)) \(unit)")
                            .font(PulseText.caption)
                            .foregroundStyle(PulseColor.inkSecondary)
                    }
                }
                // **Die Kennung gehört an das zusammengefasste Element, nicht
                // an die Überschrift darin.** `children: .combine` macht aus
                // der Zeile ein Element; eine Kennung an einem Kind wäre danach
                // nicht mehr zu greifen.
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("jahresmonate-titel")

                PeriodBars(columns: daten.spalten, accent: accent,
                           selection: monatWahl, unit: unit,
                           height: WideLayout.chartHeight(breite)) { slot in
                    monatWahl = monatWahl == slot ? nil : slot
                }

                // Ohne Legende ist die Marke hinter dem Balken ein Strich ohne
                // Bedeutung. Zwei Wörter, und sie nennen Jahreszahlen statt
                // „Vorjahr" — welches Jahr gemeint ist, hängt hier davon ab,
                // welchen Balken oben jemand angetippt hat.
                HStack(spacing: 14) {
                    legendDot(color: accent, text: "\(daten.jahr)")
                    legendLine(text: "\(daten.jahr - 1)")
                }

                if let treiber = daten.treiber {
                    Text(treiber)
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkSecondary)
                        .accessibilityIdentifier("jahresmonate-treiber")
                }
            }
            .padding(15)
        }
    }

    private func comparisonCard(_ comparison: PeriodEngine.SlotComparison) -> some View {
        PulseCard {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .firstTextBaseline) {
                    Text(comparisonTitle(comparison))
                        .font(PulseText.cardTitle)
                        .foregroundStyle(PulseColor.ink)
                        // Damit eine Prüfung die Überschrift lesen kann, ohne
                        // sich an ihrem Wortlaut festzuhalten.
                        .accessibilityIdentifier("vergleich-titel")
                    Spacer(minLength: 8)
                    if let change = comparison.approximateChange {
                        Text("\(comparison.changeIsApproximate ? "≈ " : "")\(percentText(change))")
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(change < 0 ? PulseColor.favourable : PulseColor.adverse)
                    } else {
                        // Kein Prozentwert heißt nicht immer dasselbe: Mal fehlt
                        // das Vorjahr ganz, mal deckt es nur ein paar Tage ab.
                        // Der zweite Fall braucht ein anderes Wort, sonst sucht
                        // man einen Fehler, wo eine Ablesung fehlt.
                        Text(comparison.entries.count >= 2 && comparison.entries[1].hasData
                             ? "Zu wenig Vorjahr zum Vergleichen"
                             : "Kein Vergleich möglich")
                            .font(PulseText.caption)
                            .foregroundStyle(PulseColor.inkTertiary)
                    }
                }
                // „Februar gegenüber Vorjahr, −7 %" als ein Satz. Die Richtung
                // steckt sonst allein in der Farbe, und die liest niemand vor.
                .accessibilityElement(children: .combine)

                YearBars(rows: comparisonRows(comparison), accent: accent)

                // **Kurz halten.** Hier standen zwei Sätze: welcher Ausschnitt
                // verglichen wird, und was ≈ bedeutet. Der Ausschnitt steht
                // jetzt in der Überschrift; was übrig bleibt, ist das, was die
                // Überschrift nicht sagen kann.
                if comparison.isNarrowed {
                    Text("Weiter reichen die Ablesungen der Vorjahre nicht.")
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkSecondary)
                        .padding(.top, 2)
                }
                if comparison.entries.contains(where: \.isApproximate) {
                    Text("≈ gerechnet, nicht gemessen.")
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkTertiary)
                }
                if let meter, granularity == .month {
                    WetterZeilen(meter: meter, comparison: comparison,
                                 postleitzahl: haus?.postalCode,
                                 sommer: sommerMonate,
                                 darfBereinigen: purchase.policy.canSeeWeatherAdjusted,
                                 ortAngeben: { ortBlatt = true },
                                 kaufen: { paywallProdukt = .heatingInsight })
                }
            }
            .padding(15)
        }
    }

    private var readingsRow: some View {
        PulseCard {
            Button {
                showingReadings = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Alle Ablesungen")
                            .font(.system(.body, weight: .medium))
                            .foregroundStyle(PulseColor.ink)
                        Text(readings.isEmpty ? "Noch keine" : "\(readings.count) Einträge")
                            .font(PulseText.caption)
                            .foregroundStyle(PulseColor.inkTertiary)
                    }
                    Spacer(minLength: 10)
                    Image(systemName: "chevron.right")
                        .accessibilityHidden(true)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(PulseColor.inkTertiary)
                }
                .padding(15)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Daten

    /// Nimmt den Zähler an, den die Übersicht angetippt hat.
    ///
    /// Der ausgewählte Abschnitt fällt dabei weg: Er gehörte zum vorigen
    /// Zähler, und ein Balken, der beim Wechsel stehen bleibt, zeigt den
    /// Ausschnitt eines anderen Zählers — genau die wiederkehrende
    /// Fehlerklasse dieses Projekts.
    private func uebernimmWunsch() {
        guard let gewuenscht = zeige else { return }
        zeige = nil
        guard gewuenscht != selectedMeterID else { return }
        selectedMeterID = gewuenscht
        selectedSlot = nil
        recompute()
    }

    private func load() {
        do {
            let repository = PulseRepository(context: context)
            meters = try repository.meteringPoints()
            if selectedMeterID == nil || !meters.contains(where: { $0.id == selectedMeterID }) {
                // Nur für die Bildschirmfotos, wie `-pulse-bericht` weiter
                // oben: Vorn steht sonst der Zähler, der zuerst im Alphabet
                // kommt, und in den Beispieldaten ist das der absichtlich
                // überfällige Gaszähler. An dem gibt es nichts hochzurechnen —
                // ein Bild vom Verlauf zeigte die Vorschau also nie.
                //
                // Gewählt wird der zuletzt abgelesene Zähler und nicht ein
                // Zähler mit festem Namen: Ein Name in der App, der nur in
                // einem Datensatz vorkommt, ist eine Falle für später.
                if Startschalter.gesetzt("-pulse-verlauf-vorschau") {
                    selectedMeterID = zuletztAbgelesenerZaehler() ?? meters.first?.id
                } else {
                    selectedMeterID = meters.first?.id
                }
            }
            recompute()
        } catch {
            problem = "Der Verlauf ließ sich nicht laden: \(error.localizedDescription)"
        }
    }

    /// Der Zähler mit der jüngsten Ablesung.
    ///
    /// Nur für den Startschalter `-pulse-verlauf-vorschau` gedacht, siehe
    /// `load()`. Ohne Ablesung fällt ein Zähler heraus — er wäre der schlechteste
    /// Kandidat für ein Bild vom Verlauf.
    private func zuletztAbgelesenerZaehler() -> MeteringPoint.ID? {
        let repository = PulseRepository(context: context)
        return meters
            .compactMap { punkt -> (MeteringPoint.ID, CalendarDay)? in
                guard let letzte = try? repository.readings(for: punkt).map(\.day).max() else {
                    return nil
                }
                return (punkt.id, letzte)
            }
            .max { links, rechts in links.1 < rechts.1 }?.0
    }

    /// 1.10: Haus und Sommermonate für die Zeilen zum Wetter, und ein Blick,
    /// ob eine neuere Tabelle fällig ist. Geladen wird nur mit Postleitzahl
    /// (`Wetter.aktualisieren` prüft das selbst noch einmal).
    private func recomputeWetter(meter: MeteringPoint, repository: PulseRepository) {
        haus = (try? repository.properties())?.first { $0.id == meter.propertyID }
        guard WeatherAdjustment.applies(to: meter.kind, heatPump: meter.measuresHeatPump) else {
            sommerMonate = []
            return
        }
        sommerMonate = [today.year - 2, today.year - 1, today.year].flatMap { jahr in
            PeriodEngine.buckets(meteringPoint: meter, readings: readings, year: jahr, granularity: .month)
                .filter { (6...8).contains($0.slot) && $0.isComplete && $0.result.restsOnOwnReadings }
                .map { (range: $0.range, amount: $0.value) }
        }
        let plz = haus?.postalCode
        Task { await wetter.aktualisieren(postleitzahl: plz) }
    }

    private func recompute() {
        guard let meter, register != nil else {
            buckets = []; previousYear = []; readings = []; comparison = nil
            return
        }
        do {
            let repository = PulseRepository(context: context)
            // Alle Zählwerke, nicht nur das erste: Bei Doppeltarif zeigte der
            // Verlauf sonst den Hochtarif und die Karte darüber beide — zwei
            // Zahlen über verschiedene Sachverhalte, direkt untereinander.
            readings = try repository.readings(for: meter)
            // Dieselbe Sperre wie auf der Übersicht (0.104.0): ohne den Kauf
            // keine Tarife, also kein Umschalter „Menge / Kosten" und keine
            // Beträge. `kostenSperre` darunter zeigt dann die Zeile mit dem
            // Preis — sie fragt genau diesen leeren Bestand ab.
            tariffs = purchase.allows(.costsAndTariffs)
                ? try repository.tariffs(for: meter.id) : []
            if granularity == .year {
                // Ein Jahr hat genau einen Abschnitt — als Diagramm wäre das
                // ein einzelner Balken und damit keine Aussage. Bei „Jahr"
                // stehen deshalb mehrere Jahre nebeneinander, und die
                // Vorjahresmarke entfällt: Das Vorjahr ist der Balken daneben.
                buckets = yearSpan.compactMap { year in
                    PeriodEngine.buckets(meteringPoint: meter, readings: readings,
                                         year: year, granularity: .year).first
                }
                previousYear = []
            } else {
                buckets = PeriodEngine.buckets(meteringPoint: meter, readings: readings,
                                               year: today.year, granularity: granularity)
                previousYear = PeriodEngine.buckets(meteringPoint: meter, readings: readings,
                                                    year: today.year - 1, granularity: granularity)
            }
            recomputeWetter(meter: meter, repository: repository)
            recomputeCosts(meter: meter)
            recomputeComparison()
            recomputeJahresmonate()
            recomputeReport()
            recomputeForecast(meter: meter)
        } catch {
            problem = "Die Ablesungen ließen sich nicht laden: \(error.localizedDescription)"
        }
    }

    /// Rechnet hoch, was im **laufenden** Abschnitt zusammenkommen wird.
    ///
    /// Der Gründer beim Gebrauch: „ich will sehen, wie viel man wahrscheinlich
    /// im laufenden Monat verbrauchen wird." Am 21. August sagt ein Balken über
    /// 580 kWh nichts darüber, ob der Monat teuer wird — er zeigt drei Wochen.
    ///
    /// Gerechnet wird über den ganzen Zähler, nicht über ein Zählwerk: Der
    /// Balken daneben ist die Summe, und eine Zahl, die eine andere Sache meint
    /// als der Balken, neben dem sie steht, ist schlimmer als keine.
    ///
    /// **Auch beim Jahr.** Bis 0.76.2 stand hier `granularity != .year` mit der
    /// Begründung, eine Verlängerung am letzten Balken wäre „ein vierter
    /// Balken, den es nicht gibt". Das war schon damals die falsche Frage: Die
    /// Erwartung steht nicht im Balken, sondern in der Leiste darunter — die
    /// gibt es genau deshalb, weil eine Zahl in einen elf Punkte breiten Balken
    /// nicht passt.
    ///
    /// Vom Gerät gemeldet: „ich möchte aber auch den Forecast haben wie viel
    /// Verbrauch aufs Jahr ist … so wie bei Quartal und Monat. immer den Ist
    /// darstellen und den Forecast."
    private func recomputeForecast(meter: MeteringPoint) {
        guard let laufend = buckets.first(where: { $0.range.contains(today) }) else {
            vorschau = nil
            jahresvorschau = nil
            return
        }
        vorschau = ForecastEngine.forecast(meteringPoint: meter, readings: readings,
                                           period: laufend.range, today: today)
        // **Das Jahresende in jeder Ansicht.** Vom Gründer am 11. Oktober:
        // „wenn man auch nur einen Monat hat, ist quasi keine Vorhersage …
        // wichtig, dass wir immer eine Vorhersage machen, wo man ungefähr
        // landet zum Jahresende." Der Rechenkern hatte die Zahl; der Verlauf
        // zeigte beim Monat aber nur das Monatsende.
        jahresvorschau = granularity == .year ? nil
            : PeriodEngine.range(year: today.year, slot: 1, granularity: .year).flatMap {
                ForecastEngine.forecast(meteringPoint: meter, readings: readings,
                                        period: $0, today: today)
            }
    }

    /// Stellt den Bericht zusammen, den das Herunterladen-Menü ausgibt.
    ///
    /// **Zusammengestellt beim Laden, gezeichnet beim Teilen.** Das Rechnen ist
    /// ein Lesen aus dem Speicher und dauert Millisekunden; das Zeichnen von
    /// sechs A4-Seiten dauert lang genug, dass es kein Menü aufhalten darf.
    /// Deshalb liegt hier das Ergebnis und nicht das Dokument.
    ///
    /// `try?` ohne Meldung ist Absicht: Fehlt für den Zeitraum eine Ablesung,
    /// bleibt der Eintrag im Menü ein Knopf zum Berichtsschirm, und **dort**
    /// steht der Satz, warum es nichts zu berichten gibt. Ein Hinweisband über
    /// dem Verlauf wegen eines Berichts, den niemand angefordert hat, wäre eine
    /// Störung.
    private func recomputeReport() {
        guard let zeitraum = berichtsZeitraum else {
            bericht = nil
            return
        }
        bericht = try? ReportComposer(context: context)
            .report(scope: selectedMeterID, period: zeitraum, today: today,
                    mitKosten: purchase.allows(.costsAndTariffs))
    }

    /// Die zwölf Monate des gezeigten Jahres — woher das Jahr kommt.
    ///
    /// **Warum das den Jahresvergleich ersetzt.** Vom Gerät gemeldet: „die
    /// Funktion bei Jahren unten ist nicht verständlich. ich habe ja alle
    /// Informationen oben die mich auf Jahresbasis eigentlich interessieren."
    ///
    /// Er hat recht. Oben stehen die Jahre bereits als Balken nebeneinander —
    /// das *ist* der Jahresvergleich. Die Karte darunter sagte dasselbe ein
    /// zweites Mal und musste dafür den Zeitraum auf das kürzen, was alle Jahre
    /// abdecken. Daher die zwei verschiedenen Zahlen für dasselbe Jahr, über
    /// die er in 0.80.0 gestolpert ist.
    ///
    /// Die große Zahl oben sagt **wie viel**. Hier steht **woher** — und das
    /// ist das Einzige, woraus sich etwas ableiten lässt: Wer sieht, dass drei
    /// Wintermonate 41 % tragen, weiß, wo Sparen etwas bringt und wo nicht.
    ///
    /// **Und es ist der einzige Weg zu den Monaten eines vergangenen Jahres.**
    /// ``recompute()`` baut die Monatsabschnitte immer für `today.year`; die
    /// Monate von 2025 waren in der ganzen App nirgends zu sehen.
    private func recomputeJahresmonate() {
        guard granularity == .year, let meter, let jahr = headlineBucket?.year else {
            jahresmonate = nil
            monatWahl = nil
            return
        }
        // Ein anderes Jahr heißt andere Monate — eine stehengebliebene Auswahl
        // zeigte sonst den Februar des Jahres daneben. Dieselbe Falle wie beim
        // Zählerwechsel in 0.73.0.
        if jahresmonate?.jahr != jahr { monatWahl = nil }

        let monate = PeriodEngine.buckets(meteringPoint: meter, readings: readings,
                                          year: jahr, granularity: .month)
        let vorjahr = PeriodEngine.buckets(meteringPoint: meter, readings: readings,
                                           year: jahr - 1, granularity: .month)
        let spalten = monate.map { bucket -> PeriodBars.Column in
            let referenz = vorjahr.first { $0.slot == bucket.slot }
            return PeriodBars.Column(
                id: bucket.slot,
                label: shortSlotName(bucket),
                value: bucket.hasData ? double(bucket.value) : nil,
                reference: (referenz?.hasData ?? false) ? double(referenz!.value) : nil,
                isPartial: bucket.hasData && !bucket.isComplete
            )
        }
        jahresmonate = Jahresmonate(jahr: jahr, spalten: spalten,
                                    treiber: treiberSatz(monate))
    }

    /// „Januar, Februar und Dezember tragen 41 % des Jahres."
    ///
    /// **Der Nenner ist das Gemessene, nicht das Jahr.** Bei einem
    /// angebrochenen Jahr wären 41 % „des Jahres" eine Aussage über einen
    /// Zeitraum, den die Zahlen nicht abdecken — die wiederkehrende
    /// Fehlerklasse aus CLAUDE.md. Dann heißt es „vom bisher Gemessenen".
    ///
    /// Unter vier Monaten fällt der Satz weg: „Januar trägt 100 %" ist keine
    /// Auskunft über eine Verteilung, sondern über eine fehlende.
    private func treiberSatz(_ monate: [PeriodEngine.Bucket]) -> String? {
        let mitZahl = monate.filter(\.hasData)
        guard mitZahl.count >= 4 else { return nil }
        let summe = mitZahl.reduce(Decimal(0)) { $0 + $1.value }
        guard summe > 0 else { return nil }

        let staerkste = mitZahl.sorted { $0.value > $1.value }.prefix(3)
        let anteil = staerkste.reduce(Decimal(0)) { $0 + $1.value } / summe
        // Nach Kalender benannt, nicht nach Größe: Wer die Balken ansieht,
        // liest von links nach rechts.
        let namen = staerkste.map(\.slot).sorted()
            .compactMap { Self.monthsLong[safe: $0 - 1] }
        guard namen.count == 3 else { return nil }

        let vollstaendig = mitZahl.count == 12 && mitZahl.allSatisfy(\.isComplete)
        let bezug = vollstaendig ? "des Jahres" : "vom bisher Gemessenen"
        return "\(namen[0]), \(namen[1]) und \(namen[2]) tragen "
             + "\(number(anteil * 100, digits: 0)) % \(bezug)."
    }

    private func recomputeComparison() {
        // **Im Jahr gibt es diese Karte nicht mehr** (0.81.0). Sie stand dort
        // neben Balken, die dasselbe schon sagten, und musste dafür den
        // Zeitraum kürzen. An ihrer Stelle steht ``jahresmonateCard``.
        guard granularity != .year else {
            comparison = nil
            return
        }
        guard let meter, let selection = selectedSlot else {
            comparison = nil
            return
        }
        // Bei „Jahr" ist die Auswahl eine Jahreszahl, sonst die Nummer des
        // Abschnitts im laufenden Jahr.
        comparison = PeriodEngine.compareAcrossYears(
            meteringPoint: meter, readings: readings,
            slot: granularity == .year ? 1 : selection,
            granularity: granularity,
            referenceYear: granularity == .year ? selection : today.year,
            yearsBack: 2
        )
    }

    /// Kosten je Abschnitt.
    ///
    /// Abschnitte ohne Tarif oder ohne verwertbaren Tarif — Gas ohne
    /// Umrechnung etwa — bleiben leer statt null. Eine Null wäre die Aussage
    /// „hat nichts gekostet", und die hat niemand gemacht.
    private func recomputeCosts(meter: MeteringPoint) {
        costs = [:]
        guard !tariffs.isEmpty else { return }
        for bucket in buckets where bucket.hasData {
            guard let covered = bucket.result.coveredRange else { continue }
            // Über den ganzen Zähler: Bei Doppeltarif werden beide Arbeitspreise
            // gebraucht, und der Grundpreis darf trotzdem nur einmal anfallen —
            // das kann nur die Rechnung über die Messstelle leisten.
            guard let result = try? CostEngine.cost(meteringPoint: meter, readings: readings,
                                                    tariffs: tariffs, in: covered) else { continue }
            costs[bucket.id] = result.total
        }
    }

    /// Die drei Jahre, die die Jahresansicht zeigt.
    private var yearSpan: [Int] { [today.year - 2, today.year - 1, today.year] }

    private func columnID(_ bucket: PeriodEngine.Bucket) -> Int {
        granularity == .year ? bucket.year : bucket.slot
    }

    // MARK: - Aufbereitung

    private var chartColumns: [PeriodBars.Column] {
        buckets.map { bucket in
            let reference = previousYear.first { $0.slot == bucket.slot }
            // Die Verlängerung gehört an den Abschnitt, in dem heute liegt —
            // und an keinen anderen. Ein abgeschlossener Monat erwartet nichts
            // mehr, und ein künftiger hat noch nichts, worauf sich etwas
            // stützen ließe.
            let laufend = bucket.range.contains(today)
            return PeriodBars.Column(
                id: columnID(bucket),
                label: shortSlotName(bucket),
                value: bucket.hasData ? double(bucket.value) : nil,
                reference: (reference?.hasData ?? false) ? double(reference!.value) : nil,
                isPartial: bucket.hasData && !bucket.isComplete,
                projection: laufend ? vorschau.map { double($0.projected.value) } : nil
            )
        }
    }

    private func comparisonRows(_ comparison: PeriodEngine.SlotComparison) -> [YearBars.Row] {
        // **Geschätzt heißt gekennzeichnet, nicht verschwiegen.**
        //
        // Bis 0.64.1 stand hier `isComparable`: Ein Jahr, dessen Zahl zwischen
        // zwei weit auseinanderliegenden Ablesungen herausgeschnitten ist,
        // bekam „keine Daten" und keinen Balken. Beim ersten echten Gebrauch
        // standen dadurch drei leere Zeilen untereinander — auch für das
        // laufende Jahr. Produktprinzip 7 verlangt eine Kennzeichnung, und die
        // ist das ≈; ein Verschweigen verlangt es nicht.
        // **Und eine Zahl sagt, wie viele Tage sie meint.**
        //
        // Auf dem Gerät stand „2025 · ≈ 18 kWh" neben „2026 · 1.532 kWh". Die
        // 18 stammten aus zwei Tagen, die 1.532 aus acht Monaten. Beide Zahlen
        // stimmen, die Zeile daneben log: „2025" verspricht ein Jahr. Wie beim
        // August gilt — erst die Beschriftung, dann der Text.
        let fenster = comparison.window.spanInDays
        return comparison.entries.map { entry in
            let knapp = entry.hasData && entry.coveredDays * 2 < fenster
            return YearBars.Row(
                id: entry.year,
                year: String(entry.year),
                value: entry.hasData ? double(entry.value) : nil,
                text: entry.hasData
                    ? "\(entry.isApproximate ? "≈ " : "")\(number(entry.value, digits: 0)) \(unit)"
                    : "keine Daten",
                note: knapp ? "aus \(entry.coveredDays) von \(fenster) Tagen" : nil,
                isCurrent: entry.year == comparison.entries.first?.year
            )
        }
    }

    // MARK: - Export

    private var exportBaseName: String {
        let name = (meter?.name ?? "Zaehler")
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
        return "Zählora-\(name)"
    }

    /// Die Ablesungen als Tabelle — eine Zeile je eingetippter Zahl.
    ///
    /// **Hier wird nichts erzeugt.** Es entsteht nur die Beschreibung dessen,
    /// was beim Teilen entstehen soll; die Zeichenkette baut ``CSVAusgabe``
    /// erst, wenn jemand wirklich teilt.
    private var ablesungenAusgabe: CSVAusgabe {
        let inhalt = readings
        let punkt = meter
        return CSVAusgabe(dateiname: "\(exportBaseName)-Ablesungen.csv") {
            guard let punkt else { return "" }
            return TableExport.readings(inhalt, meteringPoint: punkt, meterName: punkt.name)
        }
    }

    /// Die Auswertung als Tabelle — eine Zeile je Zeitraum, mit dem gerechneten
    /// Verbrauch. Nicht die Zählerstände, sondern was daraus geworden ist.
    private var auswertungAusgabe: CSVAusgabe {
        let abschnitte = buckets
        // Die Einheit kommt aus dem Zählwerk und ist keine Zeichenkette — ein
        // `?? ""` daneben sieht harmlos aus und übersetzt nicht.
        let werk = register
        let punkt = meter
        return CSVAusgabe(dateiname: "\(exportBaseName)-Auswertung.csv") {
            guard let werk, let punkt else { return "" }
            return TableExport.breakdown(abschnitte, unit: werk.unit, meterName: punkt.name)
        }
    }

    /// Der Zeitraum, den der Bericht voreinstellt.
    ///
    /// Der erste zum Abrechnungsrhythmus dieses Zählers. Zwei verschiedene
    /// Voreinstellungen wären zwei verschiedene Berichte für dieselbe
    /// Handlung.
    private var berichtsZeitraum: ReportBuilder.Period? {
        ReportBuilder.periods(today: today, billingCycle: meter?.billingCycle).first
    }

    private func cellText(for bucket: PeriodEngine.Bucket) -> String {
        guard bucket.hasData else { return "—" }
        if metric == .cost {
            return costs[bucket.id].map(money) ?? "—"
        }
        return number(bucket.value, digits: 0)
    }

    /// Die Erwartung für den laufenden Abschnitt, als Zahl ohne Einheit wie
    /// die Spalte daneben. `nil` für jeden anderen Abschnitt, bei Kosten und
    /// wenn nichts hochzurechnen ist.
    ///
    /// Dieselbe `vorschau` wie im Diagramm, nicht eine zweite Rechnung: Zwei
    /// Wege zur selben Zahl laufen auseinander.
    private func erwartetMenge(for bucket: PeriodEngine.Bucket) -> String? {
        guard metric == .quantity, bucket.range.contains(today),
              let vorschau, vorschau.daysRemaining > 0 else { return nil }
        return number(vorschau.projected.value, digits: 0)
    }

    /// Die Summe zählt nur, was auch in der Spalte steht.
    ///
    /// Bei Kosten heißt das: Abschnitte ohne Tarif fehlen in der Summe, und
    /// die Beschriftung sagt es. Eine Summe über eine Spalte mit Lücken, die
    /// so aussieht wie eine Summe über eine volle, ist die wiederkehrende
    /// Fehlerklasse dieses Projekts.
    private var totalText: String {
        guard metric == .cost else { return "\(number(total, digits: 0)) \(unit)" }
        let amounts = buckets.compactMap { costs[$0.id] }
        guard let first = amounts.first else { return "—" }
        let sum = amounts.reduce(Decimal(0)) { $0 + $1.amount }
        return money(Money(sum, first.currency))
    }

    private func money(_ money: Money) -> String {
        money.amount.formatted(.currency(code: money.currency.code)
            .locale(Locale(identifier: "de_DE")))
    }

    /// Summe der Abschnitte, die tatsächlich Daten haben.
    private var total: Decimal {
        buckets.filter(\.hasData).reduce(Decimal(0)) { $0 + $1.value }
    }

    // MARK: - Die Zahl über dem Diagramm

    /// Der angetippte Abschnitt, oder keiner.
    ///
    /// Die Auswahl ist bei „Jahr" eine Jahreszahl und sonst die Nummer des
    /// Abschnitts — dieselbe Kennung, die auch die Balken tragen.
    private var selectedBucket: PeriodEngine.Bucket? {
        guard let selection = selectedSlot else { return nil }
        return buckets.first { columnID($0) == selection }
    }

    /// Was über dem Diagramm steht, wenn ein Balken angetippt ist.
    ///
    /// **Vom Gerät gemeldet:** „wenn ich hier oben im Monat die Balken anklicke
    /// will ich direkt oben sehen wie viel ich verbraucht habe. gerade wird das
    /// ganze Jahr angezeigt. das will ich aber auf Monatsebene gar nicht sehen."
    ///
    /// Er hatte recht: Die Zahl oben blieb die Jahressumme, egal was man antippt.
    /// Die Auswahl stand allein im Balken und in der Vergleichskarte weiter
    /// unten — also außerhalb des Blickfelds, in dem die große Zahl steht.
    ///
    /// Die Beschriftung nennt den Ausschnitt, den die Zahl meint, und bei einem
    /// angebrochenen Abschnitt auch, aus wie vielen Tagen sie stammt. Dieselbe
    /// Wendung wie in den Vergleichszeilen: „aus 12 von 31 Tagen".
    /// Was oben steht, wenn niemand einen Balken angetippt hat.
    ///
    /// **In der Jahresansicht das laufende Jahr, keine Summe darüber.** Vom
    /// Gerät gemeldet: „auf Jahresbasis macht es keinen Sinn über alle Jahre
    /// die Summe. damit fängt ja keiner was an und daran werden ja keine
    /// Analysen gemacht."
    ///
    /// Er hat recht. „2024 bis 2026, zusammen" beantwortet keine Frage, die
    /// jemand stellt: Verbrauch vergleicht man Jahr gegen Jahr, und dafür
    /// stehen die Balken nebeneinander. Bei Monat und Quartal bleibt die Summe
    /// des laufenden Jahres — dort ist sie die Klammer um die zwölf Balken.
    private var defaultBucket: PeriodEngine.Bucket? {
        guard granularity == .year else { return nil }
        return buckets.first { $0.year == today.year }
    }

    private var headlineBucket: PeriodEngine.Bucket? { selectedBucket ?? defaultBucket }

    private var headlineCaption: String {
        guard let bucket = headlineBucket else {
            // In der Jahresansicht gibt es keine Summe mehr, auf die
            // zurückzufallen wäre. Fehlt der Balken für das laufende Jahr,
            // steht das da — und nicht die Summe der anderen.
            return granularity == .year ? "\(today.year) · keine Ablesung" : totalCaption
        }
        let name = granularity == .year ? "\(bucket.year)" : "\(slotName(bucket)) \(bucket.year)"
        guard bucket.hasData else { return "\(name) · keine Ablesung" }
        // Der laufende Abschnitt sagt, aus wie vielen Tagen er bisher besteht.
        if bucket.range.contains(today) {
            guard !bucket.isComplete else { return name }
            return "\(name) · aus \(bucket.result.coveredDays) von \(bucket.range.spanInDays) Tagen"
        }
        let gruende = abgrenzung(bucket)
        return gruende.isEmpty ? name : ([name] + gruende).joined(separator: " · ")
    }

    /// **Woher die Zahl eines abgeschlossenen Abschnitts kommt.**
    ///
    /// Vom Gründer am 13. Oktober gemeldet: Über dem September stand
    /// „≈ 9 m³ · aus 21 von 30 Tagen", und das las sich wie eine Schätzung für
    /// einen Monat, der vorbei ist. „Leute werden nicht immer pünktlich zum 1.
    /// eines Monats neue Daten liefern … es soll sich zeigen, was in einem
    /// geschlossenen Monat verbraucht wurde."
    ///
    /// Die Zahl war richtig: Der Zähler wurde erst ab dem 10. abgelesen, und
    /// das Monatsende ist zeitanteilig aus der nächsten Ablesung im Oktober
    /// gerechnet, so wie es auch ein Versorger abgrenzt. Falsch war die
    /// Beschriftung, die beides in „21 von 30 Tagen" zusammenfasste. Jetzt
    /// nennt sie die Gründe einzeln, mit Datum (Produktprinzip 7):
    ///
    /// - Beginn später: „erst ab 10. September abgelesen"
    /// - Ende anteilig: „Monatsende anteilig aus der Ablesung am 12. Oktober"
    /// - Ende fehlt noch: „nur bis 28. September abgelesen, der Rest kommt mit
    ///   der nächsten Ablesung"
    ///
    /// Wer jeden Monat um den 3. abliest, hat an **beiden** Grenzen einen
    /// anteiligen Tag. Zwei lange Gründe hintereinander stünden dann über fast
    /// jedem Monat; deshalb wird das zu einer Zeile.
    private func abgrenzung(_ bucket: PeriodEngine.Bucket) -> [String] {
        guard let covered = bucket.result.coveredRange else { return [] }
        // Ausgeschrieben statt zusammengesetzt: „Jahr" + „sanfang" ergäbe
        // „Jahrsanfang".
        let anfang: String
        let ende: String
        switch bucket.granularity {
        case .month: anfang = "Monatsanfang"; ende = "Monatsende"
        case .quarter: anfang = "Quartalsanfang"; ende = "Quartalsende"
        case .year: anfang = "Jahresanfang"; ende = "Jahresende"
        }
        // Die Ablesung nach dem Dezember liegt im Januar des Folgejahrs; ohne
        // Jahreszahl hieße das Datum den Januar davor.
        func datum(_ day: CalendarDay) -> String {
            day.year == bucket.year ? germanDate(day) : "\(germanDate(day)) \(String(day.year))"
        }
        let tage = Set(readings.map(\.day))
        let spaeter = covered.start > bucket.range.start
        let vorher = spaeter || tage.contains(bucket.range.start)
            ? nil : tage.filter({ $0 < bucket.range.start }).max()
        let offen = covered.end < bucket.range.end
        let nachher = offen || tage.contains(bucket.range.end)
            ? nil : tage.filter({ $0 > bucket.range.end }).min()

        if let vorher, let nachher {
            return ["\(anfang) und -ende anteilig aus den Ablesungen am \(datum(vorher)) und \(datum(nachher))"]
        }
        var gruende: [String] = []
        if spaeter {
            gruende.append("erst ab \(datum(covered.start)) abgelesen")
        } else if let vorher {
            gruende.append("\(anfang) anteilig aus der Ablesung am \(datum(vorher))")
        }
        if offen {
            gruende.append("nur bis \(datum(covered.end)) abgelesen, der Rest kommt mit der nächsten Ablesung")
        } else if let nachher {
            gruende.append("\(ende) anteilig aus der Ablesung am \(datum(nachher))")
        }
        return gruende
    }

    private var headlineHasValue: Bool {
        guard let bucket = headlineBucket else { return granularity != .year }
        return bucket.hasData
    }

    private var headlineNumber: String {
        guard let bucket = headlineBucket else {
            return granularity == .year ? "—" : number(total, digits: 0)
        }
        guard bucket.hasData else { return "—" }
        return number(bucket.value, digits: 0)
    }

    /// Ob die Zahl gerechnet ist statt gemessen.
    ///
    /// Ohne Auswahl gilt sie für die Summe: Steckt in **einem** Abschnitt eine
    /// Interpolation, steckt sie auch in der Summe. Bis 0.74.0 stand sie dort
    /// ohne Zeichen — und hätte nach dieser Änderung ausgerechnet neben einem
    /// angetippten Monat mit „≈" gestanden, der in ihr enthalten ist.
    private var headlineIsApproximate: Bool {
        guard let bucket = headlineBucket else {
            return buckets.contains { $0.hasData && $0.result.confidence != .measured }
        }
        return bucket.hasData && bucket.result.confidence != .measured
    }

    /// Sagt, was die Summe umfasst — und wenn sie unvollständig ist, dass sie
    /// es ist. Eine Jahressumme, die im Mai endet, sieht sonst aus wie ein Jahr.
    private var totalCaption: String {
        var complete = buckets.filter(\.hasData).allSatisfy(\.isComplete)
        // Bei Kosten kommt eine zweite Lücke dazu: Abschnitte ohne Tarif.
        if metric == .cost {
            complete = complete && buckets.filter(\.hasData).allSatisfy { costs[$0.id] != nil }
        }
        // Nur noch für Monat und Quartal: Dort ist die Jahressumme die Klammer
        // um die Balken darunter. In der Jahresansicht steht seit 0.76.0 das
        // laufende Jahr, siehe `defaultBucket`.
        let base = "\(today.year), zusammen"
        return complete ? base : base + " · unvollständig"
    }

    // MARK: - Beschriftung

    private static let monthsShort = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
    private static let monthsLong = ["Januar", "Februar", "März", "April", "Mai", "Juni",
                                     "Juli", "August", "September", "Oktober", "November", "Dezember"]

    /// **Der Abschnitt sagt seinen Maßstab, nicht die Ansicht.**
    ///
    /// Bis 0.81.0 stand hier `switch granularity` — der Maßstab, auf den der
    /// Verlauf gerade eingestellt ist. Solange alle gezeigten Abschnitte
    /// daraus stammen, ist das dasselbe. Die Monatskarte in der Jahresansicht
    /// bricht das: Dort steht die Ansicht auf „Jahr" und die Abschnitte sind
    /// Monate — zwölf Balken hätten alle dieselbe Jahreszahl getragen.
    private func shortSlotName(_ bucket: PeriodEngine.Bucket) -> String {
        switch bucket.granularity {
        case .month: return Self.monthsShort[safe: bucket.slot - 1] ?? "\(bucket.slot)"
        case .quarter: return "Q\(bucket.slot)"
        case .year: return "\(bucket.year)"
        }
    }

    private func slotName(_ bucket: PeriodEngine.Bucket) -> String {
        switch granularity {
        case .month: return Self.monthsLong[safe: bucket.slot - 1] ?? "\(bucket.slot)"
        case .quarter: return "\(bucket.slot). Quartal"
        case .year: return "\(bucket.year)"
        }
    }

    /// Überschrift der Vergleichskarte. Beim Jahr steht die Jahreszahl schon
    /// in der Auswahl, sonst der Name des Abschnitts.
    /// Die Überschrift nennt den Ausschnitt, den die Zahlen meinen.
    ///
    /// **Warum nicht einfach „August".** Genau das stand da, über einer Zahl,
    /// die drei Tage meint — der Gründer las 11 kWh als Augustverbrauch und
    /// hielt sie für falsch. Sie war richtig, nur falsch beschriftet. Ein Satz
    /// weiter unten hat es erklärt; eine Zahl, die eine Erklärung braucht, ist
    /// die falsche Beschriftung.
    /// Die Überschrift nennt den Ausschnitt, den die Zahlen darunter meinen.
    ///
    /// **Vom Gerät gemeldet, Jahresansicht:** „beim Jahresvergleich passt doch
    /// etwas nicht? der ungefähr unten kann doch nicht weniger sein wie oben
    /// ist und Prognose."
    ///
    /// Oben stand „2026 · aus 237 von 365 Tagen · ≈ 1.652 kWh", unten in der
    /// Karte „2026 · ≈ 1.032 kWh". Beide Zahlen waren richtig: Verglichen wird
    /// der Ausschnitt, den **alle** gezeigten Jahre abdecken, und der ist
    /// kürzer als die 237 Tage oben. Nur stand über ihm „Jahresvergleich" und
    /// neben ihm „2026" — beides verspricht ein ganzes Jahr.
    ///
    /// Genau dafür gibt es diese Funktion seit 0.71.0, als „August" über einer
    /// Zahl stand, die drei Tage meinte. Monat und Quartal bekamen damals ihren
    /// Ausschnitt in die Überschrift; **die Jahresansicht kehrte eine Zeile
    /// vorher zurück** und behielt ihre falsche. Der Kommentar unter dem
    /// Diagramm behauptet seither, der Ausschnitt stehe in der Überschrift —
    /// für zwei von drei Maßstäben stimmte das.
    private func comparisonTitle(_ comparison: PeriodEngine.SlotComparison) -> String {
        let voll: String
        switch comparison.granularity {
        case .month: voll = Self.monthsLong[safe: comparison.slot - 1] ?? "\(comparison.slot)"
        case .quarter: voll = "\(comparison.slot). Quartal"
        case .year:
            guard comparison.isPartial else { return "Jahresvergleich" }
            return fensterText(comparison.window)
        }
        guard comparison.isPartial else { return voll }
        return "\(comparison.window.start.day).–\(letzterTag(comparison.window).day). \(voll)"
    }

    /// Der letzte Tag, der zum Ausschnitt gehört.
    ///
    /// Ein Verbrauch reicht von Ablesung zu Ablesung; endet er an einer
    /// Monatsgrenze, ist sein Ende der Erste des Folgemonats. Angezeigt stand
    /// dann „10.–1. September", gemeint war der 10. bis 30. Gefunden am
    /// 13. Oktober auf einem Bildschirmfoto des Gründers.
    private func letzterTag(_ window: DayRange) -> CalendarDay {
        guard window.end.day == 1, window.end > window.start,
              window.end.month != window.start.month || window.end.year != window.start.year
        else { return window.end }
        return window.end.adding(days: -1)
    }

    /// Ein Ausschnitt in Worten, ohne Jahreszahl — die steht in den Zeilen.
    ///
    /// Innerhalb eines Monats die knappe Form wie bei Monat und Quartal, sonst
    /// beide Enden ausgeschrieben. `end` ist einschließlich (`DayRange`), der
    /// genannte Tag gehört also dazu.
    private func fensterText(_ window: DayRange) -> String {
        let ende = letzterTag(window)
        if window.start.month == ende.month, window.start.year == ende.year {
            let name = Self.monthsLong[safe: window.start.month - 1] ?? "\(window.start.month)"
            return "\(window.start.day).–\(ende.day). \(name)"
        }
        return "\(germanDate(window.start)) bis \(germanDate(ende))"
    }

    private func percentText(_ change: Decimal) -> String {
        let sign = change < 0 ? "−" : "+"
        return "\(sign)\(number(abs(change) * 100, digits: 0)) % gegenüber Vorjahr"
    }

    private func germanDate(_ day: CalendarDay) -> String {
        var components = DateComponents()
        components.year = day.year
        components.month = day.month
        components.day = day.day
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let date = calendar.date(from: components) else { return day.description }
        return date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "de_DE")))
    }

    private func number(_ value: Decimal, digits: Int) -> String {
        value.formatted(.number.precision(.fractionLength(digits)).locale(Locale(identifier: "de_DE")))
    }

    private func double(_ value: Decimal) -> Double {
        NSDecimalNumber(decimal: value).doubleValue
    }
}

/// Die Liste aller Ablesungen — bewusst hinter einer Zeile versteckt.
///
/// Vom Nutzer so gewünscht: Beim Öffnen des Verlaufs interessiert der Verlauf,
/// nicht die Rohdaten. Wer sie braucht, findet sie an einer Stelle.
struct ReadingsList: View {

    let readings: [Reading]
    let unit: String
    let fractionDigits: Int
    /// Name je Zählwerk, aber nur wenn der Zähler mehr als eine Zahl führt.
    /// Bei einem gewöhnlichen Zähler stünde sonst „Bezug" an jeder Zeile —
    /// ein Wort, das der Nutzer nie gebraucht hat.
    var labels: [Register.ID: String] = [:]
    /// Der Zähler, zu dem die Ablesungen gehören. Ohne ihn ließe sich keine
    /// ändern: Stellen, Einheit und Gerätewechsel hängen am Zählwerk.
    var meteringPoint: MeteringPoint?
    /// Wird gerufen, wenn sich etwas geändert hat — der Verlauf dahinter muss
    /// dann neu rechnen.
    var onChanged: () -> Void = {}

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing: Reading?
    @State private var deleting: Reading?
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            List {
                if let problem {
                    Text(problem)
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.adverse)
                }
                ForEach(readings.reversed()) { reading in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            // Die Uhrzeit steht dabei, wenn eine angegeben
                            // wurde. Zwei Zeilen mit demselben Datum und
                            // verschiedenen Zahlen sehen sonst aus wie ein
                            // doppelter Eintrag — und genau das sollten sie
                            // nicht: Es sind Morgen und Abend.
                            Text(reading.time.map { "\(germanDate(reading.day)), \($0) Uhr" }
                                 ?? germanDate(reading.day))
                                .font(PulseText.detail)
                                .foregroundStyle(PulseColor.inkSecondary)
                            if let label = labels[reading.registerID] {
                                Text(label)
                                    .font(PulseText.detail)
                                    .foregroundStyle(PulseColor.inkTertiary)
                            }
                        }
                        Spacer(minLength: 10)
                        Text("\(number(reading.value)) \(unit)")
                            .font(.system(.body, weight: .medium))
                            .foregroundStyle(PulseColor.ink)
                        if meteringPoint != nil {
                            Image(systemName: "chevron.right")
                                .accessibilityHidden(true)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(PulseColor.inkTertiary)
                        }
                    }
                    // Die ganze Zeile führt zum Ändern, nicht nur die Schrift.
                    .contentShape(Rectangle())
                    .onTapGesture { if meteringPoint != nil { editing = reading } }
                    // Löschen zusätzlich über das Wischen — der schnelle Weg
                    // für den, der ihn kennt. Gefragt wird trotzdem: Eine
                    // gelöschte Ablesung ist nicht wiederzuholen.
                    .swipeActions(edge: .trailing) {
                        if meteringPoint != nil {
                            Button(role: .destructive) { deleting = reading } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                    }
                    // Als ein Satz: „1. Juni 2026, Hochtarif, 25.971,5 kWh".
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(meteringPoint == nil ? "" : "Öffnet die Ablesung zum Ändern")
                    .accessibilityAddTraits(meteringPoint == nil ? [] : .isButton)
                }
            }
            .navigationTitle("Ablesungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
            .sheet(item: $editing) { reading in
                if let meteringPoint {
                    ReadingEditor(reading: reading,
                                  meteringPoint: meteringPoint,
                                  others: readings.filter {
                                      $0.registerID == reading.registerID && $0.id != reading.id
                                  },
                                  onDone: {
                                      onChanged()
                                      dismiss()
                                  })
                }
            }
            .confirmationDialog("Diese Ablesung löschen?",
                                isPresented: Binding(get: { deleting != nil },
                                                     set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible) {
                Button("Löschen", role: .destructive) { entfernen() }
                Button("Abbrechen", role: .cancel) { deleting = nil }
            } message: {
                Text(deleting.map {
                    "Der Stand vom \(germanDate($0.day)) wird entfernt. Der Verbrauch davor und danach wird neu gerechnet."
                } ?? "")
            }
        }
    }

    /// **Warum das Blatt danach zugeht.** Die Liste hat ihre Ablesungen als
    /// Kopie bekommen; nach einer Änderung stimmt sie nicht mehr. Sie an Ort
    /// und Stelle nachzuladen hieße, denselben Bestand an zwei Orten zu führen
    /// — die Liste zeigt danach den Stand des Verlaufs dahinter, und der ist
    /// gerade neu gerechnet worden.
    private func entfernen() {
        guard let reading = deleting else { return }
        deleting = nil
        do {
            try PulseRepository(context: context).delete(readingID: reading.id)
            onChanged()
            dismiss()
        } catch {
            problem = "Die Ablesung ließ sich nicht löschen: \(error.localizedDescription)"
        }
    }

    private func germanDate(_ day: CalendarDay) -> String {
        var components = DateComponents()
        components.year = day.year
        components.month = day.month
        components.day = day.day
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let date = calendar.date(from: components) else { return day.description }
        return date.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "de_DE")))
    }

    private func number(_ value: Decimal) -> String {
        value.formatted(.number.precision(.fractionLength(fractionDigits)).locale(Locale(identifier: "de_DE")))
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}



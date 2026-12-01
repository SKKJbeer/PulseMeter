import SwiftUI
import StoreKit
import SwiftData
import PulseCore
import PulseData
import PulseUI

/// Gerüst der Navigation aus docs/03-ux-konzept.md: drei Ziele, keine
/// Einstellungen als vierter Tab.
struct RootView: View {

    /// Welcher Tab beim Start offen ist. Nur für die Bildschirmfotos: Ein
    /// automatischer Lauf kann nicht tippen, und ein Schirm, den niemand
    /// fotografiert, wird auch von niemandem angesehen — genau daran sind
    /// zuletzt drei Fehler im Erfassungsschirm monatelang vorbeigelaufen.
    @State private var tab: Int = {
        if Startschalter.einerVon("-pulse-verlauf", "-pulse-bericht") { return 1 }
        if Startschalter.einerVon("-pulse-zaehler", "-pulse-kaufen", "-pulse-import") { return 2 }
        return 0
    }()

    /// Welcher Zähler im Verlauf gezeigt werden soll, wenn jemand seine Karte
    /// auf der Übersicht antippt.
    ///
    /// Ein Wunsch, kein Zustand: Der Verlauf nimmt ihn entgegen und setzt ihn
    /// zurück. Bliebe er stehen, führte jeder spätere Wechsel auf den Verlauf
    /// wieder zu diesem Zähler — auch Wochen später.
    @State private var verlaufFuer: MeteringPoint.ID?

    /// Breit oder schmal — **nicht** iPhone oder iPad.
    ///
    /// Ein iPad im Splitview ist schmal, ein iPhone im Querformat teilweise
    /// breit, und ein Fenster ändert seine Klasse, während die App läuft. Wer
    /// auf das Gerät prüft (`UIDevice.current.userInterfaceIdiom`), bekommt bei
    /// jeder dieser Lagen die falsche Oberfläche.
    @Environment(\.horizontalSizeClass) private var breite

    /// Wohin ein Tipp von außen führt. Siehe ``Wegweiser``.
    @Environment(Wegweiser.self) private var wegweiser
    @Environment(\.modelContext) private var context
    @Environment(Datenstand.self) private var datenstand

    /// Der Zähler, dessen Ziffernblock ein Tipp von außen geöffnet hat.
    @State private var vonAussen: MeteringPoint?

    /// Ob die Szene im Vordergrund steht. Ein Wunsch wird erst dann genommen,
    /// siehe ``uebernimmWunsch()``.
    @Environment(\.scenePhase) private var phase

    /// Apples Bitte um eine Bewertung. Wann, entscheidet ``Bewertungsfrage``.
    @Environment(\.requestReview) private var bewerten

    /// „Neu in Zählora …“ nach einem Update. Wann, entscheidet ``Neuigkeiten``.
    @State private var neuigkeit: ReleaseNote?

    /// Die drei Ziele an einer Stelle. Vorher standen Name, Symbol und Nummer
    /// dreimal im `TabView`; mit einer zweiten Navigation wären es sechs
    /// Stellen gewesen, und die laufen auseinander.
    private static let ziele: [(nummer: Int, name: String, symbol: String)] = [
        (0, "Übersicht", "house"),
        (1, "Verlauf", "chart.bar"),
        (2, "Zähler", "gauge.medium"),
    ]

    var body: some View {
        Group {
            if breite == .regular {
                seitenleiste
            } else {
                tableiste
            }
        }
        .tint(PulseColor.tint)
        // Das Widget und jede Adresse `zaehlora://erfassen` kommen hier an.
        // Eine fremde Adresse zerlegt ``AppAddress`` zu nichts, und dann
        // passiert auch nichts.
        .onOpenURL { url in
            if let adresse = AppAddress(url: url) {
                wegweiser.springe(zu: adresse)
            }
        }
        // **Der Ziffernblock für einen Tipp von außen hängt hier, an der
        // Wurzel.** Es gibt keinen Wechsel des Schirms: Er geht über dem auf,
        // der gerade offen ist, und nach dem Sichern steht man wieder dort.
        .onChange(of: wegweiser.ziel) { _, _ in uebernimmWunsch() }
        // Beim Kaltstart kann der Wunsch schon stehen, bevor diese Ansicht da
        // ist, oder bevor die Szene im Vordergrund steht. Dann holt ihn das
        // eine oder das andere ab, je nachdem, was zuletzt kommt.
        .onAppear { uebernimmWunsch() }
        .onChange(of: phase) { _, neu in
            if neu == .active { uebernimmWunsch() }
        }
        .sheet(item: $vonAussen) { point in
            Rundgang(start: point, onSaved: { datenstand.geaendert() })
        }
        // **Hier an der Wurzel, weil jede Ablesung hier vorbeikommt.** Der
        // Ziffernblock geht an drei Stellen auf (Übersicht, Zählerliste, von
        // außen), und alle melden die Änderung über denselben Datenstand.
        .onChange(of: datenstand.version) { _, _ in fragNachBewertung() }
        .task { zeigNeuigkeiten() }
        // Wegwischen zählt wie „Weiter“: Gesehen ist gesehen.
        .sheet(item: $neuigkeit) { note in
            NeuigkeitenView(note: note)
                .onDisappear { Neuigkeiten.gesehen(note) }
        }
    }

    /// Zeigt einmal nach einem Update, was neu ist.
    ///
    /// **Nicht, wenn ein Tipp von außen den Ziffernblock öffnet.** Wer von der
    /// Erinnerung kommt, will ablesen; das Blatt wartet dann bis zum nächsten
    /// Start, gemerkt wird es erst nach dem Wegtippen.
    ///
    /// **Einen Augenblick später**, aus demselben Grund wie bei
    /// ``uebernimmWunsch()``: Ein Blatt, das aufgehen soll, während die Szene
    /// noch entsteht, verwirft SwiftUI ohne Meldung.
    private func zeigNeuigkeiten() {
        let zaehler = (try? context.fetchCount(FetchDescriptor<MeteringPointRecord>())) ?? 0
        guard let note = Neuigkeiten.beimStart(bestandVorhanden: zaehler > 0) else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            guard vonAussen == nil, wegweiser.ziel == nil else { return }
            neuigkeit = note
        }
    }

    /// Bittet einmal um eine Bewertung, nach der dritten Ablesung.
    ///
    /// **Anderthalb Sekunden später.** In dem Moment, in dem die Änderung
    /// ankommt, schließt sich gerade der Ziffernblock. Apples Blatt darüber
    /// wirkte, als hätte das Sichern etwas ausgelöst, das man wegklicken muss;
    /// danach steht man auf der Übersicht und sieht den neuen Verbrauch, und
    /// genau das ist der Moment, in dem die Frage passt.
    private func fragNachBewertung() {
        // Nicht mitten im Rundgang. Gemeldet wird noch einmal, wenn das
        // Blatt zu ist, und dann kommt die Frage (siehe ``Rundgang``).
        guard !Rundgang.laeuft, Bewertungsfrage.jetztFragen() else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1500))
            bewerten()
        }
    }

    /// Öffnet den Ziffernblock, den ein Tipp von außen verlangt.
    ///
    /// **Mit Kennung** genau diesen Zähler: So kommen Erinnerung und Widget an.
    /// **Ohne Kennung, oder wenn es den Zähler nicht mehr gibt**, den Zähler,
    /// den das Widget gerade zeigt (`WidgetSummary.headline`, der dringendste
    /// fällige, sonst der erste). Auf einen gelöschten Zähler zu zeigen wäre
    /// eine Sackgasse (Produktprinzip 4), und eine zweite Regel, welcher Zähler
    /// „am längsten wartet", hätte hier nichts verloren: Es gibt sie schon, im
    /// Rechenkern und geprüft.
    ///
    /// **Erst im Vordergrund, und einen Takt später.** Ein Tipp auf das Widget
    /// oder die Erinnerung startet die App meistens neu: Sie war beendet oder
    /// von iOS abgeräumt. Dann kommt die Adresse, während die Szene noch
    /// aufgebaut wird, und ein Blatt, das in diesem Moment aufgehen soll,
    /// verwirft SwiftUI ohne Meldung. Drei Läufe sind daran vergangen (439 bis
    /// 441). Der Wunsch bleibt deshalb stehen, bis die Szene aktiv ist, und
    /// das Blatt geht erst nach dem laufenden Durchgang auf.
    private func uebernimmWunsch() {
        guard case .capture(let gewuenscht)? = wegweiser.ziel,
              phase == .active else { return }
        wegweiser.erledigt()
        guard let points = try? PulseRepository(context: context).meteringPoints(),
              !points.isEmpty else { return }
        let bevorzugt = [gewuenscht, WidgetBridge.read()?.headline?.id].compactMap { $0 }
        let ziel = bevorzugt.lazy
            .compactMap { id in points.first { $0.id == id } }
            .first ?? points.first
        // Eine Viertelsekunde, damit das Fenster steht. Kürzer als jede
        // Bewegung, die ein Mensch am Zähler macht, und lang genug, dass der
        // erste Aufbau nach einem Kaltstart vorbei ist.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(250))
            vonAussen = ziel
        }
    }

    /// Schmal: die Tableiste, unverändert seit 0.1.
    private var tableiste: some View {
        TabView(selection: $tab) {
            ForEach(Self.ziele, id: \.nummer) { ziel in
                ansicht(ziel.nummer)
                    .tabItem { Label(ziel.name, systemImage: ziel.symbol) }
                    .tag(ziel.nummer)
            }
        }
    }

    /// Ob die Seitenleiste offen steht.
    ///
    /// **Hier stand, die Leiste sei zugeklappt gestartet und das sei die
    /// Sackgasse aus Produktprinzip 4. Das war falsch.** Der Beleg dafür war
    /// ein Knopf „Seitenleiste ausblenden" im Zugänglichkeitsbaum — den habe
    /// ich als Zeichen fürs Zuklappen gelesen. Er sagt das Gegenteil: Was sich
    /// ausblenden lässt, ist eingeblendet. Das Bildschirmfoto desselben Laufs
    /// zeigt die Leiste offen, mit allen drei Zielen.
    ///
    /// Die Angabe bleibt trotzdem stehen, aber aus einem anderen Grund: Sie
    /// sagt, was gelten soll, statt es der Vorgabe zu überlassen. Zuklappen
    /// darf man weiter; die App fängt nur nicht zugeklappt an.
    @State private var spalten: NavigationSplitViewVisibility = .all

    /// Breit: Seitenleiste links, Inhalt rechts.
    ///
    /// **Warum überhaupt eine andere Navigation.** Eine Tableiste am unteren
    /// Rand eines 13-Zoll-Bildschirms liegt dort, wo keine Hand ist, und lässt
    /// die drei Ziele wie einen Rest aussehen. Die Seitenleiste ist auf dem
    /// iPad das, was die Tableiste auf dem Telefon ist: der Ort, an dem man
    /// nachsieht, was es gibt.
    ///
    /// **Hier stand, `.balanced` sorge dafür, dass sich beide Spalten den
    /// Platz teilen. Das war falsch.** Der Stil bestimmt, wie der Platz
    /// aufgeteilt wird, *wenn* beide Spalten stehen — ob sie stehen,
    /// entscheidet ``spalten``. Ohne die Angabe klappte die Leiste im
    /// Hochformat zu, und `.balanced` änderte daran nichts. Der Stil bleibt
    /// trotzdem: Die Vorgabe schiebt die Leiste über den Inhalt, und der
    /// Inhalt springt beim Drehen in der Breite.
    private var seitenleiste: some View {
        NavigationSplitView(columnVisibility: $spalten) {
            List(Self.ziele, id: \.nummer, selection: auswahl) { ziel in
                // **Ein Element je Zeile, und das Symbol ist stumm.**
                //
                // Ohne `combine` bleiben Symbol und Schrift zwei Elemente, und
                // die Kennung darunter gilt für beide. Der Lauf 398 hat es so
                // gemeldet: „Failed to tap … identifier: 'ziel-Zähler', label:
                // 'gauge.medium'" — gegriffen wurde das Symbol, und ein Symbol
                // allein ist nicht antippbar.
                //
                // Wichtiger als die Prüfung ist aber, was dieselbe Zeile über
                // die Vorlesefunktion sagt: Dort stand als Beschriftung des
                // Symbols **`gauge.medium`** — der Name aus dem Symbolsatz von
                // Apple. Wer die App hört statt sie zu sehen, bekam an dieser
                // Stelle technisches Vokabular vorgelesen, und das schließt
                // Produktprinzip 6 aus. Das Symbol ist Schmuck neben einem
                // Wort, das schon dasteht; es hat nichts zu sagen.
                Label {
                    Text(ziel.name)
                } icon: {
                    Image(systemName: ziel.symbol).accessibilityHidden(true)
                }
                .tag(ziel.nummer)
                .accessibilityElement(children: .combine)
                // Die Kennung, weil die Bauform nicht zu erraten war: Drei
                // Läufe sind daran vergangen, dass eine Prüfung diese Zeile
                // suchte — als Zelle nicht da, als Knopf nicht da, und auf dem
                // Bildschirmfoto die ganze Zeit sichtbar.
                .accessibilityIdentifier("ziel-\(ziel.name)")
            }
            .navigationTitle("Zählora")
            .listStyle(.sidebar)
        } detail: {
            ansicht(tab)
        }
        .navigationSplitViewStyle(.balanced)
    }

    /// Die Auswahl der Seitenleiste als optionaler Wert.
    ///
    /// `List(selection:)` verlangt ein `Binding<Int?>`, der Rest der Ansicht
    /// arbeitet mit `Int`. Eine leere Auswahl gibt es hier nicht: Wer nichts
    /// wählt, sieht weiter, was er zuletzt gewählt hat — eine leere rechte
    /// Spalte wäre eine Sackgasse (Produktprinzip 4).
    private var auswahl: Binding<Int?> {
        Binding(get: { tab }, set: { if let neu = $0 { tab = neu } })
    }

    @ViewBuilder
    private func ansicht(_ nummer: Int) -> some View {
        switch nummer {
        case 1:  HistoryView(zeige: $verlaufFuer)
        case 2:  MetersView()
        default: OverviewView(oeffneVerlauf: { id in
                     verlaufFuer = id
                     tab = 1
                 })
        }
    }
}

struct PlaceholderView: View {
    let title: String
    let note: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(title, systemImage: "hammer", description: Text(note))
                .navigationTitle(title)
        }
    }
}

/// Ein Zähler, so weit für die Anzeige aufbereitet.
///
/// Die Ansicht rechnet nicht selbst — sie bekommt fertige Ergebnisse aus
/// `ConsumptionEngine`. Dadurch bleibt die Rechenlogik an einer Stelle und
/// bleibt ohne Simulator prüfbar.
struct MeterRow: Identifiable {
    let id: UUID
    let name: String
    let unit: String
    let symbolName: String
    let colorToken: String
    let lastValue: Decimal?
    let lastDay: CalendarDay?
    /// Wie viele Ablesungen es gibt. Null und eins sehen für den Rechenkern
    /// gleich aus — beide ergeben keinen Verbrauch —, für den Nutzer aber
    /// nicht: Bei eins fehlt nur noch eine.
    let readingCount: Int
    /// Nachkommastellen des Zählwerks — der Stand wird so geschrieben, wie er
    /// am Gerät abzulesen ist. Sonst steht derselbe Wert auf der Übersicht als
    /// „8.285,1" und im Erfassungsschirm als „8.285,100".
    let fractionDigits: Int
    let yearToDate: ConsumptionResult?
    let changeVersusLastYear: Decimal?
    let monthlySeries: [Double]
    let daysSinceReading: Int?
    let isDue: Bool
    /// Kosten des laufenden Jahres, `nil` ohne hinterlegten Tarif.
    let cost: Money?
    /// Ob der Betrag Schätzungen enthält.
    ///
    /// Er erbt die Verlässlichkeit vom Verbrauch: Steckt in der Menge eine
    /// Interpolation, steckt sie auch im Betrag. Bis 0.39.0 trug die Menge ihr
    /// Zeichen und der Euro-Betrag daneben nicht — dieselbe Unsicherheit,
    /// einmal gekennzeichnet und einmal nicht (Produktprinzip 7).
    let costIsApproximate: Bool
    /// Warum keine Kosten dastehen, wenn ein Tarif zwar da ist, aber nicht
    /// reicht — bei Gas ohne Zustandszahl und Brennwert etwa. Ein leeres Feld
    /// erklärt sich nicht; ein Satz schon.
    let costProblem: String?
    /// Gas und Heizöl in kWh, unter der Zahl vom Zähler (1.7). `nil` ohne
    /// Umrechnung oder ohne „Kosten und Preise“.
    var energyText: String? = nil
    /// Kosten je laufendem Abschnitt — Monat, Quartal, Jahr.
    ///
    /// **Vom Gründer am 3. September verlangt:** „wenn man die preise
    /// freigeschaltet hat, will ich in der Übersicht immer die Preise sehen auf
    /// Monats-, Quartals-, Jahres-Preise." Bis dahin stand dort nur das Jahr.
    ///
    /// Leer, solange `costsAndTariffs` nicht gekauft ist — dann gibt es keine
    /// Tarife und damit nichts zu rechnen. Leer auch ohne hinterlegten Tarif;
    /// dann greift wie bisher ``cost`` beziehungsweise ``costProblem``.
    let costSpans: [CostSpanRow.Span]
    /// Vorschau auf das Ende des Abrechnungszeitraums, wenn ein Abschlag
    /// hinterlegt ist.
    let outlook: ForecastEngine.PrepaymentOutlook?
    /// Was im laufenden Kalenderjahr voraussichtlich zusammenkommt.
    ///
    /// **Ohne Kauf und ohne Abschlag.** Bis 0.129.0 gab es auf der Übersicht
    /// einen Ausblick nur als Guthaben oder Nachzahlung, also nur mit Preisen
    /// und Abschlag. Wer einfach Zählerstände einträgt, sah keinen. Vom
    /// Gründer am 11. Oktober gemeldet: „ich bekomme keinen wirklichen
    /// Forecast in der App zum Verbrauch."
    let yearOutlook: ForecastEngine.Forecast?
    /// Eingespeiste Menge und Vergütung — nur bei einem Zweirichtungszähler.
    ///
    /// Getrennt von ``cost``, weil der Betrag dort bereits **netto** ist: Der
    /// Rechenkern zieht die Vergütung ab. Stünde die Gutschrift unter den
    /// Kosten, zöge jeder Leser sie ein zweites Mal ab — deshalb steht sie auf
    /// der Karte darüber.
    let feedIn: FeedIn?

    struct FeedIn {
        let quantity: Decimal
        let unit: String
        /// `nil`, solange kein Einspeisepreis hinterlegt ist. Dann steht die
        /// Menge allein da — eine Null wäre eine Behauptung über Geld, die
        /// niemand aufgestellt hat.
        let credit: Money?
    }
}

struct OverviewView: View {

    /// Wohin eine angetippte Karte führt. Ohne Angabe bleibt die Übersicht
    /// eine Anzeige — so, wie sie in Vorschauen und Prüfungen gebraucht wird.
    var oeffneVerlauf: ((MeteringPoint.ID) -> Void)?

    @Environment(\.modelContext) private var context
    @Environment(Datenstand.self) private var datenstand
    // Gebraucht wird davon nur eines: ob erinnert werden darf. Die Planung
    // laeuft nach jeder Ablesung mit und darf einen fehlenden Kauf nicht
    // uebergehen.
    @Environment(Purchase.self) private var purchase
    /// 1.10: das Wetter auf der Karte zum Heizungswechsel.
    @Environment(Wetter.self) private var wetter
    /// Siehe `RootView.breite`: gemessen wird das Fenster, nicht das Gerät.
    @Environment(\.horizontalSizeClass) private var breite
    /// Wie breit eine Karte im iPad-Raster mindestens ist, mit der Schrift
    /// gewachsen.
    ///
    /// Bis 0.117.2 standen hier feste 320 Punkt. Auf der größten Schriftstufe
    /// bekam das iPad damit zwei Spalten zu je 330 Punkt, und in einer davon
    /// passte „1.958 kWh" nicht mehr in eine Zeile. Die Zahl brach mitten in
    /// den Ziffern um und las sich als „1.9" über „58". Mit der Schrift
    /// wachsend wird aus dem Raster rechtzeitig eine Spalte.
    @ScaledMetric(relativeTo: .body) private var kartenbreite: CGFloat = 320
    @State private var rows: [MeterRow] = []
    @State private var points: [MeteringPoint] = []
    @State private var capturing: MeteringPoint?
    @State private var addingMeter = false
    @State private var importing = false
    @State private var problem: String?
    /// Welche Zahl gerade erklärt wird — `nil`, solange kein Blatt offen ist.
    @State private var erklaerung: ErklaerungsAnlass?
    /// 1.9: je Heizungswechsel eine Karte unter den Zählern.
    @State private var heizungen: [HeizungsKarte] = []
    @State private var heizungOffen: HeizungsKarte?
    @State private var heizungBearbeiten: MeteringPoint?
    @State private var heizungKauf = false
    @State private var heizungDanach: MeteringPoint?
    @State private var abgeloest: Set<MeteringPoint.ID> = []

    private var today: CalendarDay { CalendarDay.containing(Date(), in: .current) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(germanDate(today))
                        .font(PulseText.detail)
                        .foregroundStyle(PulseColor.inkTertiary)
                        .padding(.bottom, 2)

                    if let problem {
                        StatusBanner(tone: .notice, message: AttributedString(problem))
                    } else if !rows.isEmpty {
                        StatusBanner(tone: statusTone, message: statusMessage)
                    }

                    if rows.isEmpty && problem == nil {
                        emptyState
                    } else if breite == .regular {
                        // **Auf dem iPad nebeneinander, nicht untereinander.**
                        // Eine Karte über 1000 Punkte Breite hat drei Zahlen
                        // und viel Nichts dazwischen; das Auge braucht dann
                        // länger für „ist alles im Rahmen" als auf dem Telefon
                        // (Produktprinzip 3, fünf Sekunden).
                        //
                        // `adaptive` statt einer festen Spaltenzahl: Dasselbe
                        // Raster trägt das halbe und das ganze Fenster, und im
                        // Splitview zu einem Drittel wird von selbst wieder
                        // eine Spalte daraus.
                        //
                        // `.top`, weil das Raster sonst jede Karte in ihrer
                        // Zeile senkrecht mittig setzt. Eine Karte mit
                        // Einspeisung ist höher als eine ohne, und bis 0.117.2
                        // standen die Karten deshalb versetzt, die Köpfe auf
                        // verschiedener Höhe.
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: kartenbreite),
                                                     spacing: 12, alignment: .top)],
                                  spacing: 12) {
                            ForEach(rows) { row in card(for: row) }
                            ForEach(heizungen) { karte in heizungsKarte(karte) }
                        }
                    } else {
                        ForEach(rows) { row in card(for: row) }
                        ForEach(heizungen) { karte in heizungsKarte(karte) }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
            .background(PulseColor.ground)
            .navigationTitle("Übersicht")
            .onAppear(perform: start)
            // **Ein Weg für alle drei Ansichten.** Die Blätter melden nur, dass
            // sich etwas geändert hat; neu geladen wird hier, an derselben
            // Stelle, an der auch eine Änderung aus dem Verlauf oder der
            // Zählerliste ankommt. Zwei Wege wären zwei Gelegenheiten, dass
            // einer davon etwas ausrechnet, was der andere nicht kennt.
            .onChange(of: datenstand.version) { _, _ in reload() }
            // Eine neu geladene Gradtag-Tabelle ändert den Satz zum Wetter.
            .onChange(of: wetter.tabelle?.lastMonth) { _, _ in reload() }
            .sheet(item: $capturing) { point in
                Rundgang(start: point, onSaved: { datenstand.geaendert() })
            }
            .sheet(isPresented: $addingMeter) {
                MeterEditor(draft: MeterDraft(), readingCount: 0,
                            onDone: { datenstand.geaendert() })
            }
            .sheet(isPresented: $importing) {
                ImportView(onDone: { datenstand.geaendert() })
            }
            .sheet(item: $erklaerung) { anlass in
                ExplainView(name: anlass.name, outlook: anlass.outlook,
                            unit: anlass.unit)
            }
            // Erst schließen, dann das nächste Blatt: Zwei Blätter im selben
            // Augenblick zeigt SwiftUI nicht, das zweite fiele still weg.
            .sheet(item: $heizungOffen, onDismiss: {
                if let alt = heizungDanach { heizungDanach = nil; heizungBearbeiten = alt }
            }) { karte in
                HeizungsVergleichView(karte: karte) {
                    heizungDanach = karte.alt
                    heizungOffen = nil
                }
            }
            .sheet(item: $heizungBearbeiten) { alt in
                HeizungsWechselSheet(alt: alt, onDone: { datenstand.geaendert() })
            }
            .sheet(isPresented: $heizungKauf) {
                UnlockSheet(product: .heatPump)
            }
        }
    }

    private func heizungsKarte(_ karte: HeizungsKarte) -> some View {
        HeizungsKarteView(karte: karte,
                          onOpen: { heizungOffen = karte },
                          onUnlock: { heizungKauf = true },
                          darf: purchase.policy.canCompareHeating)
    }

    // MARK: - Bausteine

    private var emptyState: some View {
        PulseCard {
            VStack(spacing: 14) {
                Image(systemName: "gauge.medium")
                    .accessibilityHidden(true)
                    .font(.system(size: 34))
                    .foregroundStyle(PulseColor.inkTertiary)
                Text("Noch kein Zähler")
                    .font(PulseText.cardTitle)
                    .foregroundStyle(PulseColor.ink)
                Text("Leg deinen ersten Zähler an — Name und Art genügen. Danach trägst du den Stand ein, und der Rest ergibt sich.")
                    .font(PulseText.detail)
                    .foregroundStyle(PulseColor.inkSecondary)
                    .multilineTextAlignment(.center)

                // Die Hauptsache führt zum eigenen Zähler, nicht zu
                // Beispieldaten. „Beispieldaten anlegen" stand hier als
                // einzige Möglichkeit und war Entwicklersprache an der
                // Stelle, an der ein neuer Nutzer zum ersten Mal etwas tut.
                Button { addingMeter = true } label: {
                    Text("Ersten Zähler anlegen")
                        .font(.system(.body, weight: .semibold))
                        .foregroundStyle(PulseColor.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(PulseColor.tint, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                // Wer schon eine Liste führt, fängt nicht von vorn an.
                Button("Oder Stände aus einer Tabelle einlesen") { importing = true }
                    .font(.system(.subheadline, weight: .semibold))
                    .tint(PulseColor.tintInk)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("import-leer")
                Button("Stattdessen Beispieldaten anlegen", action: seed)
                    .font(PulseText.caption)
                    .foregroundStyle(PulseColor.inkTertiary)
            }
            .padding(20)
        }
    }

    private func card(for row: MeterRow) -> some View {
        let accent = PulseColor.resource(row.colorToken)
        return ValueCard(
            title: row.name,
            symbolName: row.symbolName,
            accent: accent,
            caption: periodCaption(for: row),
            value: valueText(for: row.yearToDate),
            isApproximate: isApproximate(row.yearToDate),
            unit: row.unit,
            secondary: row.energyText,
            detail: detailText(for: row),
            flagged: row.isDue,
            series: row.monthlySeries,
            onOpen: oeffneVerlauf.map { sprung in { sprung(row.id) } }
        ) {
            VStack(spacing: 0) {
                if let value = row.lastValue, let day = row.lastDay {
                    CardFooterRow("Stand \(number(value, digits: row.fractionDigits)) \(row.unit)") {
                        Text(germanDate(day))
                            .font(PulseText.detail)
                            .foregroundStyle(PulseColor.inkTertiary)
                    }
                    // Für die Oberflächenprüfung, die belegt, dass eine im
                    // Verlauf gelöschte Ablesung auch hier ankommt. Der Stand
                    // ist dafür die einzige Zahl, die sich zwangsläufig ändert:
                    // Ein Zählwerk läuft vorwärts, also ist der vorletzte Wert
                    // ein anderer als der letzte. Am Jahresverbrauch ließe sich
                    // dasselbe nur wahrscheinlich zeigen, und eine Prüfung, die
                    // meistens stimmt, ist keine.
                    .accessibilityIdentifier("kartenstand-\(row.name)")
                }
                jahresausblick(for: row)
                // Vor den Kosten, nicht danach: Der Betrag darunter ist
                // bereits netto — die Vergütung ist abgezogen. Stünde sie
                // hinterher, zöge sie jeder Leser ein zweites Mal ab.
                if let feed = row.feedIn {
                    CardFooterRow("Einspeisung \(number(feed.quantity, digits: 0)) \(feed.unit)") {
                        if let credit = feed.credit {
                            Text("≈ \(money(credit)) vergütet")
                                .font(PulseText.detail)
                                .foregroundStyle(PulseColor.favourable)
                        } else {
                            EmptyView()
                        }
                    }
                }
                // **Drei Abschnitte statt einem, sobald Preise gekauft sind.**
                // Die Jahreszahl steckt als dritte Spalte darin — deshalb tritt
                // diese Zeile an die Stelle der einzelnen Kostenzeile und nicht
                // daneben. Zweimal derselbe Jahresbetrag auf einer Karte wäre
                // nicht doppelt so deutlich, sondern nur doppelt.
                if row.costSpans.count == 1, let einzeln = row.costSpans.first,
                   let betrag = einzeln.amount {
                    CardFooterRow("Kosten \(einzeln.label)") {
                        Text((einzeln.isApproximate ? "≈ " : "") + betrag)
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(PulseColor.ink)
                    }
                    .accessibilityIdentifier("kosten-einzeln-\(row.name)")
                } else if !row.costSpans.isEmpty {
                    CostSpanRow(spans: row.costSpans)
                } else if let cost = row.cost {
                    CardFooterRow(costCaption(for: row)) {
                        // Dasselbe Zeichen wie über der großen Zahl und wie an
                        // der Einspeisung: Ein „≈" heißt in dieser App überall
                        // dasselbe.
                        Text((row.costIsApproximate ? "≈ " : "") + money(cost))
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(PulseColor.ink)
                    }
                } else if let costProblem = row.costProblem {
                    CardFooterRow(costProblem) { EmptyView() }
                }
                if let outlook = row.outlook {
                    // „Voraussichtlich" ist kein Füllwort: Die Zahl beruht auf
                    // einer Hochrechnung des restlichen Zeitraums, nicht auf
                    // gemessenem Verbrauch (Produktprinzip 7).
                    CardFooterRow("Abschlag \(money(outlook.totalPrepayment)) im Jahr") {
                        // **Antippbar, weil es die folgenreichste Zahl der App
                        // ist.** Wer ihr glaubt, ändert seinen Abschlag. Ohne
                        // Weg dahinter ist sie eine Sackgasse
                        // (Produktprinzip 4). Der Entwurf konnte das seit
                        // Langem, die App nicht — der Gründer hat es am
                        // 3. September genau so gefunden: im Klick-Dummy
                        // getippt, in der App nicht weitergekommen.
                        Button {
                            erklaerung = ErklaerungsAnlass(name: row.name,
                                                           outlook: outlook,
                                                           unit: row.unit)
                        } label: {
                            HStack(spacing: 3) {
                                Text(outlook.expectsRefund
                                     ? "≈ \(money(outlook.balance)) Guthaben"
                                     : "≈ \(money(Money(-outlook.balance.amount, outlook.balance.currency))) Nachzahlung")
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .accessibilityHidden(true)
                            }
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(outlook.expectsRefund ? PulseColor.favourable : PulseColor.adverse)
                        }
                        .buttonStyle(.plain)
                        // **Hinweis, nicht Beschriftung.** Der erste Anlauf
                        // setzte hier `accessibilityLabel("Wie diese Zahl
                        // entsteht")` — und überschrieb damit den Betrag. Wer
                        // die App hört statt sie zu sehen, hätte an dieser
                        // Stelle die Zahl verloren, um die es geht, und
                        // stattdessen den Namen des Knopfs bekommen. Der
                        // Oberflächentest hat es gefangen, weil er nach
                        // „Guthaben" sucht; ohne ihn wäre es niemandem
                        // aufgefallen, der sehen kann.
                        .accessibilityHint("Zeigt, wie diese Zahl entsteht")
                        .accessibilityIdentifier("erklaeren-\(row.name)")
                    }
                    // **Worauf die Zahl beruht, steht seit 1.8 hinter dem
                    // Antippen** (``ExplainView``, Unterzeile), nicht mehr als
                    // eigene Zeile darunter. Das „≈" kennzeichnet die Zahl als
                    // geschätzt (Produktprinzip 7); die Erklärzeile machte die
                    // Karte so lang, dass auf einem iPhone nur eine ganz
                    // daraufpasste (Prinzip 3).
                }
                Divider().overlay(PulseColor.hairline)
                Button {
                    capturing = points.first { $0.id == row.id }
                } label: {
                    Text("Stand eintragen")
                        .font(.system(.body, weight: .semibold))
                        .foregroundStyle(accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        // Der Schriftzug ist schmal, die Zeile breit. Ohne
                        // diese Zeile reagiert nur die Schrift — beim
                        // meistbenutzten Knopf der App.
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // **Der Knopf sagt, für welchen Zähler er gilt.**
                //
                // Sichtbar steht „Stand eintragen“ — in der Karte ist das
                // eindeutig, denn der Name steht zwei Zeilen darüber. Für
                // VoiceOver war es das nicht: Wer vier Zähler hat, fand vier
                // Knöpfe mit demselben Namen und musste sich merken, in
                // welcher Karte er gerade steht. Genau die Art Sackgasse, die
                // Produktprinzip 4 ausschließt.
                //
                // Aufgefallen ist es einer Oberflächenprüfung, die den
                // richtigen Knopf nicht ansprechen konnte.
                .accessibilityLabel("Stand eintragen für \(row.name)")
            }
        }
    }

    /// Beschriftet die große Zahl mit dem Zeitraum, den sie tatsächlich
    /// abdeckt — nicht mit dem, der angefragt wurde.
    ///
    /// Die Unterscheidung ist der Kern der wiederkehrenden Fehlerklasse aus
    /// CLAUDE.md. Auf dem Schirm sah sie zuletzt so aus: „1.181 m³" beim
    /// Gaszähler, groß und ohne Zusatz, obwohl die Ablesungen im Mai enden.
    /// Daneben „1.607 kWh" beim Strom, das bis August reicht. Zwei Zahlen
    /// untereinander, die verschiedene Ausschnitte des Jahres meinen und
    /// dieselbe Form haben — der Vergleich, zu dem die Karte einlädt, ist
    /// dann falsch, und niemand kann es sehen.
    /// **Der Ausblick aufs Jahr, auf jeder Karte.**
    ///
    /// Links „Erwartet für 2026", rechts die Zahl mit ≈. Worauf sie beruht,
    /// zeigt der Verlauf, in den die Zeile führt. Mit einer einzigen Ablesung
    /// steht statt der Zahl, was noch fehlt.
    @ViewBuilder
    private func jahresausblick(for row: MeterRow) -> some View {
        let titel = "Erwartet für \(today.year)"
        if let ausblick = row.yearOutlook, ausblick.daysRemaining > 0 {
            let zahl = "\(number(ausblick.projected.value, digits: 0)) \(row.unit)"
            // **Die ganze Zeile ist der Knopf, nicht nur die Zahl.**
            // `CardFooterRow` fasst seine Teile für VoiceOver zu einem Element
            // zusammen, und ein Knopf darin fiel dabei heraus: Vorgelesen
            // wurde „Erwartet für 2026" ohne Zahl. Der Oberflächentest hat es
            // im ersten Lauf gefunden.
            Button {
                oeffneVerlauf?(row.id)
            } label: {
                CardFooterRow(titel) {
                    HStack(spacing: 3) {
                        Text("≈ \(zahl)")
                        if oeffneVerlauf != nil {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                        }
                    }
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(PulseColor.ink)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(oeffneVerlauf == nil)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(titel): ungefähr \(zahl)")
            .accessibilityHint(oeffneVerlauf == nil ? "" : "Öffnet den Verlauf")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("jahresausblick-\(row.name)")
            // Die Grundlage („Aus 212 Tagen hochgerechnet …") steht seit 1.8
            // im Verlauf, wohin diese Zeile führt — nicht mehr auf der Karte.
        } else if row.yearOutlook == nil, row.readingCount >= 1 {
            // Auch zwei Ablesungen am selben Tag ergeben noch keinen
            // Verbrauch. Dann stand hier bis 0.130.1 gar nichts.
            CardFooterRow(titel) {
                Text(row.readingCount == 1 ? "ab der zweiten Ablesung" : "ab der nächsten Ablesung")
                    .font(PulseText.detail)
                    .foregroundStyle(PulseColor.inkTertiary)
            }
            .accessibilityIdentifier("jahresausblick-\(row.name)")
        }
    }

    private func periodCaption(for row: MeterRow) -> String {
        guard let result = row.yearToDate else { return "Noch keine Ablesung" }
        if case .none = result.coverage {
            return row.readingCount == 0 ? "Noch keine Ablesung" : "Seit der ersten Ablesung"
        }
        return periodText(for: result)
    }

    /// Derselbe Satz, gebildet allein aus dem Ergebnis.
    ///
    /// Herausgelöst, weil das Widget ihn ebenfalls braucht und eine zweite
    /// Fassung früher oder später eine andere Beschriftung zeigte als der
    /// Bildschirm daneben.
    ///
    /// Eigener Name statt einer Überladung: Zwei Funktionen `periodCaption(for:)`
    /// mit `MeterRow` und `ConsumptionResult?` wären in einem Abschluss eine
    /// Einladung an den Typprüfer, die falsche zu wählen — und ich baue hier
    /// gerade ohne Compiler zur Hand.
    private func periodText(for result: ConsumptionResult?) -> String {
        guard let result else { return "Noch keine Ablesung" }

        // Ein verkürzter Zeitraum wird als Spanne ausgeschrieben, nicht als
        // „Seit Jahresbeginn" mit angehängtem Vorbehalt. Der Grund ist
        // praktisch: Wer den Strom am 1. August abliest, hat am 5. August eine
        // Zahl, die vier Tage zurückliegt — das ist normal. Beim Gaszähler
        // sind es drei Monate. Als Vorbehalt gelesen sähen beide gleich
        // dringlich aus; als Spanne stehen „bis 1. August" und „bis 1. Mai"
        // nebeneinander, und der Unterschied ist ohne ein Wort zu sehen.
        let period: String
        switch result.coverage {
        case .none:
            return "Noch keine Ablesung"
        case .full:
            period = "Seit Jahresbeginn"
        case .startsLate(let firstDay):
            period = "Seit \(shortDate(firstDay))"
        case .endsEarly(let lastDay):
            period = "\(shortDate(result.requestedRange.start)) bis \(shortDate(lastDay))"
        case .partial(let firstDay, let lastDay):
            period = "\(shortDate(firstDay)) bis \(shortDate(lastDay))"
        }

        // Nur die stärkere Einstufung bekommt Worte. Ein an der Jahresgrenze
        // interpolierter Startwert ist bei jedem länger geführten Zähler der
        // Normalfall; stünde dort jedes Mal ein Hinweis, läse ihn niemand
        // mehr. Diesen Fall trägt das Zeichen vor der Zahl.
        return result.confidence == .estimated ? period + " · enthält Schätzungen" : period
    }

    /// Beschriftet den Betrag mit dem Zeitraum, den er abdeckt.
    ///
    /// Vorher stand dort fest „Kosten seit Jahresbeginn". Auf dem Bild vom
    /// 6. August sah das so aus: Der Gaszähler war seit dem 1. Mai nicht
    /// abgelesen, die Karte sagte das auch — und zwei Zeilen tiefer standen
    /// 1.399,41 € „seit Jahresbeginn". Drei Monate, die der Betrag nicht
    /// enthält. Es ist die wiederkehrende Fehlerklasse aus CLAUDE.md, diesmal
    /// nicht in der Rechnung, sondern in ihrer Beschriftung: Die Zahl war
    /// richtig, der Satz darüber nicht.
    ///
    /// Der Zeitraum kommt aus derselben Quelle wie die Kopfzeile der Karte,
    /// damit beide nicht auseinanderlaufen können.
    private func costCaption(for row: MeterRow) -> String {
        guard let result = row.yearToDate else { return "Kosten" }
        switch result.coverage {
        case .none:
            return "Kosten"
        case .full:
            return "Kosten seit Jahresbeginn"
        case .startsLate(let firstDay):
            return "Kosten seit \(shortDate(firstDay))"
        case .endsEarly(let lastDay):
            return "Kosten bis \(shortDate(lastDay))"
        case .partial(let firstDay, let lastDay):
            return "Kosten \(shortDate(firstDay)) bis \(shortDate(lastDay))"
        }
    }

    /// Ein Strich statt einer Null, wenn für den Zeitraum nichts vorliegt:
    /// Unbekannt ist nicht dasselbe wie null verbraucht.
    private func valueText(for result: ConsumptionResult?) -> String {
        guard let result, result.hasData else { return "—" }
        return number(result.quantity.value, digits: 0)
    }

    /// Produktprinzip 7: Was nicht ausschließlich auf gemessenen Werten
    /// beruht, wird als solches gekennzeichnet.
    /// Gas und Heizöl in kWh, für die Zeile unter der Zahl (1.7).
    ///
    /// Über denselben Ausschnitt wie die Zahl darüber und je Preisabschnitt
    /// mit der Umrechnung, die dort galt (`EnergyDisplay`). Ein „≈“, wenn die
    /// Zahl darüber eins trägt oder der Heizwert geschätzt ist; Heizöl auf
    /// zehn gerundet, weil eine Zahl aus einem angenommenen Heizwert keine
    /// Kilowattstunde genau ist.
    private func energyText(point: MeteringPoint, readings: [Reading],
                            tariffs: [Tariff], result: ConsumptionResult) -> String? {
        guard result.hasData, let covered = result.coveredRange else { return nil }
        let draws = point.registers.filter { $0.direction == .consumption }
        guard !draws.isEmpty else { return nil }
        var total = Decimal(0)
        for register in draws {
            guard let kwh = EnergyDisplay.kilowattHours(register: register, readings: readings,
                                                        tariffs: tariffs, in: covered)
            else { return nil }
            total += kwh.value
        }
        let geschaetzt = draws.contains { EnergyDisplay.isEstimate(unit: $0.unit) }
        if geschaetzt {
            var gerundet = Decimal(), zehntel = total / 10
            NSDecimalRound(&gerundet, &zehntel, 0, .plain)
            return "≈ \(number(gerundet * 10, digits: 0)) kWh"
        }
        return (isApproximate(result) ? "≈ " : "") + "\(number(total, digits: 0)) kWh"
    }

    private func isApproximate(_ result: ConsumptionResult?) -> Bool {
        guard let result, result.hasData else { return false }
        return result.confidence != .measured
    }

    private func detailText(for row: MeterRow) -> Text {
        if row.isDue {
            return Text(row.daysSinceReading.map { "Seit \($0) Tagen fällig" }
                        ?? "Noch nie abgelesen")
        }
        guard let change = row.changeVersusLastYear else {
            // Mit genau einer Ablesung steht noch kein Verbrauch fest — das
            // ist kein Mangel, sondern der zweite Schritt. Die Karte sagt ihn.
            return Text(row.readingCount == 1
                        ? "Der Verbrauch ergibt sich aus zwei Ablesungen"
                        : "Noch kein Vergleichswert")
        }
        let sign = change < 0 ? "−" : "+"
        let percent = number(abs(change) * 100, digits: 0)
        return Text("\(sign)\(percent) %")
            .foregroundColor(change < 0 ? PulseColor.favourable : PulseColor.adverse)
            + Text(" gegenüber Vorjahr")
    }

    private var statusTone: StatusBanner.Tone {
        rows.contains(where: \.isDue) ? .notice : .calm
    }

    /// **Ein kurzer Satz, seit 1.8.** Vorher: „Gas ist seit 102 Tagen nicht
    /// abgelesen. Ohne aktuellen Stand ist die Vorschau ungenau." — und
    /// dieselbe Dauer noch einmal auf der Karte, dazu ein Schild „Fällig".
    /// Bei größter Schrift füllte der Satz allein den Bildschirm. Die Dauer
    /// steht jetzt nur auf der Karte, bei ihrem Zähler.
    ///
    /// Ein nie abgelesener Zähler ist fällig (`isDue`) — sonst meldete die
    /// App „Alles im Rahmen." genau beim ersten Öffnen.
    private var statusMessage: AttributedString {
        let faellig = rows.filter(\.isDue).map(\.name)
        var text = AttributedString(faellig.isEmpty ? "Alles im Rahmen." : Self.faelligSatz(faellig))
        text.font = .system(.subheadline, weight: .semibold)
        return text
    }

    /// „Gas ist fällig." / „Gas und Wasser sind fällig." / „Gas, Wasser und
    /// Strom sind fällig." — wie `faelligSatz` im Klick-Dummy.
    static func faelligSatz(_ namen: [String]) -> String {
        guard let letzter = namen.last else { return "" }
        if namen.count == 1 { return "\(letzter) ist fällig." }
        return "\(namen.dropLast().joined(separator: ", ")) und \(letzter) sind fällig."
    }

    // MARK: - Daten

    /// Beim Start. Liest, was da ist.
    ///
    /// Zurückgesetzt und mit Beispielen befüllt wird nicht mehr hier, sondern
    /// beim Start der App in ``LaunchFixture``. Der Grund steht dort: Ein Lauf,
    /// der in einem anderen Tab beginnt, erreichte diese Stelle nie, und die
    /// Bildschirmfotos hingen dadurch voneinander ab.
    private func start() {
        reload()

        // Öffnet den Erfassungsschirm gleich beim Start. Nur für die
        // Bildschirmfotos: Es ist der wichtigste Schirm der App und der
        // einzige, den ein automatischer Lauf sonst nie zu Gesicht bekommt —
        // `simctl` kann nicht tippen.
        if Startschalter.einerVon("-pulse-capture-pv", "-pulse-capture-step2") {
            // Eigener Schalter für den Zweirichtungszähler: `-pulse-capture`
            // nimmt den ersten Zähler, und das ist Gas mit einem einzigen
            // Zählwerk. Der zweistufige Ablauf — erst Bezug, dann Einspeisung —
            // kam dadurch auf keinem Bild vor, obwohl er neu ist.
            capturing = points.first { $0.registers.count > 1 } ?? points.first
        } else if Startschalter.gesetzt("-pulse-capture") {
            capturing = points.first
        }
        // Für die eigene Produktseite „Wärmepumpe“: der Vergleich vorher und
        // nachher, und das Blatt, in dem man den Wechsel einträgt. Beides
        // erreicht `simctl` sonst nicht, es kann nicht tippen.
        if Startschalter.gesetzt("-pulse-heizungsvergleich") {
            heizungOffen = heizungen.first
        } else if Startschalter.gesetzt("-pulse-heizungswechsel") {
            heizungBearbeiten = points.first(where: HeatingChange.canBeOldMeter)
        }
    }

    private func reload() {
        problem = nil
        do {
            let repository = PulseRepository(context: context)
            let points = try repository.meteringPoints()
            self.points = points
            let today = self.today
            guard let yearStart = CalendarDay(year: today.year, month: 1, day: 1),
                  let yearRange = DayRange(start: yearStart, end: today) else { return }
            let wechsel = try repository.heatingChanges()
            // **Ein abgelöster Zähler ist nie fällig.** Nach dem Wechsel liest
            // niemand mehr den Gaszähler ab; die Übersicht hätte ihn sonst
            // jeden Monat angemahnt, und die Erinnerung gleich mit.
            let abgeloest = Set(wechsel.filter { $0.day <= today }.map(\.oldMeterID))
            self.abgeloest = abgeloest

            rows = try points.map { point in
                guard let register = point.primaryRegister else {
                    return MeterRow(id: point.id, name: point.name, unit: "",
                                    symbolName: point.appearance.symbolName,
                                    colorToken: point.appearance.colorToken,
                                    lastValue: nil, lastDay: nil, readingCount: 0,
                                    fractionDigits: 0, yearToDate: nil,
                                    changeVersusLastYear: nil, monthlySeries: [],
                                    daysSinceReading: nil, isDue: false,
                                    cost: nil, costIsApproximate: false,
                                    costProblem: nil, costSpans: [],
                                    outlook: nil, yearOutlook: nil, feedIn: nil)
                }
                // **Zwei Listen, und die Namen sagen welche.**
                //
                // `primary` sind die Ablesungen des Bezugs, `everything` die
                // aller Zählwerke. Beide hießen einmal `readings`, und beim
                // Umstellen auf den Zweirichtungszähler bekam die
                // Abschlagsvorschau die falsche: Sie rechnete dann, als gäbe
                // es die Anlage nicht, und zeigte auf den Cent denselben Wert
                // wie vorher. Ein Name, der die Verwechslung nicht bemerkbar
                // macht, ist ein Fehler, der auf seine Gelegenheit wartet.
                //
                // Menge, Stand und Vorjahresvergleich gehören zum **Bezug** —
                // sonst stünde bei einem PV-Zähler der Einspeisestand auf der
                // Karte. Kosten, Vorschau und Einspeisezeile gehören zur
                // **Messstelle**, weil die Vergütung dort gegengerechnet wird.
                let primary = try repository.readings(for: register.id)
                let everything = point.registers.count > 1
                    ? try repository.readings(for: point)
                    : primary
                let last = primary.last
                // **Ohne den Kauf keine Tarife, und damit nirgends ein
                // Betrag.**
                //
                // Bis 0.104.0 hing die Kostenanzeige daran, *ob Tarife
                // vorliegen* — nicht daran, ob jemand sie freigeschaltet hat.
                // Der Knopf „Beispieldaten anlegen" legt welche an, und damit
                // bekam jeder Kosten, Abschlagsvorschau und Einspeisevergütung
                // geschenkt. Gefunden hat es ein Audit der Website gegen den
                // Quelltext; drei von fünf Käufen waren mit einem Tipp offen.
                //
                // Die Sperre sitzt hier und nicht an den drei Stellen darunter:
                // Kosten, Vorschau und Vergütung rechnen alle aus dieser Liste,
                // und drei Prüfungen wären drei Gelegenheiten, dass eine davon
                // beim nächsten Umbau vergessen wird. Die Daten bleiben
                // unangetastet — nach dem Kauf ist alles sofort wieder da.
                let tariffs = purchase.allows(.costsAndTariffs)
                    ? try repository.tariffs(for: point.id) : []
                let periods = try repository.billingPeriods(for: point.id)
                // **Menge und Vergleich gehören zum Zähler, nicht zum ersten
                // Zählwerk.** Bei einem Doppeltarifzähler stünde sonst der
                // Hochtarif allein auf der Karte, und der Niedertarif fehlte
                // wortlos. Beim Zweirichtungszähler ändert sich dadurch nichts:
                // Die Einspeisung ist kein Bezug und zählt nicht mit.
                let result = ConsumptionEngine.consumption(meteringPoint: point,
                                                           readings: everything, in: yearRange)
                // **Die Kosten über denselben Ausschnitt wie die Menge darüber.**
                // Vor 0.148.0 lief der Grundpreis bis heute, der Verbrauch nur
                // bis zur letzten Ablesung: „bis 1. August" stand über einem
                // Betrag, der den Grundpreis bis November enthielt. Der
                // Klick-Dummy schnitt schon immer zu (`costYearToDate`).
                let costs: KostenErgebnis = Self.abgedeckt(yearRange, von: result)
                    .map { cost(point: point, readings: everything, tariffs: tariffs, in: $0) }
                    ?? (nil, false, nil)
                let comparison = ConsumptionEngine.yearOverYear(meteringPoint: point,
                                                               readings: everything, in: yearRange)
                var row = MeterRow(
                    id: point.id,
                    name: point.name,
                    unit: register.unit.symbol,
                    symbolName: point.appearance.symbolName,
                    colorToken: point.appearance.colorToken,
                    lastValue: last?.value,
                    lastDay: last?.day,
                    readingCount: primary.count,
                    fractionDigits: register.fractionDigits,
                    yearToDate: result,
                    changeVersusLastYear: comparison?.relativeChange,
                    monthlySeries: monthlySeries(point: point, readings: everything, today: today),
                    daysSinceReading: last.map { today.days(since: $0.day) },
                    isDue: !abgeloest.contains(point.id)
                        && ConsumptionEngine.isReadingDue(meteringPoint: point,
                                                          readings: primary, today: today),
                    cost: costs.value,
                    costIsApproximate: costs.isApproximate,
                    costProblem: costs.problem,
                    costSpans: costSpans(point: point, readings: everything,
                                         tariffs: tariffs, yearResult: result,
                                         today: today),
                    outlook: outlook(point: point, readings: everything,
                                     tariffs: tariffs, periods: periods),
                    yearOutlook: PeriodEngine.range(year: today.year, slot: 1, granularity: .year)
                        .flatMap { ganzesJahr in
                            ForecastEngine.forecast(meteringPoint: point, readings: everything,
                                                    period: ganzesJahr, today: today)
                        },
                    feedIn: feedIn(point: point, readings: everything,
                                   tariffs: tariffs, in: yearRange)
                )
                row.energyText = energyText(point: point, readings: everything,
                                            tariffs: tariffs, result: result)
                return row
            }
            let haeuser = (try? repository.properties()) ?? []
            heizungen = try wechsel.compactMap { change in
                guard let alt = points.first(where: { $0.id == change.oldMeterID }),
                      let neu = points.first(where: { $0.id == change.newMeterID }) else { return nil }
                let mitBetraegen = purchase.allows(.costsAndTariffs)
                let tarife = mitBetraegen
                    ? try repository.tariffs(for: alt.id) + repository.tariffs(for: neu.id) : []
                let neuAblesungen = try repository.readings(for: neu)
                let ablesungen = try repository.readings(for: alt) + neuAblesungen
                let outcome = HeatingComparison.compare(
                    change: change, old: alt, new: neu,
                    readings: ablesungen, tariffs: tarife, today: today)
                var karte = HeizungsKarte(change: change, alt: alt, neu: neu,
                                          outcome: outcome, mitBetraegen: mitBetraegen)
                if case .compared(let r) = outcome {
                    // Postleitzahl des Hauses, Sockel aus den Sommermonaten
                    // der Wärmepumpe (wie im Verlauf, `recomputeWetter`).
                    let plz = haeuser.first { $0.id == alt.propertyID }?.postalCode
                    let sommer = [today.year - 2, today.year - 1, today.year].flatMap { jahr in
                        PeriodEngine.buckets(meteringPoint: neu, readings: neuAblesungen,
                                             year: jahr, granularity: .month)
                            .filter { (6...8).contains($0.slot) && $0.isComplete && $0.result.restsOnOwnReadings }
                            .map { (range: $0.range, amount: $0.value) }
                    }
                    karte.wetter = HeizungsWetter.rechnen(
                        r, wetter: wetter, postleitzahl: plz,
                        darfBereinigen: purchase.policy.canSeeWeatherAdjusted, sommer: sommer)
                }
                return karte
            }

            // Das Widget bekommt dieselbe Rechnung wie dieser Schirm, nur
            // kleiner. Gebaut wird sie in `PulseCore`, damit die beiden nicht
            // auseinanderlaufen können — ein Widget, das eine andere Zahl
            // zeigt als der Bildschirm daneben, ist schlimmer als keines.
            WidgetBridge.write(WidgetSummary.build(
                meteringPoints: points,
                readings: Dictionary(uniqueKeysWithValues: try points.map { point in
                    (point.id, try repository.readings(for: point))
                }),
                range: yearRange,
                today: today,
                caption: { result in periodText(for: result) }))
            // Siri kennt die Zähler aus derselben Datei. Nach dem Schreiben
            // melden, sonst hieße ein umbenannter Zähler für Siri weiter wie
            // vorher.
            ZaehloraKurzbefehle.aktualisieren()

            // Eine Ablesung verschiebt den nächsten Termin. Ohne dieses
            // Nachziehen käme die Erinnerung zu einem Zeitpunkt, an dem längst
            // nichts mehr fällig ist — und der Hinweis verlöre seinen Wert.
            // Ohne erteilte Erlaubnis tut der Aufruf nichts.
            Task { await rescheduleReminders() }
        } catch {
            problem = "Die Zähler ließen sich nicht laden: \(error.localizedDescription)"
        }
    }

    private func rescheduleReminders() async {
        guard !points.isEmpty else { return }
        do {
            let repository = PulseRepository(context: context)
            var byMeter: [MeteringPoint.ID: [Reading]] = [:]
            for point in points where !abgeloest.contains(point.id) {
                guard let register = point.primaryRegister else { continue }
                byMeter[point.id] = try repository.readings(for: register.id)
            }
            await Reminders.reschedule(meteringPoints: points.filter { !abgeloest.contains($0.id) },
                                       readings: byMeter,
                                       today: today,
                                       darfErinnern: purchase.policy.canRemind)
        } catch {
            // Erinnerungen sind Beiwerk. Wenn sie sich nicht planen lassen,
            // darf das die Übersicht nicht mit einer Fehlermeldung belegen.
        }
    }

    /// Kosten des Zeitraums — oder der Grund, warum es keine gibt.
    ///
    /// Ohne Tarif ist beides `nil`: Das ist kein Fehler, sondern der
    /// Normalfall, solange niemand Preise eingetragen hat. Ein hinterlegter
    /// Tarif, der nicht reicht, ist dagegen etwas, das der Nutzer beheben kann
    /// — und dann muss dastehen, was fehlt.
    private func cost(point: MeteringPoint, readings: [Reading], tariffs: [Tariff],
                      in range: DayRange) -> (value: Money?, isApproximate: Bool, problem: String?) {
        guard !tariffs.isEmpty else { return (nil, false, nil) }
        do {
            guard let result = try CostEngine.cost(meteringPoint: point, readings: readings,
                                                   tariffs: tariffs, in: range)
            else { return (nil, false, nil) }
            // Der Rechenkern reicht die Verlässlichkeit vom Verbrauch bis in
            // den Betrag durch. Sie hier fallen zu lassen hieße, eine
            // geschätzte Zahl als gemessene auszugeben.
            return (result.total, result.confidence != .measured, nil)
        } catch CostEngine.CostError.missingConversion {
            return (nil, false, "Für die Kosten fehlen Zustandszahl und Brennwert von deiner Rechnung.")
        } catch CostEngine.CostError.noTariff {
            return (nil, false, nil)
        } catch {
            return (nil, false, "Die Kosten ließen sich nicht berechnen.")
        }
    }

    /// Kosten für Monat, Quartal und Jahr — jeder Abschnitt bis heute.
    ///
    /// **Jeder Betrag wird für seinen eigenen Zeitraum gerechnet, keiner wird
    /// aus einem anderen abgeleitet.** Der Monatsbetrag aus dem Jahresbetrag zu
    /// schätzen wäre die wiederkehrende Fehlerklasse dieses Projekts in ihrer
    /// reinsten Form: ein Zeitraum, den die Daten abdecken, geteilt durch einen,
    /// den sie nicht abdecken. Bei einem Gaszähler läge das im Februar um mehr
    /// als das Doppelte daneben.
    ///
    /// Widerspruchsfrei sind die drei trotzdem, weil ``CostEngine`` den
    /// Grundpreis je Tag umlegt (`monthlyBasePrice * 12 / daysInYear`) und nicht
    /// je Aufruf. Sonst stünde er dreimal darin.
    ///
    /// Leer ohne Tarif — dann bleibt es bei der bisherigen einzelnen Zeile
    /// beziehungsweise bei ``costProblem``.
    private func costSpans(point: MeteringPoint, readings: [Reading],
                           tariffs: [Tariff], yearResult: ConsumptionResult?,
                           today: CalendarDay) -> [CostSpanRow.Span] {
        guard !tariffs.isEmpty, let yearResult else { return [] }

        let abschnitte: [(String, PeriodEngine.Granularity)] = [
            ("monat", .month), ("quartal", .quarter), ("jahr", .year),
        ]
        let spans: [CostSpanRow.Span] = abschnitte.compactMap { kennung, granularitaet -> CostSpanRow.Span? in
            guard let range = PeriodEngine.runningRange(containing: today,
                                                        granularity: granularitaet)
            else { return nil }
            // **Nur über den Teil des Abschnitts, den Ablesungen abdecken.**
            // Vor 0.148.0 stand beim Gaszähler, seit August nicht abgelesen,
            // „November ≈ 4,77 €": der Grundpreis von elf Tagen, ohne einen
            // Kubikmeter Gas. Der Verbrauch fehlte, weil es keine Ablesung
            // gab, und der Betrag sah trotzdem wie Kosten aus — die
            // Fehlerklasse aus CLAUDE.md. Jetzt steht dort ein Strich, wie
            // im Klick-Dummy (`costSpans`) schon immer.
            let ergebnis: KostenErgebnis = Self.abgedeckt(range, von: yearResult)
                .map { cost(point: point, readings: readings, tariffs: tariffs, in: $0) }
                ?? (nil, false, nil)
            return CostSpanRow.Span(
                id: kennung,
                label: spanLabel(granularitaet, today: today, yearResult: yearResult),
                amount: ergebnis.value.map { money($0) },
                isApproximate: ergebnis.isApproximate)
        }
        // Steht in keinem der drei ein Betrag, ist die Zeile eine Reihe
        // Striche — die sagt weniger als die bisherige Zeile mit ihrer
        // Begründung. Dann wird sie gar nicht erst gezeigt.
        //
        // Seit 1.8 fallen auch einzelne Abschnitte ohne Betrag weg: „November
        // –" neben einem Jahresbetrag sagte nur, dass etwas fehlt. Bleibt einer
        // übrig, zeigt die Karte ihn als einzelne Zeile.
        return spans.filter { $0.amount != nil }
    }

    /// Was ``cost(point:readings:tariffs:in:)`` liefert. Benannt, weil ein
    /// `?? (nil, false, nil)` sonst als unbeschrifteter Tupel gilt und die
    /// Namen `value`, `isApproximate`, `problem` verliert.
    typealias KostenErgebnis = (value: Money?, isApproximate: Bool, problem: String?)

    /// Der Teil von `range`, den die Ablesungen hinter `result` abdecken —
    /// `nil`, wenn es keinen ganzen Tag davon gibt.
    ///
    /// Eine Spanne von null Tagen hat keinen Verbrauch, aber einen Grundpreis
    /// von null; beides zusammen wäre eine Zahl ohne Aussage.
    static func abgedeckt(_ range: DayRange, von result: ConsumptionResult) -> DayRange? {
        guard let covered = result.coveredRange,
              let schnitt = range.intersection(with: covered),
              schnitt.spanInDays > 0 else { return nil }
        return schnitt
    }

    /// Der Abschnitt beim Namen, nicht bei seiner Art.
    ///
    /// „Monat" wäre zweideutig — dieser Monat oder je Monat? „September" nicht.
    /// Beim Jahr erbt die Beschriftung die Genauigkeit von ``costCaption``:
    /// Decken die Ablesungen das Jahr nicht von Anfang an ab, steht dort der
    /// Tag, ab dem gerechnet wurde, und nicht die Jahreszahl.
    private func spanLabel(_ granularity: PeriodEngine.Granularity,
                           today: CalendarDay,
                           yearResult: ConsumptionResult?) -> String {
        switch granularity {
        case .month:
            return monthName(today.month)
        case .quarter:
            return "\(PeriodEngine.slot(of: today, granularity: .quarter)). Quartal"
        case .year:
            // Erst auspacken, dann verzweigen: Ein `switch` über einen
            // optionalen Aufzählungswert liest sich, als ginge er — und geht
            // nicht.
            guard let coverage = yearResult?.coverage else { return String(today.year) }
            switch coverage {
            case .startsLate(let firstDay):
                return "seit \(shortDate(firstDay))"
            case .endsEarly(let lastDay):
                return "bis \(shortDate(lastDay))"
            case .partial(let firstDay, _):
                return "seit \(shortDate(firstDay))"
            case .none, .full:
                return String(today.year)
            }
        }
    }

    private func monthName(_ month: Int) -> String {
        var components = DateComponents()
        components.year = 2000
        components.month = month
        components.day = 1
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let date = calendar.date(from: components) else { return "\(month)." }
        return date.formatted(.dateTime.month(.wide).locale(Locale(identifier: "de_DE")))
    }

    /// Was ins Netz zurückgegangen ist — und was es eingebracht hat.
    ///
    /// Nur die Menge, wenn kein Einspeisepreis hinterlegt ist. Eine Null wäre
    /// dort eine Aussage über Geld, die niemand gemacht hat (Produktprinzip 7).
    private func feedIn(point: MeteringPoint, readings: [Reading], tariffs: [Tariff],
                        in range: DayRange) -> MeterRow.FeedIn? {
        guard let register = point.registers.first(where: { $0.direction == .feedIn })
        else { return nil }

        let result = ConsumptionEngine.consumption(register: register,
                                                   readings: readings, in: range)
        guard result.hasData else { return nil }

        // Der Arbeitspreisanteil, **nicht** der Gesamtbetrag: In `total` steckt
        // auch der Grundpreis, und der gehört zum Anschluss, nicht zu einer
        // Richtung. Mit `total` stand auf dem Bildschirmfoto „≈ 79,02 €
        // vergütet", wo 171 € richtig gewesen wären — der Grundpreisanteil war
        // von der Gutschrift abgezogen.
        //
        // Der Rechenkern gibt die Einspeisung als negativen Betrag zurück.
        // Auf der Karte steht sie als positive Zahl mit dem Wort „vergütet";
        // ein Minuszeichen neben „Einspeisung" läse sich wie ein Fehler.
        var credit: Money?
        if let money = try? CostEngine.cost(register: register, readings: readings,
                                            tariffs: tariffs, in: range).energyAmount,
           money.amount < 0 {
            credit = Money(-money.amount, money.currency)
        }
        return MeterRow.FeedIn(quantity: result.quantity.value,
                               unit: register.unit.symbol,
                               credit: credit)
    }

    /// Hochrechnung auf das Ende des Abrechnungszeitraums gegen die
    /// Abschläge.
    ///
    /// Nur für den *laufenden* Zeitraum: Ein abgeschlossener Zeitraum braucht
    /// keine Vorschau, sondern eine Abrechnung — und die ist etwas anderes.
    private func outlook(point: MeteringPoint, readings: [Reading],
                         tariffs: [Tariff], periods: [BillingPeriod])
    -> ForecastEngine.PrepaymentOutlook? {
        guard let running = point.currentBillingPeriod(on: today),
              let period = periods.first(where: { $0.range == running })
        else { return nil }
        return try? ForecastEngine.prepaymentOutlook(
            meteringPoint: point, readings: readings, tariffs: tariffs,
            period: period, today: today)
    }

    /// Die letzten zwölf abgeschlossenen Monate.
    ///
    /// Monate ohne vollständige Daten werden ausgelassen und nicht als Null
    /// gezeichnet — eine Datenlücke ist kein Nullverbrauch.
    private func monthlySeries(point: MeteringPoint, readings: [Reading], today: CalendarDay) -> [Double] {
        var values: [Double] = []
        for offset in stride(from: 12, through: 1, by: -1) {
            var month = today.month - offset
            var year = today.year
            while month < 1 { month += 12; year -= 1 }
            let nextMonth = month == 12 ? 1 : month + 1
            let nextYear = month == 12 ? year + 1 : year
            guard let from = CalendarDay(year: year, month: month, day: 1),
                  let to = CalendarDay(year: nextYear, month: nextMonth, day: 1),
                  let range = DayRange(start: from, end: to) else { continue }
            let result = ConsumptionEngine.consumption(meteringPoint: point, readings: readings, in: range)
            guard result.isComplete else { continue }
            values.append(NSDecimalNumber(decimal: result.quantity.value).doubleValue)
        }
        return values
    }
    /// Beispieldaten auf Wunsch — aus derselben Quelle wie der Ausgangszustand
    /// der Bildschirmfotos, damit beide dasselbe zeigen.
    private func seed() {
        do {
            try LaunchFixture.seedSamples(into: PulseRepository(context: context), today: today)
            datenstand.geaendert()
        } catch {
            problem = "Die Beispieldaten ließen sich nicht anlegen: \(error.localizedDescription)"
        }
    }

    // MARK: - Formatierung

    /// Datum in der Sprache des Nutzers, nicht in der des Datenmodells.
    ///
    /// `CalendarDay.description` liefert `2026-08-04` — richtig für ein
    /// Protokoll, aber technisches Vokabular auf dem Schirm.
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

    /// Tag und Monat ohne Jahr — auf der Übersicht geht es immer um das
    /// laufende Jahr, und „1. Mai 2026" wäre in einer Beschriftung zu lang.
    private func shortDate(_ day: CalendarDay) -> String {
        var components = DateComponents()
        components.year = day.year
        components.month = day.month
        components.day = day.day
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let date = calendar.date(from: components) else { return day.description }
        let format = day.year == today.year
            ? Date.FormatStyle.dateTime.day().month(.wide)
            : Date.FormatStyle.dateTime.day().month(.wide).year()
        return date.formatted(format.locale(Locale(identifier: "de_DE")))
    }

    /// Beträge immer mit zwei Nachkommastellen und Währungszeichen — eine
    /// Zahl ohne Einheit wäre auf einer Karte voller kWh und m³ mehrdeutig.
    private func money(_ money: Money) -> String {
        money.amount.formatted(.currency(code: money.currency.code)
            .locale(Locale(identifier: "de_DE")))
    }

    private func number(_ value: Decimal, digits: Int) -> String {
        value.formatted(.number.precision(.fractionLength(digits)).locale(Locale(identifier: "de_DE")))
    }
}

#Preview {
    RootView()
        .modelContainer(try! PulseStore.container(inMemory: true, cloudKit: false))
        .environment(Purchase())
        .environment(Datenstand())
        .environment(Wetter())
        .environment(Wegweiser())
}

/// Der Anlass, ein Erklärblatt zu öffnen.
///
/// Trägt seine eigenen Daten statt einer Kennung, damit das Blatt nicht ein
/// zweites Mal rechnet. Zwei Rechenwege für dieselbe Zahl sind zwei
/// Gelegenheiten, dass einer davon etwas anderes herausbekommt — dieselbe
/// Regel wie beim Widget.
struct ErklaerungsAnlass: Identifiable {
    let name: String
    let outlook: ForecastEngine.PrepaymentOutlook
    let unit: String
    var id: String { name }
}

import SwiftUI
import SwiftData
import PulseCore
import PulseData
import PulseUI

/// Die Zeilen zum Wetter unter dem Monatsvergleich im Verlauf (1.10).
///
/// Frei: wie kalt der Ausschnitt gegenüber dem Vorjahr war. Mit dem Kauf
/// „Heizung im Blick“: der Verbrauch bei gleichem Wetter. Gerechnet wird in
/// PulseCore (`WeatherAdjustment`), hier steht nur, was daraus folgt.
///
/// **Beide Seiten, derselbe Ausschnitt, dieselbe Station.** Der Ausschnitt
/// kommt aus dem Vergleich selbst (`requestedRange` beider Jahre), die
/// Station aus der Postleitzahl des Hauses. Es gibt keine zweite Wahl, die
/// auseinanderlaufen könnte.
struct WetterZeilen: View {
    let meter: MeteringPoint
    let comparison: PeriodEngine.SlotComparison
    let postleitzahl: String?
    /// Ganze Sommermonate früherer Jahre, für den Sockel ohne Heizen.
    let sommer: [(range: DayRange, amount: Decimal)]
    let darfBereinigen: Bool
    let ortAngeben: () -> Void
    let kaufen: () -> Void

    @Environment(Wetter.self) private var wetter

    var body: some View {
        if WeatherAdjustment.applies(to: meter.kind, heatPump: meter.measuresHeatPump),
           comparison.entries.count >= 2 {
            inhalt
        }
    }

    @ViewBuilder private var inhalt: some View {
        let jetzt = comparison.entries[0], vorjahr = comparison.entries[1]
        if postleitzahl == nil {
            Button("Wetter dazunehmen", action: ortAngeben)
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(PulseColor.tintInk)
                .frame(minHeight: 44)
                .accessibilityIdentifier("wetter-ort")
        } else if let tabelle = wetter.tabelle, !wetter.stationen(fuer: postleitzahl).isEmpty {
            let range = jetzt.result.requestedRange, vRange = vorjahr.result.requestedRange
            if let ort = treffer(range: range, vRange: vRange, tabelle: tabelle) {
                VStack(alignment: .leading, spacing: 6) {
                    (Text(Self.kaelter(ort.prozent)).fontWeight(.semibold).foregroundStyle(PulseColor.ink)
                     + Text(" als \(String(vorjahr.year))"))
                        .font(.subheadline)
                        .foregroundStyle(PulseColor.inkSecondary)
                        .accessibilityIdentifier("wetter-zeile")
                    bereinigt(range: range, vRange: vRange, station: ort.station.id, tabelle: tabelle,
                              jetzt: jetzt, vorjahr: vorjahr)
                    Text("Wetter: \(ort.station.name), \(ort.km) km entfernt")
                        .font(PulseText.caption)
                        .foregroundStyle(PulseColor.inkTertiary)
                }
            } else if let satz = Self.luecke(range: range, tabelle: tabelle,
                                             heute: CalendarDay.containing(Date(), in: .current)) {
                // Keine Zahl und keine Schätzung, aber ein Satz, warum.
                Text(satz)
                    .font(PulseText.caption)
                    .foregroundStyle(PulseColor.inkTertiary)
                    .accessibilityIdentifier("wetter-zeile")
            }
        }
    }

    /// Die nächste Station, die für beide Seiten Werte hat (`Wetter.stationen`).
    private func treffer(range: DayRange, vRange: DayRange, tabelle: DegreeDayTable)
        -> (station: DegreeDayTable.Station, km: Int, prozent: Decimal)? {
        for ort in wetter.stationen(fuer: postleitzahl) {
            if let p = WeatherAdjustment.colderPercent(range, than: vRange, station: ort.station.id, table: tabelle) {
                return (ort.station, ort.km, p)
            }
        }
        return nil
    }

    /// Warum zu diesem Monat kein Wetter dasteht.
    ///
    /// Unterwegs: „kommt Anfang Dezember“. Verspätet (der DWD liefert nicht,
    /// das Laden ist aus, das Netz fehlt): wie weit das Wetter reicht. Nie ein
    /// Termin, der schon vorbei ist.
    static func luecke(range: DayRange, tabelle: DegreeDayTable, heute: CalendarDay) -> String? {
        let monat = DegreeDayTable.Month(containing: range.start)
        switch tabelle.gap(for: monat, today: heute) {
        case .notYetReleased(let wann)?:
            return "Das Wetter für \(Self.monat(range.start)) kommt Anfang \(Self.monat(wann))."
        case .missing(let bis)?:
            return "Wetter liegt bis \(Self.monat(bis.firstDay)) \(String(bis.year)) vor, für \(Self.monat(range.start)) noch nicht."
        case nil:
            return nil
        }
    }

    @ViewBuilder
    private func bereinigt(range: DayRange, vRange: DayRange, station: String, tabelle: DegreeDayTable,
                           jetzt: PeriodEngine.SlotComparison.Entry,
                           vorjahr: PeriodEngine.SlotComparison.Entry) -> some View {
        if jetzt.isComparable, vorjahr.isComparable, vorjahr.value > 0 {
            if !darfBereinigen {
                Button("Bei gleichem Wetter: mit „Heizung im Blick“", action: kaufen)
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(PulseColor.tintInk)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("wetter-kauf")
            } else if case .adjusted(let r) = WeatherAdjustment.adjust(
                jetzt.value, over: range, toWeatherOf: vRange,
                baseLoad: WeatherAdjustment.baseLoad(from: sommer), station: station, table: tabelle) {
                let d = NSDecimalNumber(decimal: (r.adjusted - vorjahr.value) / vorjahr.value).doubleValue
                let satz = abs(d) < 0.005 ? "gleich viel"
                    : "\(Int((abs(d) * 100).rounded())) % \(d < 0 ? "weniger" : "mehr")"
                (Text("Bei gleichem Wetter: ") + Text(satz).fontWeight(.semibold).foregroundStyle(PulseColor.ink)
                 + Text(r.baseLoad.isAssumed ? " ≈" : ""))
                    .font(.subheadline)
                    .foregroundStyle(PulseColor.inkSecondary)
                    .accessibilityIdentifier("wetter-bereinigt")
            }
        }
    }

    /// „28 % kälter“, „12 % wärmer“, „etwa so kalt“ (±5 %, Konzept 3.2).
    /// `nonisolated`, weil die Vorher-Nachher-Karte denselben Text außerhalb
    /// einer Ansicht braucht (HeizungsText, auch für das geteilte Bild).
    nonisolated static func kaelter(_ prozent: Decimal) -> String {
        let p = Int(NSDecimalNumber(decimal: prozent).doubleValue.rounded())
        if abs(p) < 5 { return "Etwa so kalt" }
        return p > 0 ? "\(p) % kälter" : "\(-p) % wärmer"
    }

    private static let monate = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
                                 "August", "September", "Oktober", "November", "Dezember"]
    static func monat(_ tag: CalendarDay) -> String { monate[tag.month - 1] }
}

/// Postleitzahl des Hauses für das Wetter. Mehr nicht: Die Station ergibt
/// sich daraus, und eine zweite Wahl wäre ein zweiter Ort, an dem der
/// Vergleich auseinanderlaufen kann.
struct WetterOrtBlatt: View {
    let property: Property
    let onSaved: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(Wetter.self) private var wetter
    @State private var eingabe = ""
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Postleitzahl", text: $eingabe)
                        .keyboardType(.numberPad)
                        .textContentType(.postalCode)
                        .accessibilityIdentifier("wetter-plz")
                } footer: {
                    Text("Bleibt auf dem Gerät. Zählora holt einmal im Monat eine Tabelle des Deutschen Wetterdienstes, für alle dieselbe.")
                }
                if let ort = wetter.station(fuer: eingabe) {
                    Section("Wetter von") {
                        LabeledContent(ort.station.name, value: "\(ort.km) km")
                    }
                } else if PostcodeIndex.normalized(eingabe) != nil {
                    Section { Text("Für diese Postleitzahl gibt es keine Station.") }
                }
                if property.postalCode != nil {
                    Section {
                        Button("Ohne Wetter", role: .destructive) { sichern(nil) }
                    }
                }
            }
            .navigationTitle("Wetter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") { sichern(PostcodeIndex.normalized(eingabe)) }
                        .disabled(wetter.station(fuer: eingabe) == nil)
                        .accessibilityIdentifier("wetter-sichern")
                }
            }
            .alert("Nicht gesichert", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(problem ?? "") }
            .onAppear { eingabe = property.postalCode ?? "" }
        }
    }

    private func sichern(_ plz: String?) {
        var neu = property
        neu.postalCode = plz
        do {
            try PulseRepository(context: context).save(neu)
            onSaved()
            dismiss()
            Task { await wetter.aktualisieren(postleitzahl: plz) }
        } catch {
            problem = error.localizedDescription
        }
    }
}

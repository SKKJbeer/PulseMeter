import Foundation
import SwiftData
import PulseCore
import PulseData

/// Der Ausgangszustand für Oberflächentests und Bildschirmfotos.
///
/// **Warum beim Start und nicht in der Übersicht.** Bis 0.21.3 wertete
/// `OverviewView` die Startschalter aus. SwiftUI baut einen Tab aber erst,
/// wenn er sichtbar wird — ein Lauf, der direkt im Zähler-Schirm beginnt,
/// erreichte diesen Code nie. Übrig blieb, was der **vorherige** Start
/// hinterlassen hatte, und weil davor `-pulse-empty` lief, zeigte das Bild des
/// Zähler-Schirms „Noch kein Zähler", während die Übersicht drei Zähler
/// führte.
///
/// Der Fehler saß nicht in der App, sondern in der Prüfung — und das ist der
/// schlimmere Ort: Ein Bild, das lügt, sieht aus wie ein Bild. Der
/// Ausgangszustand gehört deshalb dorthin, wo er unabhängig von der
/// Bildschirmfolge entsteht.
///
/// `@MainActor`, und hier zu Recht: `ModelContext` ist weder threadsicher noch
/// `Sendable`. Das ist der Gegenfall zu `Reminders`, wo die Isolation an einer
/// ohnehin threadsicheren Systemschnittstelle nur geschadet hat.
@MainActor
enum LaunchFixture {

    /// Wird beim Start ausgeführt, bevor die erste Ansicht entsteht.
    ///
    /// Ohne Startschalter passiert nichts — im Alltag berührt diese Datei die
    /// Daten des Nutzers nie.
    static func apply(to container: ModelContainer) {
        let empty = Startschalter.gesetzt("-pulse-empty")
        let reset = Startschalter.gesetzt("-pulse-reset")
        guard empty || reset else { return }

        let repository = PulseRepository(context: ModelContext(container))
        do {
            try repository.deleteEverything()
            if reset && !empty {
                try seedSamples(into: repository, today: CalendarDay.containing(Date(), in: .current))
            }
        } catch {
            // Absichtlich laut. Ein stillschweigend fehlgeschlagener
            // Ausgangszustand sähe auf dem Bild aus wie der Kaltstart — also
            // wie ein gültiger Zustand —, und genau daran wäre der Fehler
            // wieder unsichtbar. Erreichbar ist diese Stelle nur mit einem
            // Startschalter, den kein Nutzer setzt.
            fatalError("Der Ausgangszustand ließ sich nicht herstellen: \(error)")
        }
    }

    /// Legt drei Zähler mit gut zwei Jahren Historie an.
    ///
    /// So viel Vergangenheit braucht es, damit Verlaufslinie und
    /// Vorjahresvergleich überhaupt etwas zeigen können. Und drei Zähler statt
    /// einem, weil der Gaszähler bewusst überfällig ist: Nur so lassen sich
    /// der Fällig-Zustand, die Hinweiszeile und der Erfassungsfluss prüfen.
    /// Nicht privat: Der leere Startzustand bietet dieselben Beispieldaten an.
    /// Zwei Fassungen davon würden auseinanderlaufen, und dann zeigte das Bild
    /// etwas anderes als der Knopf.
    static func seedSamples(into repository: PulseRepository, today: CalendarDay) throws {
        // Jahresverläufe: Strom flach mit Winterhügel, Gas stark saisonal,
        // Wasser fast gleichmäßig.
        // Preise nach den Größenordnungen einer deutschen Jahresrechnung 2026.
        // Gas rechnet in kWh ab, obwohl der Zähler m³ misst — deshalb dort die
        // Umrechnung, ohne die der Rechenkern zu Recht keinen Betrag bildet.
        // Ein benannter Typ statt eines langen Tupels: Mit dem neunten Feld
        // war beim Lesen nicht mehr zu erkennen, welche Zahl wofür steht.
        struct Profile {
            let name: String
            let kind: ResourceKind
            let start: Decimal
            let monthly: [Decimal]
            let staleMonths: Int
            let price: Decimal
            let base: Decimal
            let gas: Bool
            let prepay: Decimal?
            /// Jahresform der Einspeisung. Gesetzt heißt: Zweirichtungszähler.
            var feedIn: (start: Decimal, monthly: [Decimal], price: Decimal)?
            /// Jahresform des Nachtstroms. Gesetzt heißt: zwei Arbeitspreise.
            var lowTariff: (start: Decimal, monthly: [Decimal], price: Decimal)? = nil
            /// Erste Ablesung so viele Monate zurück. Der Zähler einer
            /// Wärmepumpe darf erst mit dem Wechsel anfangen, sonst hält der
            /// Vergleich ihn für den Zähler des ganzen Hauses.
            var firstMonths: Int = 25
            /// Der Zähler, der die Wärmepumpe misst (Schalter aus 1.9).
            var heatPump: Bool = false
        }

        // **`-pulse-schaufenster`: der Haushalt für die Bilder im App Store.**
        //
        // Vom Gründer am 19. Oktober: Die Bilder im Store müssen „einen vollen
        // Haushalt darstellen" und so attraktiv sein wie möglich. Die
        // Beispieldaten unten sind für die Prüfungen gebaut, und dort ist Gas
        // mit Absicht überfällig: Im Store hieß das erste Bild der Übersicht
        // „Gas ist seit 105 Tagen nicht abgelesen", und die Wärmepumpe meldete
        // eine Nachzahlung. Beides stimmt als Prüffall und verkauft nichts.
        //
        // Hier also ein Haus, wie es oft dasteht: Strom mit Solar auf dem
        // Dach, Gasheizung, Kalt- und Warmwasser, eine Wallbox in der Garage.
        // Alles abgelesen, die Abschläge reichen. Die Zahlen sind dieselbe Art
        // ausgedachter Verlauf wie unten, nichts davon wird geschönt gerechnet.
        let schaufenster = Startschalter.gesetzt("-pulse-schaufenster")

        // **`-pulse-waermepumpe`: das Haus nach dem Wechsel, für die eigene
        // Produktseite „Wärmepumpe“ und das Ereignis im App Store.**
        //
        // Vor genau zwölf Monaten kam die Wärmepumpe. Der Gaszähler läuft bis
        // dahin, der Zähler der Wärmepumpe fängt dort an. So liegt ein ganzes
        // Jahr nachher gegen ein ganzes Jahr vorher, und die Karte zeigt eine
        // Zahl statt „Noch kein ganzer Monat“. Die Wärmepumpe ist so gerechnet,
        // wie sie wäre: Gas in kWh mal 0,9 Wirkungsgrad, durch eine
        // Jahresarbeitszahl um 3,4, und im Sommer bleibt das warme Wasser.
        // Nur zwei Zähler, damit die Karte zum Wechsel auf dem Bild noch Platz
        // hat; sie steht unter den Zählern.
        let waermepumpe = schaufenster && Startschalter.gesetzt("-pulse-waermepumpe")
        let wechselVor = 12
        let profiles: [Profile] = waermepumpe ? [
            Profile(name: "Wärmepumpe", kind: .electricity, start: 0,
                    monthly: [1_150, 1_040, 830, 500, 260, 120, 105, 110, 235, 530, 850, 1_110],
                    staleMonths: 0,
                    price: Decimal(string: "0.27")!, base: Decimal(string: "9.50")!,
                    gas: false, prepay: 160, feedIn: nil,
                    firstMonths: wechselVor, heatPump: true),
            Profile(name: "Gas", kind: .gas, start: 3_579,
                    monthly: [418, 376, 298, 178, 92, 41, 36, 39, 84, 192, 308, 402],
                    staleMonths: wechselVor,
                    price: Decimal(string: "0.11")!, base: Decimal(string: "14.50")!,
                    gas: true, prepay: nil, feedIn: nil)
        ] : schaufenster ? [
            Profile(name: "Strom", kind: .electricity, start: 41_230,
                    monthly: [312, 286, 268, 241, 218, 205, 198, 204, 226, 258, 289, 315],
                    staleMonths: 0,
                    price: Decimal(string: "0.34")!, base: Decimal(string: "12.90")!,
                    gas: false, prepay: 100,
                    feedIn: (start: 6_480,
                             monthly: [58, 112, 224, 331, 428, 461, 472, 409, 298, 168, 71, 44],
                             price: Decimal(string: "0.082")!)),
            Profile(name: "Gas", kind: .gas, start: 3_579,
                    monthly: [418, 376, 298, 178, 92, 41, 36, 39, 84, 192, 308, 402],
                    staleMonths: 0,
                    price: Decimal(string: "0.11")!, base: Decimal(string: "14.50")!,
                    gas: true, prepay: 230, feedIn: nil),
            Profile(name: "Wasser", kind: .water, start: 998,
                    monthly: [10.8, 9.9, 11.2, 10.6, 12.4, 13.1, 13.8, 13.2, 11.6, 10.9, 10.4, 11.1],
                    staleMonths: 0,
                    price: Decimal(string: "2.15")!, base: Decimal(string: "8.40")!,
                    gas: false, prepay: nil, feedIn: nil),
            Profile(name: "Warmwasser", kind: .hotWater, start: 412,
                    monthly: [3.4, 3.1, 3.3, 3.0, 2.8, 2.5, 2.3, 2.4, 2.7, 3.1, 3.3, 3.5],
                    staleMonths: 0,
                    price: Decimal(string: "9.80")!, base: 0,
                    gas: false, prepay: nil, feedIn: nil),
            Profile(name: "Wallbox", kind: .wallbox, start: 5_148,
                    monthly: [212, 198, 205, 214, 226, 231, 244, 238, 221, 215, 206, 218],
                    staleMonths: 0,
                    price: Decimal(string: "0.34")!, base: 0,
                    gas: false, prepay: nil, feedIn: nil)
        ] : [
            // Strom mit Photovoltaik: der Fall, an dem ein Modell mit einer
            // Zahl pro Zähler scheitern würde — und in Deutschland längst
            // keine Randgruppe mehr. Die Einspeisung ist gegenläufig zum
            // Verbrauch: hoch im Sommer, fast nichts im Winter.
            Profile(name: "Strom", kind: .electricity, start: 41_230,
                    monthly: [312, 286, 268, 241, 218, 205, 198, 204, 226, 258, 289, 315],
                    staleMonths: 0,
                    price: Decimal(string: "0.34")!, base: Decimal(string: "12.90")!,
                    gas: false, prepay: 100,
                    feedIn: (start: 6_480,
                             monthly: [58, 112, 224, 331, 428, 461, 472, 409, 298, 168, 71, 44],
                             price: Decimal(string: "0.082")!)),
            Profile(name: "Wasser", kind: .water, start: 998,
                    monthly: [10.8, 9.9, 11.2, 10.6, 12.4, 13.1, 13.8, 13.2, 11.6, 10.9, 10.4, 11.1],
                    staleMonths: 0,
                    price: Decimal(string: "2.15")!, base: Decimal(string: "8.40")!,
                    gas: false, prepay: nil, feedIn: nil),
            Profile(name: "Gas", kind: .gas, start: 3_579,
                    monthly: [418, 376, 298, 178, 92, 41, 36, 39, 84, 192, 308, 402],
                    staleMonths: 3,
                    price: Decimal(string: "0.11")!, base: Decimal(string: "14.50")!,
                    gas: true, prepay: 230, feedIn: nil),
            // Wärmepumpe mit getrennten Preisen für Tag und Nacht — derselbe
            // Zähler wie im Entwurf, mit denselben Preisen. Nachts läuft sie
            // länger und kostet weniger; genau darum gibt es den Tarif.
            Profile(name: "Wärmepumpe", kind: .electricity, start: 24_180,
                    monthly: [402, 361, 288, 174, 96, 44, 38, 41, 88, 186, 297, 388],
                    staleMonths: 0,
                    price: Decimal(string: "0.31")!, base: Decimal(string: "8.90")!,
                    gas: false, prepay: 60, feedIn: nil,
                    lowTariff: (start: 28_940,
                                monthly: [428, 384, 306, 185, 102, 47, 41, 44, 94, 198, 316, 413],
                                price: Decimal(string: "0.21")!))
        ]

        let property = try repository.ensureDefaultProperty()
        var angelegt: [String: MeteringPoint] = [:]

        for profile in profiles {
            // Nur Zähler mit Abschlag bekommen einen Abrechnungsrhythmus —
            // sonst entstünden Zeiträume, gegen die es nichts zu rechnen
            // gibt. Wasser läuft hier bewusst ohne, damit auf den Bildern
            // beide Fälle nebeneinander stehen.
            var point = MeteringPoint(
                propertyID: property.id, name: profile.name, kind: profile.kind,
                billingCycle: profile.prepay == nil ? nil : BillingCycle(anchorMonth: 1, anchorDay: 1)
            )
            // Die Reihenfolge der Liste oben ist die auf dem Bild. Ohne
            // Nummer sortiert die App nach dem Namen, und Gas stünde vorn.
            if waermepumpe { point.sortIndex = angelegt.count }
            point.measuresHeatPump = profile.heatPump
            if profile.lowTariff != nil, var first = point.registers.first {
                first.label = "Hochtarif"
                point.registers[0] = first
                point.registers.append(
                    Register(label: "Niedertarif", unit: .kilowattHour, direction: .consumption,
                             integerDigits: first.integerDigits,
                             fractionDigits: first.fractionDigits, obisCode: "1.8.2")
                )
            }
            if profile.feedIn != nil, var first = point.registers.first {
                first.label = "Bezug"
                point.registers[0] = first
                point.registers.append(
                    Register(label: "Einspeisung", unit: .kilowattHour, direction: .feedIn,
                             integerDigits: first.integerDigits,
                             fractionDigits: first.fractionDigits, obisCode: "2.8.0")
                )
            }
            try repository.save(point)
            angelegt[profile.name] = point
            guard let register = point.primaryRegister else { continue }

            var value = profile.start
            var feedValue = profile.feedIn?.start ?? 0
            var lowValue = profile.lowTariff?.start ?? 0
            let feedRegister = point.registers.first { $0.direction == .feedIn }
            let lowRegister = point.registers.filter { $0.direction == .consumption }.dropFirst().first
            // Stand am Ersten des laufenden Monats, für die Teilablesung
            // darunter. Gesetzt nur bei Zählern, die bis heute abgelesen sind.
            var laufenderStand: (day: CalendarDay, wert: Decimal,
                                 einspeisung: Decimal, niedrig: Decimal)?
            for offset in stride(from: profile.firstMonths, through: profile.staleMonths, by: -1) {
                var month = today.month - offset
                var year = today.year
                while month < 1 { month += 12; year -= 1 }
                guard let day = CalendarDay(year: year, month: month, day: 1) else { continue }
                if offset == 0 { laufenderStand = (day, value, feedValue, lowValue) }
                try repository.save(
                    Reading(registerID: register.id, day: day, value: value),
                    fractionDigits: register.fractionDigits
                )
                // Beide Zählwerke am selben Tag: Es ist dasselbe Gerät, und
                // Ablesungen an verschiedenen Tagen ergäben Zeiträume, die
                // sich nicht gegenüberstellen lassen.
                if let feedRegister, let feed = profile.feedIn {
                    try repository.save(
                        Reading(registerID: feedRegister.id, day: day, value: feedValue),
                        fractionDigits: feedRegister.fractionDigits
                    )
                    feedValue += feed.monthly[month - 1]
                }
                if let lowRegister, let low = profile.lowTariff {
                    try repository.save(
                        Reading(registerID: lowRegister.id, day: day, value: lowValue),
                        fractionDigits: lowRegister.fractionDigits
                    )
                    lowValue += year == today.year
                        ? low.monthly[month - 1] * Decimal(string: "0.93")!
                        : low.monthly[month - 1]
                }
                // Das laufende Jahr liegt sieben Prozent unter dem Vorjahr.
                let seasonal = profile.monthly[month - 1]
                value += year == today.year ? seasonal * Decimal(string: "0.93")! : seasonal
            }

            // Eine Ablesung mitten im laufenden Monat.
            //
            // Ohne sie steht im laufenden Monat genau ein Zählerstand, nämlich
            // der vom Ersten — und ein einzelner Stand ergibt keinen Verbrauch.
            // Der Balken für diesen Monat bliebe leer und die Hochrechnung
            // hätte nichts, worauf sie sich stützt. Ausgerechnet der Monat, für
            // den man den Schirm aufmacht, wäre der einzige ohne Aussage.
            // Derselbe Fehler steckte im Klick-Dummy (0.67.0).
            //
            // Abgelesen wird gestern: So sieht das Bild aus, wie es bei jemandem
            // aussieht, der seinen Zähler im Blick hat. Am Monatsersten und
            // -zweiten entfällt es — dann gibt es schlicht noch keine Strecke.
            //
            // Im Schaufenster liegt sie neun Tage zurück statt einen: Das
            // Ablesebild rechnet dann „in 9 Tagen" nach, und eine Strecke von
            // einem Tag sähe auf einem Werbebild nach nichts aus.
            let abstand = schaufenster ? min(9, today.day - 2) : 1
            if let stand = laufenderStand, today.day > 2,
               let gestern = CalendarDay(year: today.year, month: today.month, day: today.day - abstand) {
                let tageImMonat = CalendarDay.daysInMonth(year: today.year, month: today.month)
                let anteil = Decimal(gestern.days(since: stand.day)) / Decimal(tageImMonat)
                // Dieselben sieben Prozent unter dem Vorjahr wie in der Schleife
                // — die Einspeisung ausgenommen, die dort auch ungedämpft läuft.
                let gedaempft = anteil * Decimal(string: "0.93")!
                try repository.save(
                    Reading(registerID: register.id, day: gestern,
                            value: stand.wert + profile.monthly[today.month - 1] * gedaempft),
                    fractionDigits: register.fractionDigits
                )
                if let feedRegister, let feed = profile.feedIn {
                    try repository.save(
                        Reading(registerID: feedRegister.id, day: gestern,
                                value: stand.einspeisung + feed.monthly[today.month - 1] * anteil),
                        fractionDigits: feedRegister.fractionDigits
                    )
                }
                if let lowRegister, let low = profile.lowTariff {
                    try repository.save(
                        Reading(registerID: lowRegister.id, day: gestern,
                                value: stand.niedrig + low.monthly[today.month - 1] * gedaempft),
                        fractionDigits: lowRegister.fractionDigits
                    )
                }
            }

            // **`-pulse-ohne-preise` lässt die Tarife weg.**
            //
            // Der Zustand eines Nutzers, der nie „Kosten und Preise" gekauft
            // hat: Zähler und Ablesungen vollständig, Beträge nirgends. Bis
            // 0.93.1 gab es ihn im Fixture nicht — die Beispieldaten brachten
            // immer Tarife mit, auch mit `-pulse-frei`, und damit zeigte die
            // App einem angeblich kostenlosen Nutzer Kosten. Prüfen ließ sich
            // die Sperre so nicht: Sie greift genau dann, wenn keine Tarife da
            // sind.
            if Startschalter.gesetzt("-pulse-ohne-preise") { continue }

            guard let yearStart = CalendarDay(year: today.year - 2, month: 1, day: 1) else { continue }
            // Bei zwei Arbeitspreisen hängt an jedem Zählwerk ein eigener
            // Tarif, und der Grundpreis steht nur am ersten: Er gehört zum
            // Anschluss, und der Anschluss ist einer. Dieselbe Ablageform, die
            // `MeterEditor` schreibt — zwei Fassungen davon würden
            // auseinanderlaufen.
            try repository.save(Tariff(
                meteringPointID: point.id,
                registerID: profile.lowTariff == nil ? nil : register.id,
                validFrom: yearStart,
                pricePerUnit: profile.price,
                monthlyBasePrice: profile.base,
                billingUnit: profile.gas ? .kilowattHour : profile.kind.defaultUnit,
                gasConversion: profile.gas ? .typical : nil,
                feedInPricePerUnit: profile.feedIn?.price
            ))
            if let lowRegister, let low = profile.lowTariff {
                try repository.save(Tariff(
                    meteringPointID: point.id,
                    registerID: lowRegister.id,
                    validFrom: yearStart,
                    pricePerUnit: low.price,
                    monthlyBasePrice: 0,
                    billingUnit: profile.kind.defaultUnit
                ))
            }

            if let prepay = profile.prepay,
               let running = point.currentBillingPeriod(on: today) {
                try repository.save(BillingPeriod(
                    meteringPointID: point.id,
                    range: running,
                    monthlyPrepayment: prepay
                ))
            }
        }

        // Der Wechsel selbst, am Tag der letzten Gasablesung und der ersten
        // der Wärmepumpe. Derselbe Wert, den `HeizungsWechselSheet` sichert.
        if waermepumpe, let gas = angelegt["Gas"], let wp = angelegt["Wärmepumpe"] {
            var month = today.month - wechselVor
            var year = today.year
            while month < 1 { month += 12; year -= 1 }
            if let tag = CalendarDay(year: year, month: month, day: 1) {
                try repository.save(HeatingChange(
                    day: tag, oldMeterID: gas.id, newMeterID: wp.id,
                    boilerEfficiency: HeatingChange.defaultEfficiency(for: .gas)))
            }
            // **`-pulse-wetter`: dasselbe Haus mit Postleitzahl**, für das
            // Ereignis im Januar („Wie kalt war dein Winter?“). Erfurt, weil
            // alle drei Stationen dort seit 2024 lückenlos sind. Kassel stand
            // hier zuerst und zeigte nichts: Allen drei Stationen fehlt ein
            // Monat im Jahr nach dem Wechsel (gemessen am 7. Dezember, etwa
            // 1 % der Postleitzahlen geht es so). Gelesen wird aus der Tabelle
            // im Bündel, geladen wird im Schaufenster nichts.
            if Startschalter.gesetzt("-pulse-wetter") {
                var haus = property
                haus.postalCode = "99084"
                try repository.save(haus)
            }
        }
    }
}

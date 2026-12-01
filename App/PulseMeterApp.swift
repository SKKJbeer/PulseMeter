import SwiftUI
import SwiftData
import UserNotifications
import PulseData

@main
struct PulseMeterApp: App {

    private let container: ModelContainer

    /// Der Vermittler zum Store. Einmal, weil er einen Beobachter auf
    /// `Transaction.updates` hält — zwei davon meldeten jeden Kauf doppelt.
    private let store = StoreKitGateway()

    /// Der Kaufzustand, einmal für die ganze App.
    ///
    /// Hier und nicht in einer Ansicht: Vier Stellen fragen ihn, und vier
    /// eigene Kopien wären vier Gelegenheiten, dass eine davon nach einem Kauf
    /// noch die alte Antwort gibt.
    @State private var purchase: Purchase

    /// Das Signal, dass sich am Bestand etwas geändert hat — einmal für die
    /// ganze App, aus demselben Grund wie der Kaufzustand darüber: Drei
    /// Ansichten hören darauf, und drei eigene Kopien wären drei Zähler, die
    /// einander nicht erreichen.
    @State private var datenstand = Datenstand()

    /// Die Gradtage für „Heizung im Blick“ (1.10). Einmal für die ganze App:
    /// Verlauf und Einstellungen lesen dieselbe Tabelle und denselben Schalter.
    @State private var wetter = Wetter()

    /// Ob der iCloud-Abgleich klappt, für die Zeile im Zähler-Tab (1.8).
    @State private var abgleich: ICloudAbgleich

    /// Wohin ein Tipp von außen führt — auf eine Erinnerung, das Widget oder
    /// eine Adresse. Einmal für die ganze App, aus demselben Grund wie die
    /// beiden darüber.
    @State private var wegweiser: Wegweiser

    /// Hält den Empfänger für Mitteilungen am Leben.
    ///
    /// `UNUserNotificationCenter` hält seinen Delegaten nur schwach. Ohne diese
    /// Eigenschaft wäre er nach dem Konstruktor fort, und ein Tipp auf die
    /// Erinnerung öffnete die App wieder irgendwo.
    private let mitteilungen: MitteilungsEmpfang

    init() {
        // **Drei Stufen, nicht ein Schalter.**
        //
        // Bis 0.55.0 stand hier fest `cloudKit: false`, weil ohne die
        // iCloud-Berechtigung schon der Aufbau des Speichers scheitert. Sie
        // einfach auf `true` zu setzen wäre falsch gewesen: Im Simulator und
        // in der CI gibt es keine Berechtigung, der Aufbau schlüge fehl, und
        // die alte zweite Stufe fiel auf einen **flüchtigen** Speicher zurück.
        // Die App liefe dann — und würde nichts sichern. Jede
        // Oberflächenprüfung, die eine Ablesung einträgt, wäre rot, und der
        // Grund stünde nirgends.
        //
        // Deshalb ist die zweite Stufe jetzt derselbe Speicher ohne Abgleich.
        // Auf dem Gerät greift die erste, im Simulator die zweite, und
        // flüchtig wird es erst, wenn beides nicht geht.
        // Nur mit `scripts/cloudkit-schema.sh`: legt das CloudKit-Schema in
        // der Entwicklungsumgebung an und beendet sich. Im Auslieferungsbau
        // gibt es weder den Schalter noch die Funktion dahinter.
        //
        // Das Ergebnis geht in eine Datei im Zwischenordner der App, nicht in
        // eine Protokollausgabe (`check-sicherheit.sh` verbietet `print`).
        // Das Skript liest sie aus dem Simulator.
        #if DEBUG
        if Startschalter.gesetzt("-pulse-cloudkit-schema") {
            let ergebnis: String
            do {
                try PulseStore.cloudKitSchemaAnlegen()
                ergebnis = "CLOUDKIT-SCHEMA: angelegt\n"
            } catch {
                ergebnis = "CLOUDKIT-SCHEMA-FEHLER: \(error)\n"
            }
            let datei = FileManager.default.temporaryDirectory
                .appendingPathComponent("cloudkit-schema-ergebnis.txt")
            try? ergebnis.write(to: datei, atomically: true, encoding: .utf8)
            exit(0)
        }
        #endif

        var mitICloud = false
        if let store = try? PulseStore.container(cloudKit: true) {
            container = store
            mitICloud = true
        } else if let lokal = try? PulseStore.container(cloudKit: false) {
            // Kein Abgleich, aber alles bleibt erhalten. Das ist der Zustand
            // im Simulator, in der CI und auf einem Gerät ohne angemeldete
            // iCloud.
            container = lokal
        } else if let memory = try? PulseStore.container(inMemory: true, cloudKit: false) {
            // Lieber flüchtig arbeiten als gar nicht starten.
            //
            // **Hier stand „Der Nutzer sieht in der Übersicht, dass nichts
            // gesichert wird". Das war nie gebaut.** Es gibt keine solche
            // Zeile, in keiner Ansicht — der Satz beschrieb eine Absicht und
            // las sich wie ein Zustand. Wer diese Stufe erreicht, verliert
            // seine Eingaben beim Beenden und erfährt es nicht.
            //
            // Stehen bleibt sie trotzdem: Eine App, die gar nicht startet,
            // ist schlechter. Der Hinweis gehört nachgebaut, bevor jemand
            // diesen Fall erreicht — bisher hat ihn niemand erreicht, weil
            // Stufe zwei auf jedem Gerät und in jedem Simulator greift.
            container = memory
        } else {
            fatalError("Der Datenspeicher ließ sich nicht anlegen.")
        }
        _abgleich = State(initialValue: ICloudAbgleich(aktiv: mitICloud))

        // Vor der ersten Ansicht, nicht in einer davon: Welcher Tab beim Start
        // sichtbar ist, darf nicht darüber entscheiden, welche Daten da sind.
        // Ohne Startschalter tut das gar nichts.
        LaunchFixture.apply(to: container)

        // **`-pulse-ohne-store` prüft den Fall, den es im Simulator nicht
        // gibt.** Die Annahme war, dort gebe es keinen Store — der Lauf zu
        // 0.90.0 hat das Gegenteil ausgeschrieben: Auf der Kaufseite standen
        // `$2.99` und `$8.99`, also echte Preise aus der Sandbox. Ein Test für
        // „der Store liefert nichts" braucht deshalb einen Vermittler, der
        // nichts liefert, statt einer Umgebung, von der man es annimmt.
        let gateway: PurchaseGateway = Startschalter.gesetzt("-pulse-ohne-store")
            ? UnavailablePurchaseGateway()
            : store
        let purchase = Purchase(gateway: gateway)
        _purchase = State(initialValue: purchase)

        // Käufe, die woanders passiert sind: auf dem iPad, durch eine Freigabe
        // der Kindersicherung, oder eine Rückerstattung. Ohne diese Zeile
        // erführe die Oberfläche davon erst beim nächsten Start.
        store.onChange = { [weak purchase] neu in purchase?.synchronise(with: neu) }

        // **Im Konstruktor und nicht in einer Ansicht.** Tippt jemand auf eine
        // Erinnerung, während die App geschlossen ist, liefert iOS den Tipp
        // gleich nach dem Start ab. Wer den Empfänger erst in einer Ansicht
        // einsetzt, kommt zu spät, und die App öffnet auf der Übersicht.
        let wegweiser = Wegweiser()
        _wegweiser = State(initialValue: wegweiser)
        Wegweiser.aktuell = wegweiser
        mitteilungen = MitteilungsEmpfang(wegweiser: wegweiser)
        UNUserNotificationCenter.current().delegate = mitteilungen
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(purchase)
                .environment(datenstand)
                .environment(wetter)
                .environment(wegweiser)
                .environment(abgleich)
                .task {
                    // **Nicht im Konstruktor.** Beides geht übers Netz, und
                    // ein Konstruktor kann nicht warten. Solange nichts
                    // geladen ist, zeigt die Kaufseite ihre Leistungen mit
                    // „ca."-Preisen und ohne Knopf — was ohne Netz auch der
                    // richtige Zustand ist.
                    purchase.synchronise(with: await store.laden())
                }
        }
        .modelContainer(container)
    }
}

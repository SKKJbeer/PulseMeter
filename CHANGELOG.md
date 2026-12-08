# Änderungen

Alle nennenswerten Änderungen an PulseMeter, neueste Version oben.
Versionierung nach [Semantic Versioning](https://semver.org/lang/de/);
bis zur Einreichung im App Store bleibt die Hauptversion `0`.

Der Ablauf, nach dem diese Datei gepflegt wird, steht in
`.claude/skills/release-discipline/SKILL.md`.

---

## 0.186.3 — 2026-12-08

**Gebaut mit Xcode 27 und dem iOS-27-SDK.** Apple meldete zu Bau 59
(0.186.0) ITMS-90725: gebaut mit dem iOS-26.2-SDK, ab April 2027 nimmt
App Store Connect nur noch Bauten mit dem iOS-27-SDK an. Bau 59 bleibt
gültig; der nächste Bau soll die Warnung nicht mehr tragen. In der App
ändert sich nichts, Mindestsystem bleibt iOS 18.

- **Läuferbild `xcode-27`** für den App-Bau in `ci.yml` (iPhone und iPad)
  und für `testflight.yml`, statt `macos-15` mit Xcode 26.3.
- **`scripts/xcode-waehlen.sh`** (neu): wählt das neueste Xcode und prüft
  das **iOS-SDK** gegen `MIN_SDK` = 27, nicht die Xcode-Nummer. Die alte
  Prüfung in `testflight.yml` („Xcode ≥ 26") war bei Bau 59 grün, weil
  Xcode 26.3 das SDK 26.2 mitbringt. CI und TestFlight rufen dasselbe
  Skript, die CI prüft also das SDK, das später hochgeladen wird.
- **`scripts/check-xcode.py`** (neu, in `ci.yml` und `pruefen.sh`): jeder
  Auftrag, der die App baut, läuft auf `xcode-27`+ und ruft vorher das
  Auswahlskript; `MIN_SDK` darf nicht unter 27 sinken. Mit Selbsttest
  (sechs Fälle); gegen den alten Stand rot gesehen (drei Aufträge).
- **Simulator ohne Sonderform** (`scripts/sim.sh`): Xcode 27 bringt eine
  eigene Laufzeit für das „iPhone Duo“ mit zwei Bildschirmen
  (`iOS-27-2-iPhone19-4`). Die Auswahl las alle Zahlen des Schlüssels als
  Version, (27, 2, 19, 4) schlug jede andere Laufzeit, und die CI testete
  auf dem Duo: keine Tableiste, fast jeder Oberflächentest rot. Jetzt zählen
  die ersten zwei Zahlen, und beim iPhone nur Geräte mit Nummer. Gegenprobe
  mit nachgestellter Liste: alt „iPhone Duo“, neu „iPhone 18 Pro Max“.
- **Oberflächentests, Zeilen der vordersten Liste**: Unter iOS 27 steht die
  Seitenleiste des iPads in der Reihenfolge hinten, `zeilen(in:)` nahm sie
  für die Liste, und ein Tipp auf eine Ablesung traf „Verlauf“. Die
  Seitenleiste wird jetzt an der Lage ihres Ziels `ziel-Verlauf` erkannt
  und übergangen (ein Vergleich von Rahmen, keine Suche durch die ganze
  Liste).
- **Schalter „Zwei Preise“ im Test** (`testCreatingADualTariffMeterAsksForBothNumbers`):
  Unter iOS 27 auf dem iPad landete der Ausweich-Tipp an den Rand des
  Schalters außerhalb des Blatts und schloss es. Jetzt zuerst der Knopf im
  Schalter, der Rand nur innerhalb des Formulars; der Wert wird als Text
  oder Zahl gelesen.
- **iPad-Prüfungen in zwei Teilen** (`ipad-pruefungen`, `PULSE_TEIL` in
  `scripts/test.sh`): Unter iOS 27 brauchte der iPad-Simulator für alle 72
  Oberflächenprüfungen über 80 Minuten, zusammen mit den Bildern über zwei
  Stunden, und ein an der Zeitgrenze abgebrochener Auftrag hinterließ kein
  abrufbares Protokoll. Jetzt laufen je 36 Prüfungen auf zwei Läufern
  nebeneinander, das Protokoll geht immer als Artefakt hinaus; der
  `ipad`-Auftrag macht nur noch die Bilder.
- Zeitlimit der Aufträge iPhone und iPad 120 statt 90 Minuten: Der
  Simulator mit iOS 27 ist langsamer.
- Nicht umgestellt: `kamera.yml` (Messung, lädt nichts hoch),
  `cloudkit-*.yml` (nur `cktool`) und der Bilder-Auftrag (nur `sips`).
- Doku: `docs/12-auslieferung.md` 3.5, Baukasten.

## 0.186.2 — 2026-12-08

**Wechsel-Paket: Hinweise noch klarer, Fassung 1.11 vorbereitet.** Vom
Gründer: deutlicher sagen, dass die Zahlen nicht rechtsverbindlich sind, dann
einreichen. Neuer Bau.

- Start: „unverbindliche Schätzungen … keine Planung, keine Beratung und keine
  rechtsverbindliche Auskunft, und sie sichern nichts zu … allein der
  Fachbetrieb“; Knopf „Verstanden, los geht’s“. „Mehr dazu“ mit „Wofür die
  Zahlen nicht taugen“ (Bestellung, Vertrag, Förderantrag). Ergebnis: „Eine
  unverbindliche Schätzung, keine Zusage.“ Mappe und Fußzeile: „keine
  rechtsverbindliche Auskunft“, „sichert keine Eigenschaft zu“. Kaufblatt:
  „schätzt es unverbindlich“. In App, Klick-Dummy und Konzept gleich.
- `docs/fassungen/1.11.json`: Versionshinweise für das Wechsel-Paket; nimmt
  „vor-dem-wechsel“ beim Freigeben aus dem Plan auf `entwicklung.html`.
- Test: Das Kaufblatt sagt „unverbindlich“ und „Fachbetrieb“.

## 0.186.0 — 2026-12-07

**Wechsel-Paket gebaut: geschätzte Größe der Wärmepumpe aus dem eigenen
Verbrauch, Angebot gegenprüfen, Mappe für den Fachbetrieb.** Vom Gründer am
7. Dezember: „machen wir jetzt schon alles“, statt Januar (Rechnung) und
Februar (Ansichten). Kauf 4,99 €, Extra außerhalb des Bündels, „Heizung im
Blick“ inklusive. Jede Zahl sagt „geschätzt“; berechnen und festlegen muss
der Fachbetrieb. Neuer Bau.

- **Wetterdaten.** `gradtage-v1.json` trägt jetzt `heiztage` je Monat und
  Station und `auslegung`, einen Wert für sehr kalte Tage je Station: das
  kälteste Zweitagesmittel, 9. Ereignis 1995–2012, aus DWD-Tagesmitteln
  (`scripts/auslegung-holen.py` → `daten/wetter/auslegung.csv`). 290 von 523
  Stationen haben eine Reihe ab 1995; Berlin-Tempelhof −10,8 °C. Eigene
  Ableitung, kein amtlicher Normwert, und so beschriftet. Ältere App-Stände
  ignorieren die neuen Felder.
- **Rechenkern** (`HeatLoadEstimate.swift`, `DegreeDays.swift`): Ausgleichsgerade
  gegen Heizgradtage über 15 °C (G20/15 − 5 K × Heiztage) statt gegen G20/15.
  Die alte Formel `heatLoadKilowatts` unterschätzte um rund ein Drittel und ist
  entfernt. Spanne von Innen 15 bis 20 °C, Nutzungsgrad aus der Frage nach dem
  Alter der Heizung, Verlässlichkeit als Wort (Ziemlich verlässlich, Noch
  unsicher, Eher zu niedrig), Stromkosten in Euro mit Jahresarbeitszahl 3,4.
  Zeiträume von Ablesung zu Ablesung (20 bis 100 Tage), damit auch
  vierteljährliches Ablesen reicht. Fehlt einer Station der Wert für sehr kalte
  Tage, gilt die nächste, mit Entfernung. `OfferCheck`: „Passt“ oder „Frag
  nach“ mit fertiger Frage. Eine Wettertabelle ohne Heiztage ersetzt nie eine
  mit (`mayReplace`). 15 neue Tests, PulseCore 435 grün.
- **Kauf** `ProductID.switchPackage` (`de.karjoth.pulsemeter.switchpackage`,
  4,99 €): nicht in `individually`, nicht im Bündel, schaltet „Heizung im
  Blick“ mit frei. Kaufübersicht: eigene Karte „Extra, nicht im Bündel“;
  das Kaufblatt bietet beim Paket kein Bündel an. `asc-kaeufe.py` legt ihn an.
- **App** (`App/WechselPaket.swift`): im Verlauf bei Gas und Heizöl die Zeile
  „Wie groß muss die Wärmepumpe sein?“. Fünf Ansichten: Start mit farbigem
  Hinweis und „Mehr dazu“, drei Fragen mit großen Knöpfen, Ergebnis als Satz
  („Geschätzt braucht dein Haus an sehr kalten Tagen etwa 9 bis 12 kW
  Heizleistung.“) mit „Wie kommt die Zahl zustande?“ und „Für Fachleute“
  (eigener Wert für sehr kalte Tage änderbar), Angebot prüfen, Mappe als PDF
  mit drei Seiten über das Teilen-Blatt, ohne Name, Adresse oder Telefon.
- **Klick-Dummy**: dieselben fünf Ansichten, rechnend mit echten Heiztagen und
  Werten für sehr kalte Tage; 21 neue Prüfungen in `check-prototype.mjs`.
- **Website nebenbei**: Startseite und Hilfe sagten seit 1.10 noch „alle
  sieben“ und „15,93 €“; jetzt „alle acht“ und „17,92 €“.
  `check-versprechen.py` zählt „Heizung im Blick“ seit 1.10 im Laden mit und
  erkennt den schon geänderten Satz zur Netzverbindung.
- Doku: Konzept (Abschnitt „Umsetzung 0.186.0“), `04-monetarisierung.md`,
  `05-roadmap.md`, `06-uebergabe.md`, `daten/wetter/README.md`.

## 0.185.5 — 2026-12-06

**Wechsel-Paket: jede Zahl als Schätzung erkennbar.** Wunsch des Gründers:
überall klar, dass es berechnete Schätzwerte sind, der Fachbetrieb berechnet
und festlegt und das Paket nur eine Hilfe ist. Kein neuer Bau.

- `docs/konzepte/wechsel-paket-entwurf.html`: Start („Alle Zahlen hier sind
  geschätzt … berechnet und legt der Fachbetrieb fest“), Ergebnis
  („Geschätzt braucht dein Haus …“, Stromkosten „geschätzt“ mit dem Satz,
  wovon sie abhängen), Angebotsprüfung („passen zu unserer Schätzung“,
  Fragen an den Betrieb mit „geschätzt“, Schlusszeile), „Wie kommt die Zahl
  zustande?“ und Mappe Seite 1.
- `docs/konzepte/wechsel-paket.md`: Grundsatz 8, Kaufblatt, Starthinweis,
  Zeilen unter den Ergebnissen, Mappe Seite 1 und Fußzeile, Wortwahl.
- Website: Der Wärmebedarfsrechner (`waermebedarf.js`, auch in der
  einbettbaren Fassung) zeigt unter dem Ergebnis „Alles geschätzt, nur als
  Hilfe. Die Größe der Wärmepumpe legt der Fachbetrieb fest.“; `waermebedarf-berechnen.html` sagt, dass die
  Berechnung des Fachbetriebs gilt.

## 0.185.4 — 2026-12-06

**Wechsel-Paket kostet 4,99 € statt 14,99 €.** Nur Dokumente, kein neuer Bau.

- Entscheidung des Gründers vom 6. Dezember: eigenständiger Kauf außerhalb
  des Bündels, als Extra, das nicht abschreckt; „Heizung im Blick“ bleibt
  inklusive. Nachgezogen in `docs/konzepte/wechsel-paket.md`,
  `04-monetarisierung.md`, `05-roadmap.md`, `06-uebergabe.md` und
  `docs/konzepte/1.10-wetter-heizmonate.md`.

## 0.185.3 — 2026-12-06

**Wechsel-Paket für alle verständlich.** Nur Dokumente, kein neuer Bau.

- `docs/konzepte/wechsel-paket.md`: neuer Abschnitt „Bedienung für alle“ mit
  sieben Grundsätzen, drei Ebenen (vorne, „Wie kommt die Zahl zustande?“,
  „Für Fachleute“) und einer Übersetzungstabelle von Fachbegriff zu
  Alltagssprache. Nutzungsgrad wird über das Alter der Heizung erfragt, die
  Temperatur für sehr kalte Tage kommt aus der Postleitzahl (eigener Wert aus
  DWD-Tagesdaten, für Fachleute änderbar). Verlässlichkeit als Wort und Farbe,
  Stromkosten in Euro, Hinweis „Schätzung, keine Planung, keine Gewähr“ vorn
  in einfachen Worten.
- `docs/konzepte/wechsel-paket-entwurf.html`: fünf statt sechs Bildschirme,
  vorne nur Sätze und die eine Zahl aus dem Angebot, Rechenweg und Diagramm
  zum Aufklappen, Angebotsprüfung mit „Passt“ oder „Frag nach“ und fertiger
  Frage.

## 0.185.2 — 2026-12-06

**Konzept für das Wechsel-Paket.** Nur Dokumente, kein neuer Bau.

- `docs/konzepte/wechsel-paket.md`: Was der Kauf für 14,99 € kann und was er
  ausdrücklich nicht ist. Heizlast als Spanne aus der Heizsignatur des Hauses
  (eigene Ablesungen gegen Heizgradtage über 15 °C des DWD), Einordnung in
  DIN EN 12831, VDI 4645/4650 und SIA 384/1 ohne Normkonformität zu
  behaupten, Rechenbeispiel mit echten Gradtagen von Berlin-Tempelhof,
  Unsicherheiten und Güte der Messreihe, Gegenprobe für Angebote mit fünf
  Prüfungen, Mappe als PDF, Hinweistexte für Kaufblatt, App und PDF,
  Entwurf einer Haftungsklausel zur anwaltlichen Prüfung.
- `docs/konzepte/wechsel-paket-entwurf.html`: sechs Bildschirme zum Anklicken,
  die Rechnung darin ist echt.
- Befund: `HeatingSignature.heatLoadKilowatts` (1.10, nur in Tests benutzt)
  unterschätzt die Heizlast um rund ein Drittel, weil es die Steigung gegen
  G20/15 mit (20 °C − θe) multipliziert. Wird mit dem Paket korrigiert;
  ausgeliefert ist davon nichts.
- Befund: Die Quelle der Volllaststunden auf `waermebedarf-berechnen.html`
  (Praxisleitfaden BürgerNetzwerkSolar Worms) liefert HTTP 404.

---

## 0.185.1 — 2026-12-06

### Geändert

- Zählora hat ein neues Zeichen: Drei bernsteinfarbene Verbrauchsbalken
  lassen einen Blitz frei. Du siehst es als App-Symbol, auf der Website
  und im Klick-Dummy.

_Website und Klick-Dummy in Chromium geprüft. Die iOS-Bauprüfung läuft auf GitHub._

## 0.185.0 — 2026-12-01

**1.10 ist bereit zum Einreichen.** Was noch fehlte, damit App, Laden und
Website zu 1.10 dasselbe sagen.

- `docs/fassungen/1.10.json`: „Wie kalt war dein Winter?“ als Kurzform in
  der App („Neu in Zählora“), als Eintrag auf `entwicklung.html` und auf der
  Startseite. Die Datei liegt vor dem Einreichen da, sonst bricht
  `einreichen.yml` ab.
- `docs/09-appstore.md`: Versionshinweise „Für 1.10:“, mit dem, was der Text
  nicht verspricht (Wetter nur bei Zählern, die heizen).
- `datenschutz.html`: Absatz „Wetter (ab Version 1.10)“. Die Postleitzahl
  bleibt auf dem Gerät, geladen wird eine Tabelle, die für alle gleich ist,
  höchstens einmal am Tag und nur mit eingetragenem Ort. Steht jetzt da,
  **bevor** es die Funktion gibt, wie Abschnitt 11 der Erklärung verspricht.
- Startseite, Kasten „Keine Server“: nennt zaehlora.de neben App Store und
  iCloud.
- `scripts/asc-kaeufe.py`: Bündeltext „Alle acht Freischaltungen zusammen.“
  Zu Apple erst mit der Einreichung (`berechtigungen.yml`), bis dahin sind es
  im Laden sieben.
- Klick-Dummy zeigt die neue Kurzform.

Offen bis zur Freigabe: `heatingInsight` aus `NOCH_NICHT_IM_LADEN` in
`check-versprechen.py` nehmen.

Klick-Dummy: https://claude.ai/artifact/JaBg5phNxpDrq4LaC5rmDW

## 0.184.0 — 2026-12-01

**1.10: Das Wetter auf der Vorher-Nachher-Karte**

Klick-Dummy: https://claude.ai/artifact/3kjBDYDYWjSaEDTXrZuXyv

- Die Karte zum Heizungswechsel und ihr Vergleich sagen jetzt, wie kalt es
  nach dem Wechsel war: „Nach dem Wechsel war es 12 % kälter als vorher.“ Mit
  „Heizung im Blick“ dazu: „Bei gleichem Wetter hätte die Wärmepumpe
  ≈ 2.840 kWh Strom gebraucht statt 3.120 kWh.“ Bereinigt wird die Seite
  nachher auf das Wetter von vorher, beide mit derselben Station. Der Sockel
  ohne Heizen kommt aus den Sommermonaten der Wärmepumpe, sonst die Annahme
  (≈). Ohne Postleitzahl bleibt der Satz aus 1.9 stehen.
- Die Fußzeile der Karte in der Übersicht: „Nachher 12 % kälter“ oder „Bei
  gleichem Wetter ≈ 2.840 kWh Strom“. Dasselbe steht auf dem geteilten Bild.
- `HeizungsWetter.rechnen` (App) nimmt wie der Monatsvergleich die nächste
  Station mit Werten für beide Zeiträume. Lädt die App eine neue Tabelle,
  rechnet die Übersicht neu.
- Klick-Dummy: `hwWetter` mit Ersatzstation; `check-prototype.mjs` prüft
  ohne Ort, mit Ort, mit Kauf und mit ausgefallener Station.
  Oberflächentest: Unter dem Vergleich steht der Satz zum Wetter.

## 0.183.0 — 2026-11-30

**1.10 „Heizung im Blick“: Rechenkern, Klick-Dummy und erste App-Fassung**

Klick-Dummy: https://claude.ai/artifact/3RHXg1Y3NxLge8HqeH7YwC

- **Ausfallsicherheit der Wetterdaten** (vom Gründer am 30. November verlangt,
  Konzept 1.10, Abschnitt 4.9, ADR-007):
  - **Eigene Kopie** in `daten/wetter/`: alle 106 Monatsdateien des DWD seit
    Januar 2018 roh, dazu Stationsliste und Mittelpunkte der Postleitzahlen.
    `wetter-holen.py` holt nur noch Neues (und die letzten zwei Monate nach),
    rechnet ohne DWD oder GeoNames mit der Kopie weiter und baut mit
    `--aus-archiv` ganz ohne Netz. Geprüft: Mit allen drei Quellen
    abgeschaltet entstehen dieselben Tabellen.
  - **Nie rückwärts:** Skript (`nicht_rueckwaerts`) und App
    (`DegreeDayTable.mayReplace`) ersetzen eine Tabelle nur durch eine mit
    mindestens gleichem Stand, gleich langer Reihe und mindestens 90 % der
    Stationen. Eine kaputte Datei auf dem Telefon wird beim Start verworfen.
  - **Wächter:** `wetter.yml` läuft zusätzlich am 10. und 20. und wird rot,
    wenn der Vormonat dann noch fehlt (`--pruefe-stand`).
  - **Ehrlicher Satz:** `DegreeDayTable.gap` unterscheidet „Das Wetter für
    November kommt Anfang Dezember." (bis zum 9.) von „Wetter liegt bis
    Oktober 2026 vor, für November noch nicht." (ab dem 10.). Vorher hätte die
    App auch im Februar noch „kommt Anfang Dezember" gesagt.
  - **Station springt ein:** Hat die nächste Station für einen Monat keinen
    Wert, rechnet die nächste der drei Kandidaten, die für beide Jahre Werte
    hat. Eine Station je Vergleich, die Zeile nennt sie.
  - Klick-Dummy wie die App: keine Stationswahl mehr im Blatt, Ersatzstation,
    beide Lückensätze; `check-prototype.mjs` prüft alle drei.
  - Tests: zwei neue in `DegreeDaysTests` (Lücke, nie rückwärts), sieben neue
    im Selbsttest von `wetter-holen.py`. Beide Rechenregeln einmal absichtlich
    kaputt gemacht und rot gesehen.
  - Der neue Oberflächentest tippt erst einen Monatsbalken an: Die
    Vergleichskarte gibt es nur mit Auswahl.
- **Oberflächentest am Monatsersten:** `testTheRunningMonthNamesItsExpectedTotal`
  verlangte die Monatsvorschau auch am Ersten, an dem vom Monat noch kein Tag
  vergangen ist. Am 1. Dezember fiel deshalb der iPad-Lauf auf `main`. Am
  Ersten prüft der Test jetzt das Jahresende und dass keine Monatsvorschau
  ohne Grundlage dasteht.
- **PulseCore** (`Engine/DegreeDays.swift`): `DegreeDayTable` liest
  `gradtage-v1.json` und prüft alles, bevor gerechnet wird (Kennungen,
  Doppelte, Monatszahl, Wertebereich, Mittel). Gradtage eines Zeitraums
  halboffen, innerhalb eines Monats nach Tagen; ein fehlender Monat gibt keine
  Zahl. `PostcodeIndex` für die Zuordnung Postleitzahl → Station.
  `WeatherAdjustment`: nur der Heizanteil folgt dem Wetter, der Sockel kommt
  aus ganzen Sommermonaten oder als gekennzeichnete Annahme (18 %), beide
  Seiten mit derselben Station; unter einem Gradtag je Tag wird nicht
  bereinigt. `HeatingSignature` (Sockel und kWh je Gradtag, Heizlast) für das
  Wechsel-Paket. 15 neue Tests, darunter das Beispiel aus dem Konzept
  (Januar 2026 bei Wetter wie Januar 2025: 2.058 kWh, 2 % weniger).
- **Kauf „Heizung im Blick“** (`heatingInsight`, 1,99 €, im Bündel, Kennung
  `de.karjoth.pulsemeter.heatinginsight`), `AccessPolicy.canSeeWeatherAdjusted`.
  In `asc-kaeufe.py` eingetragen; `check-versprechen.py` führt ihn als
  „noch nicht im Laden“ und verlangt beim Herausnehmen den neuen Satz auf der
  Startseite und den Abruf in der Datenschutzerklärung.
- **App:** `Wetter` lädt die Tabelle von zaehlora.de nur mit eingetragener
  Postleitzahl, ohne Cookies und Zwischenspeicher, höchstens einmal am Tag und
  nur, wenn ein neuer Monat fällig sein kann; Schalter im Zähler-Tab. Im Bündel
  liegen Tabelle und Postleitzahlen (`project.yml`, Ordner `wetter`). Im
  Verlauf unter dem Monatsvergleich eines Heizungszählers: „Wetter
  dazunehmen“, danach „28 % kälter als 2025“ (frei) und „Bei gleichem Wetter:
  …“ (Kauf). Die Postleitzahl steht am Haus (`Property.postalCode`, schon in
  der iCloud-Produktion). Die Station folgt aus der Postleitzahl, ohne eigene
  Wahl: kein neues iCloud-Feld, und fällt eine Station aus, rückt die nächste
  für beide Seiten nach.
- **Klick-Dummy:** dieselbe Rechnung mit echten DWD-Werten für acht Städte,
  Blatt „Wetter“, Zeilen im Monatsvergleich, Vorher-Nachher-Karte mit dem
  Wetter, achter Kauf. `check-prototype.mjs` prüft Rechnung und Ablauf.
- Oberflächentest `testWeatherLineAfterEnteringAPostcode`.

Noch nicht in dieser Fassung: Wetter auf der Vorher-Nachher-Karte der App,
Jahresvorschau mit echtem Wetter, Website- und Datenschutztexte (kommen mit
dem Einreichen von 1.10).
## 0.182.3 — 2026-11-30

**Datenschutz als Stärke: eigenes Bild im App Store und ein Kasten oben auf der Startseite**

Vom Gründer am 30. November: Rückmeldungen nennen den Datenschutz immer wieder,
er ist das, was Zählora von anderen Zähler-Apps unterscheidet.

- **App Store, neues Bild auf Platz drei** (iPhone und iPad): „Deine
  Zählerstände sehen *nur du*“, darunter das echte Zähler-Bild und eine Tafel
  mit Apples Kennzeichnung „Keine Daten erfasst“ und vier Zeilen: ohne Konto,
  keine Werbung und kein Tracking, kein Server, der die Zahlen sammelt,
  Abgleich nur über die eigene iCloud. Jede Zeile ist am Code nachgeprüft (kein
  `URLSession` in 1.9, kein Analyse- oder Werbebaustein, CloudKit nur privat;
  1.10 lädt eine Datei für alle, die Postleitzahl bleibt auf dem Gerät). Die
  Kennzeichnung steht am 30. November so auf apps.apple.com. Texte in
  `docs/09-appstore.md`, `store-shots.mjs` kann dafür jetzt eine Tafel setzen
  (fünftes Feld `tafel: <Titel>`). Hochgeladen wird das Bild mit der nächsten
  Fassung; an einer Fassung im Laden lässt Apple keine Bilder ändern.
- **Startseite:** Direkt unter dem App-Store-Knopf steht ein Kasten mit
  „Keine Daten erfasst“ und den Zusagen, statt einer kleinen Zeile. Im
  Abschnitt „Deine Daten“ steht dieselbe Kennzeichnung als Plakette.
  „Keine Auswertung“ heißt dort jetzt „kein Tracking“, wie im Laden.
- **Kopfleiste:** neuer Eintrag „Deine Daten“ auf allen Seiten, er springt zum
  Abschnitt auf der Startseite.

## 0.182.2 — 2026-11-30

**„Alles freischalten“ sagt bei Apple jetzt „sieben“**

Der Beschreibungstext des Bündels stand bei Apple seit Wochen auf einem alten
Wortlaut („Alle vier Freischaltungen zusammen.“). Ändern ließ er sich nicht:
Ein freigegebener Text antwortet auf jede Änderung mit `409 … ACTIVE state`.
`asc-kaeufe.py` legt in diesem Fall jetzt eine neue Beschriftung in derselben
Sprache an und schickt den Kauf damit zur Prüfung, wie es die Weboberfläche
tut. Am 30. November so gelaufen (Lauf 46403551440): neue Beschriftung 201,
Kauf zur Prüfung geschickt. Bis Apple den Text freigibt, steht im Laden der
alte.

## 0.182.1 — 2026-11-30

**Wärmepumpen-Seiten zeigen im App Store die eigene Produktseite „Wärmepumpe“**

Apple hat am 30. November die Produktseite „Wärmepumpe“ und das Ereignis
„Winter-Check: Heizung“ freigegeben. Die sieben Seiten zur Wärmepumpe (Heizstab,
Umstellen, Jahresarbeitszahl, Wärmebedarf, Wärmemengenzähler, Stromverbrauch je
Monat, zwei Zähler) verlinken jetzt mit `?ppid=…` auf diese Produktseite. Wer von
dort kommt, sieht im Laden den Vergleich vorher und nachher statt der
allgemeinen Bilder. `check-strings.py` hält fest, dass jede Wärmepumpen-Seite
so verlinkt.

Außerdem stand auf `entwicklung.html` seit der Freigabe von 1.9 kein „Als
Nächstes“ mehr, und die Prüfung der Website hielt seitdem jede Veröffentlichung
auf. Dort steht jetzt 1.10 „Heizung im Blick“, grob und ohne Termin, wie am
29. November gesetzt.

Die Version 0.182.0 ist auf einem anderen Zweig vergeben; diese Fassung zählt
von dort weiter.

### Prüfungen
- `check-strings.py` einmal rot gesehen (eine Seite ohne Zusatz), dann grün.
- `scripts/pruefen.sh schnell` unter Linux.

---

## 0.181.0 — 2026-11-29

**Gradtagzahlen je Postleitzahl: Stufe 0 von 1.10 „Heizung im Blick“**

Die Wetterdaten für 1.10 kommen jetzt jeden Monat von selbst, und die Website
zeigt sie schon, bevor die App sie nutzt.

- `scripts/wetter-holen.py` holt die Monatsgradtage nach VDI 3807 vom
  Deutschen Wetterdienst (523 Stationen, Januar 2018 bis Oktober 2026, dazu
  das Mittel der zehn Jahre davor) und die Mittelpunkte der Postleitzahlen von
  GeoNames. Daraus werden `docs/website/wetter/gradtage-v1.json` (133 KB
  gepackt) und `plz-v1.json` (92 KB, je Postleitzahl die drei nächsten
  Stationen, Bergstationen nur ohne Talstation im Umkreis von 40 km).
  Jede Zeile wird geprüft: Tage im Monat, Kennung, Doppelte, Wertebereich,
  Mindestzahl an Stationen. Schlägt etwas fehl, wird nichts geschrieben.
- `.github/workflows/wetter.yml` läuft am 4., 5. und 6. jedes Monats, hält
  nur einen neuen Monat fest und stößt danach `website.yml` an.
- Neue Seite `gradtagzahlen.html` „Wie kalt war dein Monat?“: Postleitzahl
  eingeben, die nächste Station wählen, Gradtage gegen Vorjahr und Mittel,
  Verlauf der letzten zwölf Monate und 24 Monate als Tabelle. Die
  Postleitzahl bleibt im Browser; geladen werden nur die beiden Tabellen.
  Verlinkt aus Startseite und Ratgeber, in der Sitemap und in der Zählung.
- Selbsttest (`wetter-holen.py --selbsttest`, neun Prüfungen an einem
  Ausschnitt der Januardatei) in `scripts/pruefen.sh` und in der CI.

Die App ändert sich nicht. Quelle: Deutscher Wetterdienst, CC BY 4.0;
GeoNames, CC BY 4.0.

## 0.180.2 — 2026-11-29

**Winter-Check: Ankündigung ab 30. November**

Steffen hat am 29. November das Einreichen von Ereignis und Produktseite
freigegeben. Der geplante Ankündigungstag (28. November) war da schon vorbei.
`asc-schaufenster.py` kündigt das Ereignis deshalb ab 30. November, 12 Uhr
deutscher Zeit, an. Die Laufzeit bleibt 1. bis 31. Dezember. Die App ändert
sich nicht.

Beim Einreichen nahm Apple das Ereignis nicht an („not in valid state“), und
das Skript hielt die Antwort 409 für „liegt schon drin“: Die Produktseite ging
allein zur Prüfung. Jetzt gilt nur „schon drin“ als erledigt, sonst bricht
`einreichen` ab und zeigt Apples Begründung vollständig. Sie lautete: Ein
Ereignis braucht einen Link in die App. Es bekommt `zaehlora://heizungsvergleich`;
die heutige App öffnet damit die Übersicht. Was schon in Prüfung liegt, reicht
`einreichen` nicht noch einmal ein. Apple lässt je Plattform nur zwei
Einreichungen gleichzeitig in Prüfung; liegt die Produktseite schon allein in
einer, zieht `einreichen` sie zurück und reicht sie mit dem Ereignis zusammen
neu ein. `stand` zeigt, welche Einreichungen unterwegs sind.

### Prüfungen
- `python3 scripts/asc-schaufenster.py --pruefen` und `scripts/pruefen.sh schnell` unter Linux.

---

## 0.180.1 — 2026-11-24

**CI antwortet in einer statt drei Stunden, grüne PRs gehen von selbst rein, keine Fehler-Mails ohne Fehler**

Anlass: PR #33 war am 23. November um 23:53 Uhr grün und lag bis zum Morgen,
und in zwei Tagen kamen über zwanzig „Run failed"-Mails. Ausgewertet wurden alle
Läufe seit dem 17. November.

### Ursachen
- **Zwei volle Läufe je Push.** CI lief auf `push` und auf `pull_request`. Beide
  standen in denselben Gruppen `iphone-<zweig>` und `ipad-<zweig>` ohne Abbruch,
  liefen also nacheinander: zwei bis drei Stunden bis zur Antwort statt einer.
  Mit drei Arbeitszweigen reichten die fünf Mac-Läufer nicht, „Kamera messen"
  bekam am 23. November zwanzig Minuten lang keinen und fiel ohne einen Schritt.
- **Verdrängte Aufträge machen den Lauf rot.** Wartet ein Auftrag und kommt ein
  neuerer in dieselbe Gruppe, bricht GitHub den wartenden ab und setzt den
  ganzen Lauf auf „failure". Etwa die Hälfte der Fehler-Mails hatte keinen
  Fehler dahinter.
- **Wackelige iPad-Prüfungen.** Neunmal fiel der iPad-Zweig an einer einzelnen
  Prüfung, die davor oder danach mit demselben Code grün war. Jeder rote Lauf
  kostete einen neuen von über einer Stunde.
- **Paketsperre auf dem Linux-Läufer.** `timeout` beendete beim Holen von
  Chromium nur `npx`, nicht das `apt-get` darunter. Das hielt die dpkg-Sperre,
  und der WebKit-Schritt scheiterte an „Could not get lock" (Lauf 45323965381,
  PR #33).
- **Zusammenführen hing an einer wachen Sitzung.** Nach grüner CI passierte
  nichts, bis jemand schrieb. Kam main in der Zeit weiter, fing alles von vorn an.

### Geändert
- `ci.yml`: nur noch `push` (die Prüfungen erscheinen trotzdem am PR) und eine
  Gruppe für den ganzen Lauf. Auf einem Arbeitszweig bricht ein neuer Push den
  alten Lauf ab („cancelled", keine Mail), auf `main` läuft jeder Commit zu Ende.
- `scripts/chromium-holen.sh`: wartet bis zu zehn Minuten auf die Paketsperre,
  holt Systempakete und Browser getrennt, je drei Anläufe, und nimmt mehrere
  Browser in einem Gang (`chromium webkit`). Der Entwurfs-Auftrag hat dafür 30
  statt 20 Minuten.
- `scripts/test.sh`: In der CI bekommt eine gefallene Oberflächenprüfung einen
  zweiten Anlauf. Was erst dann grün wird, steht als Warnung mit Namen im Lauf.
  Ein echter Fehler fällt zweimal und bleibt rot. Lokal bleibt es bei einem
  Anlauf.

### Neu
- `zusammenfuehren.yml` mit `scripts/zusammenfuehren.sh`: Ein PR mit der Marke
  `zusammenfuehren` wird als Squash zusammengeführt, sobald CI für seinen
  letzten Commit grün ist und keine andere Prüfung rot. Danach stößt der Ablauf
  CI auf main an (ein Zusammenführen mit dem Token des Ablaufs löst das sonst
  nicht aus), dazu Website, Kamera und CloudKit-Wache, wenn der PR dort etwas
  ändert, und mit der Marke `testflight` den Bau. Bei Konflikt oder roter
  Prüfung bleibt er grün mit einem Hinweis, damit es keine Mail gibt. `PROBE=1`
  prüft alles, ohne zusammenzuführen. Gezählt werden nur Prüfungen aus den
  Abläufen dieses Repositorys: „Workers Builds: pulsemeter“ (Cloudflare) ist
  seit Oktober an jedem Commit rot, auch auf main, und hängt an keinem Ablauf
  hier.

### Prüfungen
- `scripts/pruefen.sh schnell` unter Linux. `zusammenfuehren.sh` mit `PROBE=1`
  gegen PR #33 und #36 (nicht offen, ohne Marke, CI nicht grün: alle drei
  Ausgänge gesehen). Die neue `ci.yml` prüft sich mit dem Push dieses Zweigs
  selbst.

---

## 0.180.0 — 2026-11-24

**Nach einem Update sagt die App einmal, was neu ist. App, Laden und Website aus einer Quelle**

Der Gründer: „wenn neue versionen kommen will ich dass es auch in der app die update notes in kurzform
kommen dass man direkt sieht dass sich hier etwas weiter entwickelt. es soll einfach wegklickbar dann
sein und nur einmalig kommen.“ Dazu ein Blick auf die Website und darauf, dass App, Versionshinweise und
Website nicht mehr auseinanderlaufen.

### Hinzugefügt
- **„Neu in Zählora 1.9“.** Nach einem Update geht einmal ein halbes Blatt auf: Fassung, Überschrift,
  höchstens drei Punkte, ein Knopf „Weiter“. Wegwischen zählt wie „Weiter“. Danach kommt es erst mit der
  nächsten Fassung wieder. Nach einer Neuinstallation kommt es nie, und nicht, wenn eine Erinnerung oder
  das Widget gerade den Ziffernblock öffnet (dann beim nächsten Start). Gemerkt wird je Gerät
  (`UserDefaults`), nicht über iCloud.
- `ReleaseNotes` und `ReleaseNote` in `PulseCore` mit `ReleaseNotesTests` (12 Tests, einmal rot gesehen):
  die Regel, das Lesen der Datei, Fassungen der Zahl nach (1.10 nach 1.9), und dass die echten Dateien
  in `docs/fassungen/` sich lesen lassen und die neueste einen Text für die App hat.
- `App/Neuigkeiten.swift` (Blatt und Speicher), eingehängt in `RootView`. `project.yml` bringt
  `docs/fassungen/` als Ordner ins Bündel.
- `AppUITests/NeuigkeitenTests.swift`: erscheint nach einem Update und kommt nach „Weiter“ beim nächsten
  Start nicht wieder; Wegwischen zählt als gesehen; nach einer Neuinstallation nie, auch nicht beim
  zweiten Start mit Zählern; andere Prüfläufe sehen es nie (Schalter `-pulse-neuigkeiten`,
  `-pulse-neuigkeiten-vergessen`).
- **Eine Quelle für drei Orte.** `docs/fassungen/<fassung>.json` hat jetzt den Block `app` (Kurzform in
  der App) neben `weg` und `start` (Website) und `plan` (welche angekündigte Zeile die Fassung erfüllt).
  Die Versionshinweise im Laden bleiben in `docs/09-appstore.md`. `docs/fassungen/1.9.json` und „Für 1.9:“
  sind geschrieben.
- `scripts/check-neuigkeiten.py`: zu jeder Fassung ab 1.5 Datei und Versionshinweise, die neueste auf
  beiden Seiten dieselbe, ab 1.9 eine Kurzform für die App mit derselben Überschrift wie auf der Website,
  keine Floskel und kein Fachwort darin, keine Zeichen, die Apple ablehnt, nichts mehr als „Als Nächstes“
  angekündigt, was schon im Laden steht, und der Klick-Dummy zeigt dieselbe Kurzform. Läuft in
  `pruefen.sh`, in der CI und vor dem Einreichen (`einreichen.yml`). Einmal rot gesehen (fünf
  Abweichungen an absichtlich verdorbenen Dateien).
- Klick-Dummy: Knopf „Nach einem Update öffnen“ unter dem Gerät, dasselbe Blatt mit derselben Regel;
  `check-prototype.mjs` prüft den Weg.

### Geändert
- **`entwicklung.html` kündigte Erledigtes an.** Unter „Als Nächstes“ stand „Neuer Tarif ab einem Tag,
  Gas in kWh“ (seit 12. November als 1.7 im Laden), unter „Danach“ der Heizungswechsel (seit 16. November
  als 1.8 im Laden). Jetzt: „Als Nächstes“ zwei Zahlen mit der Kamera, „Danach“ „Bevor die Wärmepumpe
  kommt“, unter „Später“ dazu „Läuft die Wärmepumpe gut?“. Jede Zeile trägt `data-plan`, und
  `website-fassung.py` streicht sie von selbst, sobald die Fassung, die sie erfüllt, im Laden steht.
- `entwicklung.html`, „Das kann Zählora jetzt“: Kamera, Rundgang, Siri und Erinnerung zum Ziffernblock,
  Einfügen aus Excel, Gas und Heizöl in kWh, Heizungswechsel, Wärmepumpenzähler, neuer Preis ab einem
  Tag und alle Zähler als CSV fehlten, obwohl sie seit 1.3 bis 1.8 im Laden stehen.
- Startseite: „Mit der Kamera“ unter Erfassen, „Heizung gewechselt“ und „Gas und Heizöl in kWh“ unter
  Besondere Fälle. Beides stand bisher nur bei den Preisen bzw. im Abschnitt „Neu in der App“.

### Prüfungen
- Der erste CI-Lauf fand zwei Fehler, bevor jemand sie sah: `testAppLaunchesAndOffersItsThreeDestinations`
  startet ohne Schalter und bekam das Blatt über die Übersicht, und die Kennung am ganzen Blatt
  überschrieb die des Knopfs „Weiter“. Im Debug-Bau zeigt sich das Blatt jetzt nur mit
  `-pulse-neuigkeiten`, und das Blatt trägt keine Kennung mehr am Ganzen.
- Der zweite und dritte Lauf: Ein kurzer Wisch bewegt das Blatt nur zwischen halber und voller Höhe, die
  Prüfung zieht jetzt von der Kopfzeile bis an den Rand. Und auf dem iPad kam ein Tipp auf „Weiter“ nicht
  an, während das Blatt noch hereinfuhr; ein verlorener Tipp bekommt jetzt einen zweiten, wie in
  `LaunchTests` üblich.

_PulseCore unter Linux grün, Klick-Dummy und Website-Prüfungen grün. App-Bau und Oberflächentests prüft die
CI auf dem Mac._

---

## 0.179.1 — 2026-11-24

**„Weiter“ steht nach einer Kameralesung im Bild**

### Behoben
- Auf dem iPad rutschte „Weiter“ (beim letzten Schritt „Sichern“) nach einer Kameralesung unter
  den Rand: Der Hinweis „Von der Kamera gelesen“ und die Prüfzeile machen den Inhalt höher als das
  Blatt. Man musste hochschieben, um weiterzukommen. Jetzt rollt der Ziffernblock den Knopf von
  selbst ins Bild, sobald der Hinweis erscheint oder der Sucher schließt. Auf dem iPhone passt der
  Inhalt, dort bewegt sich nichts.
- Dadurch war `testOneCameraVisitReadsBothNumbersOfAnAlternatingDisplay` auf dem iPad wackelig
  (PR #34: „Failed to determine hittability of "Weiter"“). Der Test schiebt nicht mehr selbst hoch,
  sondern verlangt, dass der Knopf im Fenster steht. Er misst dabei den Rahmen und nicht
  `isHittable`, weil `isHittable` den Test abbricht, solange der Knopf keinen gültigen Tippunkt hat.

### Prüfungen
- `scripts/pruefen.sh schnell` unter Linux, iPhone und iPad in der CI. Den Klick-Dummy betrifft
  das nicht: Dort passt der Ziffernblock auf den Schirm.

---

## 0.179.0 — 2026-11-23

**Ereignis „Winter-Check“ und eigene Produktseite „Wärmepumpe“ im App Store, vorbereitet**

Hebel 4 aus dem Reichweiten-Konzept vom 11. November: der App Store als
zweite Suche. Beides liegt nach diesem Stand als Entwurf bei Apple bereit;
sichtbar wird es erst nach dem Einreichen und Apples Freigabe.

- **Ein Haus nach dem Wechsel** für die Bilder: `-pulse-schaufenster
  -pulse-waermepumpe` legt Gas bis vor zwölf Monaten an, seitdem einen Zähler
  für die Wärmepumpe, und den Wechsel dazwischen. So steht ein ganzes Jahr
  nachher gegen ein ganzes Jahr vorher.
- Zwei Startschalter öffnen den Vergleich (`-pulse-heizungsvergleich`) und das
  Blatt zum Eintragen (`-pulse-heizungswechsel`). Sie gelten nur für die
  Bildschirmfotos, wie die übrigen `-pulse-`Schalter.
- `run.sh` fotografiert drei neue Schirme: `store-wp-vergleich`,
  `store-wp-uebersicht`, `store-wp-wechsel`, auf iPhone und iPad.
- `store-shots.mjs` setzt auch den Bildersatz der Produktseite, mit eigenem
  Abschnitt in `docs/09-appstore.md`.
- Neu `scripts/ereignis-bilder.mjs`: Karte 1920 × 1080 und Seite 1080 × 1920
  für das Ereignis, ohne Text, weil Apple Name und Beschreibung selbst darauf
  legt.
- Neu `scripts/asc-schaufenster.py` mit dem Ablauf `schaufenster.yml`:
  `stand` fragt nur, `anlegen` legt beides als Entwurf an, `einreichen` nur
  mit dem getippten Wort EINREICHEN.
- Texte in `docs/09-appstore.md` unter „Wärmepumpe im Laden“. Ereignis vom 1.
  bis 31. Dezember in Deutschland, Österreich und der Schweiz, Kennzeichnung
  „Großes Update“, Kauf nötig.

Tests: neuer Oberflächentest `testTheHeatPumpShowcaseComparesAWholeYear`
(das Haus zeigt einen Betrag in Euro, nicht „Noch kein ganzer Monat“).
`asc-schaufenster.py --pruefen` läuft in `pruefen.sh` mit und prüft Apples
Längengrenzen und das Maß der Bilder; einmal rot gesehen mit einer Karte in
halber Größe.

Die App ändert sich für Nutzer nicht. Die Änderungen in `App/` greifen nur
mit Startschaltern.

---

## 0.178.1 — 2026-11-23

**Prüfung: Der Zwei-Zahlen-Kameratest lief auf dem iPad in seine Frist**

### Behoben
- Die Kamera-Vorführung im Simulator (`-pulse-kamera-test`) rechnet die Bilder einer Folge jetzt
  nebeneinander statt nacheinander. Im Debug-Bau braucht ein Bild auf dem iPad bis zu zwei
  Minuten; nacheinander kam die gefragte Zahl erst nach rund vier Minuten, und
  `testOneCameraVisitReadsBothNumbersOfAnAlternatingDisplay` scheiterte in zwei von drei Läufen
  von PR #33 mit „Kein Vorschlag nach 240 Sekunden“. Die Frist dort steht jetzt bei 420 Sekunden.
  Die App selbst ändert sich nicht: Der Weg gilt nur ohne Kamera.

### Prüfungen
- `scripts/pruefen.sh schnell` unter Linux, iPhone und iPad in der CI.

---

## 0.178.0 — 2026-11-22

**Kamera, Stufe 2: Ein Kamerabesuch liest beide Zahlen eines wechselnden Displays**

Der Gründer hat Kamera Stufe 2 als nächste Funktion gewählt („ok machen wir weiter“). Die moderne
Messeinrichtung zeigt Bezug und Einspeisung, beim Zweitarifzähler Hoch- und Niedertarif, abwechselnd
auf einem Display. Bisher fand die Kamera die gefragte Zahl, und die andere musste man im nächsten
Schritt noch einmal mit der Kamera holen oder eintippen.

### Hinzugefügt
- **Die andere Zahl wird gemerkt.** Passt eine gelesene Zahl nicht in den Bereich des gefragten
  Zählers, aber in genau einen anderen, merkt die Kamera sie für diesen. Der Sucher sagt
  „„Einspeisung“ gelesen. Warte, bis „Bezug“ kommt.“, auf der Karte steht „Auch gelesen: …“, und im
  nächsten Schritt steht die Zahl schon im Ziffernblock, mit „Von der Kamera gelesen“. Gesichert wird
  erst mit „Sichern“. Das geht ab der zweiten Ablesung, weil es vorher keine Bereiche gibt.
- `RegisterAssignment` in `PulseCore`: entscheidet vorschlagen, merken, nicht eindeutig oder passt
  nicht. Der eigene Bereich zählt immer. Im Klick-Dummy dieselbe Regel, mit gemeinsamen Fällen in
  `docs/kamera/vektoren.json`.
- `KameraSitzung` prüft eine Lesung nach dem eigenen auch gegen die Bereiche der anderen Zähler,
  ohne neu zu lesen.
- Klick-Dummy: Beim Stromzähler gibt es unter den Beispielbildern „Display wechselt“: ein
  gezeichnetes Display, das zwischen Einspeisung und Bezug wechselt, gelesen vom echten Ziffernnetz.
- Oberflächentest `testOneCameraVisitReadsBothNumbersOfAnAlternatingDisplay`.

### Behoben
- **Die Kamera schlug im ersten Schritt eines Zählers mit zwei Zahlen nie etwas vor** (seit 1.7). Der
  Ziffernblock lud nur die Ablesungen des gefragten Zählers. Die anderen hatten deshalb keinen Bereich,
  und ein Zähler ohne Bereich schließt nichts aus: „Diese Zahl kann auch „Einspeisung“ sein“, bei
  jedem Bild. Im zweiten Schritt ging es, weil die Ablesungen des ersten da schon geladen waren. Der
  Klick-Dummy rechnete richtig, deshalb fiel es dort nicht auf. Gefunden hat es der neue
  Oberflächentest. Jetzt lädt `CaptureView` die Ablesungen aller Zähler des Zählers.

### Gemessen und zurückgestellt
- **Die Kennzahl (1.8.0, 2.8.0) liest die App noch nicht.** Ein eigenes Netz dafür, in zwei Runden
  trainiert, las sie auf echten Fotos entweder zu selten (1 von 120) oder manchmal falsch (4 von
  120). Eine falsche Kennzahl bei der ersten Ablesung ordnet die Zahl dem falschen Zähler zu. Die
  Messung und die Werkzeuge (`scripts/kamera-netz/kennzahl*.py`) stehen in `docs/kamera/stufe-2.md`,
  die Regeln für die Kennzahl (`ObisCode`, `LabeledConsensus`) im Rechenkern, damit ein besseres Netz
  nur noch angeschlossen werden muss.

### Prüfungen
- `swift test` für `PulseCore` grün, die neuen Fälle einmal rot gesehen (eigener Bereich abgeschaltet:
  sieben Fehlschläge).
- `scripts/check-kamera-js.mjs` und `scripts/check-prototype.mjs` grün.

---

## 0.176.2 — 2026-11-23

**Website: Wärmebedarf-Rechner zum Einbinden, und die Zählung kennt die Wärmepumpen-Seiten**

Hebel 3 aus dem Reichweiten-Konzept Stufe 2: Energieagenturen, Berater und
Gemeinden zeigen unseren Rechner auf ihrer eigenen Website.

### Neu
- **`rechner-waermebedarf.html`**: der Wärmebedarf-Rechner allein, ohne Kopf,
  Fuß und App-Hinweis, zum Einbinden in einen Rahmen. Darunter eine Zeile
  „Rechner von Zählora. So wird gerechnet · Datenschutz · Impressum“, alle
  Verweise öffnen ein neues Fenster. `noindex`, kanonisch auf die volle Seite.
  Im Rahmen meldet er seine Höhe, damit der Rahmen mitwächst.
- **`rechner-einbinden.html`**: Seite für Berater mit Vorschau, dem Code zum
  Kopieren (Rahmen plus drei Zeilen Skript für die Höhe, die nur Meldungen von
  zaehlora.de annehmen) und was dabei gilt: kostenlos, keine Cookies, keine
  fremden Server, keine App-Werbung im Rechner, Schätzung statt
  Heizlastberechnung. Verlinkt aus Ratgeber, Startseite, Sitemap und von der
  Seite Wärmebedarf berechnen.
- Nur dieser Rechner darf in fremden Rahmen stehen (`frame-ancestors *` in der
  Funktion und in `_headers`), alle anderen Seiten bleiben bei SAMEORIGIN.

### Behoben
- **Die Zählung führte keine der Seiten zu Heizung und Wärmepumpe**: Heizöl
  in kWh, Wärmebedarf, Von Öl oder Gas zur Wärmepumpe, Verbrauch im Monat,
  zwei Zähler, Heizstab, Wärmemengenzähler. Sie zählten als „andere“, und der
  Bericht vom 22. November konnte nicht sagen, ob sie gelesen werden. Jetzt
  stehen sie in der Liste, und eine Prüfung verlangt, dass jede Seite der
  Website dort steht.

### Geändert
- Die Rechnung des Wärmebedarf-Rechners liegt in `waermebedarf.js`, eine
  Datei für beide Seiten. Eine Prüfung vergleicht die Kacheln beider Seiten
  (einmal rot gesehen mit einer abweichenden Kopie).
- Neue Prüfungen: Zählung kennt jede Seite (rot gesehen mit einer fehlenden),
  Einbinden nur für den Rechner (rot gesehen), Rahmen so hoch wie der Rechner
  (rot gesehen ohne Höhenmeldung), Code zeigt auf zaehlora.de, Verweise im
  Rahmen öffnen neue Fenster.
- Von Hand geprüft auf einer fremden Seite (andere Adresse), am Telefon und
  am Rechner: Der Rahmen passt sich an, die Seite wird nicht breiter.

_Website-Prüfung (`check-website.mjs`) vollständig grün. App unverändert._

---

## 0.176.1 — 2026-11-22

**Auf Rezensionen im App Store antworten**

### Neu
- Ablauf „Auf eine Rezension antworten“ (`rezension-antworten.yml`) mit
  `scripts/asc-rezension-antworten.py`: sucht die Rezension über den
  Spitznamen und veröffentlicht die Antwort aus `docs/rezensionen/`. Ohne das
  Wort `senden` läuft nur die Probe. Bei keinem oder mehreren Treffern wird
  nichts gesendet; eine bestehende Antwort wird ersetzt.
- Erste Antwort: `docs/rezensionen/2026-11-lionthooth.txt`, auf die Rezension
  „Eine fast perfekte App ohne Abo“. Der Export als Datei und „Alle Zähler als
  Tabelle“ sind seit 1.8 im Laden. Vom Gründer am 22. November freigegeben.

_Zeichenketten- und Python-Prüfung grün. App unverändert._

## 0.174.0 — 2026-11-22

**Testkonzept: Bedienung bei Fehlern, iCloud-Wache, ehrliche Abdeckung**

Der Gründer: „erweitere das testkonzept und erweitere weitere tests. prio ist die qualität und vor
allem einfaches und user freundliches interface“. Das Konzept steht jetzt in einer Datei, und die neuen
Prüfungen haben gleich einen echten Fehler gefunden.

### Geändert
- **Rückfrage im Ziffernblock in Mengen statt Faktoren.** Bisher stand bei einem auffälligen Stand
  „rund 3.039,2× dein üblicher Verbrauch“ und, wenn jemand den letzten Stand übernahm, „rund 0×“. Jetzt:
  „Das wären 20.000 kWh in einem Tag, sonst sind es rund 7 kWh. Stimmt die Zahl?“ und „Derselbe Stand
  wie vor 40 Tagen. Stimmt die Zahl?“. Beim Eintragen (`CaptureView`) und beim Ändern
  (`ReadingEditor`), im Klick-Dummy genauso.

### Hinzugefügt
- `docs/15-testkonzept.md`: Ebenen, woran „einfach“ gemessen wird (je Anspruch die Prüfung in App und
  Klick-Dummy), wann welcher Test dazukommt, Fehlerklassen mit ihren Wachen, was nur am Gerät geht, und
  die offenen Lücken nach Gewicht.
- `scripts/check-testkonzept.py`: Jeder Test und jede Datei im Konzept existiert, jedes Prüfskript
  steht darin.
- `AppUITests/BedienungTests.swift`: „Sichern“ wartet auf eine Zahl und sagt warum; ein zu kleiner
  Stand wird sofort beanstandet, bietet den Zählerwechsel an, lässt sich trotzdem sichern, und
  „Abbrechen“ sichert nichts; der unveränderte Stand wird in Worten beanstandet.
- `scripts/check-bedienung.mjs`: dieselben Fälle im Klick-Dummy, jeder Zweig der Prüfung einmal, kein
  Satz mit „×“. Zuerst rot gegen den alten Stand (drei Fehlschläge), dann grün.
- `ConsumptionEngine.Plausibility.usualConsumption` in PulseCore mit `UsualConsumptionTests`.
- **iCloud-Wache.** `scripts/check-cloudkit-schema.py` vergleicht `cloudkit/schema.ckdb` mit der neuen
  Ablage `cloudkit/produktion.ckdb`: nichts aus der Produktion umbenannt oder umgetypt (immer), alles
  dort angekommen (mit `--auslieferung`). `.github/workflows/cloudkit-wache.yml` liest jeden Montag die
  echte Produktion und vergleicht. `testflight.yml` lädt keinen Bau hoch, dessen Felder die Produktion
  nicht kennt. So lief der Abgleich von 1.0 bis 1.6 nie, ohne dass es jemand merkte.
- `CloudKitRegelnTests` in PulseData: Das Modell hält die Regeln von CloudKit ein (optional oder
  Vorgabewert, nichts Eindeutiges, Beziehungen optional mit Umkehrung); ein absichtlich kaputtes Modell
  zeigt, dass jede Regel anschlägt.
- `scripts/check-versionen.py`: CHANGELOG, `project.yml`, README und Klick-Dummy nennen dieselbe
  Version. Die Kopfzeile des Klick-Dummys stand bis hier auf 0.138.0.

### Prüfungen
- `pruefen.sh --nur` findet Tests auch außerhalb von `LaunchTests`.
- Neue Schritte in `pruefen.sh` und im CI-Auftrag `prototype`: iCloud-Schema, Versionen, Testkonzept,
  Bedienung bei Fehlern.
- Der Kameratest (`testCameraProposalLandsInTheKeypadAndIsNotSavedByItself`) fiel auf iPhone und iPad
  immer wieder, ohne dass die App etwas falsch machte: Solange das Netz im Debug-Bau rechnet,
  beantwortete die App die Fragen des Tests nicht rechtzeitig. Er wartet jetzt geduldig und lässt
  dabei nur genau diesen Fehler durch; ob Vorschlag und Hinweis am Ende dastehen, entscheidet
  weiter eine echte Frage. Die Vorführung ohne Kamera rechnet mit niedrigerem Vorrang. Und
  „Übernehmen“ wird erst getippt, wenn der Knopf stillsteht: Im nächsten Lauf ging genau dieser
  Tipp verloren, der Sucher stand danach noch da (zweiter Tipp nur dann).
- `testCapturingBothDirectionsInOneGo` tippt „Sichern“ erst, wenn der Knopf freigeschaltet ist, und
  ein zweites Mal, wenn das Blatt danach nachweislich noch offen ist (fiel auf dem iPhone).
- `BedienungTests` erkennt den überfälligen Gaszähler am neuen Satz der Übersicht aus 1.8
  („… fällig.“) statt an der alten Erklärzeile.
- Die CloudKit-Wache ist im Pull Request bei neuen Feldern nur ein Hinweis; streng ist sie auf
  main, montags, von Hand und im Bau für TestFlight. Sie hat beim ersten Lauf nach 1.9 gemeldet,
  dass `HeatingChangeRecord` und `MeteringPointRecord.measuresHeatPump` noch nicht in der
  Produktion stehen. Am 15. November standen beide dort; `cloudkit/produktion.ckdb` ist nachgezogen.

---

## 0.173.2 — 2026-11-17

**1.8 ist im Laden, das Bündel kostet jetzt 7,99 €**

Seit 1.8 gibt es den Kauf „Wärmepumpe“ (4,99 €) im Laden. „Alles freischalten“
umfasst damit sieben Freischaltungen und kostet 7,99 €, so wie der Gründer es
am 12. November entschieden hat. Einzeln kämen 15,93 € zusammen.

- `scripts/asc-kaeufe.py`: Bündel 7,99 €, Text „Alle sieben Freischaltungen
  zusammen.“
- Website (Start und Hilfe): neue Kachel „Wärmepumpe“, Bündel 7,99 €.
- `scripts/check-versprechen.py`: keine Ausnahme mehr für den Laden. Neu ist
  die Prüfung, dass jeder eigene Einzelpreis auf der Website stimmt (4,99 € für
  die Wärmepumpe). Kennt jetzt „sieben“ und „acht“.

Die App selbst ändert sich nicht, deshalb gibt es keinen neuen Bau.

---

## 0.173.1 — 2026-11-15

**Einreichen sagt, warum Apple einen Kauf ablehnt**

Bei 1.8 nahm Apple den Kauf „Wärmepumpe" nicht an und sagte im Protokoll nur
„please check associated errors". Den eigentlichen Grund schnitt
`scripts/asc-einreichen.py` ab. Jetzt steht er da, bei 1.8:
`IAP_SUBMISSION_NOT_ALLOWED_PROVIDER_MISSING_VALID_CONTRACT`, also fehlt die
Vereinbarung für bezahlte Apps.

Außerdem reicht `einreichen.yml` einen offenen Kauf auch nach, wenn die Fassung
schon bei der Prüfung wartet. Vorher hieß es dort „Nichts zu tun".

Nur Skripte, kein neuer Bau.

---

## 0.173.0 — 2026-11-15

**Alle Zähler als Tabelle, und die Tabelle kommt als Datei an**

Aus einer Rezension im Laden (4 Sterne, sieben Zähler): „Warum ist der
CSV-Export nur tabellarisch in einer E-Mail abgehängt? Ich wünsche mir eine
echte CSV, die auch in Excel eingelesen werden kann.“ Konzept:
`docs/konzepte/export-alle-zaehler.md`.

### Neu
- Im Tab „Zähler“ steht ab zwei Zählern unter „Aus einer Tabelle einlesen“ die
  Karte **„Alle Zähler als Tabelle“**. Ein Tipp öffnet das Teilen-Blatt mit
  einer Datei `Zählora-Alle-Zähler-<Datum>.csv`: alle Ablesungen aller Zähler,
  archivierte eingeschlossen, Zähler für Zähler, darin nach Datum. Ohne Kauf.
- Die Spalten sind dieselben wie beim Export je Zähler. „Bezeichnung“ und
  „Uhrzeit“ stehen da, sobald ein Zähler sie braucht; zwei Zähler mit gleichem
  Namen heißen „Wasser“ und „Wasser (2)“. Die Datei lässt sich mit „Aus einer
  Tabelle einlesen“ wieder einlesen.

### Behoben
- **Die Tabelle landete in Mail im Text statt als Anhang.** Sie ging als
  Textdaten ins Teilen-Blatt (`DataRepresentation`, Typ CSV), und Mail setzt
  Text in die Nachricht. Jetzt wird eine Datei geschrieben und weitergegeben
  (`FileRepresentation`): in Mail ein Anhang, in „In Dateien sichern“ eine
  `.csv`, in Excel und Numbers zum Öffnen. Gilt auch für „Ablesungen als CSV“
  und „Auswertung als CSV“ im Verlauf. Der Inhalt der Dateien ist unverändert.
  Unbemerkt hätte jeder, der seine Daten an Excel weitergeben will, eine Mail
  voller Semikolons bekommen und keine Datei.

### Geändert
- Der Knopf im Verlauf heißt **„Tabelle sichern oder teilen“** mit dem
  Teilen-Symbol statt „Tabellen“ mit Download-Pfeil. Der Pfeil versprach einen
  Download, es kam das Teilen-Blatt, und dort lag Mail am nächsten.
- `CSVAusgabe` steht in einer eigenen Datei (`App/CSVAusgabe.swift`), weil
  zwei Schirme sie brauchen. Der Inhalt entsteht weiter erst beim Teilen, jetzt
  auf dem Hauptfaden.
- Der Export je Zähler und „Alle Zähler“ sind dieselbe Umsetzung
  (`TableExport.allMeters`), damit beide Dateien nebeneinander passen.
- `scripts/check-verwaiste-namen.py` hält eine Argumentbeschriftung
  (`CSVAusgabe(dateiname: …)`) nicht mehr für eine Verwendung. Sie meldete
  sonst `dateiname` als verwaist, nachdem `CSVAusgabe` in eine eigene Datei
  gewandert war. Ein echter Fall (Variable umbenannt, alter Name noch benutzt)
  wird weiter gemeldet, gegengeprüft.

### Tests
- `TableExportTests`: gemeinsame Kopfzeile und Reihenfolge über drei Zähler,
  gleich viele Felder in jeder Zeile, gleiche Namen unterscheidbar, keine
  leere Spalte ohne Doppeltarif, Formeln im Namen entschärft, ein Zähler über
  die neue Funktion gibt dieselbe Datei wie der Verlauf.
- `TableImportTests.testAllMetersExportReadsBack`: Datei aller Zähler wieder
  eingelesen, vier Reihen, acht Stände.
- Neue Prüfungen einmal rot gesehen (Namensnummer und Spaltenregel
  abgeschaltet: drei Tests fielen).
- App: `testAllMetersCanBeExportedFromTheMetersTabWithoutPurchase`;
  `testTheReportIsWatermarkedAndTheExportNeverCosts` sucht den Knopf unter
  dem neuen Namen.

_PulseCore: TableExport- und TableImport-Tests grün unter Linux (Swift 6.0.3).
Klick-Dummy: alle Prüfungen durchgelaufen. App-Bau und App-Tests in der CI._

---

## 0.171.0 — 2026-11-15

**Website: Wärmemengenzähler ablesen**

Die fünfte kleine Frage aus dem Reichweiten-Konzept Stufe 2.

### Neu
- **`waermemengenzaehler-ablesen.html`**: Zwei Stände vom
  Wärmemengenzähler eintippen, die Einheit im Display wählen (kWh, MWh, GJ),
  dazu den Strom derselben Zeit. Die Seite zeigt die Wärme in kWh und die
  Arbeitszahl. Erklärt, welche Anzeige die Wärme ist (nicht m³, °C oder kW)
  und die drei häufigsten Fehler (Komma bei MWh, verschiedene Zeiträume, der
  falsche Strom). Verlinkt aus Ratgeber, Startseite und Sitemap.

### Geändert
- Vier neue Prüfungen in `check-website.mjs`: 4,5 MWh sind 4.500 kWh und
  mit 1.300 kWh Strom eine Arbeitszahl von 3,5, 4,5 GJ sind 1.250 kWh, ohne
  Strom keine Arbeitszahl, ein kleinerer Stand jetzt ergibt einen Hinweis.
  Einmal rot gesehen (GJ mit 1.000 statt 277,8 gerechnet).

_Website-Prüfung (`check-website.mjs`) vollständig grün. App unverändert._

---

## 0.170.0 — 2026-11-12

**Website: Heizöl in kWh, Wärmepumpe im Monat, mit zwei Zählern und der Heizstab, die ersten Seiten aus dem Reichweiten-Konzept Stufe 2**

Aus dem Konzept „Mehr Leser über die Wärmepumpe“ (11. November): Zuerst
kommen die kleinen, genauen Fragen, bei denen die großen Seiten dünn sind.
„Heizöl Liter in kWh“ fehlte, obwohl die Gasseite unsere zweitstärkste ist.

### Neu
- **`heizoel-in-kwh.html`**: Rechner Liter × Heizwert, dazu der Preis je
  kWh aus dem Preis je 100 Liter und die Kosten. Das Ergebnis trägt „≈“, weil
  der Heizwert auf keiner Rechnung steht (Prinzip 7). Dieselbe Rechnung wie
  `EnergyDisplay` in PulseCore.
- Abschnitt **„Öl gegen Gas: mit 10,7 vergleichen“**: Die Gasrechnung zählt
  nach dem Brennwert, wer Öl mit 10 rechnet, macht es um sieben Prozent zu
  teuer. Quelle Wikipedia, Heizöl EL (Werte des IWO), auf der Seite genannt.
- Verlinkt aus Ratgeber (Karte und strukturierte Daten), Startseite,
  Sitemap und der Seite „Von Öl oder Gas zur Wärmepumpe“.
- **`waermepumpe-stromverbrauch-monat.html`**: Monat und Strom der Wärmepumpe
  eintippen, aufs Jahr gerechnet sehen. Verteilung wie
  `SeasonalProfile.heating` (Gradtagzahlen nach VDI 2067 plus 18 %
  Warmwasser): Januar 15,5 %, Juli 2,6 %. Darunter die Tabelle aller zwölf
  Monate für 4.000 kWh im Jahr, fest im HTML, und wann ein Monat wirklich zu
  hoch ist (Frost, Heizstab, Sommer). Verlinkt aus Ratgeber, Startseite,
  Sitemap und der Seite zur Jahresarbeitszahl.
- **`waermepumpe-zwei-zaehler.html`**: Verbrauch HT und NT mit ihren Preisen
  eintippen, Summe, Anteil NT, Arbeitspreis und den Preis im Mittel sehen.
  Der Mittelwert ist nach Menge gewichtet, nicht der Durchschnitt der beiden
  Preise (27,6 statt 27,0 ct im Beispiel). Erklärt die drei Aufbauten im
  Zählerschrank und die drei häufigsten Fehler. Verlinkt aus Ratgeber,
  Startseite, Sitemap und der Seite zum Monat; dort heißt der Hinweis unter
  dem Feld jetzt „ganzer Monat, HT plus NT“.
- **`heizstab-waermepumpe.html`**: Leistung und Stunden des Heizstabs aus
  dem Menü der Anlage eintippen, dazu Jahresarbeitszahl und Strompreis. Die
  Seite zeigt seinen Strom, was die Wärmepumpe für dieselbe Wärme gebraucht
  hätte, und die Mehrkosten (6 kW × 100 Stunden = 600 kWh, mit
  Jahresarbeitszahl 3,5 rund 129 € mehr). Woran man merkt, dass er
  mitläuft, und was hilft, wenn er zu oft läuft. Verlinkt aus Ratgeber,
  Startseite, Sitemap und der Seite zum Monat.

### Gefunden, nicht behoben
- **Die App rechnet einen Wärmepumpen-Zähler mit dem Profil für
  Haushaltsstrom hoch** (Januar 9,7 % statt rund 15,5 %), weil er als
  Stromzähler angelegt wird. Im Januar läge die Hochrechnung aufs Jahr damit
  gut die Hälfte zu hoch. Gehört in die Planung von 1.9 (Vorher und nachher
  braucht den Wärmepumpen-Zähler ohnehin als eigene Art).

### Geändert
- `check-website.mjs`: Die Liste der Rechnerseiten stand fünfmal
  ausgeschrieben und ist jetzt eine (`rechnerSeiten`). Eine neue Seite wäre
  sonst in einer der Listen vergessen worden.
- Vier neue Prüfungen für die Seite zum Monat, darunter der Abgleich der
  festen Tabelle mit dem Rechner (einmal rot gesehen mit Juli 2,9 statt 2,6).
- Vier neue Prüfungen für die Heizstab-Seite: Strom, Vergleich und
  Mehrkosten, ohne Strompreis keine Kostenkachel, mit Arbeitszahl 1 kein
  Vergleich, ohne Stunden ein Hinweis. Einmal rot gesehen (Vergleich mit
  falscher Formel).
- Fünf neue Prüfungen für die Seite mit zwei Zählern: Summe und Anteil NT,
  Mittel nach Menge und Kosten, ohne NT-Preis kein Mittel, nur HT, ohne
  Verbrauch ein Hinweis. Einmal rot gesehen (Mittel als einfacher
  Durchschnitt gerechnet).
- Fünf neue Prüfungen für den Ölrechner: 2.000 Liter sind 20.000 kWh, 110 €
  je 100 Liter sind 11,0 ct je kWh und 2.200 €, mit 10,7 sind es 10,3 ct,
  ohne Preis keine Preiskachel, ohne Liter ein Hinweis. Einmal rot gesehen
  (Rechnung künstlich um ein Prozent verfälscht).

_Website-Prüfung (`check-website.mjs`) vollständig grün. App unverändert._

---

## 0.163.0 — 2026-11-12

**1.9 in der App: Heizung gewechselt, vorher und nachher**

### Neu
- Am Gas- oder Ölzähler steht unter „Heizung“ der Knopf „Heizung gewechselt
  am …“. Er öffnet das Blatt „Heizungswechsel“: Tag, Zähler der Wärmepumpe
  (ein vorhandener Stromzähler oder ein neuer Zähler „Heizstrom“) und der
  angenommene Wirkungsgrad des alten Kessels. Stromzähler, die schon vor dem
  Wechsel abgelesen wurden, sind ausgegraut und sagen warum.
- In der Übersicht steht unter den Zählern die Karte „Gas und Wärmepumpe“
  (oder „Heizöl und …“): Unterschied in Euro, mit „Kosten und Preise“, sonst
  in kWh. Solange noch kein ganzer Monat gemessen ist, sagt sie, ab wann es
  eine Zahl gibt.
- Ein Tipp öffnet „Vorher und nachher“: dieselben Monate auf beiden Seiten,
  Menge, kWh, Wärme und Kosten, darunter der Hinweis zum Wetter. „Teilen“
  gibt ein Bild weiter, „Gemessen mit Zählora“, ohne Zählerstände und ohne
  Link.
- Ohne den Kauf „Wärmepumpe“ öffnen Knopf und Karte das Kaufblatt.
- Ein neuer Zähler „Heizstrom“ zählt gegen die Grenze von zwei Zählern; ohne
  „Unbegrenzt viele Zähler“ bleibt ein vorhandener Stromzähler wählbar.

### Geändert
- Ein abgelöster Gas- oder Ölzähler gilt ab dem Wechseltag nicht mehr als
  fällig und bekommt keine Erinnerung mehr.

### Tests
- `testAHeatingChangeShowsBeforeAndAfterOnTheOverview`: Wechsel am Gaszähler
  mit neuem Zähler, Karte in der Übersicht, Gas nicht mehr fällig.
- `testTheHeatingChangeLeadsToItsPurchaseWithoutIt`: ohne Kauf das
  Kaufblatt, kein Blatt „Heizungswechsel“.
- `check-versprechen.py` kennt den Stand im Laden: „Wärmepumpe“ steht noch
  nicht dort, und das Bündel kostet im Laden bis 1.9 weiter 4,99 €. Beides
  kommt beim Einreichen von 1.9 heraus. Vorher fiel die Prüfung seit 0.162.0,
  weil die Website richtig den Ladenpreis nennt.

## 0.162.0 — 2026-11-12

**Rechenkern und Datenmodell für 1.9: Heizungswechsel, vorher und nachher**

### Neu
- `HeatingChange` (Tag, alter Zähler, Zähler der Wärmepumpe, Wirkungsgrad
  des Kessels, Vorgabe 90 % Gas, 85 % Öl).
- `HeatingComparison.compare(change:old:new:readings:tariffs:today:)`:
  ganze Monate nach dem Wechsel gegen dieselben Monate ein Jahr früher.
  Ein Monat zählt erst ab der ersten Ablesung am neuen Zähler. Höchstens
  das jüngste Jahr; ein ganzes Jahr steht gegen die zwölf Monate vor dem
  Wechsel, weil „ein Jahr früher“ dann schon in der Zeit der Wärmepumpe
  läge. Ergebnis: Menge, kWh, Wärme (Brennstoff × Wirkungsgrad), Kosten
  mit Grundpreis und den Tarifen, die dort galten, Unterschied in Euro und
  kWh. Sonst „wartet bis …“ oder „Vorjahr fehlt“.
- `HeatingComparison.eligibility`: Ein Stromzähler mit Ablesungen mehr als
  31 Tage vor dem Wechsel gilt nicht als Zähler der Wärmepumpe.
- Kauf `ProductID.heatPump` („Wärmepumpe“, 4,99 €,
  `de.karjoth.pulsemeter.heatpump`), `AccessPolicy.canCompareHeating`. Das
  Bündel nennt sieben Stücke, der Ersatzpreis in der App ist 7,99 €.
- Bei Apple (`scripts/asc-kaeufe.py`): Kauf „Wärmepumpe“ eingetragen. Das
  Bündel bleibt dort bei 4,99 €, bis 1.9 im Laden ist, weil ein Preis bei
  Apple sofort gilt.
- `HeatingChangeRecord` in PulseData, mit Speichern, Löschen, Sicherung und
  Wiederherstellung; neuer Typ in `cloudkit/schema.ckdb`. Sicherungen ohne
  `heatingChanges` lesen sich weiter ein.
- Klick-Dummy: dieselbe Regel für die erste Ablesung und für das ganze Jahr.

### Tests
- `HeatingComparisonTests` (11), darunter „halber Winter gegen ganzen“,
  Preiswechsel im Ausschnitt, Heizöl, Grundpreis, mehr als ein Jahr. Rot
  gesehen mit einem Ausschnitt über das ganze Vorjahr.
- `AccessPolicyTests.testTheHeatPumpIsItsOwnPurchaseAndPartOfTheBundle`
  (rot gesehen), Summe einzeln 15,93 €, „Alle sieben“.
- `PulseSnapshotTests.testAHeatingChangeRoundTrips`. PulseCore: 378 Tests
  grün.

---

## 0.161.0 — 2026-11-12

**Klick-Dummy für 1.9: Heizung gewechselt, vorher und nachher**

Regel 1: erst anklickbar, dann gebaut. Konzept
`docs/konzepte/1.9-heizungswechsel.md`.

### Neu im Klick-Dummy
- **„Heizung gewechselt am …“** am Gas- oder Heizölzähler. Das Blatt fragt
  nach dem Tag, dem Zähler der Wärmepumpe (neu anlegen oder einen
  vorhandenen) und dem Wirkungsgrad des alten Kessels (90 % Gas, 85 % Öl,
  sichtbar als Annahme). Der alte Zähler wird danach nicht mehr als fällig
  gemeldet, der neue bekommt „Misst eine Wärmepumpe“. Löschen lässt die
  Zähler stehen.
- **Welcher Zähler zählt:** Ein Stromzähler mit Ablesungen mehr als einen
  Monat vor dem Wechsel lässt sich nicht wählen („also schon vor dem
  Wechsel“). Damit ist der offene Punkt aus dem Konzept beantwortet.
- **Karte „Gas und Wärmepumpe“** in der Übersicht unter den Zählern. Groß
  der Unterschied in Euro, darunter beide Beträge. Verglichen werden nur
  ganze Monate nach dem Wechsel gegen dieselben Monate ein Jahr früher
  („Oktober bis Juli“), höchstens ein Jahr. Ohne vollen Monat: „Ab
  1. September steht hier der Vergleich“. Ohne „Kosten und Preise“ kWh
  statt Euro.
- **Ansicht dahinter:** Zeitraum, gekauft, Wärme (Gas × Wirkungsgrad, bei
  der Wärmepumpe „unbekannt“), Kosten mit Grundpreis, der Satz zum Wetter.
- **Als Bild teilen:** 1080 × 1350, „Gemessen mit Zählora“, ohne Link,
  ohne Zählerstände, ohne Namen.
- **Kauf „Wärmepumpe“ 4,99 €.** Ohne ihn führt der Knopf aufs Kaufblatt.
  Das Bündel kostet jetzt 7,99 € und enthält sieben Käufe (entschieden am
  12. November).
- Nur im Entwurf: Schalter „Beispiel: Heizung gewechselt“ (vor 2 Wochen,
  4 Monaten, 10 Monaten), damit man den Ausschnitt wachsen sieht.

### Tests
- Neuer Block „1.9“ in `scripts/check-prototype.mjs`, 17 Prüfungen. Die
  Gegenprobe (ganzes Vorjahr statt desselben Ausschnitts) wurde rot
  gesehen. Bündel-Prüfungen auf sieben Teile und 7,99 € umgestellt.

---

## 0.160.0 — 2026-11-12

**Ein Wärmepumpenzähler rechnet mit dem Heizprofil (1.9, Teil C)**

Erster Schritt von 1.9 „Heizungswechsel, vorher und nachher“
(`docs/konzepte/1.9-heizungswechsel.md`). Er steht vorn, weil er einen
Rechenfehler behebt, den heutige Nutzer schon haben.

### Behoben
- **Jahreszahl eines Wärmepumpenzählers im Winter rund 60 % zu hoch.** Ein
  Stromzähler wurde immer mit dem Haushaltsprofil H0 hochgerechnet: Januar
  9,7 % des Jahres statt rund 15,5 % beim Heizen. Aus 1.500 kWh im Januar
  wurden so 15.484 kWh im Jahr statt 9.697 kWh (gemessen im neuen Test, mit
  rot gesehen).

### Neu
- **Schalter „Misst eine Wärmepumpe“** beim Stromzähler, kostenlos. Ist er
  an, folgt die Hochrechnung dem Heizprofil (Gradtagszahlen nach VDI 2067
  mit Warmwasser). Kein neuer Zählertyp, sondern ein Merkmal am Zähler
  (`MeteringPoint.measuresHeatPump`).
- Klick-Dummy: derselbe Schalter im Zählerblatt, dieselbe Profilwahl.

### Technisch
- `SeasonalProfile.reference(for:direction:heatPump:)`, durchgereicht in
  `ForecastEngine` (Hochrechnung, Abschlagsausblick, Rest nach Preiswechsel).
- `MeteringPointRecord.measuresHeatPump` mit Vorgabe `false`, neues Feld
  `CD_measuresHeatPump` in `cloudkit/schema.ckdb`.
- `MeteringPoint` liest Sicherungen ohne das Feld weiter ein (eigener
  Decoder, sonst scheiterte jede Sicherung aus einer älteren Fassung).

### Tests
- `ForecastEngineTests.testAHeatPumpMeterProjectsTheYearByTheHeatingProfile`,
  `SeasonalProfileTests.testTheHeatPumpFlagOnlyChangesElectricity`,
  `PulseSnapshotTests.testABackupFromBeforeTheHeatPumpFlagStillLoads`, alle
  drei einmal rot gesehen. `PulseCore`: 365 Tests grün.

---

## 0.150.0 — 2026-11-12

**1.8 „Einfacher“: Übersicht kürzer, Verlauf mit zwei Reihen oben, iCloud sichtbar**

Entschieden vom Gründer am 11. November: 1.8 vereinfacht die Bedienung.
Konzept: `docs/konzepte/1.8-einfacher.md`. Klick-Dummy und App gleich (Regel 2).

### Geändert
- **Statuszeile ein kurzer Satz.** „Gas ist fällig.“, „Gas und Wasser sind
  fällig.“ oder „Alles im Rahmen.“ Vorher zwei Sätze („Gas ist seit 102 Tagen
  nicht abgelesen. Ohne aktuellen Stand ist die Vorschau ungenau.“), die bei
  größter Schrift allein den Bildschirm füllten.
- **Kein Schild „Fällig“ mehr auf der Karte.** Die Zeile „Seit 102 Tagen
  fällig“ und der farbige Rand bleiben.
- **Keine Erklärzeilen auf der Karte.** „Aus 212 Tagen hochgerechnet, …“ und
  „Beides hochgerechnet …“ stehen jetzt dort, wohin das Antippen führt
  (Verlauf, Erklärung zum Guthaben). Das „≈“ bleibt an der Zahl.
- **Kostenabschnitte ohne Betrag fallen weg.** Statt „November –“ steht nur,
  was es gibt; bleibt ein Abschnitt, ist es eine Zeile („Kosten bis 1. Aug.“).
- **Verlauf: oben nur Zähler und Zeitraum.** „Diagramm / Alle Zahlen“ steht
  unter dem Diagramm und in der Tabelle über ihr. Der Satz „Tippe einen
  Abschnitt an …“ entfällt.
- **Kaufblatt:** Unter „Alles freischalten“ steht nur noch die Ersparnis,
  nicht ein zweites Mal „Alle sechs Freischaltungen zusammen“.

### Neu
- **iCloud-Zeile im Zähler-Tab:** „Mit iCloud abgeglichen: heute, 18:10“,
  „iCloud ist an. Der Abgleich läuft.“, „Der iCloud-Abgleich klappt gerade
  nicht.“ oder „iCloud ist aus.“ mit Knopf zu den Einstellungen. Gelesen
  werden nur Kontostatus und Abgleichsereignisse auf dem Gerät.

### Gemessen (Klick-Dummy, 393 Punkte breit)
- Statuszeile 89 → 48 Punkte, Karten 36 bis 71 Punkte kürzer
  (Strom 478 → 442, Gas 440 → 369).

### Prüfungen
- Klick-Dummy: neuer Abschnitt „1.8: Einfacher“ in `check-prototype.mjs`.
- Oberflächentests: `testMonthWithoutReadingShowsNoCost` verlangt jetzt, dass
  kein Abschnitt einen Strich zeigt; neu `testStatusLineIsOneShortSentence`,
  `testHistoryHasTwoRowsOnTop`, `testMetersShowICloudLine`.

---

## 0.148.0 — 2026-11-11

**Review: zwei Beträge, die nicht stimmten**

Gefunden beim Review des ganzen Stands am 11. November, an den
Bildschirmfotos der CI, gegengehalten mit dem Klick-Dummy. Beide Male rechnete
der Klick-Dummy richtig und die App nicht (Regel 2).

### Behoben
- **Übersicht, Kosten je Monat und Quartal ohne Ablesung.** Beim Gaszähler,
  zuletzt am 1. August abgelesen, stand „November ≈ 4,77 €“ und
  „4. Quartal ≈ 19,55 €“: nur der Grundpreis, ohne einen Kubikmeter Gas.
  Der Betrag sah aus wie Kosten und war um ein Vielfaches zu klein. Jetzt steht
  dort ein Strich, solange keine Ablesung einen ganzen Tag des Abschnitts
  abdeckt. Liegt eine Ablesung im Abschnitt, rechnet der Betrag bis zu ihr.
- **Übersicht, Jahresbetrag „bis 1. August“** enthielt den Grundpreis bis
  heute. Er rechnet jetzt über denselben Ausschnitt wie die Menge darüber,
  wie Verlauf, Bericht und Klick-Dummy schon immer.
- **Bericht, Zeile „Arbeitspreis“ bei Gas.** Dort stand
  „1.338,3 m³ × 0,11 €“ neben 1.468,42 €; der Preis gilt je kWh. Jetzt steht
  die abgerechnete Menge in kWh davor, und Menge mal Preis ergibt den Betrag.
  Gilt im Zeitraum mehr als ein Preis (ab 1.7 möglich), steht der Preis nicht
  mehr in der Zeile, statt einer Rechnung, die nicht aufgeht.

Wäre es geblieben: Wer Gas im Winter selten abliest, hätte auf der Übersicht
für November und das Quartal Beträge von wenigen Euro gesehen, mitten in der
Heizzeit.

### Hinzugefügt
- `ReportBuilder.RegisterLine.billedQuantity` mit zwei Tests (Gas in kWh,
  Strom unverändert).
- Oberflächentest `testMonthWithoutReadingShowsNoCost`.

### Dokumente
- `docs/06-uebergabe.md`, Abschnitt „Wo die Arbeit steht“, neu geschrieben:
  Er stand auf dem 22. Oktober und nannte 1.6 „eingereicht“. Dazu eine Regel
  für Versionsnummern bei parallelen Zweigen.
- Kopfzeile des Klick-Dummys auf 0.148.0 (stand auf 0.138.0).

_PulseCore unter Linux geprüft, siehe PR. App-Bau und Oberflächentests in der CI._
## 0.147.2 — 2026-11-11

**Prüfung „Kein Text über den Rand“ wartet auf die erste Karte**

### Behoben
- Auf dem iPad quer in größter Schrift wartete die Prüfung auf die Karte
  „Strom“. Seit die Gaskarte die Zeile in kWh trägt, liegt Strom dort
  außerhalb dessen, was die Liste schon gebaut hat, und die Prüfung meldete
  „Übersicht kam nicht“, obwohl die Übersicht dastand. Sie wartet jetzt auf
  „Gas“, die erste Karte. Auf dem iPhone liefen alle Prüfungen von 0.147.1
  grün, auch die beiden neuen.

---

## 0.147.1 — 2026-11-11

**1.7: Rückfrage beim Löschen eines Preises geht zuverlässig auf**

### Behoben
- Die Rückfrage „Jüngsten Preis löschen?“ hing an einem Abschnitt, den es
  nur mit zwei Preisen gibt, und ging im Oberflächentest auf dem iPhone nicht
  auf. Sie hängt jetzt am Formular; der Knopf heißt „Preis löschen“, damit er
  sich vom Knopf in der Zeile unterscheidet.
- Der kWh-Test las die Beschriftung der ganzen Karte und erwartete am Ende
  „kWh“. Er prüft jetzt, dass eine Zahl mit kWh darin steht. Die Zeile selbst
  stand richtig da („1.338 m³ … 13.349 kWh“).
- Speichern der Preisliste läuft auf dem Haupt-Thread (`@MainActor`), wie der
  Bau für das iPhone verlangt.

---

## 0.147.0 — 2026-11-11

**1.7 in der App: neuer Preis ab einem Tag, Gas und Heizöl in kWh**

### Neu
- **„Neuer Preis ab …“** im Zähler (`NewPriceSheet`): Tag wählen, nur ändern,
  was sich ändert, sichern. Der bisherige Preis gilt bis zum Vortag, die
  Kosten davor bleiben. Ein Satz unter dem Tag sagt, was er bewirkt, auch
  wenn er vor der letzten Ablesung liegt und Kosten neu gerechnet werden.
- **Preisverlauf** im Zähler, sobald es mehr als einen Preis gibt: je Preis
  eine Zeile mit Zeitraum und Arbeitspreis, beim Doppeltarif beide; der
  jüngste lässt sich mit Rückfrage löschen. Die Überschrift über den
  Preisfeldern sagt, ab wann sie gelten.
- **Gas und Heizöl in kWh auf der Karte**, eine Zeile unter der Zahl vom
  Zähler, je Preisabschnitt mit der Umrechnung, die dort galt. Heizöl mit
  „≈“ und auf zehn gerundet, weil der Heizwert geschätzt ist.
- **Heizwert** als Feld bei Heizöl (üblich 10 kWh je Liter).

### Geändert
- Der Zähler liest und schreibt nur noch die jüngste Preisgeneration. Bis
  1.6 suchte er in allen Tarifen und hätte mit einem Verlauf einen alten
  Preis über den aktuellen geschrieben.

### Tests
- `testGasCardAlsoShowsKilowattHours`, `testANewPriceFromADayStartsAPriceHistory`
  (Blatt öffnen, Preis ändern, sichern, zwei Zeilen im Verlauf, jüngsten
  löschen). Laufen auf dem macOS-Läufer; hier unter Linux nur Syntax geprüft.

---

## 0.146.1 — 2026-11-11

**Rechenkern für 1.7: Preisverlauf, kWh, Hochrechnung je Preis**

### Neu
- `TariffHistory` in `PulseCore`: `startingNewPrice(on:tariffs:meteringPointID:adjust:)`
  schließt die jüngste Generation am Vortag und legt eine neue an, ohne einen
  Tarif zu überschreiben; `removingNewest` löscht die jüngste und öffnet die
  vorige; `generations` liefert den Preisverlauf, neueste zuerst. Beim
  Doppeltarif gehören alle Tarife eines Tages zu einer Generation.
- `EnergyDisplay`: Gas in kWh je Preisabschnitt mit der Umrechnung, die dort
  galt; Heizöl als `GasConversion` mit Zustandszahl 1 und 10.000 kWh/m³
  (10 kWh/l), ohne neues Feld im Speicher; `isEstimate` für die Kennzeichnung.

### Behoben
- **Die Abschlagsvorschau kannte keinen Preiswechsel in der Zukunft.**
  `prepaymentOutlook` skalierte die bisherigen Kosten hoch. Eine Erhöhung ab
  1. Oktober stand damit erst in der Zahl, wenn der Oktober gemessen war.
  Jetzt kostet der noch nicht gemessene Rest je Abschnitt dessen Preis,
  verteilt nach der Jahresform; der Grundpreis zählt je Abschnitt. Mit einem
  Preis bleibt jede Zahl, wie sie war. Gefunden im Klick-Dummy (0.146.0).

### Tests
- `TariffHistoryTests` (13): Vortag, Doppeltarif, Abweisen, Zukunft, andere
  Zähler unberührt, Löschen, Kosten über die Grenze, Hochrechnung und
  Grundpreis mit künftigem Preis (beide ohne die Änderung rot gesehen),
  Gas je Abschnitt, Heizöl ohne Einfluss auf den Betrag. PulseCore: 360 grün.

---

## 0.146.0 — 2026-11-11

**Klick-Dummy für 1.7: neuer Preis ab einem Tag, Gas und Heizöl in kWh**

Der erste Schritt für 1.7 (Einreichen 2. Dezember), so wie im Konzept
`docs/konzepte/1.7-preis-ab-tag-und-kwh.md`. Noch nicht in der App.

### Neu
- Im Zähler unter den Preisen der Knopf **„Neuer Preis ab …“**. Das Blatt
  fragt den Tag (Vorschlag heute, auch in der Zukunft) und die Preise,
  vorbelegt mit den bisherigen; bei Doppeltarif beide Arbeitspreise, bei
  Einspeisung die Vergütung, bei Gas Zustandszahl und Brennwert, bei Heizöl
  der Heizwert. Ein Satz unter dem Tag sagt, was passiert („Kosten ab dem
  1. März werden mit dem neuen Preis neu berechnet.“). Ein Tag vor dem Beginn
  des jüngsten Preises wird abgewiesen.
- **Preisverlauf** im Zähler, neuester oben. Nur der jüngste lässt sich
  löschen, dann gilt der vorige wieder offen. Die Überschrift über den Feldern
  sagt, welchen Preis sie ändern („Preise ab 1. Januar 2027“).
- Kosten in Verlauf, Übersicht und Bericht werden je Preisabschnitt
  gerechnet, Grundpreis tagesgenau. Der Bericht hat je Preis eine Zeile.
- Die Hochrechnung aufs Jahr teilt sich an einem Preiswechsel: Gemessenes
  bleibt, wo es gemessen ist, der Rest verteilt sich nach der Jahresform.
- Die Kostenerklärung zeigt je Preis eine Zeile und nennt den Wechsel
  („Ab 1. März 0,150 € statt 0,112 € je kWh.“).
- **Gas in kWh:** Auf der Karte unter den m³, in der Kopfzeile des Verlaufs
  und als Spalte im Jahresvergleich. Je Abschnitt mit dem Brennwert, der dort
  galt. Nur mit „Kosten und Preise“.
- **Heizöl in kWh:** Heizwert im Zähler, vorbelegt mit 10 kWh je Liter, die
  Zahl auf zehn gerundet und mit ≈. Abgerechnet wird weiter in Litern.

### Behoben
- Die Hochrechnung rechnete nur das erste Zählwerk zum Preis des Zählers.
  Beim Doppeltarif fehlte damit der Niedertarif, und der Hochtarif kostete den
  Zählerpreis statt seines eigenen. Die App rechnete schon je Zählwerk.
- Wer einen neuen Zähler auf „Gas“ stellte, bekam keine Felder für
  Zustandszahl und Brennwert: Die Felder wurden nur beim Öffnen gebaut.
- Die Einspeisevergütung stand in der Erklärung mit zwei Stellen (0,08 €
  statt 0,082 €).

### Tests
- `check-prototype.mjs`: 28 neue Prüfungen im Abschnitt „1.7“, darunter
  Kosten vor dem Wechsel unverändert, Kosten über die Grenze gegen eine
  Rechnung von Hand, Doppeltarif, Abweisen, Löschen, kWh mit und ohne Kauf,
  Heizöl ohne Einfluss auf den Betrag.

---

## 0.145.4 — 2026-11-11

**1.7 bringt den Tarif ab einem Tag und Gas in kWh**

Am 11. November vom Gründer entschieden: Was für 1.8 geplant war, kommt
schon am 2. Dezember als 1.7. Kamera Stufe 2 rückt hinter 1.9.

### Neu
- `docs/konzepte/1.7-preis-ab-tag-und-kwh.md`: Konzept für 1.7. Neuer Preis
  ab einem Tag mit Preisverlauf, Gas mit kWh neben m³, Heizöl in kWh mit
  geschätztem Heizwert. Ohne neues Feld im Speicher.

### Geändert
- `docs/05-roadmap.md`: 1.7 neuer Preis ab einem Tag, Gas in kWh; 1.8 Puffer;
  Kamera Stufe 2 nach 1.9, erster Schritt liegt in PR #14.
- `entwicklung.html`: „Als Nächstes“ ist jetzt der Tarif ab einem Tag mit Gas
  in kWh, „Danach“ der Heizungswechsel mit vorher und nachher. Die Kamera für
  zwei Zahlen steht unter den Ideen.

---

## 0.145.3 — 2026-11-11

**CI: Entwurfsprüfung wieder auf Ubuntu 24.04**

### Behoben
- `ci.yml`: Der Auftrag `prototype` lief auf `ubuntu-latest`, inzwischen
  Ubuntu 26.04. Dort fand der Läufer die Paketquellen nicht, und die
  Einrichtung von WebKit hing zweimal bis zum Abbruch. Jetzt fest auf
  `ubuntu-24.04`; die Prüfungen selbst sind unverändert.

---

## 0.145.2 — 2026-11-11

**Wechsel-Paket und Vermittlung entschieden**

### Geändert
- `docs/04-monetarisierung.md`: zweiter Kauf „Wechsel-Paket“ für 14,99 €
  (Februar bis April 2027), die Mappe für den Fachbetrieb wandert aus 1.9
  dorthin. Vermittlung mit Provision nur auf der Website, ab 5.000 Besuchen
  im Monat.
- `docs/05-roadmap.md`: Wechsel-Paket eingeplant, 2.0 im Sommer 2027.

---

## 0.145.1 — 2026-11-11

**Kauf „Wärmepumpe“ und 1.9 entschieden**

Der Gründer hat am 11. November beide offenen Fragen aus dem Konzept
beantwortet: Der Kauf „Wärmepumpe“ kostet 4,99 €, und der Vorher-Nachher-
Vergleich kommt schon mit 1.9 am 13. Januar statt eines Puffers.

### Geändert
- `docs/04-monetarisierung.md`: der neue Kauf mit Preis und Umfang.
- `docs/05-roadmap.md`: 1.9 mit dem Heizungswechsel.

---

## 0.145.0 — 2026-11-11

**Website: der Wechsel zur Wärmepumpe**

Erstes Paket aus dem Schwerpunkt Wärmepumpe. Wer von Öl oder Gas umsteigt,
findet auf der Website jetzt die Schritte und einen Rechner, der aus dem alten
Verbrauch die Größe der Wärmepumpe grob schätzt.

### Neu
- `waermebedarf-berechnen.html`: Gas in m³, Gas in kWh oder Heizöl in Litern,
  Kessel und Zustand des Hauses. Ergebnis: Wärme im Jahr, Heizlast grob mit
  Spanne, Strom bei einer Jahresarbeitszahl von 3,4 (Feldtest Fraunhofer ISE).
  Rechenweg und Volllaststunden aus dem Leitfaden des BürgerNetzwerkSolar
  Worms (März 2026, nach VDI 4645 und VDI 4650), Quelle auf der Seite.
  Ergebnisse auf hundert gerundet und mit ≈, weil es eine Schätzung ist.
- `heizung-auf-waermepumpe-umstellen.html`: vier Schritte vom Festhalten des
  alten Verbrauchs bis zur Bilanz nach dem ersten Jahr.
- Beide Seiten im Ratgeber, auf der Startseite und in der Sitemap.
- `stil.css`: Umschalter mit drei Feldern.

### Geprüft
- `check-website.mjs`: Werte für Gas in m³, Heizöl und Gas in kWh, leeres
  Feld, Tabelle der Volllaststunden gleich dem Rechner; beide Seiten in allen
  Seitenprüfungen, der Rechner in den Prüfungen für Rechner. Alles grün.

---

## 0.144.0 — 2026-11-10

**Kamera: keine Zahl des anderen Zählwerks (erster Schritt zu 1.7)**

Die moderne Messeinrichtung zeigt Bezug (1.8.0) und Einspeisung (2.8.0) abwechselnd auf einem
Display, jede Zahl einige Sekunden lang. Die Einigung „vier von sechs“ steht nach einer Sekunde:
Wer im Schritt „Bezug“ die Kamera hielt, während gerade die Einspeisung dastand, bekam sie als Bezug
vorgeschlagen. Bei einer Solaranlage liegen beide Zahlen oft nah genug beieinander, dass der Bereich
das nicht abfing.

### Geändert
- Hat der Zähler weitere Zählwerke, schlägt die Kamera eine Zahl nur vor, wenn sie **nicht** in den
  Bereich eines anderen passt. Ein anderes Zählwerk ohne letzten Stand schließt nichts aus. Sonst sagt
  der Sucher: „Diese Zahl kann auch „Einspeisung“ sein. Warte, bis die andere Zahl kommt, oder tipp
  sie selbst ein.“ Zeigt das Display gleich darauf die gefragte Zahl, wird sie vorgeschlagen.
- Klick-Dummy rechnet dieselbe Regel.

### Hinzugefügt
- `RegisterChoice` in PulseCore, mit Tests und gemeinsamen Fällen in `docs/kamera/vektoren.json`
  (Abschnitt `zuordnung`), die `check-kamera-js.mjs` gegen den Klick-Dummy laufen lässt.
- `docs/kamera/stufe-2.md`: das Konzept für 1.7. Als Nächstes die Kennzahl neben dem Wert lesen
  und die Zahl dem richtigen Zählwerk zuordnen; vorher wird gemessen, ob das Netz sie liest.

### Prüfungen
- Oberflächentests auf dem iPad-Läufer ruhiger: Der Kameratest tippt „Löschen“ erst, wenn der
  Knopf stillsteht; der Import bekommt 60 s; „Zurück“ beim Zähler mit zwei Zahlen wird ein
  zweites Mal getippt, wenn der erste Tipp nachweislich nichts bewirkt hat.

---

## 0.143.0 — 2026-11-10

**Ratgeberseite „Nachzahlung prüfen“, vor der Abrechnungszeit**

### Hinzugefügt
- `docs/website/nachzahlung-pruefen.html`: Rechner für die Jahresabrechnung bei Strom und Gas. Aus
  Anfangs- und Endstand, Abrechnungszeitraum (beide Enden mitgezählt), Arbeits- und Grundpreis und der
  Summe der Abschläge kommen Nachzahlung oder Guthaben, die Kosten im Zeitraum und der passende Abschlag.
  Wer den Betrag aus dem Brief einträgt, sieht, ob er stimmt (unter einem Euro: „stimmt“). Bei Gas mit
  Zustandszahl und Brennwert. Dazu, was auf der Rechnung zu prüfen ist und warum eine Nachzahlung auch
  stimmen kann.
- Verlinkt aus Ratgeber und Startseite, in Sitemap und Server-Liste.
- `check-website.mjs`: Seite in allen Prüflisten, dazu 14 Rechenprüfungen (Beispiel Strom und Gas,
  Abgleich mit der Rechnung, Guthaben, ≈ bei kürzerem Zeitraum, kaputte Eingaben).

Nur Website, kein neuer Bau.

---

## 0.142.1 — 2026-11-11

**iCloud-Abgleich läuft, Wünsche eines Käufers im Plan**

Das CloudKit-Schema steht seit dem 10. November in der Produktion, alle acht
Typen nachgelesen; der Gründer hat den Abgleich am 11. November auf zwei
Geräten bestätigt. Die beiden Wünsche aus derselben Mail kommen in 1.8.

### Geändert
- `docs/05-roadmap.md`: Abgleich als behoben, 1.8 mit Tarifwechsel ab einem
  Tag und Gas in kWh.
- `entwicklung.html`: „Als Nächstes" zeigte noch die Kamera, die seit 1.6 im
  Laden ist. Jetzt Tag- und Nachtstrom mit einem Foto, danach Tarif ab einem
  Tag und Gas in kWh.
## 0.142.0 — 2026-11-10

**CloudKit-Schema ohne Mac: aus dem Modell abgeleitet, per CI hochgeladen**

In der CloudKit-Konsole steht unter Development nur der Typ `Users`, kein
einziger von Zählora. Der Abgleich hat also nie etwas hochgeladen, auch nicht
aus einem Entwicklungsbau. Der Weg aus 0.141.0 braucht einen Mac mit
angemeldetem Simulator; dieser hier nicht.

### Hinzugefügt
- `PulseStore.cloudKitSchemaText()`: das Schema in Apples Schemasprache,
  abgeleitet aus demselben `NSManagedObjectModel`, das SwiftData für den
  Abgleich baut.
- `cloudkit/schema.ckdb` und `CloudKitSchemaTests`: Datei und Modell müssen
  gleich sein, sonst rot, mit dem richtigen Inhalt in der Meldung.
- `.github/workflows/cloudkit-schema.yml`: Modus `stand` liest beide Umgebungen,
  `hochladen` prüft bei Apple und lädt nach Development. Das Übertragen in die
  Produktion bleibt ein Knopf in der Konsole.

### Geändert
- `PulseStore.modelTypes`: die Datensatzarten an einer Stelle für Speicher,
  Schema und Anlegen.

Im Auslieferungsbau ändert sich nichts.

---

## 0.141.0 — 2026-11-10

**iCloud-Abgleich: Das Schema kommt in die Produktion**

Ein Käufer meldete am 14. Oktober, dass er seine Zähler nur auf einem Gerät
sieht (die Mail lag bis heute im Spam). Wahrscheinlicher Grund: Laden und
TestFlight sprechen mit der Produktionsumgebung von CloudKit, und dort stand nie
ein Schema. CloudKit lehnt dann jedes Hochladen ab, SwiftData sichert lokal
weiter und meldet nichts. Noch nicht gemessen, aber im Repository gibt es
keinen Schritt, der das Schema je übertragen hätte.

### Hinzugefügt
- `PulseStore.cloudKitSchemaAnlegen()` (nur Debug): legt das Schema mit
  `initializeCloudKitSchema()` in der Entwicklungsumgebung an, in einer eigenen
  Datei, ohne den Bestand anzufassen. Startschalter `-pulse-cloudkit-schema`.
- `scripts/cloudkit-schema.sh`: baut für einen Simulator, startet mit dem
  Schalter und sagt, was danach in der CloudKit-Konsole zu tun ist.
- `docs/12-auslieferung.md` 3.8, Baukasten „CloudKit hat zwei Umgebungen“.
- Roadmap „Aus Rückmeldungen von Käufern“: Abgleich, Tarifwechsel mit Datum,
  Gas auch in kWh.

Im Auslieferungsbau ändert sich nichts.

---

## 0.140.2 — 2026-11-08

**Website nennt die Kamera als Kauf (1.6 im Laden seit 3. November, 20:32 UTC)**

### Geändert
- Preise auf der Startseite: Karte „Mit Kamera ablesen“ (1,99 €); das Bündel heißt dort wie in der App
  und im Laden „Alles freischalten“, „alle sechs“, einzeln 10,94 €.
- Hilfe, „Was kostet was?“: Kamera bei den Freischaltungen für je 1,99 €, „Alle sechs zusammen“.
- `check-versprechen.py`: `NOCH_NICHT_IM_LADEN` ist leer, die Prüfung verlangt jetzt sechs und 10,94 €.

Nur Website und Prüfskript, kein neuer Bau.

---

## 0.140.1 — 2026-11-02

**Kamera vor 1.6 geprüft: schlechte Bilder und Rahmen neben der Anzeige**

Der Gründer: „mache du nochmal ausgiebige test als test und quantität experte und bringe es dann live“.

### Hinzugefügt
- `scripts/kamera-netz/stoertest.py`: dieselbe Messung wie `evaluate.py`, aber jedes Sucherbild verdorben
  (unscharf, verwackelt, dunkel, flau, schräg, verrauscht, stark komprimiert, Spiegelung). Falsche Vorschläge
  bleiben bei allen acht unter 0,3 Prozent der Versuche; schlechte Bilder enden in „nichts“.
- `scripts/kamera-netz/danebentest.py`: Rahmen auf Seriennummer, Strichcode und Aufkleber statt auf der
  Anzeige. 0 Vorschläge in 2700 Versuchen.
- Ergebnisse in `docs/kamera/README.md` („Geprüft vor 1.6“) und `netz-messung.txt`.

### Für das Einreichen von 1.6 vorbereitet
- **`asc-einreichen.py`**: Käufe auf `READY_TO_SUBMIT` gehen beim Einreichen mit zur Prüfung
  (`inAppPurchaseSubmissions`), nachgesehen wird ohne Schalter. Ohne das wäre die Kamera mit 1.6 in der App
  gewesen und ihr Kauf ein Entwurf geblieben.
- `docs/fassungen/1.6.json`, Neuigkeiten „Für 1.6“ in `docs/09-appstore.md`, Bündeltext „Alle sechs
  Freischaltungen zusammen.“ in `asc-kaeufe.py`.
- **Store-Beschreibung**: Kamera im Abschnitt „Zehn Sekunden am Zähler“ und in der Preisliste („Alle sechs
  zusammen 4,99 €“, vorher „Alle fünf“). `asc-kaeufe.py` zieht einen abweichenden Kauftext nach, statt ihn nur
  beim ersten Mal anzulegen.
- **Datenschutzerklärung** (Website und `docs/datenschutz.md`): Absatz zur Kamera. Das Bild bleibt auf dem
  Gerät, gespeichert wird nur die übernommene Zahl. Die Preiskarte und die Hilfe auf der Website folgen, wenn
  1.6 im Laden steht (Regel 4a).

---

## 0.140.0 — 2026-11-01

**Die Kamera schlägt erst vor, wenn sie dieselbe Zahl viermal gelesen hat**

Der Gründer: „finalisiere das kamera feature dass wir es ausrollen können mit best möglicher qualität“.
Gemessen an einer neuen, blinden Fotosammlung lag die Kamera bei 3 von 6 Bildern zu oft daneben. Jetzt braucht
sie 4 von 6.

### Geändert
- **`ReadingConsensus`**: vier gleiche von sechs Bildern statt drei (`standardRequired`), in der App und im
  Klick-Dummy. Über alle drei Fotosammlungen fallen falsche Vorschläge von 28 auf 8, auf der blinden von 12 auf 0;
  richtige werden ein Sechstel weniger. Weil der Sucher weiterläuft, heißt das: etwas länger halten.
- Oberflächentest der Kamera wartet 120 statt 90 Sekunden auf den Vorschlag (im Debug-Bau braucht das Netz
  Sekunden je Bild, und jetzt eins mehr).
- Vorführung ohne Kamera (`-pulse-kamera-test`, nur Debug): Das gezeichnete Bild wird einmal ausgewertet und
  der Befund Bild für Bild an die Einigung gegeben, statt das Netz jedes Mal neu rechnen zu lassen. Mit vier
  gleichen fand der Oberflächentest auf dem iPad den Hinweis nach dem Übernehmen nicht mehr rechtzeitig.
- Oberflächentest des laufenden Monats kennt den Fall „noch nicht abgelesen“ (erste Tage eines Monats); er
  fiel am 2. November, unabhängig von der Kamera.

### Hinzugefügt
- **Dritte Fotosammlung, blind** (`docs/kamera/fotos-blind/`, acht Fotos von Wikimedia Commons, sechs mit Stand,
  zwei Fallen). Abgelesen, bevor daran gemessen wurde; kein Fehlerbild hat Generator oder Netz verändert.
  `evaluate.py` misst sie mit (`NUR=blind` allein), `check-kamerafotos.py` prüft ihre Lizenzen.
- Test `testDefaultNeedsFourOfSix`, einmal rot gesehen (mit drei).

### Verworfen, nach Messung
- **Ein neu trainiertes Netz** (Generator mit Einsen in der linken Spalte, Buchstaben dicht vor der Zahl, kleinen
  Punkten): auf der blinden Sammlung 23 statt 9 falsche Vorschläge. Die Netze von 0.138.0 bleiben.
- Vier von **acht** Bildern (20 statt 8 falsche) und eine Regel zur Stellenzahl (keine Wirkung).

Zahlen und Rohdaten: `docs/kamera/README.md`, Abschnitt „Gemessen: blind, und eine strengere Einigung“,
und `docs/kamera/netz-messung.txt`.

---

## 0.139.1 — 2026-10-24

**CI: der Simulator wird vor dem ersten Test gestartet, und die Läufe dürfen 90 Minuten dauern**

Der Lauf zu 0.139.0 war zweimal rot, ohne dass am Code etwas fehlte. Beide Male fiel der erste
Oberflächentest (`testAddingAMeterFromTheMetersTab`) mit „Timed out while launching application via
Xcode" durch. Er braucht auch in grünen Läufen 72 Sekunden (im Lauf zu 0.138.0 genau so, die anderen
Tests zwei bis zwölf), und er fiel nach 70 durch. **Vermutung:** Der Start des Geräts steckt in seiner
Zeit; der nächste Lauf zeigt, ob das stimmt. Im Neustart kam ein langsamer Läufer
dazu, und das Zeitlimit von 60 Minuten hat den Auftrag mitten in den Bildern abgebrochen und das
Protokoll des roten Schritts gleich mit.

### Geändert
- `scripts/test.sh`: `simctl boot` und `bootstatus -b` vor `xcodebuild test`, damit der Start des Geräts
  nicht mehr in die Zeit des ersten Tests fällt. Ob das die Ursache war, ist offen; ein Lauf entscheidet.
- `ci.yml`: Zeitlimit für `iphone` und `ipad` von 60 auf 90 Minuten (normal 45 und 55, langsam 65).

**Gemessen im nächsten Lauf (614):** `testAddingAMeterFromTheMetersTab` 36 statt 72 Sekunden, alle 53 iPhone-Tests grün.
Der iPad-Job brach beim ersten Versuch am neuen Limit ab (Läufer mit der zweieinhalbfachen Zeit für die Bilder), der
zweite lief durch.

_Keine Änderung an App, Rechenkern oder Klick-Dummy._

---

## 0.139.0 — 2026-10-24

**Die Kamera ist ein Kauf, und sie steckt im Bündel**

Der Gründer: „baue alles sauber auch dass kamera in dem 5€ paket ist." Der Kauf zu 1,99 € steht seit
0.138.1 in App Store Connect; jetzt kennt ihn die App.

### Hinzugefügt
- **`ProductID.camera`** („Mit Kamera ablesen", 1,99 €) als sechster Einzelkauf, zuletzt in der Reihenfolge der
  Kaufseite. **Im Bündel enthalten:** Wer „Alles freischalten" hat, hat die Kamera, ohne dass ein eigener Eintrag
  im Bestand liegt. Das Bündel bleibt bei 4,99 €; einzeln wären es jetzt 10,94 €, also 5,95 € gespart.
- **Der Knopf im Ziffernblock** führt ohne Kauf aufs Kaufblatt der Kamera statt in den Sucher, mit einem
  Schloss davor. Gesperrt ist nur der Weg über die Kamera: Tippen, Ablesen und alles schon Gelesene bleiben frei.
  Nach „Fertig" oder einem Kauf steht der Ziffernblock wieder da, mit der Ziffer, die jemand schon eingetippt hat.
- **`AccessPolicy.canUseCamera`**, ein Satz Tests dazu (Kauf, Bündel, kein anderer Kauf schaltet sie mit frei,
  Speicherform, Kennung, Preis, Summe).
- Prüfung im Klick-Dummy und ein Oberflächentest: ungekauft Kaufblatt, gekauft Sucher.

### Geändert
- **„Alle vier Freischaltungen zusammen" stand falsch auf der Kaufseite** (es waren schon fünf). Die Zahl wird jetzt aus
  der Liste gezählt (`ProductID.individuallyCountWord`): „Alle sechs zusammen — 5,95 € günstiger als einzeln."
- `check-versprechen.py` kennt `NOCH_NICHT_IM_LADEN`: Die Website nennt weiter fünf Freischaltungen und 8,95 €,
  bis 1.6 im Laden ist (Regel 4a: öffentlich steht nur, was im Laden ist). **Beim Einreichen von 1.6 kommt die Kamera
  aus dieser Liste**, und die Prüfung verlangt dann „alle sechs" und 10,94 € auf der Website.

### Noch zu tun, wenn 1.6 eingereicht wird
- Website: `hilfe.html` und `index.html` auf sechs Freischaltungen und 10,94 € ziehen, Kamera aus `NOCH_NICHT_IM_LADEN`.
- App Store Connect: Beschreibung des Bündels „Alle fünf Freischaltungen zusammen." auf „sechs" ändern
  (`scripts/asc-kaeufe.py`, Eintrag `everything`), den Kauf „Kamera" mit der App-Fassung zur Prüfung einreichen.
- `docs/fassungen/1.6.json`, Store-Texte und Datenschutzerklärung (Kamera, Bilder bleiben auf dem Gerät).

_Tests in PulseCore: 336 grün ohne `DigitNetTests` (die laufen in der CI im Release-Bau), davon 26 in `AccessPolicyTests`, 3 neu. Klick-Dummy: alle Prüfungen in Hell und Dunkel, mit 7 neuen. Oberflächentests (neu: Kauf der Kamera) laufen in der CI._

---

## 0.138.1 — 2026-10-24

**Kamera: der Kauf wird in App Store Connect angelegt, zu 1,99 €**

Der Gründer: „kamera soll auch 2€ kosten. lege das schonmal an." Geplant waren am 3. Oktober
0,99 €. Apple verkauft in Deutschland zu 1,99 € und 2,99 €, nicht zu 2,00 €; es sind 1,99 €,
wie bei den vier großen Käufen.

### Hinzugefügt
- **Kauf „Kamera"** in `scripts/asc-kaeufe.py`: Kennung `de.karjoth.pulsemeter.camera`, Anzeigename
  „Mit Kamera ablesen", einmalig, nicht teilbar in der Familie. Er entsteht als Entwurf
  („Bereit zum Senden"), in TestFlight kostenlos zu sehen und im Laden erst mit der Einreichung von 1.6.

### Geändert
- Preis der Kamera in `04-monetarisierung.md`, `05-roadmap.md` und `06-uebergabe.md` von 0,99 € auf 1,99 €;
  einzeln wären es 10,94 € gegen 4,99 € im Bündel.

### Noch nicht
- Die App kennt den Kauf nicht: Kein `ProductID.camera`, keine Sperre im Ziffernblock, kein Eintrag im
  Bündel. Die Kamera bleibt in TestFlight frei, bis das gebaut ist.

_Keine Änderung an App und Rechenkern; Tests unverändert._

---

## 0.138.0 — 2026-10-22

**Kamera: Sucher mit Rahmen und ein eigenes Netz, das LCD-Ziffern liest**

Der Gründer wollte die Kamera fertig und die Erkennung bei Siebensegment-Anzeigen gelöst
(Apples Texterkennung hatte 1 von 9 getroffen). Eine Erkennung, die alles liest, gibt es
nicht; zugesagt ist, dass die App **nichts Falsches vorschlägt**. Gemessen, nicht versprochen.

### Hinzugefügt
- **„Mit Kamera ablesen“ im Ziffernblock.** Ein Sucher mit Rahmen: Du hältst die Zahl hinein,
  sobald dieselbe Zahl in drei von sechs Bildern gelesen wurde, steht sie da. **Übernehmen** trägt sie
  in den Ziffernblock ein, gesichert wird erst mit „Sichern“. Darunter steht „Von der Kamera
  gelesen“, solange niemand eine Ziffer ändert; die Ablesung trägt dann die Herkunft „Kamera“.
- **Hinweise zum Bild:** „Zu dunkel“ (mit Taschenlampe im Sucher), „Kaum Kontrast“, „Unscharf“, nach zwölf
  Sekunden „Klappt nicht? Tipp den Stand einfach ein.“ Unter dem Rahmen steht live, was das Netz sieht.
- **Das Ziffernnetz** (`DigitNet`, PulseCore): 250 000 Gewichte, ausgeschrieben in Swift, etwa 90 Millionen
  Multiplikationen je Bild. Trainiert auf **nachgebauten** Anzeigen (echte Siebensegment-Schriften DSEG, Nebenzeichen,
  Spiegelungen; `scripts/kamera-netz/`), an Fotos nur gemessen. **Zwei Netze müssen sich einig sein**
  (`DigitEnsemble`). Python, Swift und der Klick-Dummy rechnen dasselbe, gegen 27 Referenzbilder.
- **Zweite Fotosammlung** `fotos-lcd.json`: neun Fotos, die nie zum Training dienten, damit die Messung unabhängig bleibt.
- **Der Klick-Dummy rechnet das Netz im Browser** an elf Beispielzählern (Ausschnitt um den Rahmen aus
  dem Foto). Rollen liest dort weiter die nachgestellte Texterkennung.
- **Bereich aus der Prüfung:** `ConsumptionEngine.plausibleReadingRange` ist dieselbe Grenze, ab der der
  Ziffernblock „Stimmt die Zahl?“ fragt. Die Kamera schlägt nur vor, was darin liegt.
- **Berechtigung `NSCameraUsageDescription`**, die erste und einzige. `scripts/check-sicherheit.sh` lässt genau
  diese zu, verlangt, dass sie benutzt wird, und bricht ab, sobald die Kamera ein Bild speichern könnte.
- **Prüfungen:** `kamera-gewichte.py --pruefen` (Gewichte in Quelle, App und Klick-Dummy gleich),
  `kamera-beispiele.py --pruefen`, UI-Test `testCameraProposalLandsInTheKeypadAndIsNotSavedByItself`
  (ein gezeichnetes Bild geht im Simulator durch dieselbe Auswertung wie ein Kamerabild).

### Gemessen (je Foto 100 Versuche, sechs Bilder, drei gleiche nötig, Leser wie in der App)
- **Erste Sammlung** (die sieben LCD-Fotos, nach vielen Runden Fehlerbilder angesehen, also kein unabhängiger Test mehr):
  zweite Ablesung **401 richtig, 0 falsch**, 299 nichts (von 700); erste Ablesung 205 richtig, 0 falsch (von 900).
- **Zweite Sammlung** (`docs/kamera/fotos-lcd.json`, neun neue Fotos, nie trainiert): zweite Ablesung **215 richtig,
  5 falsch**, 380 nichts (von 600); erste Ablesung 90 richtig, **11 falsch**, 799 nichts (von 900).
  **Alle Fehler stammen von einem Foto**, dem Elster-Zähler: Beide Netze lesen `7` statt `1` (matte Anzeige,
  Spiegelung, Ziffer am Rand). Ein gemeinsamer Fehler, den auch die Einigung nicht fängt.
- **Meterus und Kamstrup: 0 von 100** (nichts gelesen, nichts Falsches). Datum, leere Displays und Displaytest:
  in 500 Versuchen nie ein Vorschlag.
- **Die Zusage „nie etwas Falsches“ hat sich nicht gehalten.** In der ersten Fassung dieses Eintrags stand
  „in 1.600 Versuchen kein falscher Vorschlag“. Das galt nur für die Fotos, an denen ich gebaut hatte. Auf neuen
  Fotos las ein einzelnes Netz in 17 von 360 und 33 von 240 Versuchen falsch. Zwei Netze, die sich einig sein müssen,
  senken das auf den Wert oben. Es bleibt eine Quote, keine Zusage; der Nutzer sieht die Zahl vor dem Übernehmen.
- Rohdaten: `docs/kamera/netz-messung.txt`; Einzelheiten und Grenzen: `docs/kamera/README.md`.

### Behoben (auf dem Weg, mit Test)
- **Ein verlorener Punkt machte aus 4,67 ein 467** (Faktor 100, Meterus, 1 von 360). Hat das Zählwerk
  Nachkommastellen und ist die gerahmte Zahl ohne Komma breiter als der Vorkommateil, schlägt die App nichts
  vor. Fälle `gerahmt-verlorener-punkt-…` in `vektoren.json`.
- **Ein Displaytest (`88888888`, alle Segmente) wurde als 888.888 vorgeschlagen.** Lauter Achten (vier oder mehr)
  gelten nicht als Stand.
- **Das Datum `27:08:22` wurde ohne Doppelpunkte als 270.822 kWh gelesen.** Der „eingerahmt“-Modus des Lesers
  senkt deshalb nur die nötige Sicherheit im Bereich; die erste Ablesung bleibt streng.

### Geändert
- **PulseCore-Tests in zwei Läufen** (`scripts/test-core.sh`): Die Netz-Tests laufen im Release-Bau (10 statt 170 Sekunden lokal), alles andere
  wie bisher. Im Debug-Bau brauchte der Mac-Läufer 38 statt 4 Minuten und riss das Zeitlimit des iPhone-Auftrags.
- Die Kamera ist ein Sucher, kein Foto aus der Mediathek: Ein ganzes Foto liest zuerst das Typenschild.
  Der Rahmen legt fest, was gelesen wird (`docs/kamera/README.md`).
- `docs/11-sicherheit.md`, `docs/05-roadmap.md`, `docs/06-uebergabe.md` und der Baukasten nachgezogen.

### Ungeprüft
- **Der App-Code wurde unter Linux nie übersetzt** (kein Xcode): `KameraSitzung`, `KameraView`, die Einbindung
  im Ziffernblock und der UI-Test laufen zum ersten Mal auf dem macOS-Läufer.
- **Ein echtes iPhone-Bild.** Schärfe, Licht, Handzittern im Rahmen zeigt erst TestFlight.
- **Apples Texterkennung im Sucher** (Rollen) ist nachgemessen (21.10.), nicht am Gerät.
- **Der Kauf** (0,99 €) ist nicht eingebaut: Die Kaufkennung gibt es in App Store Connect noch nicht.

_343 Tests in PulseCore, alle grün (24 neu: Netze, Ensemble, Sucher, Einigung, Bereich, Leser); Klick-Dummy-Prüfung grün. Im CI-Lauf zu `4ac5371` waren die iPhone-Prüfungen grün, auf dem iPad fielen der neue Kamera-Test (jetzt behoben, die Vorführung rechnete nach dem Treffer weiter) und ein Widget-Test (Simulator-Wackler `kAXErrorServerNotFound`)._

---

## 0.137.1 — 2026-10-21

**Kamera: Übersetzungsfehler im Rahmen-Modus behoben**

### Behoben
- **`kamera-messen --ausschnitt` übersetzte nicht.** Im Vision-Teil stand `var bild = bild`
  im selben Gültigkeitsbereich wie das `guard let bild`: „invalid redeclaration". Der
  Teil steht hinter `#if canImport(Vision)` und lässt sich unter Linux nicht
  übersetzen; `kamera.yml` hat es nach 41 Sekunden gemeldet, ohne dass eine Stunde
  CI nötig war. Die Messung des Rahmen-Modus steht damit weiter aus.

_319 Tests in PulseCore, alle grün; unverändert._

---

## 0.137.0 — 2026-10-21

**Kamera: die erste Zahl von Vision, und ein Rahmen-Modus, der Stufe 2 prüft**

Der Vision-Aufruf aus 0.136.1 übersetzt und läuft. Auf dem ganzen Foto (macOS 15.7,
GitHub-Läufer): **erste Ablesung 1 richtig, 14 nichts, 0 falsch; zweite Ablesung
1 richtig, 1 teilweise, 13 nichts, 0 falsch.** Was Vision dabei gelesen hat, steht in
`docs/kamera/vision-gelesen.json`.

### Hinzugefügt
- **`kamera-messen --ausschnitt`:** liest nur den Rahmen um das Display, wie ihn ein
  Nutzer im Sucher setzte (Stufe 2). Die Rahmen stehen in `fotos.json` (`ausschnitt`),
  für neun Fotos, von Hand gesetzt. `kamera.yml` misst beide Modi.
- **Urteil „teilweise"** im Werkzeug: Die Vorkommastellen stimmen, es fehlen nur die
  roten Stellen, und der Vorschlag sagt das. Der Siemens-Rollenzähler
  (`65521` statt 65.521,9) wurde vorher als „falsch" gezählt. Das war er nicht: Die
  Oberfläche fragt dann nach der roten Stelle.
- **`MeterTextReaderVisionTests`:** Der Leser an dem, was Vision wirklich gelesen
  hat, nicht an nachgebildeten Texten. Gehalten wird eine Regel, kein falscher
  Vorschlag, auch ohne Mac, bei jeder Änderung am Leser.

### Geändert
- **Der Vision-Schritt ist aus `ci.yml` raus.** Er stand dort mit
  `continue-on-error` und meldete „success", obwohl er nicht übersetzte; `kamera.yml`
  deckt ihn ab, mit eigenen Pfaden und fünf Minuten statt einer Stunde.

### Gemessen
- **Vision liest Rollen mit Sicherheit 1,0, Siebensegment mit 0,3.** `9023 kWh`,
  `14426` und `00047,3 6 65` sind richtig gelesen, `1935**` statt `1936` ist falsch,
  **alle vier mit 0,3.** Die Sicherheit trennt Richtiges nicht von Falschem; die
  Schwelle hält die falsche Ziffer heraus, die richtigen mit.
- **Stufe 1 (ein Foto aus der Hand) trägt damit Rollenzähler, nicht LCD.**
- **Der Rahmen um das Display ändert daran nichts** (gemessen mit `--ausschnitt`, nach
  der Korrektur in 0.137.1): dieselben Zahlen, 1 richtig, 1 teilweise, 13 nichts, 0
  falsch. Vision liest Siebensegment im Rahmen mal richtig (`1936`, 0,5), mal gar nicht
  (Aidon: `E208`), mal mit einer falschen Ziffer (`19426` statt `14426`). **Für die
  LCD-Zähler braucht es eine eigene Ziffernerkennung** (`docs/kamera/README.md`).

### Ungeprüft
- **Vision auf einem iPhone.** Gemessen ist auf einem macOS-15-Läufer; die Engine
  ist dieselbe Familie, die Ergebnisse müssen nicht gleich sein. Die Nachprüfung am
  Gerät ist Sache der TestFlight-Fassung.

_319 Tests in PulseCore, alle grün (3 neu, an echten Vision-Texten)._

---

## 0.136.1 — 2026-10-21

**Kamera: Der Vision-Aufruf übersetzt jetzt, und es gibt eine Schleife in fünf Minuten**

Der erste Lauf von `kamera-messen` auf dem Mac-Läufer (CI zu 0.136.0) hat den
Vision-Teil nicht übersetzt. Das war die eine Stelle, die ich unter Linux nicht
prüfen konnte, und deshalb stand der Schritt auf „meldet nur".

### Behoben
- **`RecognizedText` ist in PulseCore jetzt `RecognizedLine`.** Apples Vision-Rahmen
  hat seit macOS 15 und iOS 18 selbst einen Typ `RecognizedText`; wer Vision und
  PulseCore zugleich importierte, bekam „is ambiguous for type lookup". Es hätte
  die Kamera in der App genauso getroffen, nur später und teurer. Der Typ war
  nirgends in der App benutzt, die Umbenennung kostet fünf Dateien.
- **Der Schritt in der CI meldete „success", obwohl er nicht übersetzte.** Das ist
  die Wirkung von `continue-on-error`: Die Schrittzeile in der Auflistung ist
  grün, der Fehler steht nur im Protokoll. Ohne ins Protokoll zu sehen, hätte die
  Kamera wochenlang „grün" gewesen sein können, ohne je gelaufen zu sein.

### Hinzugefügt
- **`.github/workflows/kamera.yml`:** nur `kamera-messen` auf dem Mac-Läufer, fünf
  Minuten statt der Stunde der großen CI. Läuft bei Änderungen an den Fotos, am
  Leser und am Messwerkzeug und von Hand; die Tabelle steht in der Zusammenfassung.

### Ungeprüft
- **Ob der Vision-Aufruf jetzt übersetzt und was er liest:** Das zeigt erst der
  Lauf von `kamera.yml`. Weitere Übersetzungsfehler im Vision-Teil sind möglich,
  der Compiler hat zuerst nur den einen gemeldet.

_316 Tests in PulseCore, alle grün. Klick-Dummy und Website unberührt._

---

## 0.136.0 — 2026-10-21

**Kamera: Messwerkzeug für Vision, und ein Fehler im Leser, den es sofort fand**

Die offene Frage der Kamera ist, wie gut Apples Texterkennung die Zählerfotos
liest. Dafür gibt es jetzt `Packages/KameraMessung` (`kamera-messen`): Es schickt
jedes der 15 Fotos aus `docs/kamera/` durch Vision, lässt `MeterTextReader`
darüber laufen und zählt je Foto **richtig, nichts oder falsch**, einmal wie bei
der ersten Ablesung (ohne Bereich), einmal wie bei einer zweiten (mit Bereich).
Es läuft in der CI auf dem Mac-Läufer, die Zahlen stehen in der Zusammenfassung
des Laufs; ein Mac in der Hand ist nicht nötig.

### Hinzugefügt
- **`kamera-messen`** mit `--zeige` (dazu die gelesenen Texte je Foto), `--streng`
  (Ausstieg 1 bei jedem falschen Vorschlag) und `--texte <datei>` (gelesene Texte
  aus einer Datei statt aus Vision; so läuft alles außer dem Vision-Aufruf auch
  unter Linux). Das Ziel für Stufe 1 ist **kein** falscher Vorschlag.

### Behoben
- **Ein Kürzel auf dem Typenschild wurde zur Zahl.** `kamera-messen` meldete beim
  leeren Display (Foto 06) einen FALSCHEN Vorschlag: Die Materialnummer
  `B11538` wurde durch die Buchstabenkorrektur (B→8) zu `811538`. Dieselbe
  Lücke hatte `D12345` oder `Q10006`: Aus dem Buchstaben wurde eine führende Null,
  und die zählte als Merkmal einer echten Anzeige. Ein repariertes Wort gilt
  jetzt nur noch mit Einheit (`O02423 kWh`), nie allein wegen seiner Breite.
  Kein ausgedachter Test hatte das gefunden, die 15 echten Fotos fanden es beim
  ersten Lauf. Vier neue gemeinsame Fälle (30 statt 26), dazu ein Test in Swift.
- **Der erste Entwurf des Werkzeugs prüfte zu locker:** Bei Fotos ohne Stand gab
  es einen Bereich über alle Zahlen, und damit ließ jede Zahl vom Typenschild
  den Schritt „im Bereich" passieren. Die App hat nach einer Ablesung immer einen
  engen. Das Werkzeug nimmt jetzt einen engen (12.345 bis 13.845).

### Gemessen
- **Tesseract, Vergleichswert:** 1 richtig, 14 nichts, **0 falsch** in beiden
  Modi (vorher 1 falsch in der zweiten). Das ist ein Maß für den Leser mit echtem
  Rauschen, nicht für Vision.

### Ungeprüft
- **Der Vision-Aufruf** (`Erkennung.swift`, 15 Zeilen) ist unter Linux nicht
  übersetzbar und noch nie gelaufen. Deshalb meldet der Schritt in der CI mit
  `continue-on-error` und in `pruefen.sh` ohne Fehlschlag; beides fällt weg, sobald
  er einmal gelaufen ist.

_316 Tests in PulseCore, alle grün (23 neu für den Leser). Klick-Dummy und
Website unverändert grün; 30 gemeinsame Fälle in Swift und JavaScript identisch._

---

## 0.135.1 — 2026-10-21

**Website-Bericht: 404 getrennt von echten Aufrufen**

Der Wochenbericht vom 19. Oktober nannte 1551 Seitenaufrufe. 1272 davon waren
Aufrufe von Adressen, die es nicht gibt, also gut vier Fünftel; echte Seiten
bekamen 279. Die Spitze von 890 Aufrufen am 14. Oktober, mit Italien, den USA
und Indien vorn, passt zu Suchläufen nach Schwachstellen (`wp-login.php`,
`.env`), wie jede neue Adresse sie bekommt, und nicht zu Lesern. Gesagt hat der
Bericht das nicht, und ob jemand einen kaputten Verweis auf eine unserer Seiten
anklickte, war aus „404" nicht zu lesen.

### Geändert
- **Die Zählung unterscheidet bei einem 404 drei Fächer:** „404: Suchlauf"
  (sieht nach einem Scanner aus), „404: /name" (nur Kleinbuchstaben, Ziffern,
  Bindestrich, höchstens 40 Zeichen, also gebaut wie unsere Seiten: ein
  möglicher kaputter Verweis) und „404: sonst". **Der Name wird nur im zweiten
  Fach gespeichert.** Eine Adresse mit `@`, Punkt, Umlaut, Unterordner oder mehr
  als 40 Zeichen speichert nichts, auch keine E-Mail-Adresse im Pfad.
- **Die Datenschutzerklärung sagt das**, im selben Zug (`check-website.mjs` hält
  sie und die Zählung gegeneinander).
- **Der Bericht zählt „Seitenaufrufe" ohne 404** und führt diese in einer
  eigenen Tabelle „Adressen, die es nicht gibt". Woher, Gerät, Land und
  `?von=` beschreiben ebenfalls nur noch echte Seiten, sonst hätten
  Suchläufe die Länderliste bestimmt.

### Ungeprüft
- **Der Bericht gegen Cloudflare:** Hier fehlt der Leseschlüssel; die Abfragen
  (`NOT LIKE '404%'`) sind nur gegen nachgestellte Antworten gelaufen. Der erste
  echte Lauf ist der Montagsbericht oder ein Start von Hand.
- **Alte Zeilen** tragen noch „404" ohne Fach und stehen in der neuen Tabelle
  als eigene Zeile.

_Website-Prüfung ohne Fehler (alle Prüfungen der Zählung, vier neue für die
Fächer). `PulseCore` und App unberührt._

---

## 0.135.0 — 2026-10-20

**Kamera, Vorarbeit: der Leser, die Fotos und der Ablauf im Klick-Dummy**

Vom Gründer: Die Kamera als Nächstes angehen, mit eigenen Beispielfotos aus dem
Netz statt auf seine zu warten. Nach 1.5.1 steht 1.6 (Kamera, Stufe 1) an; was
hier entstanden ist, braucht kein Xcode und kein Foto vom Gründer.

### Hinzugefügt
- **`MeterTextReader` in PulseCore.** Nimmt, was eine Texterkennung auf einem
  Zählerfoto gelesen hat, und liefert einen Vorschlag oder keinen, mit Grund
  (nichts gefunden, mehrdeutig, außerhalb des erwarteten Bereichs, zu unsicher).
  Er schlägt nur vor, was eindeutig ist: Typenschild, Seriennummern, Baujahr,
  Impulskonstanten und Kennzahlen wie `1.8.0` werden nie zum Stand.
- **Fotosammlung `docs/kamera/`:** 15 Zählerfotos von Wikimedia Commons (Strom,
  Gas, Wasser; Display, Rollen, Zeiger), je mit Urheber, Lizenz, Quelle und von
  Hand abgelesenem Soll-Stand. Sechs davon haben absichtlich keinen: leeres
  Display, Display mit Datum, Zeigerzähler, halb gedrehte Rolle.
- **Klick-Dummy: „Vom Foto ablesen"** im Ziffernblock. Sechs Beispielfotos, die
  Regeln des Lesers laufen echt (JavaScript-Fassung), nur die Texterkennung ist
  nachgestellt. Ein Vorschlag landet im Ziffernblock mit dem Hinweis „aus dem
  Foto"; gesichert wird die Ablesung mit der Herkunft „Kamera".
- **Zwei Prüfungen:** `check-kamerafotos.py` (jedes Foto mit Urheber, Quelle,
  freier Lizenz) und `check-kamera-js.mjs` (Swift und Klick-Dummy bestehen
  dieselben 26 Fälle aus `docs/kamera/vektoren.json`), in `pruefen.sh` und CI.

### Gemessen, und was es für 1.6 heißt
- **Auf einem ganzen Zählerfoto liest Tesseract fast nur das Typenschild:**
  den richtigen Stand fand es bei 1 von 9 Fotos, auf einem Ausschnitt um das
  Display bei 0 von 7, bei Foto 32 mit `9357` sogar eine falsche Zahl statt
  `1936`. Das ist ein Maß für Tesseract, nicht für Apples Vision.
- **Ob die Kamera auf den häufigsten Zählern taugt, ist deshalb offen**, bis
  Vision auf dem Mac an denselben Fotos gemessen ist. Das Ziel für Stufe 1 steht
  in `docs/kamera/README.md`: kein falscher Vorschlag.
- **Drei Fallen beim Abtippen der Soll-Stände**, zwei davon hatte ich selbst
  falsch gelesen: ein Display, das das Datum zeigt (`27:08:22`, nicht 270.822 kWh),
  ein Dezimalpunkt, der aus 4,67 ein 467 macht, und halb gedrehte Rollen.

### Ungeprüft
- **Nichts davon läuft in der App.** Es gibt noch keine Kamera-Oberfläche, keinen
  Aufruf von Vision und keinen Berechtigungstext. `PulseData` und die App sind
  unberührt; unter Linux nicht baubar, hier auch nicht geändert.
- **Die Texte in den Tests und im Klick-Dummy sind von Hand nachgebildet**, mit
  dem Typenschild-Rauschen, das Tesseract auf denselben Fotos gezeigt hat. Was
  Vision liefert, ist nicht gemessen.

_315 Tests in PulseCore, alle grün (22 neu für den Leser, einer davon liest die
26 gemeinsamen Fälle). Klick-Dummy in Hell und Dunkel geprüft, ohne JS-Fehler und ohne
Überlauf; die Kameraprüfung deckt Vorschlag, Ablehnung, Bereich und Herkunft ab._

---

## 0.134.1 — 2026-10-20

**Weniger Token je Sitzung**

Vom Gründer: „ich habe das gefühl dass ich aktuell mehr token verbrauche."
Ausgewertet wurde das Sitzungsprotokoll (990 Antworten, 13 Tage).

### Gemessen
- **Der Kontext war im Schnitt 411 000 Token groß**, zuletzt 622 000, und jede
  Antwort liest ihn neu: 58 bis 67 % der Kosten.
- **22 komplette Neuaufbauten des Zwischenspeichers**, 22 bis 30 % der Kosten:
  19 nach einer Pause über einer Stunde, 3 nach einem Modellwechsel. Am
  19. Oktober acht, davon fünf durch Wecker im Abstand von drei Stunden.
- **Im Kontext lagen 206 000 Token Meldungen**, die niemand lesen muss:
  Verbundene und getrennte Dienste 111 000, CLAUDE.md fünf Mal neu 34 000,
  Benachrichtigungen 28 000, Skill-Verzeichnis 22 000, Erinnerung an die
  Aufgabenliste 20 000.
- **Nicht die Ursache:** der große Baukasten (nie als Ganzes geladen) und die
  Länge von CLAUDE.md (ein Zehntel der Länge der Sitzung).

### Geändert
- **`scripts/token-bericht.py`** wertet eine Sitzung aus: Kontextgröße,
  Kostenanteile, Neuaufbauten nach Ursache, was mitgelesen wird, und sagt, ob
  eine neue Sitzung billiger ist.
- **Regel 5 in `CLAUDE.md`**: eine Sitzung je Auftrag (Übergabe, neu anfangen
  ab 300 000 Token), ein Modell je Sitzung, Wecker nach der erwarteten Dauer,
  Ergebnisse klein halten, Aufgabenliste leeren.
- **`docs/12-auslieferung.md`, Abschnitt 3a**: Nachschau-Rezepte. Ein Wecker
  trägt zwei Zeilen und nennt ein Rezept, statt zehn Zeilen zu wiederholen.
- **`scripts/bild-klein.sh`** verkleinert Bilder zum Ansehen auf 1000 Pixel
  Höhe (ein Viertel der Kosten, 360 auf 52 KB).
- **`CLAUDE.md` 24,8 auf 21,9 KB**: Vorgeschichte (Umbenennung, GitHub Pages,
  Baukasten in andere Vorhaben, Gruppen der CI) wortgleich nach
  `docs/14-arbeitsweise-hintergrund.md`; die Regeln selbst sind unverändert.
- Erledigte Aufgaben gelöscht: Die Erinnerung daran kam 126 Mal.

### Nicht gemacht
- Die **Anbindungen** (Vercel, CoinMarketCap, Cloudflare, Claude Docs) lassen
  sich nur in claude.ai abschalten, nicht aus dem Repository.

---

## 0.134.0 — 2026-10-19

**Neue Bilder für den App Store, und die Startseite sagt in drei Sätzen,
wofür sich der Download lohnt**

Vom Gründer: Das erste Bild im Store „muss eins sein, das Interesse weckt",
und die Bilder sollen „einen vollen Haushalt darstellen". Dazu eine Rückmeldung
zur Startseite (P2): inhaltlich stark, aber für jemanden, der nur kurz prüfen
will, sehr ausführlich.

### Hinzugefügt
- **Schaufenster-Haushalt** (`-pulse-schaufenster` in `LaunchFixture`): Strom
  mit Solar, Gas, Kalt- und Warmwasser, Wallbox, alles abgelesen, die Abschläge
  reichen. Bis jetzt kamen die Store-Bilder aus den Prüfdaten, und dort ist Gas
  mit Absicht überfällig: Das zweite Bild im Laden meldete „Gas ist seit 105
  Tagen nicht abgelesen", das iPad-Bild eine Nachzahlung bei der Wärmepumpe.
- **Ein eingetippter Stand auf dem Ablesebild.** Das erste Store-Bild war ein
  leerer Ziffernblock („00.000,000", grauer Knopf). Mit dem Schaufenster steht
  ein Stand darin, und darunter die Rückmeldung, ob er passt.
- **Gesetzte Store-Bilder** (`scripts/store-shots.mjs`): Überschrift,
  Unterzeile und echtes Bildschirmfoto auf warmem Dunkel wie das App-Symbol,
  für iPhone (1320 × 2868) und iPad (2064 × 2752). Die Texte und die
  Reihenfolge stehen in `09-appstore.md` unter „Überschriften der
  Bildschirmfotos" und laufen durch `check-store-texte.py`. Gesetzt wird in
  `einreichung.yml` direkt vor dem Hochladen; lädt die Schrift nicht, bricht
  der Setzer ab.
- **Neue Reihenfolge:** 1. „Weißt du schon, ob du nachzahlen musst?" mit der
  Übersicht und den fünf Zählern, 2. Ablesen, 3. Vorjahresvergleich, 4. alle
  Zähler, 5. Import aus Excel, 6. Bericht. In der Suchliste sieht man drei.
- **Alte Bilder werden ersetzt, nicht ergänzt.** Eine neue Fassung übernimmt
  die Bilder der vorigen; bisher blieben fremde hinten stehen. Jetzt entfernt
  `asc-einreichung.py` sie, aber nur, wenn der neue Satz vollständig
  bereitliegt.
- **Startseite: „Wofür sich der Download lohnt"** direkt unter dem Kopf: drei
  Gründe (jeden Monat Bescheid wissen, die Nachzahlung vorher sehen, deine
  Zahlen bleiben bei dir) und ein zweiter Knopf in den App Store. Alles
  darunter bleibt, wie es war. `check-website.mjs` prüft die Reihenfolge der
  drei Gründe.
- **Versionshinweise und Website-Text für 1.5.1**, die Fassung, mit der die
  Bilder in den Laden gehen (`docs/fassungen/1.5.1.json`).

### Behoben
- **„Zählwerk" stand in der Oberfläche**, obwohl es auf der Liste der
  verbotenen Wörter steht: „Zählwerk 2 von 2" auf dem Ablesebild (im Store an
  zweiter Stelle), dazu in drei Sätzen, die VoiceOver vorliest, und als
  Spaltenname im Import. Jetzt „Schritt 2 von 2", „Weiter zur nächsten Zahl",
  „Hier passen nur 8 Stellen", „Zahl am Zähler". Im Klick-Dummy ebenso.
  **`check-strings.py` sucht seitdem nach allen sieben Wörtern** in jeder
  Zeichenkette der App; vorher zählte sie niemand.
- **„in 1 Tagen"** in der Rückmeldung beim Ablesen und Bearbeiten, wenn die
  letzte Ablesung von gestern war. Jetzt „in einem Tag", auch im Klick-Dummy.

**Nachtrag, derselbe Tag:** Die Veröffentlichung der Website fiel auf dem
Läufer mit „iPhone SE, Textgröße 300 %: index.html: 3 px Überlauf". Der neue
zweite App-Store-Knopf war bei dreifacher Schrift breiter als der Schirm; hier
lief die Prüfung grün, weil die Schriften im Container schmaler sind. Der
Knopf darf jetzt umbrechen („App" und „Store" auf zwei Zeilen).

_Prüfung: `pruefen.sh schnell` grün, darin `check-strings.py` mit der neuen
Wortprüfung, `check-website.mjs`, `check-prototype.mjs`, `check-store-texte.py`
und `website-fassung.py --selbsttest`. Probesatz der Store-Bilder aus den
vorhandenen Bildern gesetzt und angesehen; die Bilder aus dem Schaufenster
entstehen in der CI auf dem Mac._

---

## 0.133.5 — 2026-10-19

**Die Website nennt immer die Fassung, die im App Store steht**

Vom Gründer: „dass wenn neue versionen deployed und live gehen auch die
webseite immer das aktuelle darstellt. aktuell laufen die auseinander." 1.5
stand seit dem 14. Oktober im Laden, die Seite nannte fünf Tage lang 1.4.1.

- **`website-fassung.yml`** fragt alle drei Stunden den Laden
  (`itunes.apple.com/lookup`, ohne Schlüssel). Steht dort eine Fassung, die
  auf `entwicklung.html` fehlt, trägt der Ablauf sie mit dem Datum der
  Freigabe ein (auch auf der Startseite), zählt „Fassungen im App Store" hoch,
  stößt die Veröffentlichung an und sieht danach auf der veröffentlichten Seite
  nach. Fehlt der Text, wird der Lauf rot.
- **Der Text entsteht vor dem Einreichen** als `docs/fassungen/<fassung>.json`
  (Vorlage `1.5.json`). **`einreichen.yml` bricht ab**, wenn die Datei fehlt.
- **`scripts/website-fassung.py`** zeigt Laden, Repository und Startseite
  nebeneinander. `--selbsttest` erzeugt jeden vorhandenen Eintrag neu und
  vergleicht ihn mit der Seite; er läuft in `pruefen.sh` und in der CI.
- **Nachgezogen, was 1.5 mitgebracht hat:** Zwei neue Fragen auf der
  Hilfeseite (Excel-Liste übernehmen, nicht am Ersten ablesen), sichtbar und im
  JSON-LD gleich; zwei Zeilen in der Funktionsliste der Startseite; die
  Seitenbeschreibung von „Entwicklung" nennt keinen Einzelpunkt mehr, der
  überholt werden kann.
- **Skill und `CLAUDE.md`:** `release-discipline` Abschnitt 4a, Regel 4a, und
  eine Lehre im Baukasten („Was ein Mensch ‚danach noch tut', tut am Ende
  niemand").

_Prüfung: `website-fassung.py --selbsttest`, `check-website.mjs`,
`check-versprechen.py`, `pruefen.sh schnell`._

---

## 0.133.4 — 2026-10-19

**1.5 steht im App Store**, seit 14. Oktober 22:44 UTC, mit Bau 44. Die
Website zieht nach: `entwicklung.html` führt „Fassung 1.5“ mit Datum, die
Kamera rückt auf „Als Nächstes“, und unter „Danach“ steht Tag- und Nachtstrom
mit einem Foto (Stufe 2 aus `05-roadmap.md`). Die Startseite nennt 1.5 unter
„Was zuletzt dazugekommen ist“.

**Reichweite, gemessen am 14. Oktober** (`10-sichtbarkeit.md`, 4.1): Platz 1
für „zählerstand ablesen“, „strom ablesen“, „gas ablesen“, „wasser ablesen“
und „stromzähler ablesen“, Platz 2 für „zähler ablesen“, Platz 21 für
„zählerstand“ (vorher über 50). „Stromzähler“ allein ist von 38 auf über 50
gerutscht.

---

## 0.133.3 — 2026-10-14

**Der Zwei-Wochen-Takt ist eine Untergrenze.** Vom Gründer: „wir müssen uns
nicht hart an unseren 2 wochen rhythmus halten. vor allem wenn auch kleine
anpassungen gemacht werden müssen." Spätestens alle zwei Wochen geht eine
Fassung in den Laden; eine Korrektur oder eine fertige Funktion darf früher
gehen, sobald sie grün in TestFlight steht. Das Einreichen gibt weiter der
Gründer frei. Geändert in `CLAUDE.md` (Regel 4a) und `05-roadmap.md`.

---

## 0.133.2 — 2026-10-14

**Versionshinweise für 1.5, und 1.5 geht zu Apple, mit Bau 44.**

Vom Gründer freigegeben („freigegeben“), drei Wochen vor dem geplanten
4. November. 1.5 bringt den Import aus einer Tabelle (0.133.0), den Ausblick
aufs Jahresende auf jeder Karte und in jeder Ansicht des Verlaufs (0.130.0 bis
0.131.1) und die Beschriftung abgeschlossener Monate (0.133.1). Der Text steht
in `09-appstore.md` unter „Für 1.5:“ und besteht `check-store-texte.py`.

**Die Handynummer im App Store.** Der Gründer möchte sie dort nicht mehr
haben. Sie steht öffentlich auf der Produktseite in der EU, unter den
Händlerangaben nach dem Gesetz über digitale Dienste. Ein Händler muss dort
eine Telefonnummer angeben; streichen geht nicht, austauschen gegen eine nicht
private Nummer schon. Das geht nur im Portal und löst eine neue Prüfung durch
Apple aus, während der jede Einreichung scheitert. Deshalb erst einreichen,
dann tauschen. Festgehalten in `09-appstore.md`, Abschnitt 6.

---

## 0.133.1 — 2026-10-13

**Ein abgeschlossener Monat sagt, woher seine Zahl kommt**

Vom Gründer mit einem Bildschirmfoto gemeldet: Über dem September stand
„≈ 9 m³ · aus 21 von 30 Tagen", als wäre der Monat noch offen. „Leute werden
nicht immer pünktlich zum 1. eines Monats neue Daten liefern. Das müssen wir
alles korrekt darstellen, aber es soll sich zeigen, was in einem geschlossenen
Monat verbraucht wurde."

Die Zahl stimmte. Der Monatsrand wird zeitanteilig aus der nächsten Ablesung
gerechnet, so wie ein Versorger abgrenzt. Falsch war die Beschriftung.

- **Abgeschlossene Monate, Quartale und Jahre nennen den Grund mit Datum**
  statt einer Tageszahl: „erst ab 10. September abgelesen · Monatsende
  anteilig aus der Ablesung am 12. Oktober". Liegen beide Ränder zwischen zwei
  Ablesungen, steht das in einer Zeile: „Monatsanfang und -ende anteilig aus
  den Ablesungen am 3. Februar und 2. April". Fehlt die Ablesung nach dem
  Monat noch: „nur bis 28. Mai abgelesen, der Rest kommt mit der nächsten
  Ablesung". Das ≈ bleibt. Der laufende Abschnitt sagt weiter „aus 2 von 31
  Tagen".
- **Die Vergleichskarte endet am Monatsletzten.** Dort stand „10.–1.
  September", weil ein Verbrauch am Ersten des Folgemonats endet. Jetzt
  „10.–30. September".
- **„Gemessen" nur, wenn es gemessen ist.** Liegt der Monatserste zwischen
  zwei Ablesungen, ist auch der bisherige Teil des laufenden Monats anteilig
  gerechnet: „≈ 4 m³ bisher, anteilig". Vorher stand dort „gemessen", und
  daneben im Vormonat „≈" für die andere Hälfte derselben Ablesung.

Geprüft: `check-prototype.mjs` mit dem Fall vom Bildschirmfoto (Ablesung ab
dem 10., nächste im Folgemonat), beiden anteiligen Rändern und dem Gas ohne
Ablesung nach dem 28. Mai. Die App spiegelt dieselben Sätze in `HistoryView`.

---

## 0.133.0 — 2026-10-13

**Stände aus einer Tabelle einlesen** (für 1.5)

Vom Gründer: „mache es dynamisch und so benutzerfreundlich wie möglich." Er
selbst führt keine Liste. Deshalb ist der Import auf Listen gebaut, wie sie
Menschen wirklich führen, und kommt ohne eine einzige Einstellung aus.

- **Ein Blatt, kein Assistent.** Zellen in Excel oder Numbers kopieren und
  „Einfügen" tippen, oder eine Datei wählen. Darunter steht sofort: „3 Zähler ·
  15 Stände · 03.01.2025 bis 03.05.2025", je Zähler das Ziel (neuer oder
  vorhandener Zähler), Hinweise mit Zeilennummer, und der Knopf „15 Stände
  einlesen". Danach „Rückgängig machen".
- **Erkannt wird alles aus dem Inhalt** (`TableImport` im Rechenkern):
  Tabulator, Semikolon oder Komma; Windows-Zeichensatz aus Excel; mit oder
  ohne Kopfzeile; deutsche und englische Zahlen; `03.04.2025`, `3.4.25`,
  `2025-04-03`, `3. April 2025`, mit Uhrzeit; eine Spalte je Zähler oder eine
  Spalte, die den Zähler nennt; „Strom HT" und „Strom NT" werden ein Zähler mit
  zwei Zählwerken, „Einspeisung" ein Zählwerk mit Einspeisung; die Einheit aus
  Kopf oder Zelle. Unser eigener Export liest sich wieder ein.
- **Was nicht passt, bleibt draußen und wird genannt:** Verbrauchs- und
  Kostenspalten, Stände, die zurückgehen, doppelte Zeilen, unlesbare Daten. Und
  ein Stand, der nicht zwischen die vorhandenen eines Zählers passt. Das hat
  der Klick-Dummy gefunden: Das Beispiel wäre wegen des Namens „Strom" in einem
  Zähler gelandet, dessen Stände viermal so hoch waren.
- **Zählergrenze:** Ohne Kauf legt der Import nur so viele Zähler an, wie
  kostenlos sind, und sagt das. **Der Import selbst ist kostenlos**, wie der
  Export.
- **Einstiege:** im Zähler-Tab unter „Zähler hinzufügen" und auf der leeren
  Übersicht („Oder Stände aus einer Tabelle einlesen").
- **Tests:** 27 im Rechenkern (darunter zehn Jahre täglicher Stände in unter
  einer Sekunde und tausend gegen tausend beim Abgleich), 18 Prüfungen im
  Klick-Dummy mit denselben Tabellen wie in Swift, zwei Oberflächentests
  (Einlesen mit Rückgängig, Zählergrenze), zwei neue Bildschirmfotos.

---

## 0.132.0 — 2026-10-13

**co2online sagt ja, und der Wärmepumpenrechner nutzt jetzt den Heizspiegel**

Am 13. Oktober hat die co2online gGmbH die Nutzung von Strom- und Heizspiegel
erlaubt (Ticket #109369), mit einer Bedingung: Die co2online gGmbH wird als
Quelle genannt.

- **Wärmepumpenrechner:** Mit der Fläche steht jetzt eine Kachel „Strom je
  m²“ mit der Einstufung des **Heizspiegels für Deutschland 2026**
  (Abrechnungsjahr 2025): niedrig, mittel, erhöht oder zu hoch, je nach Größe
  des Gebäudes. 4.000 kWh auf 140 m² sind 29 kWh je m², „mittel“. Unter 80
  und über 500 m² nennt der Heizspiegel für Wärmepumpen nichts, und das sagt
  die Kachel auch. Darunter die Tabelle mit den Grenzen und der Quelle,
  abgeschrieben aus dem Faltblatt und auf dem Seitenbild gegengelesen.
- **Stromvergleich:** Die Quelle heißt jetzt „co2online gGmbH, verwendet mit
  ihrer Erlaubnis“.
- `check-website.mjs` prüft die Einstufung an drei Beispielen, dass Tabelle
  und Rechner dieselben Grenzen haben, und dass die Quelle auf beiden Seiten
  steht. Die geplante Umstellung auf Destatis entfällt.

---

## 0.131.2 — 2026-10-12

**Search Console: Was Google meldet, nachgemessen**

Google hat per Mail drei Gründe gemeldet, warum Seiten nicht im Index sind.
Geprüft an der echten Website, alle 14 Adressen der Sitemap und jeder interne
Verweis:

- **„noindex“**: Impressum und 404-Seite. Gewollt.
- **„Seite mit Weiterleitung“**: alte und Nebenadressen (`.html`, `http://`,
  `www.`, beide `pages.dev`). Alle landen nach höchstens zwei Sprüngen auf der
  richtigen Seite. Sitemap und `canonical` nennen schon die endgültigen
  Adressen. Gewollt.
- **„Gecrawlt – zurzeit nicht indexiert“**: Googles Entscheidung, bei neuen
  Seiten üblich.

**Ein echter Fehler war dabei:** Cloudflare schrieb die E-Mail-Adresse auf
Impressum, Datenschutz und Hilfe in einen Verweis auf
`/cdn-cgi/l/email-protection` um. Für Google ist das eine 404, und ohne
JavaScript fehlte im Impressum die Adresse. Die Stellen sind jetzt mit
`<!--email_off-->` ausgenommen; `check-website.mjs` und die Prüfung nach dem
Veröffentlichen achten darauf.

---

## 0.131.1 — 2026-10-12

**Zwei Fehler, gefunden auf dem Bildschirmfoto aus der CI**

Beim Nachsehen, ob der Verlauf das Jahresende wirklich zeigt:

- **„Erwartet für 2,026“.** Die neue Zeile im Verlauf setzte die Jahreszahl
  mit Tausenderzeichen. SwiftUI liest `Text("… \(jahr)")` als übersetzbaren
  Schlüssel und formatiert die Ganzzahl. Jetzt steht dort ein fertiger Text.
  `check-strings.py` schlägt bei diesem Muster künftig an.
- **Gas: zwei Grundlagen, die sich widersprachen.** Ohne Ablesung im Monat
  sagte die Leiste „nach einem typischen Jahresverlauf, weil noch kein eigenes
  Jahr vorliegt“. Die Jahreszeile darunter sagte „nach dem Verlauf deines
  Vorjahres“. Der Rückfall schob sein Vergleichsfenster ein Jahr zurück und
  landete dabei vor der ersten Ablesung. Jetzt beginnt das Fenster frühestens
  ein Jahr nach der ersten Ablesung, und das eigene Vorjahr greift. Neuer Test
  im Rechenkern (267 grün), im Entwurf nachgezogen.

---

## 0.131.0 — 2026-10-11

**Das Jahresende steht überall, auch mit nur einem Monat Daten**

Vom Gründer: „wenn man auch nur einen Monat hat, ist quasi keine Vorhersage.
ich finde es wichtig, dass wir immer eine Vorhersage machen, wo man ungefähr
landet zum Jahresende."

Der Review hat gezeigt: Am Rechnen lag es nicht. Mit zwei Ablesungen im
Abstand von einem Monat rechnet der Rechenkern ein Jahr hoch (Strom ≈ 3.232
kWh, Gas ≈ 783 m³, Wasser ≈ 110 m³). Es stand nur nicht da, wo man hinschaut.

- **Im Verlauf steht das Jahresende jetzt auch bei Monat und Quartal.** Unter
  der Leiste des laufenden Monats steht „Erwartet für 2026 ≈ …“. Antippen
  stellt auf das Jahr um. Bis jetzt stand dort nur das Monatsende.
- **Die Grundlage nennt die Tage.** „Aus 30 Tagen hochgerechnet, nach einem
  typischen Jahresverlauf“, auf der Karte und im Verlauf. Eine Zahl aus einem
  Monat soll man als solche erkennen.
- **Keine leere Stelle mehr bei zwei Ablesungen am selben Tag.** Dann steht
  „ab der nächsten Ablesung“ da.
- **Entwurf und App rechnen wieder gleich (Regel 2).** Beim Nachrechnen fiel
  auf: Der Entwurf schrieb gleichmäßig nur vom letzten Ablesetag bis
  Silvester fort, die App aufs ganze Jahr. Bei einem Wasserzähler, der seit
  Juli abgelesen wird, waren das 54 statt 110 m³. Außerdem fehlte dem
  Monatsausblick im Entwurf der typische Jahresverlauf.
- Drei neue Tests im Rechenkern (ein Monat Wasser, ein Monat Gas, zwei
  Ablesungen an einem Tag), ein Oberflächentest für die Jahreszeile im
  Verlauf, drei neue Prüfungen im Entwurf.

**Was weiter offen ist:** Mit einer einzigen Ablesung gibt es keinen
Verbrauch und damit keine ehrliche Zahl. Eine Lösung wäre ein Feld
„Verbrauch laut letzter Jahresabrechnung“; das braucht eine Änderung am
Speicher und ist eine Entscheidung des Gründers.

---

## 0.130.1 — 2026-10-11

**VoiceOver liest den Jahresausblick mit Zahl vor**

Der erste CI-Lauf von 0.130.0 fand es: Die Zeile „Erwartet für 2026“ fasst
ihre Teile für VoiceOver zu einem Element zusammen, und der Knopf mit der Zahl
fiel dabei heraus. Vorgelesen wurde „Erwartet für 2026“, ohne Zahl. Bau 41
hat den Fehler noch.

- Die ganze Zeile ist jetzt der Knopf. VoiceOver sagt „Erwartet für 2026:
  ungefähr 2.809 kWh“ und dass er den Verlauf öffnet. Das ganze Feld ist
  antippbar, nicht nur die Zahl.
- `testOverviewShowsYearOutlook` prüft, was vorgelesen wird: „ungefähr“ und
  eine Zahl.
- `testTheRoundContinuesWithTheNextDueMeter` fiel auf dem iPad: Das Übernehmen
  des letzten Stands fiel in die Einblendung des Blatts, „Weiter“ blieb
  gesperrt. Der Test wartet jetzt, bis der Knopf freigeschaltet ist.

---

## 0.130.0 — 2026-10-11

**Immer ein Ausblick auf den Verbrauch**

Vom Gründer gemeldet: „irgendwie bekomme ich keinen wirklichen Forecast in der
App zum Verbrauch." Der Review fand drei Lücken:

1. **Auf der Übersicht gab es den Ausblick nur als Abschlag.** Wer keinen
   Abschlag eingetragen oder keine Preise gekauft hatte, sah keine
   Hochrechnung. Jetzt steht auf jeder Karte unter dem Stand
   **„Erwartet für 2026 ≈ 2.787 kWh"** (Strom im Klick-Dummy), kostenlos und ohne Abschlag. Antippen
   öffnet den Verlauf. Darunter steht, woraus die Zahl stammt.
2. **Im Verlauf verschwand der Monatsausblick, solange im Monat noch nicht
   abgelesen war.** Wer am 28. September abliest, sah den ganzen Oktober
   nichts. `ForecastEngine` rechnet jetzt aus dem Verbrauch der letzten zwölf
   Monate bis zur letzten Ablesung weiter: nach dem eigenen Vorjahr, sonst
   nach dem typischen Jahresverlauf (Heizung, Haushaltsstrom, Solar), sonst
   gleichmäßig nach Tagen. Der Streifen sagt dann „Oktober noch nicht
   abgelesen · ≈ 3,1 m³ erwartet" und nennt das Datum der letzten Ablesung.
3. **Am ersten Tag eines Zeitraums gab es gar keine Zahl.** Jetzt greift
   derselbe Rückfall.

Mit nur einer Ablesung steht da, ab wann es eine Zahl gibt („ab der zweiten
Ablesung"), statt einer leeren Stelle.

Geschätzt bleibt gekennzeichnet (≈ und die Grundlage darunter, Prinzip 7).

- `Forecast.lastReadingDay` und `restsOnEarlierReadings`, sechs neue Tests
  (263 grün), darunter erster Tag, nur eine Ablesung, Vorjahresform, Profil
  beim Gas und „Ablesung im Zeitraum gewinnt".
- Oberflächentest `testOverviewShowsYearOutlook`.
- Klick-Dummy rechnet dasselbe: Gas im August (letzte Ablesung 28. Mai) zeigt
  jetzt einen Ausblick, jede Karte „Erwartet für 2026".
- Website: Das Datum auf der Entwicklungsseite darf bei 300 % Textgröße
  umbrechen (lief 6 px über den Rand).
- `chromium-holen.sh` prüft Playwright so, wie es geladen wird (`import`).

---

## 0.129.0 — 2026-10-08

**Neue Seite: Wie sich der Strompreis entwickelt hat** (`strompreis-entwicklung.html`)

Vom Gründer verlangt: eine Grafik zur Strompreis-Entwicklung, mit offiziellen
Quellen, schön dargestellt.

- **Quelle: Eurostat**, Datensatz `nrg_pc_204` (DOI 10.2908/NRG_PC_204),
  Haushalte mit 2.500 bis 5.000 kWh, alle Steuern und Abgaben, je Halbjahr,
  2007 bis Anfang 2026. Deutschland neben dem EU-Durchschnitt. **Die Lizenz
  ist vorher gelesen:** kommerzielle Nutzung erlaubt mit Quellenangabe; die
  Umrechnung in Cent und die Übersetzung sind auf der Seite genannt, ebenso,
  dass Eurostat für die Darstellung nicht verantwortlich ist.
- **Die Grafik** zeichnet der Browser selbst, ohne Bibliothek: Achse ab null,
  Haarlinien, Linien 2 Punkte, der Höchststand markiert, die Werte am Ende der
  Linien. Eine Zeile darüber zeigt den neuesten Wert und beim Darüberfahren
  oder Antippen das gewählte Halbjahr. Die Farben sind mit dem Palettenprüfer
  gemessen, hell und dunkel getrennt (`--serie-de`, `--serie-eu`).
- **Als Text:** drei Kacheln (20,3 ct 2007, 41,3 ct Höchststand 2023, 36,2 ct
  Anfang 2026), ein Absatz (79 % teurer seit 2007, 5,1 ct unter dem
  Höchststand, in jedem Halbjahr über dem EU-Schnitt, am weitesten 2023 mit
  12,4 ct) und alle Werte als aufklappbare Tabelle.
- **`scripts/strompreis-holen.py`** holt die Zahlen bei Eurostat und schreibt
  sie in die Seite. Eine neue Prüfung hält Kacheln und Sätze an diesen Zahlen
  fest, damit der Text nach dem nächsten Abruf nicht stehen bleibt.
- Verlinkt im Ratgeber an erster Stelle und auf der Startseite.

Nur die Website, kein App-Bau. Endet in `main`.

---

## 0.128.0 — 2026-10-08

**Neuer Rechner: Wie viel vom Solarstrom nutze ich selbst?**
(`photovoltaik-eigenverbrauch.html`)

Aus Erzeugung, Einspeisung (2.8.0) und Bezug (1.8.0) im selben Zeitraum:
selbst verbraucht und als Anteil des Solarstroms (Eigenverbrauchsquote), vom
Dach gedeckt (Autarkiegrad), was man nicht kaufen musste, und auf Wunsch die
Einspeisevergütung. **Nur Rechnung, keine fremden Vergleichswerte**, damit
auch keine Lizenzfrage. Die Vergütung hat absichtlich keinen Vorgabewert: Eine
Zahl dort sähe aus wie der aktuelle Satz, und den kennt nur der Bescheid.

- Ein Balken zeigt, wie sich der Solarstrom aufteilt.
- Der Hinweis auf die App nennt den Preis: Einspeisung neben dem Bezug ist
  ein Kauf für 1,99 €.
- Verlinkt im Ratgeber, auf der Startseite, aus „Zählerstand ablesen".
- 7 neue Prüfungen: Werte, Vergütung, mehr eingespeist als erzeugt, alles
  eingespeist, leeres Feld.

Und an 1.4.1 im Laden steht seit heute der Werbetext aus 0.127.0
(„✓ Werbetext an 1.4.1").

Nur die Website, kein App-Bau. Endet in `main`.

---

## 0.127.0 — 2026-10-08

**Werbetext zum neuen Namen, Ablesen als erstes Store-Bild, Text für Apples
Aufnahme-Anfrage.** Vom Gründer freigegeben: „mache deine Empfehlungen und
setze um".

- **Werbetext** (166 Zeichen): „Zählerstand eintippen, fertig. Zählora zeigt,
  was du an Strom, Gas und Wasser verbrauchst, jeden Monat neben dem Vorjahr.
  Deine Zählerstände bleiben auf deinem Gerät." Nur kostenlose Funktionen; der
  Abschlagsvergleich aus dem ersten Entwurf ist ein Kauf und flog raus.
  Eingetragen an 1.4.1 im Laden.
- **Bilder:** Ablesen steht vorn, für iPhone und iPad. Neu `bilder_ordnen()`
  in `asc-einreichung.py`: Eine neue Fassung übernimmt die alte Reihenfolge,
  und vorhandene Bilder werden nicht neu hochgeladen; erst das Ersetzen der
  Beziehung `appScreenshots` stellt um. Wirksam mit 1.5.
- **Aufnahme-Anfrage für 1.5** als Entwurf in `09-appstore.md`, Abschnitt 4a,
  mit Frist 14. Oktober (als Wette markiert).
- **Korrigiert:** In `09-appstore.md` stand noch „iPad-Bilder sind nicht
  nötig" aus der Zeit vor 1.1.

---

## 0.126.0 — 2026-10-08

**Neue Seite: Zählerstand ablesen, mit Ablesehilfe für vier Zähler.**
(`zaehlerstand-ablesen.html`)

Punkt 4 aus dem Reichweitenplan vom 8. Oktober: die Suche, auf die auch der
neue Name im App Store zielt, jetzt bei Google.

- **Ablesehilfe:** Strom mit Scheibe, Strom digital, Gas, Wasser. Jeder Zähler
  als Bild aus Schrift, die Ziffern zum Aufschreiben umrandet, die roten rot,
  darunter „Du schreibst auf: …“.
- **Was drinsteht, mit Quelle:** bis zum Komma ablesen, rote Stellen weg
  (Stadtwerke Witten); 1.8.0, 2.8.0, 1.8.1 und 1.8.2, Stand ohne PIN
  (Stromnetz Berlin); Nullen am Anfang beim Gas mitangeben, Datum mitmelden
  (Vattenfall); Wärmemengenzähler mit Nachkommastellen (Witten). Dass 1.8.1
  nicht überall der Hochtarif ist, steht so da.
- **Verweise:** im Ratgeber an erster Stelle, auf der Startseite unter den
  Karten, aus dem Umzugsprotokoll beim Gas. Sitemap und Zählung ergänzt.
- **Ein Fehler, den die Prüfung fand:** Die Knöpfe der Auswahl lagen
  übereinander, weil eine Stilregel nur innerhalb von Rechnern griff. Jeder
  Tipp hätte „Wasser“ gewählt. Behoben, Eintrag im Baukasten.
- **Prüfungen:** je Zähler, dass nur er sichtbar ist und die Zahl unter dem
  Bild den umrandeten Ziffern entspricht.

Nur die Website, kein App-Bau. Endet in `main`.

---

## 0.125.0 — 2026-10-08

**1.4.1 steht im Laden, und der neue Name steht jetzt überall.**

Seit 7. Oktober, 13:16 UTC heißt die App im App Store „Zählora –
Zählerstand ablesen". README, CLAUDE.md, das JSON-LD der Startseite und
`12-auslieferung.md` ziehen nach; auf `entwicklung.html` steht 1.4.1 im Weg
(7 Fassungen). Die Nachschau dafür war mit dem Neustart der Sitzung
verschwunden, aufgefallen ist es einen Tag später.

Erste Messung (`scripts/store-rang.py`): „zählerstand ablesen", „gas
ablesen", „wasser ablesen" auf Platz 1, „stromzähler ablesen" auf 2,
„zählerstände" von über 50 auf 26. „zählerstand" allein bleibt über 50.

---

## 0.124.3 — 2026-10-08

**Die Anfrage an co2online ist raus.** Auf Ansage des Gründers aus seinem
Postfach gesendet: Erlaubnis für die Klassen des Stromspiegels und die
Wärmepumpenwerte des Heizspiegels, mit dem offenen Hinweis, dass der
Stromvergleich schon online ist und bei einem Nein vom Netz geht. Frist und
nächster Schritt in `06-uebergabe.md`, Punkt 5.

---

## 0.124.2 — 2026-10-08

**Neue Kontaktadresse auf der Website: `bierfinanzen@gmail.com`.**

Auf Ansage des Gründers. Ersetzt `geschult-atome.6r@icloud.com` auf der
Hilfeseite, im Impressum und in der Datenschutzerklärung, dazu der Eintrag in
`docs/website/EINTRAGEN.md`. Das Impressum ist zugleich die Quelle für den
Kontakt, den `asc-einreichung.py` bei der nächsten Fassung an Apple gibt.

---

## 0.124.1 — 2026-10-08

**Der Wärmepumpenrechner vergleicht jetzt auch je Quadratmeter, mit Werten
von Fraunhofer statt aus dem Heizspiegel.**

Der Gründer fragte nach einer anderen Quelle. Der Abschlussbericht von
„WP-QS im Bestand“ misst auch die Wärme für Heizung und Warmwasser je
Quadratmeter beheizter Fläche: 68 Häuser, 2024, 32 bis 200 kWh, Median 97
(S. 36, Abbildung 13). Neues Feld „Beheizte Fläche“ (darf leer bleiben), neue
Kachel „Wärme je m²“, drei neue Prüfungen. Gleicht man Wärme je m² gegen
Wärme je m², braucht es keine Umrechnung und keine eigene Annahme.

Für den Stromvergleich mit dem Stromspiegel ist die Frage offen
(`06-uebergabe.md`, Punkt 5). Frei nutzbar wäre Destatis („Vervielfältigung
und Verbreitung, auch auszugsweise, mit Quellennachweis gestattet“), aber nur
mit drei Haushaltsgrößen, als Mittelwert und mit Daten von 2021.

---

## 0.124.0 — 2026-10-08

**Neuer Rechner: Wie gut arbeitet meine Wärmepumpe?** (`jahresarbeitszahl-berechnen.html`)

Vom Gründer am 8. Oktober: ein Rechner mit Vergleichswerten zur Wärmepumpe,
mit richtigen Quellen, nichts erfunden.

- **Rechnet** die Jahresarbeitszahl aus Strom und Wärme eines Jahres, dazu
  was eine kWh Wärme kostet und wie viel Strom die Anlage mehr oder weniger
  zieht als eine im Schnitt.
- **Vergleicht** mit dem Feldtest „WP-QS im Bestand“ von Fraunhofer ISE
  (Presseinformation 3. November 2025, Abschlussbericht): Luft 3,4 (2,6 bis
  4,9), Erdreich 4,3 (3,6 bis 5,4), 61 und 16 Anlagen. Jede Zahl auf der
  Seite ist im Bericht nachgelesen, auch was in Strom und Wärme gehört
  (Bilanzgrenze 3) und dass die Messjahre eher mild waren.
- **Eine Leiste** im Ergebnis zeigt Spanne, Schnitt und die eigene Anlage.
- **Auf der Startseite** stehen die Ratgeber jetzt als sechs Karten in drei
  Spalten, mit dem neuen Rechner und dem Umzugsprotokoll.
- **Prüfungen:** 10 neue für den Rechner (Werte, Erdreich, genau der Schnitt,
  über der Spanne, vertauschte Felder, ohne Preis, leer, Tabelle gleich
  Rechner), dazu Schrift, Höhe, Ziele und Überlauf wie bei den anderen.
- **Nicht drin: der Heizspiegel.** co2online erlaubt die Nutzung nur
  nicht-kommerziell, sonst mit ausdrücklicher Genehmigung. Er ist verlinkt,
  nicht nachgerechnet. Dieselbe Frage stellt sich für den Stromvergleich vom
  4. Oktober; offen beim Gründer (`06-uebergabe.md`, Punkt 5).

Nur die Website, kein App-Bau. Endet in `main`.

---

## 0.123.1 — 2026-10-07

**Chromium wird mit Zeitgrenze geholt.** Die erste Veröffentlichung von 0.123.0
hing fünfzehn Minuten am Ubuntu-Paketspiegel und wurde abgebrochen; an der
Seite war nichts falsch. `scripts/chromium-holen.sh` versucht es jetzt zweimal
drei Minuten mit Systempaketen und holt danach nur den Browser. Eintrag im
Baukasten.

---

## 0.123.0 — 2026-10-07

**Die Seite „Entwicklung" ist ein Zeitstrahl, und sie sagt jetzt grob, was
kommt.**

Vom Gründer am 7. Oktober: die Roadmap „cooler und visuell ansprechender",
und dazu, was noch grob in die Weiterentwicklung kommt.

- **Der Weg** ersetzt die Tabelle: eine Linie von oben nach unten, gestrichelt
  für Geplantes, durchgezogen für das, was im App Store steht. Oben „Später,
  vielleicht" (Jahresabrechnung prüfen, dieser Winter gegen den letzten, ein
  Haushalt mit zwei Telefonen), dann „Danach" (die Kamera liest den Zähler),
  dann „Als Nächstes" mit pulsierendem Punkt (Zählerstände aus einer Tabelle
  übernehmen), darunter die sechs Fassungen mit Datum und grünem Haken.
- **Oben drei Kacheln:** 6 Fassungen im App Store, der 4.9. als erster Tag,
  ein Entwickler, der die Mail selbst liest.
- **Zeichen** vor jedem Titel, auch auf den Karten „Das kann Zählora jetzt".
- **Ohne Termin, ohne Preis, ohne Fassungsnummer** für alles Geplante. Die
  Regel in `CLAUDE.md` und `05-roadmap.md` ist entsprechend geändert: vorher
  stand öffentlich nur „Demnächst".
- **Neue Prüfung:** Die Zahl oben muss der Zahl der Fassungen im Weg
  entsprechen, und kein geplanter Schritt trägt ein Datum.
- Der Weg steht als Spalte in der Mitte, damit auf einem breiten Bildschirm
  keine leere Hälfte bleibt.

Nur die Website, kein App-Bau. Endet in `main`.

---

## 0.122.1 — 2026-10-07

**Versionshinweis für 1.4.1, die Fassung mit den neuen Suchbegriffen.**

Der Gründer am 7. Oktober: „du kannst jetzt schon ja". 1.4.1 geht also nicht am
21. Oktober, sondern sofort, mit einem neuen Bau aus unverändertem App-Code
(seit Bau 39 hat sich unter `App/`, `Packages/` und `Widget/` nichts geändert).
Der Versionshinweis sagt das so: An der App ändert sich nichts, im Laden heißt
sie jetzt „Zählora – Zählerstand ablesen".

Bau 40 ist VALID, 1.4.1 ist um 11:08 UTC eingereicht
(`WAITING_FOR_REVIEW`).

---

## 0.122.0 — 2026-10-07

**`Zählerstand` kommt in den Namen im App Store: „Zählora – Zählerstand
ablesen", Untertitel „Verbrauch: Strom, Gas, Wasser", neues Schlagwortfeld.**

Vom Gründer am 7. Oktober beauftragt: „baue die Suchbegriffe besser um mit
Zählerstand", mit Optimierung genau auf die Suche. Der Anlass ist eine Messung
vom selben Tag über Apples öffentliche Suche: `zählerstand` stand seit 1.3 im
Schlagwortfeld und brachte keinen Platz unter den ersten 50. Apps, die das Wort
im **Namen** tragen, stehen auf 3 und 4, mit zwei oder drei Bewertungen.

- **Name** „Zählora – Zählerstand ablesen" (29 Zeichen). `ablesen` bleibt, weil
  Zählora damit schon vorn steht (3 bei „stromzähler ablesen", 6 bei „gas
  ablesen", 8 bei „strom ablesen").
- **Untertitel** „Verbrauch: Strom, Gas, Wasser" (29). Nimmt `Verbrauch` aus
  dem alten Namen auf, das `und` ist weg.
- **Schlagworte** `zählerstände,zähler,stromzähler,gaszähler,wasserzähler,
  stromverbrauch,gasverbrauch,nebenkosten` (94 Zeichen, 100 Byte). Heraus:
  `zählerstand` (jetzt im Namen), `abschlag` (gehört E.ON und Vattenfall),
  `abrechnung`, `photovoltaik`.
- **Widerlegt und geändert:** die Regel „keine Mehrzahl und Einzahl desselben
  Worts". Unter „zählerstände" und „zählerstand" zeigt Apple verschiedene
  Listen; der Umlaut macht ein anderes Wort daraus.
- **Neu: `scripts/store-rang.py`** misst den Rang über curl, mit Pause und
  Wiederholung, und sagt „nicht gemessen" statt „nicht gefunden", wenn Apple
  sperrt. Die Ausgangsmessung steht in `10-sichtbarkeit.md` 4.1.
- **Jahreswechsel gestrichen**, vom Gründer: Er interessiert kaum noch jemanden,
  weil man den Anbieter jederzeit wechseln kann. Aus 1.8, aus den
  In-App-Ereignissen und aus den Ratgeberseiten. An seine Stelle bei den Seiten
  tritt „Zählerstand ablesen".
- **Plan:** 1.4.1 am 21. Oktober nur mit den neuen Suchbegriffen, damit eine
  Bewegung im Rang ihnen zuzuordnen ist. Einreichen mit Freigabe des Gründers.

Im Laden steht bis dahin weiter „Zählora – Zähler & Verbrauch"; README,
CLAUDE.md und das JSON-LD der Startseite ziehen nach, wenn die Fassung
erschienen ist. Kein App-Bau betroffen, endet in `main`.

---

## 0.121.5 — 2026-10-07

**Die Rollenprüfung für Apple-Schlüssel verlangt jetzt zwei Antworten statt
einer, und die Anleitung sagt, was Admin nicht aufmacht.**

Die Nutzerliste allein war ein zu schwacher Beweis; eine Admin-Antwort gilt
erst, wenn auch die offenen Einladungen mit 200 antworten. Die Berichte zur
App-Analyse bleiben davon unberührt: Sie antworten mit 403, auch für Admin
(`asc-rechte.yml` zeigt die Tabelle). Dafür bleibt der Screenshot der Analyse
alle zwei Wochen der Weg.

Geändert: `scripts/asc-rolle-pruefen.py`, `docs/13-zugaenge.md`, Baukasten.
Kein App-Bau betroffen, endet in `main`.

---

## 0.121.4 — 2026-10-07

**Das Vorgehen für Apple-Zugänge in weiteren Projekten steht im Baukasten, und
der Ablauf nennt jetzt, was im Ziel liegt.**

Der Gründer am 7. Oktober: Es solle geprüft sein, dass alles für Entwicklung
und Veröffentlichung bei Apple in `NewIdea` liegt, und im Skill festgehalten
werden, weil das bei seinen Projekten öfter vorkommt.

- **Geprüft:** NewIdea (CardBeacon) liest in `ios.yml` genau vier Apple-Namen
  und signiert in der Cloud mit dem Schlüssel; Zertifikat und Profile gibt es
  dort nicht. Die vier liegen dort, vom Ziel selbst bestätigt. Der
  Admin-Schlüssel hat die Rollenprüfung bestanden. Nicht übertragen: die
  Kontaktdaten für die Prüfung, die NewIdea nicht liest.
- **Der Ablauf** schreibt am Ende die Namen aller Geheimnisse im Ziel in die
  Zusammenfassung, gelesen von GitHub. Im Ziel stehen jetzt außer den vier
  Apple-Namen die Cloudflare-Schlüssel und `NETCUP_API` aus dem ersten
  Transfer sowie `STUDIO_PASSWORD` und `VERCEL_TOKEN`.
- **Baukasten:** Abschnitt „Apple-Zugänge in ein weiteres Projekt bringen“:
  erst lesen, was das Ziel erwartet; wie viel bei Cloud-Signatur und wie viel
  bei eigener Signatur mitgeht; welche Dateien in ein anderes Quellprojekt
  mitgenommen werden; die Rolle messen; nur Namen ausgeben.

---

## 0.121.3 — 2026-10-07

**Die Apple-Zugänge sind in `SKKJbeer/NewIdea`, und eine Annahme ist
widerlegt.**

Lauf 112646615925: `APPLE_TEAM_ID`, `APP_STORE_CONNECT_KEY_ID`,
`APP_STORE_CONNECT_ISSUER_ID` und `APP_STORE_CONNECT_KEY_P8` stehen dort, vom
Ziel selbst bestätigt (je Antwort 200). Hinüber ging der Schlüssel, mit dem
hier eingereicht wird: Der Berichtsschlüssel existiert nicht, und der
vorhandene meldet sich bei der Rollenprüfung als **Admin**. Damit ist die
Erklärung „zu schwach für Berichte“ aus `13-zugaenge.md` Punkt 5 vermutlich
falsch. Dort vermerkt, die Ursache des 403 bleibt offen.

---

## 0.121.2 — 2026-10-07

**Ein Ablauf, der die Apple-Zugänge versiegelt in ein anderes eigenes Projekt
kopiert.**

Auf Wunsch des Gründers nach `SKKJbeer/NewIdea`, unter den Namen, die dort
erwartet werden: `APPLE_TEAM_ID`, `APP_STORE_CONNECT_KEY_ID`,
`APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_KEY_P8`. Nur ein Schlüssel
mit der Rolle Admin geht hinüber. Welche Rolle ein Schlüssel hat, sagt Apple
nirgends; `scripts/asc-rolle-pruefen.py` fragt nach der Liste der Teamnutzer,
die nur Admin lesen darf, und gibt dabei nur den Statuscode aus, nie den
Antworttext (Namen und Adressen des Teams, in einem öffentlichen Lauf). Ist
keiner der beiden Schlüssel Admin, geht nichts hinüber und der Lauf sagt es.
Nach jedem Schreiben fragt der Ablauf das Ziel, ob der Name dort steht.

---

## 0.121.1 — 2026-10-06

**Fassung 1.4 ist im App Store**, seit 5. Oktober 16:42 UTC, mit Bau 39. Auf
der Website steht sie seit heute früh: Der Eintrag „Fassung 1.4“ auf der
Startseite und in `entwicklung.html`.

Der Eintrag kam 14 Stunden zu spät. Die Nachschau war als Aufgabe dieser
Sitzung geplant, nicht als dauerhafte Erinnerung, und lief deshalb nie.
Belegt ist die Freigabe jetzt an der Produktseite. Vermerkt in
`12-auslieferung.md`.

---

## 0.121.0 — 2026-10-04

**Neue Seite: „Ist mein Stromverbrauch normal?“, mit den Klassen des
Stromspiegels 2025.**

Der Gründer am 4. Oktober: Reichweite nur über Inhalte und Google, keine
Presse, keine Foren, keine Seite „Über Zählora“; als Nächstes diese Seite.
Festgehalten in `05-roadmap.md`.

- **Der Vergleich** nimmt Jahresverbrauch, Personenzahl (1 bis 5+), Wohnung
  oder Haus und Warmwasser mit oder ohne Strom und nennt die Klasse A bis G
  mit der Einordnung des Stromspiegels (gering, niedrig, mittel, hoch, sehr
  hoch), dazu was in diesem Haushalt sparsam und was mittel wäre und wie viele
  Kilowattstunden bis zur nächsten besseren Klasse fehlen. Eine Skala A bis G
  zeigt die eigene Stufe.
- **Die Grenzen sind abgeschrieben, nicht geschätzt**: aus der Tabelle des
  Stromspiegels für Deutschland 2025 (co2online, 57.117 Verbrauchsdaten),
  alle 120 Grenzwerte. Die Tabelle „Was mittel ist“ auf derselben Seite wird
  in `check-website.mjs` gegen die Daten des Rechners geprüft, dazu sieben
  Proben an Klassengrenzen („bis 1.700“ gehört noch zu C).
- **Wann der Vergleich nicht passt**, steht auf der Seite: Wärmepumpe,
  Stromheizung, E-Auto (laut co2online kein sinnvoller Vergleich), PV-Anlage
  (eigener Stromspiegel seit Februar 2026), ein geändertes Jahr.
- Der Hinweis zur App verspricht, was sie kann: denselben Monat im Vorjahr
  danebenlegen. Einen Vergleich mit dem Stromspiegel hat die App nicht, und
  das steht dort auch nicht.
- Startseite: Die Karte „Ist mein Stromverbrauch normal?“ ersetzt die
  Umzugskarte; das Protokoll steht als Verweis darunter. Ratgeber,
  Verbrauchsrechner, Sitemap und Zählung kennen die Seite.

---

## 0.120.3 — 2026-10-04

**Keine doppelten Rechner mehr, und die Rechnerseiten stehen mittig.**

Der Gründer am 4. Oktober: „das sieht nicht professionell aus und es sind
doppelte Rechner jetzt da". Beides stimmte, und beides kam aus 0.120.0:

- **Die Startseite hatte zwei Rechnerabschnitte.** „Nachrechnen, auch ohne
  die App“ gab es schon; 0.120.0 setzte „Erst mal nachrechnen, ohne App“
  daneben, statt den vorhandenen zu erweitern. Der zweite ist wieder weg, der
  erste trägt jetzt die Stromkostenkarte, vier Karten in einer Reihe. Eine
  Prüfung zählt jetzt, ob ein Rechner auf der Startseite mehr als eine Karte
  hat.
- **Stromkosten und Abschlag rechneten dasselbe.** Beide nahmen Verbrauch,
  Arbeitspreis und Grundpreis und gaben die Kosten im Jahr aus. Jetzt ist es
  ein Rechner, „Stromkosten und Abschlag berechnen“, mit dem Abschlag als
  freiwilligem Feld. Die Abschnitte der alten Seite („Warum der Abschlag oft
  zu hoch angesetzt ist“, „Was du brauchst, um es zu belegen“) sind
  mitgezogen. `abschlag-zu-hoch.html` leitet mit 301 auf den Abschnitt
  `#abschlag`, auf jeder Adresse. Die Abschlagsproben von vorher rechnen
  unverändert, jetzt im neuen Rechner.
- **Der Hinweis zur App stand zweimal.** Unter dem Rechner und weiter unten
  als Absatz, fast gleich formuliert. Die Absätze auf der Verbrauchs- und
  der Gasseite sind weg; der Kasten trägt ihren Inhalt.
- **Die Rechnerseiten klebten links**, auf einem breiten Bildschirm blieb die
  rechte Hälfte leer. Rechner, Gas, Verbrauch und Umzug stehen jetzt in einer
  Spalte von 760 Punkten in der Mitte, und Felder stehen höchstens zu zweit
  nebeneinander.

---

## 0.120.2 — 2026-10-04

**Fassung 1.4 ist bei Apple eingereicht, mit Bau 39.** Um 14:30 UTC,
Zustand `WAITING_FOR_REVIEW`. Eingetragen in `12-auslieferung.md`.

---

## 0.120.1 — 2026-10-04

**Versionshinweise für 1.4, und 1.4 geht zu Apple, mit Bau 39.**

Der Gründer am 4. Oktober: „ok ja“. Fassung 1.4 bringt den Rundgang. Seit
Bau 39 (0.119.1) hat sich an `App/`, `Packages/` und `Widget/` nichts
geändert. Die Hinweise in `09-appstore.md` erzählen, was man am Zähler merkt.

---

## 0.120.0 — 2026-10-04

**Website, Phase 1: Startseite besser erklärt, Rechner als Weg zur App, und
ein neuer Rechner für Stromkosten.**

Auftrag des Gründers vom 4. Oktober: Zählora für neue Besucher in fünf
Sekunden verständlich machen und über kostenlose Rechner bei Google
auffindbar werden, ohne die Seite neu zu erfinden. Farben, Logo, Aufbau,
Bilder, Ton und alle bisherigen Texte bleiben.

**Startseite**
- Über der Überschrift steht jetzt, was Zählora ist: „Die Zählerstand-App für
  iPhone und iPad“. Der Satz „Einmal im Monat ablesen. Den Rest des Jahres
  Bescheid wissen.“ bleibt die Überschrift.
- Bei den Zusagen unter dem Knopf steht zusätzlich „Kein Abo“.
- Neuer Abschnitt „Erst mal nachrechnen, ohne App“ mit den vier Rechnern und
  dem Übergabeprotokoll, vor „Was zuletzt dazugekommen ist“.
- Beschreibung für Suchmaschinen: App, Wärme, Kosten und „ohne Abo“ ergänzt.

**Neuer Rechner `stromkosten-berechnen.html`**
- Zwei Wege per Umschalter: Jahresverbrauch oder zwei Zählerstände mit Datum.
- Ergebnis: Kosten im Jahr oder im Zeitraum, im Monat oder am Tag, Preis je
  kWh mit Grundpreis, Anteil des Grundpreises.
- Grundpreis taggenau wie in der App (`CostEngine`: Monatspreis × 12 durch
  die Tage des Jahres). Hochgerechnetes trägt ein ≈. Was der Rechner nicht
  weiß (Winter, Boni, Preisänderungen, zwei Tarife), steht auf der Seite.
- Acht Rechenproben in `check-website.mjs`, von Hand nachgerechnet.

**Weg vom Rechner zur App**
- Unter allen vier Rechnern ein Hinweis „Nicht jedes Mal neu rechnen“ mit
  Knopf in den App Store und dem Preis dessen, was die App dafür braucht
  (Kosten und Gasumrechnung: „Kosten und Preise“, 1,99 €).
- Verbrauchs- und Abschlagsrechner verweisen auf den Stromkostenrechner und
  umgekehrt. Ratgeber und Sitemap kennen die neue Seite.

**Prüfungen**: Die Höhenprüfungen zählen nur sichtbare Felder, die
Seitenliste kennt die neue Seite, und der Umschalter nutzt kein `inset`
(Safari vor iOS 14.5).

---

## 0.119.5 — 2026-10-04

**Fassung 1.3 ist im App Store**, seit 3. Oktober 19:06 UTC, mit Bau 38.

Startseite: neuer Eintrag unter „Was zuletzt dazugekommen ist“.
`entwicklung.html`: „Direkt zum Ziffernblock“ von „Im Test“ zu „Fassung 1.3“.
Nachgetragen in `12-auslieferung.md`, `05-roadmap.md` und `06-uebergabe.md`.

---

## 0.119.4 — 2026-10-03

**Die Roadmap bis Januar, mit dem Gründer ausgearbeitet.**

Ziel bis Januar: mehr neue Nutzer. Danach 1.5 Import aus einer Tabelle
(4. November), 1.6 und 1.7 die Kamera, die den Zählerstand vorschlägt (eigener
Kauf 0,99 €, im Bündel enthalten), 1.8 Jahreswechsel mit In-App-Ereignis im
App Store, 1.9 Puffer. Neben jeder Fassung: neue Bilder im Laden mit A/B-Test,
eine Ratgeberseite je Woche, und vor 1.5 die Zahlen aus App Store Connect.
Abrechnung prüfen, Heizperiode und gemeinsamer Haushalt stehen unter
„Später". Wie die Kamera gebaut und geprüft wird, steht in `05-roadmap.md`.

---

## 0.119.3 — 2026-10-03

**Die Rechner und das Übergabeprotokoll, neu gestaltet.**

Der Gründer am 3. Oktober: Der Rechner „sieht in der Darstellung noch nicht
professionell aus und hat verschiedene Größen der Boxen", das Protokoll
„sieht nicht gut aus". Beides stimmte, gemessen an Bildern in drei Breiten:

| Was | Vorher | Jetzt |
|---|---|---|
| Felder | Auswahl 48 px, Zahl 52 px, Datum 55 px | jedes Feld 48 px, in einer gemeinsamen Hülle |
| Einheit | am Namen darüber („Arbeitspreis in ct/kWh“) | im Feld, rechts und leise |
| Verbrauchsrechner | Datum in der anderen Spalte als sein Stand | „Früherer Stand“ und „Heutiger Stand“ als Gruppen, Stand und Datum nebeneinander |
| Ergebnis | ein Absatz unter einer Linie | eigene Fläche als Fuß des Rechners |
| Kacheln | vierte allein in einer neuen Reihe, jede so hoch wie ihr Text, „2.702 / kWh“ umgebrochen | Hauptzahl in eigener Zeile, die übrigen gleich hoch in einer Reihe, auf dem Telefon als Zeilen mit Zahl rechts |
| Protokoll | Tabelle an der linken Kante, ohne Kopf | ein Blatt auf einer Fläche: Kopf mit Titel, Linien zum Ausfüllen, Einheiten je Zähler, Feld für Bemerkungen, Platz über den Unterschriften; gedruckt auf A4 ohne Fläche und Schatten |

Neue Prüfungen in `check-website.mjs`, breit und schmal: alle Felder gleich
hoch, Kacheln einer Reihe gleich hoch, keine Zahl bricht um, die
Nebenkacheln teilen sich eine Reihe, und die Zählertabelle passt auf dem
Telefon in die Breite. WebKit fand bei 300 % Textgröße noch einen Überlauf
von 11 Pixeln im Kopf des Blatts (ein Rasterfeld ohne `minmax(0, …)`).

---

## 0.119.2 — 2026-10-03

**Der Rundgang steht in TestFlight, Bau 39.**

CI-Lauf 37120751434 grün auf iPhone und iPad, TestFlight-Lauf 37123997029:
„Bau 39: VALID“, Testhinweise eingetragen. Auf `entwicklung.html` steht er als
„Im Test“: „Einmal rum, alles abgelesen“. Eingetragen in
`12-auslieferung.md`, `05-roadmap.md` und `06-uebergabe.md`.

---

## 0.119.1 — 2026-10-03

**Eine Oberflächenprüfung kennt den neuen Knopf.**

Lauf 37108033267 auf dem Mac: App gebaut, 46 von 47 Prüfungen grün, darunter
die neue für den Rundgang. Gefallen ist
`testCreatingADualTariffMeterAsksForBothNumbers`: Sie legt einen Zähler neben
die Beispieldaten, in denen Gas fällig ist, und suchte beim letzten Zählwerk
genau „Sichern“. Dort steht jetzt „Sichern, weiter mit Gas“. Die Prüfung
sucht den Anfang, wie die für zwei Zählwerke. Ein Prüffehler, kein
Produktfehler.

---

## 0.119.0 — 2026-10-03

**Der Rundgang: Nach dem Sichern geht es mit dem nächsten fälligen Zähler
weiter.** Das Stück für Fassung 1.4.

Der Gründer am 3. Oktober: „ja mach". Wer am Monatsanfang abliest, liest meist
alles ab, und bis hierher hieß das je Zähler: Blatt zu, Karte suchen, „Stand
eintragen", Blatt auf. Jetzt bleibt das Blatt offen.

| Wo | Was man sieht |
|---|---|
| Knopf beim letzten Zählwerk | „Sichern, weiter mit Gas“, solange danach ein fälliger Zähler kommt |
| Nach dem Sichern | derselbe Bogen mit dem nächsten Zähler, oben „Strom gesichert“ |
| Links oben | „Fertig“ nach der ersten Ablesung, vorher „Abbrechen“ |
| Unter dem Knopf | „Überspringen“, solange noch einer kommt |
| Ohne weiteren fälligen Zähler | alles wie bisher: „Sichern“, und das Blatt ist zu |

- **`PulseCore.ReadingRound`**: welche Zähler in welcher Reihenfolge kommen.
  Die der Übersicht, ab dem Zähler, mit dem es anfing, im Kreis weiter, nur
  fällige, nach derselben Regel wie Karte, Widget und Erinnerung. Festgelegt
  beim ersten Tipp; wer unterwegs fällig wird, kommt nicht dazu. Acht neue
  Prüfungen.
- **`App/Rundgang.swift`**: die Hülle um den Ziffernblock, an beiden Stellen,
  an denen er aufgeht (Übersicht und von außen, also Erinnerung, Widget,
  Siri). Je Zähler ein frischer Ziffernblock; Erscheinen und Verschwinden
  hängen an der Hülle, sonst meldete jeder Wechsel ein Schließen.
- **Die Bewertungsfrage wartet, bis das Blatt zu ist.** Apples Blatt über dem
  Ziffernblock für Wasser hielte genau den auf, der am Zähler steht.
- **Klick-Dummy** mit derselben Regel (`rundgang()`), dazu 17 Prüfungen im
  Abschnitt „Rundgang“: Reihenfolge, Knopf, Bestätigung, Überspringen, Ende,
  und dass Ändern einer Ablesung keinen Rundgang startet.
- **Oberflächenprüfung** `testTheRoundContinuesWithTheNextDueMeter`: Strom mit
  zwei Zählwerken, dann Gas, dann „Fertig“. In den Beispieldaten ist an jedem
  Tag des Monats nur Gas fällig, die Prüfung hängt also nicht am Datum.
- Prinzip 2 bleibt gemessen: Folge-Ablesung in drei Berührungen gesichert.

---

## 0.118.14 — 2026-10-03

**Fassung 1.3 ist bei Apple eingereicht, mit Bau 38.**

Um 07:35 UTC, Zustand `WAITING_FOR_REVIEW`. Eingetragen in
`12-auslieferung.md`.

---

## 0.118.13 — 2026-10-03

**Die Datenschutz-Adresse bei Apple zieht mit auf `zaehlora.de`.**

Beim Füllen von 1.3 lehnte Apple Name, Untertitel, Datenschutz-Adresse,
Kategorien und Altersfreigabe mit 409 ab. Der Grund: Mit einer Fassung im
Laden hat die App zwei Einträge, den gesperrten der laufenden Fassung und
einen offenen für die nächste. `asc-einreichung.py` nahm den ersten der Liste.
Jetzt nimmt es den offenen.

---

## 0.118.12 — 2026-10-03

**Versionshinweise für 1.3, und 1.3 geht schon heute zu Apple.**

Der Gründer am 3. Oktober: „wir können auch schon heute das nächste
releasen". Also nicht erst am Mittwoch, und mit Bau 38: Seit dessen Stand
(0.118.1) hat sich an `App/`, `Packages/` und `Widget/` nichts geändert. Die
Hinweise in `09-appstore.md` erzählen, was ein Nutzer merkt: Erinnerung und
Sperrbildschirm öffnen den Ziffernblock, Siri ebenso, die Tabelle nennt ihre
Einheit, und große Schrift passt wieder. Die Bewertungsfrage steht absichtlich
nicht darin.

---

## 0.118.11 — 2026-10-03

**Die Search Console kennt `zaehlora.de`.**

Der Gründer hat die Domain als Property angelegt, und Google hat sie über
Cloudflare selbst bestätigt: Der TXT-Eintrag kam ohne Umweg über den Chat in
die Zone. `docs/13-zugaenge.md` nennt diesen kürzeren Weg und warnt davor, den
Eintrag zu löschen. Offen bleibt das Dienstkonto, damit der Wochenbericht die
Google-Zahlen liest.

---

## 0.118.10 — 2026-10-03

**Die Website steht unter `zaehlora.de`.**

Cloudflare hat die Domain am Morgen freigegeben. Jede Seite nennt jetzt
`https://zaehlora.de` als ihre Adresse: `canonical`, Vorschaubild, Sitemap,
`robots.txt` und die strukturierten Daten für Google. `zaehlora.pages.dev` und
`www.zaehlora.de` leiten mit 301 weiter, samt Pfad; `pulsemeter.pages.dev`
zeigt ebenfalls direkt auf die neue Adresse.

- Die Weiterleitung steckt in derselben Funktion wie die Zählung und wird in
  `check-website.mjs` geprüft, nach dem Hochladen auch an der echten Seite.
  Vorschauadressen leiten nicht weiter.
- Die Einreichung trägt bei Apple `zaehlora.de/datenschutz` und
  `zaehlora.de/hilfe` ein, IndexNow meldet die neue Adresse.
- Die Search Console ist auf eine Domain-Property umgestellt. „Domain
  einrichten“ nimmt den Bestätigungscode an und schreibt ihn als TXT-Eintrag
  zu Cloudflare.
- `domain-setzen.sh` ersetzt jetzt jede volle Adresse in den Seiten. Vorher
  hätte es die strukturierten Daten auf der alten stehen lassen.
- `check-strings.py` vergleicht die Adresse mit der Prüfung in `website.yml`
  statt mit dem Projektnamen bei Cloudflare.

---

## 0.118.9 — 2026-10-03

**Ein Ablauf, der die Cloudflare- und netcup-Schlüssel in ein anderes eigenes
Projekt kopiert.**

Der Gründer braucht dieselben Schlüssel im Schwesterprojekt, kennt die Werte
nicht mehr und will keine neuen anlegen. GitHub zeigt ein Geheimnis nie wieder
an, ein Lauf kann es aber lesen. „Geheimnisse weitergeben" liest fünf davon
und legt sie versiegelt im Ziel ab. Dafür kann `gh-geheimnis.py` jetzt in ein
anderes Repository schreiben und nimmt den Wert aus der Umgebung statt aus
der Befehlszeile. Anleitung in `docs/13-zugaenge.md`, Punkt 8.

---

## 0.118.8 — 2026-10-03

**„Domain einrichten" stößt die Prüfung bei Cloudflare selbst an.**

Seit dem Morgen nennt die DENIC für `zaehlora.de` die Nameserver von
Cloudflare. Cloudflare sieht aber nur in Abständen nach, die Zone blieb auf
„pending", und die Zusammenfassung schickte den Gründer ein zweites Mal zu
netcup. Jetzt fragt der Ablauf, welche Nameserver die Domain gerade hat. Stimmen
sie schon, ruft er Cloudflares Aktivierungsprüfung auf und sagt, dass bei
netcup nichts mehr zu tun ist.

---

## 0.118.7 — 2026-10-02

**Die Anleitung für netcup führt über ein Nameserver-Set.**

Im Reiter „Nameserver" einer neu registrierten Domain gibt es bei netcup kein
Eingabefeld, nur eine Auswahl fertiger Sets. Die Zusammenfassung von „Domain
einrichten" schickte direkt dorthin, und der Gründer stand vor einem Formular
ohne Felder. Jetzt steht dort zuerst „Nameserver Set erstellen", dann die
Auswahl an der Domain; dasselbe in `docs/13-zugaenge.md` und im Baukasten.

---

## 0.118.6 — 2026-10-01

**„Domain einrichten" findet den netcup-Schlüssel unter `NETCUP_API`.**

Der erste Lauf hat bei Cloudflare alles eingerichtet: Zone `zaehlora.de`
(wartet auf die Nameserver `rita.ns.cloudflare.com` und
`rudy.ns.cloudflare.com`), beide CNAMEs, beide Namen am Pages-Projekt. Bei
netcup fand er nichts, weil der Schlüssel unter einem Namen lag, den er nicht
probierte. Für die Anmeldung verlangt netcup außerdem Kundennummer und
API-Passwort; ohne die bleibt der Weg von Hand.

---

## 0.118.5 — 2026-10-01

**Ein Ablauf, der `zaehlora.de` an die Website hängt.**

Der Gründer hat `zaehlora.de` bei netcup gekauft und einen netcup-Schlüssel
hinterlegt. `domain.yml` mit `scripts/domain-einrichten.py` legt die Zone bei
Cloudflare an, setzt für die Domain und `www` je einen CNAME auf
`zaehlora.pages.dev` (über Cloudflare geleitet; an der Wurzel löst Cloudflare
ihn selbst auf, was netcups DNS nicht kann), entfernt Platzhalter-Einträge und
hängt beide Namen an das Pages-Projekt. Danach versucht er bei netcup, die
Nameserver auf Cloudflare umzustellen. Lehnt netcup ab, schreibt er die zwei
Namen in die Zusammenfassung. Jeder Schritt sieht zuerst nach, ob er schon
erledigt ist; der Ablauf darf also auch zum Nachsehen laufen.

Die Adressen in den Seiten stellt er absichtlich nicht um. Das macht
`domain-setzen.sh`, erst wenn die Domain antwortet.

`13-zugaenge.md` Punkt 7 und `06-uebergabe.md` nennen, was dafür noch fehlt.

---

## 0.118.4 — 2026-09-30

**Der Wochenbericht liest die Zählung.**

Der Gründer hat den Leseschlüssel `CLOUDFLARE_STATISTIK_TOKEN` hinterlegt.
„Website-Zahlen" von Hand gestartet: Die Abfrage an Cloudflare geht durch,
und die Tabellen stehen in der Zusammenfassung. In den ersten Stunden nach dem
Einschalten: drei Aufrufe unbekannter Adressen (404), direkt, von einem
Rechner in den USA, dazu zwei Bots. Das sind Abtaster, die nach üblichen
Adressen suchen, und genau dafür zählt eine unbekannte Adresse als „404"
statt mit ihrem Namen.

Offen beim Gründer: Search Console, Google-Dienstkonto,
App-Store-Berichtsschlüssel und die Anbieterkennung (`docs/13-zugaenge.md`).

---

## 0.118.3 — 2026-09-30

**Die Website zählt.**

Der Gründer hat Analytics Engine eingeschaltet und dabei den Datensatz
`zaehlora_aufrufe` mit der Bindung `ZAEHLUNG` angelegt, genau wie in
`website-paket.sh`. Danach „Website veröffentlichen" von Hand angestoßen:
mit Zählung hochgeladen, Rückfall übersprungen, und die Prüfung an der echten
Seite meldet `x-zaehlung: ohne-personenbezug` und alle Sicherheitsangaben.
Damit stimmt auch die Datenschutzerklärung, die die Zählung seit 0.117.5
beschreibt.

Offen für den Wochenbericht bleibt der Leseschlüssel (`docs/13-zugaenge.md`,
Punkt 2). Gezählt wird ab jetzt trotzdem, und Cloudflare hebt die Zeilen drei
Monate auf.

---

## 0.118.2 — 2026-09-29

**Bau 38 ist in TestFlight, und die Entwicklungsseite sagt es.**

Nach der Regel „Wie eine Zeile nach außen wandert" (`05-roadmap.md`): Steht
eine Fassung in TestFlight, bekommt `entwicklung.html` eine Zeile „Im Test".
Sie nennt, was jemand davon merkt: Erinnerung, Feld am Sperrbildschirm und
Siri öffnen den Ziffernblock des richtigen Zählers, und mit großer Schrift
bleibt jede Zahl ganz. Die Bewertungsfrage steht dort nicht; sie ist keine
Funktion, auf die jemand wartet.

Bau 38 (0.118.1) im Auslieferungsprotokoll nachgetragen.

Dabei gefunden: Seit 0.117.8 prüft `pruefen.sh` die Website in Chromium und
WebKit gleichzeitig, und beide bauten die Auslieferung in denselben Ordner.
Der eine räumte weg, was der andere gerade kopierte („cp: cannot create
directory … File exists"). Jetzt ein Ordner je Engine.

Kein App-Bau: Das ändert nur Website, Prüfskripte und Dokumente.

---

## 0.118.1 — 2026-09-28

**Die Tabelle im Verlauf nennt ihre Einheit.**

Vorgeschlagen am 26. September, vom Gründer am 28. mit „ok mach" bestätigt.
In der Tabelle stand „290", nicht „290 kWh", in jeder Schriftgröße, und
nirgends auf dem Schirm stand, was die Zahl misst. Der Klick-Dummy sagte es in
einem Satz unter der Tabelle; nach `selbstsprechend` gehört es in die
Beschriftung.

- App: unter „Verbrauch" im Kopf klein „in kWh" (oder m³), ohne die
  Versalien des Kopfes, sonst stünde dort „KWH". Gestapelt in großer Schrift
  unter „Verbrauch je Monat". Bei Kosten nicht, dort steht das Euro an jeder
  Zahl.
- Klick-Dummy: dieselbe Zeile im Kopf der Monats- und Quartalstabelle, der
  Satz darunter ist weg.
- Prüfungen: drei im Klick-Dummy (Einheit im Kopf, nicht in Versalien, kein
  Nachsatz), eine in `testHistoryTableSwitchesToCosts`.

---

## 0.118.0 — 2026-09-28

**Siri öffnet den Ziffernblock, und nach der dritten Ablesung fragt die App
einmal nach einer Bewertung.** Die beiden offenen Stücke von 1.3.

Der Gründer am 28. September: „mache die nächsten feature fertig".

### Siri

„Zählerstand in Zählora eintragen", „Zählora ablesen" oder „Strom in Zählora
ablesen" öffnen den Ziffernblock, ohne dass jemand einen Kurzbefehl anlegt.
Mit Zählername genau für diesen, ohne für den, der am längsten auf eine
Ablesung wartet. Dieselben Sätze stehen in der Kurzbefehle-App.

- `App/Kurzbefehle.swift`: ein App Intent `ZaehlerstandEintragen` mit
  optionalem Zähler, die Zähler als `AppEntity` aus der Datei des Widgets, und
  die Sätze als `AppShortcutsProvider`.
- **Kein vierter Weg.** Siri setzt denselben Wunsch in den `Wegweiser` wie der
  Tipp auf eine Erinnerung. Welcher Zähler, was bei einem gelöschten, wie ein
  kalter Start behandelt wird: an einer Stelle gelöst und geprüft.
- **Nie die Zahl selbst.** Eine gesprochene Zahl umginge die Rückfrage vor dem
  Sichern, wie schon bei der Erinnerung.
- Die App meldet Siri nach jedem Laden der Übersicht die Zählernamen, damit
  ein umbenannter Zähler auch für Siri neu heißt.
- `project.yml`: Deutsch als Entwicklungssprache. XcodeGen setzt sonst
  Englisch, und die Sätze gälten als englische.

### Bewertungsfrage

Einmal, nach der dritten Ablesung, die jemand selbst im Ziffernblock
gesichert hat, anderthalb Sekunden später, wenn der Ziffernblock zu ist und
der neue Verbrauch dasteht. Beispieldaten, ein Zählerwechsel und das Ändern
einer alten Ablesung zählen nicht. Wer gefragt wurde, wird nicht wieder
gefragt. Ob das Blatt erscheint, entscheidet iOS (höchstens dreimal im Jahr);
**in TestFlight zeigt iOS es nie**, dort ist es also nicht zu sehen.

- Die Regel in `PulseCore` (`ReviewPrompt`) mit vier Prüfungen, das Zählen in
  `App/Bewertungsfrage.swift` über `UserDefaults`, je Gerät und nicht über
  iCloud gespiegelt. In Oberflächenprüfungen und Bildschirmfotos nie.
- Der Klick-Dummy zeigt das Blatt nachgebaut, mit Schleier; sechs neue
  Prüfungen in `check-prototype.mjs` (nicht nach der ersten und zweiten, erst
  nach dem Schließen, einmal, „Nicht jetzt" schließt, nie wieder).

### Übergabe

`06-uebergabe.md` trägt den laufenden Stand vom 28. September, darunter die
sechs offenen Zugänge beim Gründer und der Vorschlag zur Einheit in der
Tabelle.

---

## 0.117.8 — 2026-09-26

**Die Website hält 300 % Textgröße auch in Safari, und `pruefen.sh` prüft in
WebKit mit.**

Die CI-Läufe 457 bis 461 waren rot, alle am selben Schritt „Website in WebKit
prüfen": Bei 300 % Textgröße liefen „Verbrauch berechnen" 9 und „Zählerstand
beim Umzug" 2 Pixel über. Chromium zeigte beides nicht, und `pruefen.sh`
prüfte bis hierher nur in Chromium.

- Safari zeichnet das Innere eines Datumsfelds mit eigener Breite, 142 Pixel
  in einem 101 Pixel breiten Feld. Jetzt `overflow: hidden` am Feld.
- „Protokoll drucken" blieb einzeilig 115 Pixel breit; unter 260 Pixeln darf
  er schmaler werden. Die Felder im Rechner nehmen dort 16 Pixel Schrift und
  weniger Innenabstand, damit das Datum ganz zu sehen bleibt.
- `pruefen.sh` prüft die Website zusätzlich in WebKit, wenn es installiert
  ist, und sagt in der Zusammenfassung, wenn nicht. 1194 Prüfungen in beiden.

---

## 0.117.7 — 2026-09-26

**Die Zahlen kommen von selbst, sobald ein Schlüssel da ist.**

Der Gründer am 26. September: „übernimm du alles soweit es geht mit
automatisierung und key", und für den Rest direkte Links.

- `docs/13-zugaenge.md`: sechs Dinge, die nur der Kontoinhaber anlegen kann,
  je mit direktem Link und dem, was danach von allein passiert.
- „Zahlen" (App Store Connect) nimmt einen Berichtsschlüssel
  `ASC_BERICHT_KEY_ID`/`ASC_BERICHT_KEY_P8`, sobald es ihn gibt. Der
  vorhandene darf keine Berichte lesen (403 seit dem 5. September). Beim
  ersten erfolgreichen Lauf fordert er die Vergangenheit gleich mit an, ohne
  dass jemand an den Schalter denken muss.
- „Website-Zahlen" versucht es für Cloudflare zuerst mit dem vorhandenen
  Schlüssel und meldet, wenn ein eigener nötig ist. Neu darin: Google.
  `scripts/gsc-zahlen.py` liest über ein Dienstkonto Suchbegriffe,
  Einblendungen, Klicks und Position je Seite und meldet bei jedem Lauf die
  Sitemap an.
- Beide Berichtsschritte bleiben grün, wenn ein Schlüssel fehlt, und sagen,
  welcher.

---

## 0.117.6 — 2026-09-26

**Was die ersten Bilder in größter Schrift noch zeigten, und eine Website, die
nicht an ihrer Zählung hängt.**

Aus Lauf 455 (0.117.3), dem ersten mit Bildern vom iPhone SE (iOS 18.5) und
iPad mini:

- **Tabelle im Verlauf, iPhone SE, größte Schrift:** Der Spaltenkopf stand als
  „VER-" über „BRAUC" über „H". Gestapelt gibt es keine Spalten mehr; der Kopf
  heißt dann „Verbrauch je Monat" (oder Quartal, Jahr, Kosten).
- **Übersicht, iPad, größte Schrift:** Zeitraum, Zahl und Linie standen
  eingerückt, weil die Karte den gestapelten Block mittig setzte. Jetzt bündig.
- Die Randprüfung wartete auf die Taste „7". In größter Schrift passen auf dem
  iPad nur drei Tasten auf den Schirm, und das Raster legt die übrigen erst
  beim Blättern an; sie fiel deshalb auf beiden Geräten, obwohl der
  Ziffernblock dastand. Sie wartet jetzt auf die „1".

Unverändert rot auf dem iPad: `testCapturingBothDirectionsInOneGo` einmal in
Lauf 456, auf dem iPhone im selben Lauf grün. Noch nicht eingeordnet; der
nächste Lauf zeigt, ob es wiederkommt.

Website: Das Hochladen mit Zählung scheiterte an „You need to enable Analytics
Engine", einem Schalter im Cloudflare-Konto, den kein Token umlegen kann. Die
Seite blieb dabei auf dem vorigen Stand online. Scheitert es künftig, geht
sie ohne Zählung hoch, und der Lauf nennt den fehlenden Schalter.

---

## 0.117.5 — 2026-09-26

**Die Website zählt ihre Aufrufe, auf dem Server und ohne Personenbezug.**

Der Gründer am 26. September: „so haben wir aktuell wirklich 0 transparenz
für seitenaufrufe der webseite wie die erreicht wird." Entschieden, mit
„ok machen wir", für drei Wege, keiner davon im Browser:

- **Zählung auf dem Server** (`docs/website-server/_middleware.js`, eine
  Cloudflare Pages Function). Sie schreibt je Seitenaufruf fünf grobe Angaben
  in Cloudflares Workers Analytics Engine: Seite, Name der Herkunftsseite,
  Land, Geräteart (Telefon, Tablet, Rechner oder Bot) und ein selbst gesetztes
  `?von=`. Keine IP-Adresse, keine Browserkennung, keine Suchanfrage, kein
  Cookie, kein Skript. Nach drei Monaten löscht Cloudflare. Scheitert die
  Zählung, wird die Seite trotzdem ausgeliefert. Bilder, Stylesheet und
  Symbole laufen über `_routes.json` an ihr vorbei.
- **Wochenbericht** `website-zahlen.yml` mit `scripts/website-zahlen.py`:
  Aufrufe je Tag, je Seite, Herkunft, Quelle, Gerät und Land. Braucht einen
  eigenen Lese-Schlüssel (`CLOUDFLARE_STATISTIK_TOKEN`, nur „Account
  Analytics: Read"); Anleitung in `docs/website/CLOUDFLARE.md`.
- **Kampagne am Laden-Knopf:** `website-fertig.sh` hängt `pt` und `ct` an,
  sobald die Anbieterkennung in `website.yml` steht. Bis dahin bleibt der
  Knopf, wie er war.

Die Datenschutzerklärung beschreibt die Zählung in einem eigenen Abschnitt.
„Kein Analysewerkzeug" heißt dort jetzt genauer: keines im Browser, nichts
auf dem Gerät gespeichert oder ausgelesen. Die Startseite („keine Cookies,
keine Zählpixel, keine fremden Schriftarten") bleibt wahr und unverändert.
`10-sichtbarkeit.md` 3.5 hieß „Keine Besucherzählung" und ist umgeschrieben.

`website-paket.sh` baut das Paket aus Seiten, Funktion und `wrangler.toml`;
`website.yml` lädt es hoch und prüft danach an der echten Seite, dass Seiten
durch die Zählung laufen und ihre Sicherheitsangaben behalten.
`check-website.mjs` ruft die Funktion auf wie Cloudflare und liest mit, was
sie schreibt: 15 Prüfungen, darunter keine IP-Adresse in der Zeile, keine im
Quelltext, und die Datenschutzerklärung nennt, was gezählt wird. Gegenprobe:
Mit gespeicherter IP-Adresse fallen vier davon.

Kein App-Bau: Das ändert nur Website, Abläufe und Dokumente.

---

## 0.117.4 — 2026-09-26

**Die Website hält die Textgröße in Safari bis 300 %, und die Randprüfung der
App läuft in jeder Schrift und auf dem iPad auch quer.**

Website: Über „aA" lässt sich in Safari jede Seite bis auf das Dreifache
vergrößern. Safari bricht sie dann um, als wäre der Bildschirm um diesen Faktor
schmaler, auf einem iPhone SE also 188 Pixel bei 200 % und 125 Pixel bei 300 %.
Bei 200 % lief bis hierher **jede** Seite 26 bis 82 Pixel über den Rand:

- Rasterspalten ohne Untergrenze (`minmax(248px, 1fr)`, die stille Spalte
  `auto`) blieben so breit wie ihr breitestes Wort. Jetzt `minmax(min(…,
  100%), 1fr)` und `minmax(0, 1fr)`.
- Eingabefelder behielten ihre eigene Breite von etwa zwanzig Zeichen.
- Die Mailadresse ließ sich nicht umbrechen.
- Die Tabelle auf „Entwicklung" blieb als Tabelle so breit wie ihr Inhalt.
- Unter 260 Pixeln gehen die Abstände zurück, Knöpfe und Schilder dürfen
  umbrechen, und der Rechner verliert seinen Rahmen. Zahlen brechen nicht um.
- „Zum Inhalt springen" war um feste 70 Pixel nach oben geschoben. In zwei
  Zeilen ist er 78 hoch und schaute als weißer Streifen über die Kopfleiste.
  Jetzt um die eigene Höhe.

`check-website.mjs` nimmt beide Textgrößen in die Geräteliste auf (zwölf
Geräte), prüft auf jedem, dass der Sprungverweis nicht ins Bild ragt, und dass
er mit der Tabulatortaste erscheint. 1179 Prüfungen.

App: Aus `testTheLargestTextStaysOnScreen` wird `testNoTextReachesPastTheEdge`.
Sie prüft fünf Schirme (dazu die Kaufseite) in normaler und größter Schrift,
auf dem iPad zusätzlich im Querformat, und sammelt alle Funde, statt beim
ersten abzubrechen.

---

## 0.117.3 — 2026-09-26

**Die App in größter Schrift auf iPad und iPhone: Zahlen brechen nicht mehr
um, und Karten stehen bündig.**

Zweiter Teil des Auftrags vom 26. September, die Kompatibilität „für
webseite wie auch app" sicherzustellen. Das vorhandene Bild der Übersicht in
größter Schrift zeigte auf dem iPad:

- **„1.9" über „58", „kW" über „h".** Die große Zahl brach in einer schmalen
  Karte mitten in den Ziffern um. Sie bleibt jetzt in einer Zeile und wird
  notfalls kleiner, die Einheit bleibt ganz.
- **„FÄL-" über „LIG".** Das Schild wird nicht mehr getrennt.
- **Karten versetzt**, auch in normaler Schrift: Das Raster setzte jede Karte
  in ihrer Zeile senkrecht mittig. Jetzt stehen alle oben bündig.
- **Zwei Spalten zu je 330 Punkt.** Die Mindestbreite wächst mit der Schrift,
  und bei großer Schrift wird aus dem Raster eine Spalte.

Bei den Größen für Bedienungshilfen (ab AX1) stehen außerdem untereinander,
was vorher nebeneinander zu eng war: Stand und Datum, Abschlag und Ergebnis,
die drei Kostenabschnitte, Zeitraum und Wert in der Tabelle im Verlauf. Die
kleine Linie auf der Karte steht dann unter der Zahl. Die Wertspalte der
Tabelle und die Zahlenfelder für Preise und den Zählerwechsel wachsen mit der
Schrift, statt fest 108, 110 und 130 Punkt zu haben.

Neue Prüfung `testTheLargestTextStaysOnScreen`: Sie läuft auf jedem Gerät der
CI und fragt auf Übersicht, Verlauf als Tabelle, Zählerliste und
Ziffernblock, ob in größter Schrift ein Text über den Rand reicht. Dazu drei
neue Bilder in großer Schrift (Verlauf als Tabelle, Ziffernblock,
Zählerliste), die ersten beiden auch vom iPhone SE und iPad mini. Der
Startschalter `-pulse-verlauf-tabelle` öffnet den Verlauf gleich als
Tabelle.

Der Klick-Dummy kennt keine Schriftgrößen und kein iPad-Raster. Er ändert
sich nur in der Versionsnummer.

---

## 0.117.2 — 2026-09-26

**Die Website auf allen Geräten geprüft, auch auf alten, und die App künftig
auch auf dem kleinsten iPhone und dem iPad mini.**

Vom Gründer am 26. September: prüfen, „ob das überall perfekt dargestellt
wird, auch für ältere Modelle und nicht nur die neuesten".

Website, gemessen über zehn Geräte vom iPhone SE der ersten Generation
(320 × 568) bis zum iPad Pro quer, in Chromium **und in WebKit**:

- **Kein Überlauf auf keinem Gerät.**
- **Ältere iPhones (iOS 15 und 16):** Die stehende Kopfleiste war dort
  durchsichtig, weil `color-mix()` erst ab iOS 16.2 geht. Jetzt steht vor
  jeder solchen Farbe eine einfache. Silbentrennung mit `-webkit-hyphens`
  (vor iOS 17 nötig), `inset` durch Einzelangaben ersetzt (vor iOS 14.5).
- **Kleine iPhones:** Die Kopfleiste stand mit zwei Zeilen 124 Punkte hoch und
  blieb stehen. Unter 560 Punkten scrollt sie jetzt mit.
- **Fingerbedienung:** Verweise im Fuß und im Pfad und die Mailadresse waren
  19 bis 23 Punkte hoch, jetzt 44. Mit Maus bleibt das Bild, wie es war.
- **Pfad** steht in WebKit bündig; vorher stand der letzte Eintrag versetzt.
- „Laden im" auf dem App-Store-Knopf von 11 auf 12 Pixel.

Prüfungen in `check-website.mjs`, bei jedem Lauf: zehn Geräte mit echter
Größe, Pixeldichte und Fingerbedienung, je Seite Überlauf, Schrift ab 12 px,
Ziele ab 44 px, Anteil einer stehenden Kopfleiste, bündiger Pfad; dazu ein
nachgestelltes altes Safari (Stylesheet ohne `color-mix()`), und eine
Zählung der Funktionen, die ältere Safari nicht kennen. Die CI prüft die
Website jetzt zusätzlich in WebKit (`PULSE_ENGINE=webkit`).

App: Die CI fotografiert zusätzlich ein **iPhone SE** und ein **iPad mini**,
jeweils mit dem ältesten iOS ab 18, das der Läufer mitbringt, und legt die
Bilder als `klein-…` und `ipad-mini-…` in den Zweig `screenshots`. `sim.sh`
legt die Geräte an, wenn sie fehlen; `run.sh` nimmt mit `PULSE_NUR` nur die
zehn Schirme, auf denen es eng werden kann.

## 0.117.1 — 2026-09-26

**Verbrauch zuerst, Datenschutz direkt dahinter, und Rechner, die man auf
einen Blick liest.**

Vom Gründer am 26. September: nicht nur Abschlag und Kosten, sondern
Transparenz über den tatsächlichen Verbrauch, „man unterschätzt, wie viele
nicht sagen können, was sie unterjährig verbrauchen". Stärker herausstellen,
dass wir keine Zählerstände tracken oder besitzen. Und bei den Rechnern nicht
zu viel Text, klare Benennungen.

Website:

- **Neuer Rechner „Was verbrauche ich eigentlich?"**: zwei Zählerstände mit
  Datum, heraus kommen Verbrauch, am Tag, im Monat und im Jahr. Für Strom,
  Gas und Wasser; bei Gas der Verweis aufs Umrechnen. Ein kleinerer neuer
  Stand oder ein falsches Datum ergibt einen Hinweis, keinen negativen
  Verbrauch.
- **Alle Rechner zeigen ihr Ergebnis als Kacheln**: Name, Zahl, Bezug.
  Gerechnetes mit ≈, Gemessenes ohne. Der Rechner steht direkt unter der
  Überschrift, Feldhinweise sind kurz, das doppelte Rechenbeispiel auf der
  Gasseite ist gestrichen. Das Einlesen von Zahlen steht in `rechner.js`, an
  einer Stelle statt in jeder Seite.
- **Startseite:** Der Kopf spricht vom Verbrauch („Die meisten erfahren einmal
  im Jahr, was sie verbraucht haben"), die erste Zusage heißt „Deine
  Zählerstände sehen wir nie". Der Abschnitt „Deine Zählerstände haben wir
  nicht" steht jetzt an zweiter Stelle, als einziger dunkel.
- **Vorschaubild zum Teilen** und Beschreibung mit derselben Botschaft.

Store:

- **Werbetext:** „Du siehst jeden Monat, was du an Strom, Gas und Wasser
  verbrauchst. Deine Zählerstände bleiben auf deinem Gerät, wir sehen sie nie."
- **Beschreibung** beginnt mit dem Verbrauch, der Abschnitt „Wir wissen nicht,
  wie viel Strom du verbrauchst" steht an zweiter Stelle. 3982 von 4000
  Zeichen. Wirksam mit 1.3.

Konzept: `docs/10-sichtbarkeit.md` hat einen neuen Abschnitt 0 mit der
Reihenfolge der drei Aussagen und den Regeln für die Rechner.

Prüfungen: Die Rechner werden über ihre Kacheln geprüft, nicht über Sätze;
neu sind der Verbrauchsrechner mit Zahlen und Fehlerfällen, höchstens fünf
Wörter je Feldhinweis und fünfzehn neben den Kacheln, der Rechner direkt
unter der Überschrift, und auf der Startseite die Reihenfolge Verbrauch vor
Datenschutz mit der Zusage ganz oben. 1159 Prüfpunkte.

## 0.117.0 — 2026-09-25

**Die Website für Google und die anderen Suchdienste, gemessen an der
ausgelieferten Seite.**

An der echten Seite nachgemessen, nicht am Quelltext, und dabei zwei ernste
Fehler gefunden:

- **Jede unbekannte Adresse lieferte die Startseite mit Status 200.**
  Cloudflare fällt ohne `404.html` auf die Startseite zurück; für Google
  sind das beliebig viele Kopien. Neu: eine Seite „Diese Seite gibt es nicht"
  mit `noindex`, die mit 404 antwortet und zur Startseite, zum Ratgeber und
  zur Hilfe führt.
- **Es gab kein Symbol als Datei.** `/favicon.ico` lieferte ebenfalls die
  Startseite; Google zeigt neben einem Treffer nur ein Symbol, das es als
  Datei holen kann. Neu: `favicon.ico`, `favicon.svg`, `apple-touch-icon.png`
  und `icon-512.png`, aus demselben Zeichen erzeugt.

Außerdem:

- **Ein Vorschaubild zum Teilen** in 1200 × 630 statt des hochkanten
  Telefonbilds, mit Maßen und Beschreibung.
- **Bilder bleiben eine Woche im Browser**, die unterhalb des ersten
  Bildschirms laden erst beim Scrollen, das erste zuerst.
- **Strukturierte Daten der Startseite** beschreiben Website, Herausgeber und
  App mit Verweis auf den App Store. Keine Sterne im Markup, solange es keine
  echten gibt.
- **Titel der Startseite:** „Zählora: die Zählerstand-App für Strom, Gas und
  Wasser".
- **Große Bildvorschau in den Suchergebnissen erlaubt**, jede Adresse in der
  Sitemap mit Datum.
- **IndexNow:** Nach jedem Veröffentlichen werden alle Adressen an Bing,
  Yandex und Seznam gemeldet, über Bing auch an DuckDuckGo und die Websuche
  von ChatGPT. Google nimmt IndexNow nicht an.
- **Verweise mit Sprungmarke** werden beim Ausliefern jetzt mit umgeschrieben.

Prüfungen: `check-website.mjs` läuft über einen kleinen Webserver statt über
`file://`, prüft Titel und Beschreibungen auf Doppel, kanonische Adressen,
Symbole in Format und Größe, das Vorschaubild in seinen echten Maßen, die
404-Seite, die Sitemap, die strukturierten Daten, das Ladeverhalten der
Bilder und den IndexNow-Schlüssel, und führt `website-fertig.sh` selbst aus,
um das Ergebnis anzusehen. `website.yml` misst nach jedem Veröffentlichen an
der echten Seite: 404 für eine unbekannte Adresse, das Symbol ein Bild, die
Bilder zwischengespeichert. 1001 Prüfpunkte; die Gegenprobe mit fünf
eingebauten Fehlern wurde fünfmal rot.

Offen beim Gründer: die Anmeldung in der Search Console
(`docs/10-sichtbarkeit.md`, Abschnitt 3.7).

## 0.116.9 — 2026-09-25

**„Alle Zahlen" nennt beim laufenden Abschnitt jetzt dieselbe Erwartung wie
das Diagramm.**

Der Gründer am Wasserzähler, erste Ablesung am 10. September: „bei wasser sehe
ich keinen forecast". Es gab ihn, im Diagramm: „6 m³ gemessen, ≈ 12 m³
erwartet, gleichmäßig aus dem bisherigen Tagesschnitt". In der Tabelle stand
beim September nur die 6 und „nur 10. bis 25. September". Zwei Ansichten
derselben Zahlen, eine mit Blick nach vorn, eine ohne.

- **App:** Unter der Zahl des laufenden Abschnitts steht „≈ 12 erwartet",
  vorgelesen als „voraussichtlich 12 m³". Es ist dieselbe `vorschau` wie im
  Diagramm, keine zweite Rechnung. Bei Kosten steht sie nicht, weil die
  Hochrechnung eine Menge ist.
- **Klick-Dummy:** Der laufende Monat zeigt in der Tabelle, was bisher
  gemessen ist, und darunter die Erwartung aus `monthForecast`. Vorher stand
  dort ein Strich.
- **Prüfungen:** `check-prototype.mjs` verlangt, dass Tabelle und Diagramm
  dieselbe Zahl nennen. Die Oberflächenprüfung der App liest die Erwartung
  aus der Leiste und sucht sie in „Alle Zahlen".

Dass beim Wasser gleichmäßig hochgerechnet wird, ist gewollt: Für Wasser gibt
es kein Jahresprofil, und der Verbrauch hängt kaum an der Jahreszeit. Nach
einem vollständigen eigenen Jahr rechnet Zählora mit dessen Verlauf.

## 0.116.8 — 2026-09-25

**Die Website, noch einmal mit den Augen eines Gestalters angesehen, und
sechs Fehler, die keine Prüfung gesehen hatte. Jeder hat jetzt eine.**

Gefunden auf den Bildschirmfotos, nicht in der Prüfung:

- **Rechts in jedem Telefonrahmen ein weißer Streifen.** Das Bild war 460
  Punkte breit, der Rahmen breiter. Jetzt füllt es ihn.
- **Die Telefone neben den Texten waren über 1000 Punkte hoch**, der Text
  daneben stand verloren in der Mitte. Jetzt höchstens 340 breit.
- **Die Bilder waren vom 2. September.** Im Bericht stand unten „PulseMeter",
  auf der Übersicht der 28. August. Neu: `scripts/website-bilder.sh` holt die
  aktuellen aus dem Zweig `screenshots`, in dem die CI sie ohnehin ablegt.
- **Die Felder im Rechner standen versetzt**, sobald der Hinweis neben einem
  Feld zwei Zeilen hatte.
- **Unter „Deine Daten" klebte der Absatz an den Karten.**
- **Die Unterseiten hatten eine andere Kopfleiste** als die Startseite, ohne
  Ratgeber und ohne Entwicklung. Jetzt überall dieselbe, mit Markierung der
  Seite, auf der man ist, und derselbe Fuß.

Überarbeitet:

- **Neuer Abschnitt auf der Startseite: „Nachrechnen, auch ohne die App"**,
  mit den zwei Rechnern und dem Umzugsprotokoll.
- **Karten, die woanders hinführen, sind als Ganzes anklickbar**, mit Art
  (Rechner, Anleitung und Vorlage) und einem „Zum Rechner".
- **Auf jeder Ratgeberseite steht der Pfad** „Zählora › Ratgeber › …" und
  unten „Weiterlesen" mit den anderen Seiten. Der Pfad sagt sichtbar dasselbe
  wie die strukturierten Daten; das verlangt Google.

Neue Prüfungen in `check-website.mjs`, sie laufen bei jedem
`pruefen.sh` und in der CI:

- jede Seite im Ordner steht in der Prüfliste und, außer dem Impressum, in der
  Sitemap
- strukturierte Daten sind gültiges JSON, der sichtbare Pfad gleicht dem im
  Markup, jeder Artikel ist von der Startseite und aus dem Ratgeber verlinkt
- dieselbe Kopfleiste auf jeder Seite, und sie zeigt, wo man ist
- nirgends „PulseMeter"
- die Rechner rechnen richtig, mit Zahlen: 2.702 kWh, 324,24 €, „1.267" als
  Tausend, 91,00 € im Monat, 468 € zu viel, Grundpreis im Monat; leere Felder
  und Buchstaben ergeben nie `NaN`
- Felder einer Reihe auf einer Höhe, jedes Feld und jeder Knopf mindestens
  44 Punkte hoch
- gedruckt wird nur das Protokoll, mit zwei Tabellen und drei Unterschriften
- jedes Bild füllt seinen Rahmen, kein Telefonbild höher als 800 px
- unter einem Kartenraster mindestens 24 px Luft, Ratgeberkarten sind Verweise

Gegenprobe: Die sechs alten Fehler wieder eingebaut, und die Prüfung ist an
allen sechs rot geworden. 862 Prüfpunkte statt 493.

## 0.116.7 — 2026-09-25

**Für Google: eine Seite zum Umzug, zwei Rechner und ein Ratgeber. Dazu die
ersten echten Zahlen aus App Store Connect.**

Die Zahlen, vom Gründer als Bildschirmfoto geschickt: 275 Impressionen,
52 Aufrufe der Produktseite, 10 Downloads in rund drei Wochen. Wer die App in
einer Liste sieht, tippt zu einem Fünftel; wer die Seite sieht, lädt zu einem
Fünftel. Es sehen sie nur kaum Leute, rund 13 am Tag. Der Engpass ist die
Reichweite, und das passt zum fehlenden Wort `zählerstand` im Schlagwortfeld.

Website:

- **Neu: „Zählerstände beim Umzug"** mit einem Übergabeprotokoll zum
  Ausdrucken. Gedruckt wird nur das Blatt, schwarz auf weiß, auch wenn der
  Schirm dunkel ist.
- **Die Gasseite rechnet jetzt**: Verbrauch, Zustandszahl, Brennwert und
  Preis eintippen, heraus kommen kWh und Euro, dazu, wie weit „mal zehn"
  danebenliegt. Dieselbe Formel wie `GasConversion.energy` in PulseCore.
- **Die Abschlagsseite rechnet jetzt**: welcher Abschlag passt und wie viel
  übers Jahr zu viel oder zu wenig vorausgezahlt wird. Grundpreis im Jahr
  oder im Monat. Zwei Satzfehler aus einer früheren Runde behoben, und das
  „schon im Oktober" ist raus.
- **Neu: „Ratgeber"** als Übersicht, verlinkt aus dem Kopf der Startseite und
  aus dem Fuß jeder Seite. Strukturierte Daten für Artikel und Brotkrumen auf
  allen Ratgeberseiten, Sitemap mit Datum.
- Beim Nachrechnen gefunden: „1.267" wurde als eins Komma zwei gelesen. Ein
  Punkt vor genau drei Ziffern gilt jetzt als Tausendertrenner.

Die Rechner rechnen im Browser; nichts wird gesendet oder gespeichert, und
`check-website.mjs` prüft weiter, dass keine Anfrage an einen fremden Server
geht.

Store:

- **Werbetext** vom Gründer freigegeben: „Du trägst deinen Zählerstand ein und
  siehst Monate vorher, ob dein Abschlag reicht. Ohne Abo, und deine Zahlen
  bleiben bei dir." `einreichung.yml` hat dafür den Schalter `werbetext`, der
  nur dieses Feld setzt; das geht auch an der Fassung, die im Laden steht.
- **Die Beschreibung beginnt mit dem, wonach bei Google gesucht wird**
  („Deine Zählerstände für Strom, Gas und Wasser an einem Ort"), wirksam mit
  1.3. Dafür fällt „Klingt selbstverständlich. Ist es nicht." weg; mit dem
  neuen Satz stand die Beschreibung bei 4040 von 4000 Zeichen, und
  `check-strings.py` hat es gemerkt.

## 0.116.6 — 2026-09-25

**Die Kaltstart-Prüfung nimmt jetzt den Weg, den ein Tipp aufs Widget nimmt.**

Lauf 442 zu 0.116.3: Die neue Prüfung mit laufender App ist grün. Die Adresse
kommt über das System an, der Ziffernblock geht über dem Verlauf auf, und nach
dem Schließen steht wieder der Verlauf da. Rot blieb nur der Kaltstart über
`app.open(URL)`, zum vierten Mal.

Ob die Adresse auf diesem Weg beim Neustart überhaupt ankommt, hat keiner der
vier Läufe belegt. Die Prüfung beendet die App jetzt und öffnet die Adresse
über das System, wie ein Widget es tut. Schlägt sie fehl, sagt sie, ob die
App im Vordergrund war.

## 0.116.5 — 2026-09-25

**Das Konzept für mehr Reichweite ist aus der Sicht der Suchmaschine neu
geschrieben.**

Der Gründer hat zwei Fehler der Fassung vom Vortag benannt:

- **Es gibt keine Saison von Oktober bis März.** Abgelesen, gewechselt und
  umgezogen wird das ganze Jahr, und die Abrechnung kommt zum Ende des eigenen
  Abrechnungsjahrs. Die App rechnet selbst so. Das Konzept geht jetzt von
  **Anlässen** aus: Umzug, Anbieterwechsel, Brief mit neuem Abschlag,
  Abrechnung, neuer Zähler, neue Anlage.
- **Gefunden werden soll Zählora auch bei Google und in KI-Antworten.** Die
  Website steht jetzt vor dem App Store. Drei Arten von Seiten: Anlassseiten,
  Rechner, die im Browser mit derselben Rechnung wie die App rechnen, und
  Vorlagen (zuerst ein Übergabeprotokoll für Zählerstände). Eine je Woche.

Dazu die Zahlen, die der Gründer genannt hat: rund 50 Aufrufe der
Produktseite, rund 10 Laden. Jeder fünfte lädt; es kommen nur zu wenige hin.

Nachgezogen, wo dieselbe Annahme stand: die Überschrift auf der Startseite
(„Die Nachzahlung siehst du Monate vorher, nicht erst im Brief"), zwei Stellen
der Store-Beschreibung (wirksam mit 1.3) und der Vorschlag für den Werbetext.

## 0.116.4 — 2026-09-24

**Reichweite: Analyse, ein neues Konzept und zwei Fehler, die sofort behoben
sind. Dazu ist 1.2 im Laden.**

Gefunden bei der Analyse von Website, Produktseite und Konkurrenz:

- **`zählerstand` stand seit der Umbenennung in keinem durchsuchten Feld.**
  Das Schlagwortfeld war gegen den alten Namen „Zählerstände" geschrieben. Neu:
  `zählerstand,stromzähler,gaszähler,wasserzähler,nebenkosten,abrechnung,abschlag,photovoltaik`,
  91 Zeichen. Wirksam mit dem Einreichen von 1.3.
- **Die Bewertungsfrage wurde nie gebaut**, obwohl sie seit August Punkt 1
  war. Die Produktseite hat eine einzige Bewertung. Sie kommt mit 1.3.
- **Die Website hat jetzt das App-Store-Banner** (`apple-itunes-app`): Wer auf
  dem iPhone über eine Antwortseite kommt, steht einen Tipp vor der App.
- Geprüft und in Ordnung: Canonical und Sitemap der ausgelieferten Seite
  zeigen auf die Adressen ohne `.html`.

`docs/10-sichtbarkeit.md` ist neu geschrieben: Befund mit Belegen, der
Kalender nach der Heizsaison, vier Hebel (App Store, Antwortseiten, Presse und
Foren, Empfehlung über den Bericht), und was beim Gründer liegt: Werbetext,
eigene Adresse, Search Console, Rolle für Nutzungsberichte.

**1.2 ist freigegeben**, seit dem Morgen des 24. September im Laden. Website
(`entwicklung.html`, Neuigkeiten auf der Startseite), Roadmap und
Auslieferungsprotokoll sind nachgezogen.

## 0.116.3 — 2026-09-24

**Der Ziffernblock geht jetzt auch auf, wenn die App erst starten muss.**

Lauf 441 war wieder rot, an derselben Prüfung. Diesmal hat der Abzug die
Ursache verraten: Die Prüfung stand im Verlauf, rief die Adresse auf, und
danach stand die Übersicht da. Seit 0.116.2 schaltet aber nichts mehr auf die
Übersicht um. Die App war also neu gestartet, und zwar von der Prüfung selbst:
`app.open(URL)` beendet die App und startet sie mit der Adresse neu.

Damit waren die Erklärungen aus 0.116.1 (verborgene Ansicht) und 0.116.2
(Tabwechsel) beide falsch. Alle drei Läufe haben den **Kaltstart** geprüft,
und dort wird ein Blatt verworfen, das aufgehen soll, während die Szene noch
aufgebaut wird. Am Telefon ist das der häufigere Fall: Wer auf das Widget
tippt, hat die App meistens nicht offen.

- **Der Wunsch wartet, bis die App im Vordergrund steht**, und das Blatt geht
  eine Viertelsekunde danach auf.
- **Zwei Prüfungen statt einer.** Die bisherige heißt jetzt, was sie ist: der
  Kaltstart. Die neue öffnet die Adresse über das System, während die App im
  Verlauf läuft, und erwartet den Ziffernblock darüber und nach dem Schließen
  wieder den Verlauf.
- Der Baukasten-Eintrag zu 0.116.2 ist ersetzt, nicht ergänzt: Seine
  Begründung war widerlegt.

## 0.116.2 — 2026-09-24

**Der Ziffernblock für einen Tipp von außen hängt jetzt an der Wurzel der App.**

Lauf 440 meldete, was die Prüfung seit 0.116.1 melden kann:

    Die Adresse kam an und schaltete auf die Übersicht,
    aber der Ziffernblock ging nicht auf

Die Behebung aus 0.116.1 (den Wunsch erst nehmen, wenn die Übersicht sichtbar
ist) war richtig gedacht und reichte nicht: Auch ein Blatt, das im `onAppear`
mitten im Wechsel des Tabs aufgehen soll, verwirft SwiftUI. Das Problem war
nicht der Zeitpunkt, sondern der Ort.

Jetzt:

- **Das Blatt hängt an `RootView`.** Es gibt keinen Wechsel mehr; der
  Ziffernblock geht über dem Schirm auf, der gerade offen ist, und nach dem
  Sichern steht man wieder dort. Wer im Verlauf auf eine Erinnerung tippt,
  liest ab und liest danach weiter.
- **Das Widget gibt den Zähler mit, den es zeigt.** Wer auf „Gas fällig"
  tippt, bekommt Gas, aus derselben Zahl. Die Regel dafür steht schon im
  Rechenkern, `WidgetSummary.headline`, und ist dort geprüft. Die eigene
  Auswahl „am längsten wartend", die 0.116.0 in die Übersicht geschrieben
  hatte, ist gestrichen: zwei Regeln für dieselbe Frage laufen auseinander.
- Die Übersicht ist wieder so wie vor 0.116.0.

Der Klick-Dummy wechselt ebenfalls nicht mehr den Schirm, und seine Prüfung
hält jetzt fest, dass der Verlauf offen bleibt.

Im Baukasten ist der Eintrag von 0.116.1 **ersetzt, nicht ergänzt**: Ein Blatt
für einen Tipp von außen hängt an der Wurzel, und eine Prüfung für eine Kette
meldet, an welchem Glied sie reißt.

## 0.116.1 — 2026-09-24

**Lauf 439: 43 von 44 grün, und die eine neue Prüfung fand einen echten
Fehler.**

    Die Adresse öffnete keinen Ziffernblock

Die Adresse kam an, während der Verlauf offen stand. `RootView` schaltete auf
die Übersicht um, und die Übersicht nahm den Wunsch **im selben Zug**
entgegen, öffnete das Blatt und hakte den Wunsch ab. Nur stand sie in diesem
Moment noch nicht auf dem Schirm, und ein Blatt aus einer verborgenen Ansicht
verwirft SwiftUI stillschweigend. Der Wunsch war weg, das Blatt nie offen.

Jetzt merkt sich die Übersicht, ob sie sichtbar ist, und nimmt den Wunsch nur
dann. Ist sie es nicht, bleibt er liegen, und ihr `onAppear` holt ihn ab. Ein
Nutzer wäre genau hierüber gestolpert: Erinnerung antippen, während die App im
Verlauf offen steht, und nichts passiert.

Die Prüfung meldet jetzt, an welchem der beiden Glieder es hängt: ob die
Adresse nie ankam, oder ob sie ankam und das Blatt nicht aufging.

Dazu ein Eintrag im Baukasten: Ein Wunsch wird erst abgehakt, wenn er erfüllt
werden kann.

Nebenbei: Fassung 1.2 steht bei Apple auf `IN_REVIEW`.

## 0.116.0 — 2026-09-23

**Direkt zum Ziffernblock: der erste Teil von Fassung 1.3.**

Bis hierher führte kein Eingang zu einem bestimmten Zähler. Die Erinnerung
„Strom — Zeit für eine Ablesung" öffnete die App dort, wo sie zuletzt stand,
das Feld auf dem Sperrbildschirm ebenso. Wer darauf tippte, musste den Zähler
noch einmal suchen, ausgerechnet am Zähler, mit einer Hand frei.

Jetzt gibt es **einen** Weg und zwei Eingänge, die ihn nutzen:

| Eingang | Wo er ankommt |
|---|---|
| Tipp auf die Erinnerung „Strom" | im Ziffernblock für Strom |
| Tipp auf das Feld am Sperrbildschirm | im Ziffernblock des fälligen Zählers, der am längsten wartet |

Wer gerade im Verlauf oder in der Zählerliste steht, wird erst auf die
Übersicht gebracht, denn dort hängt das Blatt. Die Rückfrage bei einem
unplausiblen Wert bleibt, weil jeder Eingang im selben Ziffernblock endet.

**Wie es gebaut ist.**

- `PulseCore.AppAddress` — die Adresse `zaehlora://erfassen` mit oder ohne
  Kennung, an **einer** Stelle, weil sie das Widget schreibt und die App liest.
  Zerlegt wird sie ohne Xcode prüfbar: sieben neue Prüfungen, darunter „eine
  fremde Adresse öffnet nichts" und „eine Erinnerung aus einer älteren Fassung,
  die keinen Zähler mitgab, landet trotzdem im Ziffernblock".
- `Wegweiser` — der Wunsch, wohin die App springen soll, nach demselben
  Muster wie `verlaufFuer`: Die Übersicht nimmt ihn entgegen und setzt ihn
  zurück.
- `MitteilungsEmpfang` — nimmt den Tipp auf eine Erinnerung entgegen. Er wird
  im Konstruktor der App eingesetzt und nicht in einer Ansicht: Wer die App
  über die Erinnerung kalt startet, bekommt den Tipp gleich nach dem Start
  zugestellt, und eine Ansicht käme dafür zu spät. Er lässt Erinnerungen jetzt
  auch bei offener App erscheinen; vorher verschluckte iOS sie.
- Jede Erinnerung trägt ihren Zähler mit, das Widget trägt die Adresse ohne
  Kennung, und `Info.plist` meldet das Schema `zaehlora` an.

**Dazu die Umschalter im iPad-Hochformat.** „Diagramm | Alle Zahlen" stand
dort auf rund 740 Punkten. Jetzt hält er 480, linksbündig, in der Flucht der
Zählerwahl darüber. In zwei Spalten bleibt es bei der Breite der Bühne. Auf dem
iPhone ändert sich nichts.

**Geprüft:** zwei neue Oberflächenprüfungen öffnen die Adresse aus dem Verlauf
heraus und erwarten den Ziffernblock für Gas, den in den Beispieldaten
überfälligen Zähler, und eine fremde Adresse darf nichts öffnen. Im Klick-Dummy
stehen unter „Nur im Entwurf" die beiden Tipps zum Ausprobieren, mit vier
neuen Prüfungen, die den erwarteten Zähler unabhängig bestimmen und nicht mit
derselben Funktion, die sie prüfen.

**Die Sicherheitsprüfung schlug an, und zu Recht.** `check-sicherheit.sh`
verbot jedes `CFBundleURLSchemes`, weil es keines gab und jedes eine unbenutzte
Tür gewesen wäre. Gelockert ist das nicht pauschal, sondern für genau dieses
eine Schema: nur in der App, nicht im Widget, und dasselbe, das `AppAddress`
erwartet. Ein zweites fällt weiter auf. In `docs/11-sicherheit.md` steht, was
die Tür kann: einen Ziffernblock öffnen. Sie liest nichts, schreibt nichts, und
gesichert wird erst nach Ziffern und „Sichern".

Offen für 1.3: der Siri-Kurzbefehl. Er ist das größte Stück; wird er nicht
rechtzeitig fertig, fährt er mit 1.4.

## 0.115.4 — 2026-09-23

**Fassung 1.2 ist bei Apple eingereicht, mit Bau 36.**

    ✓ Bau 36 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

Die erste Fassung im Zwei-Wochen-Takt, am ersten Einreichungstag. Vorher hat
„Einreichung nachsehen" die Fassung angelegt und die Versionshinweise aus
`09-appstore.md` eingetragen: 21 Punkte stehen, 0 offen. Die Bildschirmfotos
hat Apple aus 1.1 übernommen; mit 1.3 kommen frische.

## 0.115.3 — 2026-09-23

**Der Plan, am selben Abend umgeschnitten: ein Weg direkt zum Ziffernblock.**

Auf die Frage des Gründers, welche Funktionen als Nächstes dran sind, habe ich
im Code nachgesehen statt in der Roadmap. Zwei Befunde:

- **Kein Eingang führt zu einem bestimmten Zähler.** Die Erinnerung „Strom —
  Zeit für eine Ablesung" öffnet die App dort, wo sie zuletzt stand, das Feld
  am Sperrbildschirm ebenso, und einen Siri-Kurzbefehl gibt es nicht. Alle drei
  brauchen denselben Weg, und er ist einmal zu bauen.
- **Die geplante Eingabe in der Mitteilung umginge die Rückfrage.** Die App
  fragt nach, wenn ein Wert unter dem letzten Stand oder weit über dem Üblichen
  liegt, und so steht es auf der Website. Eine Mitteilung kann nicht
  zurückfragen. Gestrichen.

Neu geschnitten, vom Gründer bestätigt:

| Fassung | Einreichen | Inhalt |
|---|---|---|
| 1.3 | 07.10. | Direkt zum Ziffernblock: Erinnerung, Sperrbildschirm, Siri · Umschalter im iPad-Hochformat |
| 1.4 | 21.10. | Rundgang über alle fälligen Zähler |
| 1.5 | 04.11. | Import aus einer Tabelle |
| 1.6 | 18.11. | Puffer |

Dazu am selben Abend die Freigabe, 1.2 mit Bau 36 einzureichen.

## 0.115.2 — 2026-09-23

**Die interne Roadmap, im Sparring mit dem Gründer ausgearbeitet.**

Vier Fragen, jede mit Begründung vorgelegt, alle vier entschieden:

| Frage | Entscheidung |
|---|---|
| Takt | alle zwei Wochen eine Fassung, eingereicht mittwochs |
| Schwerpunkt | schneller ablesen, also die halten, die schon da sind |
| Vermieter | geparkt, bis Zahlen da sind |
| Ablage | im Repository, obwohl es öffentlich ist |

Daraus der Plan in `docs/05-roadmap.md`: 1.2 mit den zwei iPad-Spalten
(fertig), 1.3 mit den Umschaltern im Hochformat und einem Siri-Kurzbefehl, 1.4
mit dem Ablesen direkt aus der Erinnerung, 1.5 mit dem Rundgang über mehrere
Zähler, 1.6 mit dem Import. Dazu „Später", „Geparkt" und „Nie", und eine
Voraussetzung, die nur der Gründer schaffen kann: ein Schlüssel für App Store
Connect, der Nutzungsberichte lesen darf. Ohne ihn ist alles unter „Später"
geraten.

**Der Kopf von `05-roadmap.md` war ebenso alt wie sein Ende.** Dort stand
„Apple Developer Program, blockiert alles Weitere" unter „Für 1.0 offen", und
unter „Geld" standen die Erinnerungen als kostenlos. Sie kosten seit August
0,99 €. Der Kopf ist ersetzt, und die Liste zum Geld ist gestrichen statt
korrigiert: Die eine Quelle dafür ist `Entitlement.swift`. Die alten Pläne für
1.1, 1.2 und 2.0 von vor dem Start stehen nicht mehr daneben; eine Zeile sagt,
was davon übernommen und was verschoben wurde.

**Außendarstellung, aus dem Plan abgeleitet:**

- Versionshinweise für 1.2 in `09-appstore.md`, ohne Zahl zur Diagrammhöhe,
  weil sie nur auf dem 13-Zoll-Gerät stimmt.
- Die Testzeile auf `entwicklung.html` trägt jetzt die Fassung: „1.2 · im
  Test".
- `CLAUDE.md` bekommt Regel 4a: der Takt, was öffentlich steht, und dass das
  Einreichen eine Freigabe des Gründers bleibt.

## 0.115.1 — 2026-09-23

**Öffentlich steht nur, was fertig ist oder getestet wird.**

0.115.0 hatte auf der Website drei Stufen mit Einzelheiten veröffentlicht,
bis hin zu „Zählora auf dem Mac" und „CO₂ je Zähler". Das war die interne
Planung, auf einer Seite für Käufer. Der Gründer hat es getrennt: öffentlich
eine Tabelle mit dem, was gemacht ist und woran wirklich gerade gearbeitet
wird, alles andere als „Demnächst".

Die Tabelle auf `entwicklung.html`, von oben nach unten:

| Stand | Was |
|---|---|
| Demnächst | Weitere Verbesserungen, ohne Einzelheiten |
| Im Test | Zwei Spalten auf dem iPad (Bau 36) |
| Fassung 1.1 | Zählora auf dem iPad, 10.09. |
| Fassung 1.0.1 | Dieselben Zahlen auf allen Geräten, 07.09. |
| Fassung 1.0 | Der Start, 04.09. |

Oben die Zukunft, unten der Anfang, damit die Richtung der Arbeit sichtbar
ist. Schmal wird jede Zeile ein Block mit Stand und Datum oben.

**Die Regel dahinter** steht jetzt in `docs/05-roadmap.md`: Eine Zeile wandert
erst auf die Website, wenn sie im Test ist. Was geplant ist, kann sich ändern,
und dann stünde öffentlich etwas, das nie kam.

Dazu ein Satz, der in der Trennung leicht untergeht: **„Intern" heißt nicht
geheim.** Das Repository ist öffentlich, und die interne Roadmap liegt darin.

## 0.115.0 — 2026-09-23

**Eine Seite, die sagt, was drin ist und was kommt.**

Vom Gründer verlangt: ein aktueller Stand der Funktionen und eine Roadmap,
damit man sieht, dass die App weitergebaut wird. Beides steht jetzt auf
`zaehlora.pages.dev/entwicklung.html`, in der Kopfleiste unter „Entwicklung".

Drei Teile:

- **Das kann Zählora jetzt** — sechs Karten über Eintragen, Sehen, Kosten,
  Mitnehmen, Erinnern und die Geräte. Was Geld kostet, trägt ein Abzeichen.
- **Woran gerade gearbeitet wird** — Bald, Danach, und „Angesehen, nicht
  entschieden". Ohne Termine.
- **Jede Fassung mit Datum** — die Zeitleiste, die vorher nur auf der
  Startseite stand. Drei Fassungen in der ersten Woche sind das Argument, und
  sie machen es besser als jeder Satz darüber.

**Keine Termine, und das ist der Punkt.** Ein Datum auf einer Website ist ein
Versprechen. Die Seite sagt das selbst: „Das ist ein Plan und kein
Versprechen."

Beim Schreiben ist mir ein eigener Fehler aufgefallen, bevor er online ging:
Die zwei Spalten auf dem iPad standen unter „Das kann Zählora **jetzt**". Sie
stehen aber in Bau 36 und damit in TestFlight, nicht im App Store. Jetzt
stehen sie unter „Bald", ausdrücklich als „fertig, gerade im Test".

**Und die interne Roadmap war achtzig Versionen alt.** In
`docs/05-roadmap.md` stand „Aktueller Stand — Version 0.34.1" und darin
„Paywall und StoreKit — offen, braucht das Apple Developer Program". Zu dem
Zeitpunkt verkaufte die App seit Wochen sechs Freischaltungen. Der Abschnitt
ist ersetzt: Stand, was im Laden steht, was in TestFlight liegt, und die zwei
Dinge, die aus den alten Listen wirklich noch offen sind (Siri-Kurzbefehl,
Foto-Belege). Dazu der Hinweis, dass dieselbe Aussage jetzt an zwei Orten
steht und die Website im Zweifel das Dringendere ist.

Die neue Seite steht in `sitemap.xml` und in der Liste, die
`check-website.mjs` prüft: 0 Gedankenstriche auf 715 Wörter, keine Wörter, die
auf jede App passen, kein Verweis auf ein Arbeitsmittel.

## 0.114.1 — 2026-09-22

**Lauf 430: 41 von 42 grün auf beiden Familien — und die zwei Fehlschläge
steckten beide im Prüfcode, nicht im Produkt.**

Der Aufbau selbst hält: Auf dem iPad im Querformat steht die Leiste neben der
Bühne, und alle Prüfungen, die durch `Verlauf` und `Zähler` gehen, sind
durchgelaufen. Gefallen sind genau zwei Stellen.

**iPad — „Der Abschnitt Erinnerungen fehlt im Querformat."** Er fehlte nicht.
Die Überschrift trägt `.textCase(.uppercase)`, die Bedienhilfen melden also
**ERINNERUNGEN**, und `label CONTAINS` unterscheidet Groß und Klein. Gegriffen
wird jetzt die Ladenzeile „Alle Funktionen freischalten": normale Schreibweise,
fester Wortlaut, und als letzte Zeile der Leiste steht sie für die ganze
Spalte.

**iPhone — `testEnteringAPriceOnANewMeter`, abgebrochen beim Wischen:**

    Failed to swipe up ScrollView at {{20, 62}, {400, 869.1}}:
    No matches found for Element at index 1 from input {( ScrollView )}

Die Blätterhilfe griff die Bildlaufansicht über `element(boundBy: count - 1)`.
Zählen und Zugreifen sind aber zwei Auflösungen des Baums, nicht eine — und
0.114.0 hat genau dazwischen etwas verändert: Der `GeometryReader` ließ die
Ansicht **hinter** dem Blatt im Baum stehen, aus einer Bildlaufansicht wurden
zwei, und der Index von eben zeigte ins Leere. Gegriffen wird jetzt überall
`firstMatch`. Der Grund, aus dem hier einmal „die letzte" stand — eine 33 Punkte
hohe Leiste ganz hinten im Baum —, ist seit 0.113.20 anders gelöst: über die
Mindesthöhe. Die alte Begründung stand nur noch da.

Dazu enger gefasst: Die Querformatprüfung verlangte zwei Spalten ab 818 Punkten
**Fensterbreite**. Entschieden wird aber an der Detailspalte, und die ist um die
Seitenleiste schmaler. Jetzt läuft sie nur auf dem großen iPad Pro im
Querformat — dem Gerät, das `scripts/sim.sh` wählt. Ein kleineres Tablet bleibt
auch quer einspaltig, und das ist richtig.

Zwei Einträge im Baukasten: ein Index aus einer Zählung ist keine Adresse, und
was groß gesetzt wird, wird auch groß gemeldet.

## 0.114.0 — 2026-09-22

**Auf dem Tablet stehen `Verlauf` und `Zähler` jetzt in zwei Spalten.**

Seit 1.1 läuft die App auf dem iPad, aber entworfen war sie dafür nicht. Beide
Schirme waren eine einzige Spalte aus Karten quer über die ganze Fensterbreite.
Auf einem 13-Zöller im Querformat heißt das: Eine Zeile „Alle Ablesungen · 32
Einträge" steht links, ihr Pfeil tausend Punkte weiter rechts, dazwischen ist
nichts — und der Inhalt endet im oberen Drittel, während darunter der halbe
Bildschirm leer bleibt.

Die Antwort ist **eine Bühne und eine Leiste**:

- **Links** das eine, wofür der Schirm da ist. Im Verlauf das Diagramm oder die
  Tabelle, dazu die Gegenüberstellung des angetippten Abschnitts. Auf `Zähler`
  die Zählerliste und der Knopf, der einen dazutut.
- **Rechts**, in festen 360 Punkten, was dazugehört: Ablesungen, Tabellen,
  Bericht, Kostensperre — beziehungsweise Erinnerungen, Archiv und
  Freischaltungen.

**Entschieden wird an der Breite, nicht an der Größenklasse.** `.regular` heißt
nur „kein Telefon" und gilt für die 710 Punkte der Detailspalte im Hochformat
genauso wie für die 1050 im Querformat. Zwei Spalten gibt es erst, wenn der
Bühne danach noch 440 Punkte bleiben; darunter rückt die Leiste darunter, und
das ist dort die richtige Antwort. Die eine Stelle, an der das steht, ist
`PulseUI.WideLayout` — App und Klick-Dummy rechnen mit denselben Zahlen.

**Das Diagramm wächst jetzt mit.** Die 140 Punkte Balkenhöhe waren nie ein Maß,
sondern ein Rest vom Telefon; breiter wurde das Bild trotzdem, sodass die
Balken in die Breite zogen und flach blieben. Das Verhältnis ist nicht
erfunden, sondern aus dem Klick-Dummy abgelesen, wo dasselbe Diagramm seit
jeher ein SVG mit dem Ansichtsfeld 322 × 148 ist.

**Und das Querformat wird zum ersten Mal geprüft.** Seit 1.1 lässt sich die App
drehen — die vier Lagen mussten in `Info.plist`, sonst hätte Apple den Bau
abgelehnt. Angesehen hatte es nie jemand: Kein Lauf hat je gedreht, und ein
Simulator startet im Hochformat. `testTabletUsesItsWidthInLandscape` dreht
jetzt, prüft auf beiden Schirmen, dass die Leiste rechts der Fenstermitte steht
und ohne Blättern erreichbar ist, und dreht zurück.

Zwei Abweichungen zwischen App und Entwurf sind beim Umbau aufgefallen und
behoben (Regel 2):

- Die Zeile „Alle Ablesungen" steckte im Entwurf in `#view-chart` und
  verschwand beim Umschalten auf „Alle Zahlen". In der App stand sie dort
  weiter.
- Unter „Zähler hinzufügen" stand ein leerer grauer Kasten, wenn es nichts
  über die Grenze zu sagen gab. `.note` hat Hintergrund und Innenabstand; die
  App zeigt die Zeile in diesem Fall gar nicht.

Dazu eine Prüfung, die an einer gewöhnlichen Umformung falsch anschlug:
`check-verwaiste-namen.py` kannte `let` und `var`, aber kein `func`. Aus
`private var chartCard` wurde `private func chartCard(_:)`, und die Prüfung
meldete einen verwaisten Namen, der keiner war.

Neu im Entwurf geprüft: 292 statt 278 Prüfungen — die Leiste steht neben der
Bühne und hält ihre 360 Punkte, der Umschalter steht über der Bühne und nicht
über beidem, zu schmal rückt die Leiste darunter, und kein leerer Hinweiskasten
mehr.

## 0.113.26 — 2026-09-14

**Das Zeichen bleibt. Die Frage ist geschlossen.**

Drei Runden Entwürfe, drei Ablehnungen, und die letzte war die entscheidende:
„das aktuelle logo sieht um welten besser aus." Sie stimmt. Nichts aus den drei
Runden war besser als das, was seit 1.0 im Store steht.

`scripts/icon.mjs` ist unverändert geblieben, die App ist nie berührt worden,
die drei Blätter liegen als Historie in `docs/entwuerfe/`.

Der Fehler war nicht zeichnerisch, sondern im Aufbau der Mappe: Auf jedem Blatt
standen drei Entwürfe nebeneinander und das Bestehende auf keinem. Verglichen
wurde immer gegen nichts — und gegen nichts gewinnt jeder Entwurf. Dazu, dass
in jeder der drei Runden eine andere Nummer empfohlen wurde. Beides steht jetzt
im Baukasten, zusammen mit dem Abbruchkriterium, das gefehlt hat: Zwei
abgelehnte Runden sind eine Aussage über die Methode, nicht über die
Zeichnungen.

`docs/06-uebergabe.md` ist auf den laufenden Stand gebracht — mit der
Entscheidung, damit eine kalte Sitzung sie nicht von selbst wieder aufmacht,
und ohne die überholte Zeile, der iPad-Bildersatz sei noch auszuprobieren. Er
ist mit 1.1 tatsächlich hochgeladen worden, zehn Bilder, Kennung
`APP_IPAD_PRO_3GEN_129`.

## 0.113.25 — 2026-09-13

**Dritte Runde: kein Buchstabe, keine zweite Farbe, drei Silhouetten.**

Zwei Einwände vom Gründer, und der zweite erledigt eine ganze Gattung: Das
freistehende lateinische Z ist seit 2022 das Erkennungszeichen für den
russischen Angriffskrieg; in mehreren Bundesländern wird das öffentliche Zeigen
als Billigung verfolgt. Damit fällt jedes Monogramm weg — und mit ihm, für
diese App, Buchstaben überhaupt. Der ausgeschriebene Name bleibt davon
unberührt.

Was diese Runde anders macht:

- **Eine Liste der Ausschlüsse steht vor der ersten Zeichnung.** Bogen mit
  Linie darin, freistehender Buchstabe, zwei Farben im Zeichen, dreimal
  dasselbe Motiv. Zwei Runden sind daran vorbeigelaufen, weil niemand die Liste
  aufgestellt hat.
- **Drei Silhouetten statt drei Motiven** — rund, rechteckig, diagonal. Die
  drei stehen zuerst nebeneinander auf einem Blatt, ohne ein Wort dazu.
- **Ein Zeichen, eine Farbe.** Was nach einer zweiten aussieht, ist eine
  Aussparung. Das ist die Konsequenz aus 0.113.24, wo auf bernsteinfarbenem
  Grund zweimal ein Teil der Zeichnung verschwand.

Die drei Entwürfe:

- **Die Scheibe** — die Aluminiumscheibe des alten Stromzählers mit der
  schwarzen Marke auf dem Rand. Die Marke steht schräg, weil eine Scheibe, die
  sich dreht, ihre Marke nie oben stehen hat.
- **Der Unterschied** — das Ablesefenster mit zwei Ständen übereinander,
  getrennt von einer Naht. Die Felder sind ungleich hoch; gleiche Felder wären
  ein Tabellensymbol.
- **Die Stufen** — gleich breit, ungleich hoch. Der Monat ist immer gleich
  lang, der Verbrauch nie, und ein Zählerstand geht nur nach oben.

Empfohlen ist die Scheibe: die einzige der drei Formen, die sonst niemand
benutzt. Nichts ist übernommen.

## 0.113.24 — 2026-09-13

**Drei Entwürfe für ein eigenes Zeichen.**

Das heutige Symbol ist ein offener Bogen mit einer Pulslinie darin. Das ist die
Formensprache von Fitness- und Gesundheitsgeräten, und daher kommt die
Ähnlichkeit, die dem Gründer aufgefallen ist. `icon.mjs` schreibt seit dem
ersten Tag hin, was das Zeichen zeigen soll: „ein Messgerät, der Bogen einer
Skala, und ein Puls, die Linie darin". Das buchstabiert PulseMeter. Die App
heißt seit dem 28. August Zählora.

Eine erste Runde ging am selben Tag raus und war falsch angelegt — drei
Piktogramme mittig in einer Kachel, also Symbole für einen Startbildschirm und
keine Marke. Der Entwurf, den sie empfohlen hat, war ein Buchstabe im
abgerundeten Quadrat: die häufigste Vorlage überhaupt. Das stand sogar in ihrer
eigenen Bewertung. Vom Gründer abgelehnt.

Die zweite Runde nimmt deshalb drei **Gattungen** statt drei Zeichnungen:

- **Monogramm** — ein Z aus zwei Teilen, der waagerechte Schnitt durch die
  Diagonale ist die Naht, an der ein Zählwerk überträgt.
- **Wortmarke** — der Name, gesetzt in Archivo, mit den beiden Umlautpunkten als
  einzigem Farbigen. Als Zeichen allein bleibt ein gezeichnetes ä.
- **Signet** — ein verkürztes Trapez über einem Rechteck: die Ziffer, die vorn
  steht, und darüber die nächste, die wegkippt.

Jeder Entwurf steht groß, dann als App-Symbol, auf Bernstein und auf Papier,
dann im Schriftzug und auf einer Leiter in echter Größe bis 16 Pixel.

Zwei Farben je Zeichen, und auf Bernstein tauschen sie die Rollen. Der erste
Satz Kacheln hatte den Akzent fest auf Bernstein: Auf bernsteinfarbenem Grund
verschwanden die Umlautpunkte und beim Signet das ganze Trapez. Ein Zeichen
gehört auf jedem Grund geprüft, den es später wirklich trifft.

Nichts ist übernommen. Was gewählt wird, wird eine Zeichnung in
`scripts/icon.mjs`, die Kopfleiste der Website samt der fünf Seiten darunter und
das Symbol im Store mit der nächsten Fassung.

## 0.113.23 — 2026-09-10

**Zählora 1.1 ist im App Store.**

    Fassung 1.1: READY_FOR_SALE

Die erste Fassung, die auf dem iPad läuft. Eingereicht um 11:22 UTC mit Bau 35,
`IN_REVIEW` um 14:05, freigegeben am selben Abend. Rund acht Stunden von der
Einreichung bis in den Laden.

### Hinzugefügt

- Die Website führt 1.1 im Abschnitt „Was zuletzt dazugekommen ist", mit dem
  10. September als Datum. Damit stehen dort drei Fassungen in sieben Tagen,
  und der Abschnitt zeigt, wozu er da ist.

### Geändert

- `docs/12-auslieferung.md` hält den Weg fest: drei Bauten an einem Tag, und
  keiner der drei ist am Produkt gescheitert. 33 und 34 wurden nie hochgeladen,
  weil `altool` ablehnte und trotzdem 0 zurückgab; 35 ging nach der Berichtigung
  der iPad-Ausrichtungen in 93 Sekunden durch.
- `docs/06-uebergabe.md` steht auf 1.1 im Laden und Bau 35.

### Was noch offen ist

- Auf dem iPad steht der Inhalt von Verlauf und Zähler im oberen Drittel,
  darunter bleibt die Hälfte des Schirms leer. Nicht falsch, aber nicht
  entworfen.
- Querformat auf dem iPad ist erreichbar und ungeprüft. Apple hat nichts
  beanstandet, angesehen hat es trotzdem niemand.

## 0.113.22 — 2026-09-10

**Die Website zeigt jetzt, dass an der App gearbeitet wird.**

Vom Gründer verlangt: ein Abschnitt mit den neuesten Fassungen und ihrem Datum,
damit man sieht, dass regelmäßig etwas dazukommt. „Soll schon auch Werbung für
uns selber sein."

### Hinzugefügt

- Abschnitt „Was zuletzt dazugekommen ist" auf `index.html`, als Zeitleiste mit
  Datum, Fassungsnummer und dem, was sie gebracht hat. Der neueste Eintrag
  bekommt einen Ring um den Punkt, damit das Auge dort anfängt.
- Ein Verweis „Neu" in der Kopfleiste.

### Entschieden

- **Nur Fassungen, die wirklich im Laden stehen.** 1.1 ist bei Apple in
  Prüfung, steht also noch nicht drin und kommt erst dazu, wenn sie freigegeben
  ist. Eine Website, die eine Fassung ankündigt, die Apple noch ablehnen kann,
  wäre genau die Sorte Behauptung, die `09-appstore.md` verbietet.
- Datum vor der Überschrift, nicht klein darunter. Der Abschnitt soll in erster
  Linie zeigen, **wann** etwas kam.

## 0.113.21 — 2026-09-10

**Zählora 1.1 ist bei Apple eingereicht.**

    ✓ Bau 35 an die Fassung gehängt
    ✓ Einreichung angelegt (c0c348df)
    ✓ Fassung 1.1 der Einreichung hinzugefügt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

Bau 35 kam nach 93 Sekunden als VALID zurück — die ersten beiden Versuche
hatten zusammen fünf Stunden gekostet, ohne je bei Apple anzukommen.

### Geändert

- `docs/12-auslieferung.md` führt die Bauten 33, 34 und 35 mit ihren
  tatsächlichen Ursachen. **Die Zeile aus 0.113.19 ist berichtigt, nicht
  ergänzt:** Dort stand, Bau 33 sei „unterwegs verschwunden". Er wurde nie
  hochgeladen, und das stand im Protokoll.
- Die Regel dort heißt jetzt, was sie meint: Ein grünes Häkchen ist keine
  Ankunft, und `altool` schreibt „UPLOAD FAILED" mit Rückgabewert 0.
- Dazu der Satz, der über die Werkzeuge hinausreicht: **Eine Deklaration, die
  das Zielgerät ändert, ändert auch die Bedingungen, unter denen das Paket
  angenommen wird** — und die stehen woanders als im Code.

### Offen

- Apple prüft. Die Freigabe geht danach ohne weiteren Handgriff in den Laden.
- Querformat auf dem iPad ist erreichbar und ungeprüft. Ein Prüfer dreht das
  Gerät.

## 0.113.20 — 2026-09-10

**Die Bauten 33 und 34 sind nicht verloren gegangen — sie wurden nie
hochgeladen.**

Im Protokoll beider Läufe stand über dem grünen Häkchen:

    UPLOAD FAILED with 1 error
    Validation failed (409) Invalid bundle. The „UIInterfaceOrientationPortrait"
    orientations were provided … but you need to include all of the
    „…PortraitUpsideDown, …LandscapeLeft, …LandscapeRight" orientations to
    support iPad multitasking.

Zwei Fehler übereinander, und der zweite hat den ersten unsichtbar gemacht.

**Der Produktfehler:** Wer `TARGETED_DEVICE_FAMILY: "1,2"` deklariert, muss auf
dem iPad alle vier Ausrichtungen erlauben — Apple verlangt das für die
Mehrfachnutzung des Bildschirms. Die App war überall auf Hochformat gestellt.
Das war richtig, solange sie nur auf dem Telefon lief, und ist seit 0.112.0
falsch. Aufgefallen ist es niemandem, weil zwischen 0.112.0 und heute kein Bau
zu Apple ging.

**Der Werkzeugfehler, und er ist der schlimmere:** `altool` schreibt „UPLOAD
FAILED" und gibt **0** zurück. Der Schritt war deshalb grün, der Lauf war grün,
und die Suche ging stundenlang in die falsche Richtung — „Apple verarbeitet
langsam" statt „es wurde nie hochgeladen". Zwei Baunummern und zwei gemietete
Macs für einen Fehler, der im Protokoll wörtlich dastand.

### Behoben

- `UISupportedInterfaceOrientations~ipad` erlaubt alle vier Ausrichtungen. Das
  iPhone bleibt im Hochformat.
- Der Hochladeschritt **liest die Ausgabe**, statt dem Rückgabewert zu glauben.
  Steht dort „UPLOAD FAILED", ist der Schritt rot und nennt Apples Begründung.
  Fehlt die Erfolgsbestätigung, gibt es wenigstens eine Warnung.

### Zu beachten

- Auf dem iPad ist damit **Querformat erreichbar** und noch nie angesehen
  worden. Die Ansichten hängen an `horizontalSizeClass` und sollten mitgehen —
  geprüft ist es nicht. Ein Prüfer bei Apple dreht das Gerät.

## 0.113.19 — 2026-09-10

**Bau 33 ist auf dem Weg zu Apple verloren gegangen — der erste in diesem
Projekt.**

`altool --upload-app` meldete nach 26 Sekunden Erfolg, der Schritt war grün.
Bei Apple kam nichts an: nicht abgelehnt, nicht in Verarbeitung, **nicht in der
Liste**. Nach 52 Minuten stand dort noch Bau 32 als neuester, nach viereinhalb
Stunden ebenso.

Zwei Sicherungen aus den letzten Stunden haben in genau dieser Lage getragen:

- **0.113.17** unterscheidet „PROCESSING" von „nicht in der Liste". Ohne das
  hätte in beiden Fällen „noch in Verarbeitung" dagestanden, und die richtige
  Antwort — neu bauen — wäre nicht in Sicht gewesen.
- **0.113.18** hat das Einreichen angehalten: `Der neueste taugliche Bau ist 32,
  verlangt ist mindestens 33.` Ohne die Untergrenze hätte der Laden Bau 32
  bekommen — ohne iPad, während die Store-Seite mit fünf iPad-Bildern genau das
  verspricht.

### Hinzugefügt

- `docs/12-auslieferung.md` führt Bau 33 jetzt als ✗ und hält die Regel fest:
  **Ein grüner Upload ist keine Ankunft.** Erscheint der Bau nach einer Stunde
  nicht in Apples Liste, ist er nicht langsam, sondern weg — warten hilft nicht,
  und die Nummer ist ohnehin verbraucht.

### Läuft

- Ein neuer Bau ist angestoßen. Er trägt 0.113.19 und damit alles, was Bau 33
  gebracht hätte, plus die Werkzeugbehebungen von heute.

## 0.113.18 — 2026-09-10

**Eine Notbremse gegen einen Laden, der etwas verspricht, das die App nicht
kann.**

Fassung 1.1 steht bei Apple vollständig da: zehn Bildschirmfotos, davon fünf
vom iPad, und Versionshinweise, die iPad-Unterstützung ankündigen. Was fehlt,
ist der Bau — und genau da wird es gefährlich.

`bau_anhaengen` nimmt „den neuesten tauglichen". Das ist richtig, solange der
gemeinte Bau auch tauglich ist. Bau 33 ist der erste mit iPad und hing
stundenlang in Apples Verarbeitung; tauglich danebenstand Bau 32 — ohne iPad.
Ein Einreichen hätte den Laden mit Bau 32 beliefert, und die Store-Seite hätte
gelogen. Ohne rote Zeile, ohne Warnung, mit einer Regel, die für sich genommen
stimmt.

Dieselbe Fehlerklasse wie am 30. August, als Bau 24 an der Fassung hing, während
25 längst in TestFlight stand. Damals wurde daraus „ein angehängter Bau wird
verglichen, nicht bestätigt". Das reicht nicht, wenn der Vergleich einen
Kandidaten wählt, der zu alt ist.

### Hinzugefügt

- `PULSE_MIN_BAU` als Untergrenze, im Ablauf als Eingabe `min_bau`. Liegt der
  neueste taugliche Bau darunter, wird **nicht** angehängt und **nicht**
  eingereicht. Wer eine Untergrenze setzt, sagt damit: unterhalb dieser Nummer
  ist gar nichts besser als etwas Falsches.

### Gelernt

- `einreichen.yml` fällt ohne `fassung` auf **1.0** zurück — die Fassung, die
  seit dem 4. September im Laden steht. Ein Blick ohne diese Angabe beschreibt
  die falsche Fassung, ein Einreichen würde am falschen Ende arbeiten. Die
  Vorgabe stammt aus der Zeit, als es nur eine Fassung gab.

## 0.113.17 — 2026-09-10

**„Noch in Verarbeitung" war eine Behauptung über etwas, das nicht nachgesehen
wurde.**

Bau 33 liegt seit 06:02 bei Apple und war um 09:14 noch immer ohne Auskunft —
über drei Stunden. Die Meldung dazu lautete jedes Mal gleich, und sie
unterschied zwei Fälle nicht, die verschiedene nächste Schritte verlangen:

- Apple **kennt den Bau nicht**. Dann ist entweder die Aufnahme noch nicht
  durch, oder der Upload ist nie angekommen — und dann hilft Warten nicht.
- Apple hat ihn und ist **nicht fertig**. Dann hilft nur Warten.

Das Skript sah bisher in beiden Fällen dasselbe und sagte in beiden Fällen das
Zweite.

### Behoben

- `bau_abwarten` gibt jetzt zurück, wie weit es gekommen ist, und die Meldung
  nennt es: `PROCESSING` oder `nicht in der Liste`. Der Unterschied entscheidet,
  ob man wartet oder nachsieht.

### Bestätigt

- Der rote Lauf aus 0.113.15 wirkt: Der Nachtrag der Testhinweise ist mit
  Rückgabewert 1 gefallen, statt grün zu melden, dass nichts geschehen ist.
- CI-Lauf 413 grün in allen vier Aufträgen, beide Gerätefamilien.

## 0.113.16 — 2026-09-10

**Apple nimmt die iPad-Bilder — die Frage ist am Hochladeversuch entschieden,
nicht an der Dokumentation.**

`APP_IPAD_PRO_3GEN_129` steht bei Apple für 2048 × 2732, der Simulator liefert
2064 × 2752. Alle fünf Bilder gingen unter dieser Kennung durch:

    ✓ APP_IPAD_PRO_3GEN_129 Bild 1 (Übersicht): hochgeladen
    ✓ APP_IPAD_PRO_3GEN_129 Bild 2 (Ablesen): hochgeladen
    …

Damit ist Fassung **1.1** bei Apple angelegt und in Bearbeitung, mit beiden
Bildersätzen. Die Nummer ist 1.1 und nicht 1.0.2, weil iPad-Unterstützung eine
neue Fähigkeit ist und keine Fehlerbehebung.

### Hinzugefügt

- Die Versionshinweise für 1.1 in `docs/09-appstore.md`. Sie sagen, was ein
  Nutzer sieht — Auswahl links statt unten, Zähler nebeneinander —, und
  ausdrücklich **nicht**, dass die Prüfungen jetzt auf beiden Geräten laufen.
  Das war die Arbeit von acht CI-Läufen und interessiert im Store niemanden.

### Behoben

- Die Einreichungsübersicht meldete „Bildschirmfotos: 5", während zehn oben
  lagen. Sie sah nur den ersten Satz an. Jetzt zählt sie jede Kennung einzeln
  und nennt die Summe — ein leerer Satz fällt in einer Summe sonst nicht auf,
  und genau der hält die Einreichung an.

### Offen

- Bau 33 wird bei Apple noch verarbeitet; seine Testhinweise werden
  nachgetragen, sobald er steht.

## 0.113.15 — 2026-09-10

**Zwei grüne Läufe, die ihre Aufgabe nicht erledigt haben.**

Der Nachtrag der Testhinweise lief heute zweimal durch und meldete beide Male
Erfolg. Beim ersten Mal trug er den Text an Bau **32** ein statt an 33 — ohne
Nummer nimmt er den neuesten aus Apples Liste, und 33 stand dort zwölf Minuten
nach dem Hochladen noch nicht. Beim zweiten Mal, gezielt mit Nummer 33, kam:

    Bau 33 ist nach 20 Minuten noch in Verarbeitung.

Auch das mit „success" daneben. Bau 33 hat damit bis jetzt keine Hinweise, Bau
32 hat seine zweimal, und niemand hätte nachgesehen.

**Ein grüner Lauf, der seine einzige Aufgabe nicht erledigt hat, ist schlimmer
als ein roter: Er wird geglaubt.**

### Behoben

- Der Ablauf „Testhinweise nachtragen" wird **rot**, wenn der Bau noch in
  Verarbeitung ist. Dort ist das Eintragen die einzige Aufgabe. Im
  TestFlight-Lauf bleibt es ein Hinweis — da ist der Upload die Aufgabe, und
  der ist dann längst gelungen. Unterschieden wird über
  `PULSE_HINWEIS_PFLICHT`.
- Wird die Nummer nicht angegeben, sagt der Lauf jetzt als **Warnung**, welchen
  Bau er stattdessen genommen hat. Die Vorgabe „der neueste" bleibt — sie ist
  im Regelfall richtig —, aber sie arbeitet nicht mehr stillschweigend am
  falschen Bau.

### Offen

- Apple verarbeitet Bau 33 seit 06:02 und war um 07:20 noch nicht fertig. Das
  liegt nicht an uns; die Hinweise werden nachgetragen, sobald er steht.

## 0.113.14 — 2026-09-10

**Der Zugang zu Apple lief ab, während auf Apple gewartet wurde.**

Bau 33 lag um 06:02 hochgeladen bei Apple. Die Testhinweise scheiterten um
06:19:

    401 NOT_AUTHORIZED — Provide a properly configured and signed bearer
    token, and make sure that it has not expired.

Dieselben Zugangsdaten hatten im selben Lauf drei Minuten vorher noch Profile
angelegt. Der Fehler war eine Rechnung, die nicht aufging: Der Zugang wird für
**900** Sekunden signiert, das Warten auf einen verarbeiteten Bau dauert bis zu
**1200**. Der Kopf wurde einmal gebaut und danach zwanzig Minuten lang
weiterbenutzt.

Solange Apple einen Bau in unter einer Viertelstunde verarbeitete, fiel das nie
auf — zweiunddreißig Bauten lang. Diesmal hat Apple länger gebraucht.

### Behoben

- `asc-testflight.py` und `asc-einreichung.py` erneuern ihren Zugang beim
  Benutzen: nach zehn Minuten wird neu signiert, mit Luft zur Gültigkeit.
  Signieren kostet Mikrosekunden, die Alternative einen Bau ohne Hinweistext.
- In `asc-einreichung.py` war das bisher nur eine Möglichkeit und ist seit dem
  iPad-Bildersatz eine nahe: Statt fünf Bildern gehen jetzt **zehn** in voller
  Auflösung über die Leitung, jedes als eigener Hochladevorgang.

Beides ist belegt, nicht behauptet: Ein Prüfaufruf ersetzt die Signatur durch
einen Zähler, stellt die Uhr vor und zeigt, dass ohne Ablauf **nicht** und nach
Ablauf **doch** neu signiert wird.

## 0.113.13 — 2026-09-10

**iPhone und iPad sind im selben Lauf grün — zum ersten Mal, in Lauf 409.**

Acht Läufe und rund sieben Stunden gemieteter Mac liegen dazwischen. Der Befund
am Ende war banal und keine der fünf Vermutungen davor: Der gesuchte Text stand
157 Punkte unter dem Fensterrand, in normaler Größe, an der richtigen Stelle.
Geblättert wurde nur im falschen Behälter. **Der Fehler saß jedes Mal im Griff,
nie in der Sache.**

### Geändert

- **iPhone und iPad laufen jetzt nebeneinander statt nacheinander.** Aus einem
  Auftrag sind drei geworden: `iphone`, `ipad` und ein kurzer `bilder`, der auf
  beide wartet und ihre Bildersätze zusammen in den Zweig `screenshots` legt.
  Die Wartezeit ist damit die des längeren Zweiges statt der Summe — rund 35
  statt rund 75 Minuten. Und jede Familie ist für sich beantwortbar: Ein rotes
  iPad sagt nichts mehr darüber, ob das iPhone durchgelaufen ist. Genau diese
  Frage hat in den Läufen 405 bis 409 jedes Mal eine halbe Stunde gekostet.
- Die statischen Prüfungen, `PulseCore` und `PulseData` laufen nur im
  iPhone-Zweig. Sie hängen nicht am Gerät, und zweimal geprüft heißt zweimal
  bezahlt.

### Hinzugefügt

- `asc-einreichung.py` kennt den **iPad-Bildersatz**. Ohne ihn geht eine App
  mit `TARGETED_DEVICE_FAMILY: "1,2"` nicht zur Prüfung.
- Der Bildersatz wird jetzt **über seine Kennung** gesucht statt über die
  Position in der Liste. Mit zwei Sätzen wäre „der erste" eine Wette darauf,
  wie Apple sortiert — und im schlechten Fall lägen die iPad-Bilder im
  iPhone-Satz.

### Offen

- Ob Apple die Kennung `APP_IPAD_PRO_3GEN_129` für diese Bilder annimmt, ist
  **nicht nachgeschlagen, sondern auszuprobieren**. Sie steht bei Apple für
  2048 × 2732; der Simulator liefert 2064 × 2752. Lehnt der Hochladeversuch ab,
  steht Apples Begründung wörtlich in der offenen Liste des Laufs.
- Auf dem iPad steht der Inhalt von `Verlauf` und `Zähler` im oberen Drittel,
  darunter bleibt die Hälfte des Schirms leer. Nicht falsch, aber auch nicht
  entworfen. Steht in `docs/06-uebergabe.md` als Entscheidung an.

## 0.113.12 — 2026-09-10

**Lauf 408 ist nicht gefallen, sondern in die Uhr gelaufen.**

Abgebrochen nach 76 Minuten, mitten in den iPad-Prüfungen — nach dem Bau, nach
beiden Bildersätzen, nach der teuersten Stunde und ohne ein Ergebnis über
0.113.11. Die Grenze stand auf 75 Minuten und hat den Lauf getroffen statt
einen Hänger.

Die alte Begründung veranschlagte rund 52 Minuten und nannte 75 einen Puffer.
An drei Läufen nachgemessen schwankt der gemietete Mac aber um den Faktor zwei:

| Schritt              | Lauf 405 | Lauf 407 | Lauf 408 |
|----------------------|---------:|---------:|---------:|
| Bau und iPhone-Tests |   16 min |   18 min |   16 min |
| Bilder iPhone        |    7 min |    8 min |    9 min |
| Bilder iPad          |   14 min |   21 min |   21 min |
| iPad-Tests           |   15 min |   23 min |  > 25 min |
| **gesamt**           |   55 min |   73 min |  Abbruch |

Lauf 407 kam mit zwei Minuten Abstand durch. Das war kein Spielraum, das war
Glück.

### Geändert

- Die Grenze liegt bei 120 Minuten — weit über dem schlechtesten gemessenen
  Fall und weit unter einem echten Hänger.

### Bekannt und noch offen

- Der eigentliche Ausweg ist, iPhone und iPad in zwei Aufträge zu trennen, die
  nebeneinander laufen. Das halbiert die Wartezeit und macht jede Familie für
  sich beantwortbar. Kommt, sobald beide grün sind — nicht mitten in die
  Fehlersuche hinein.

## 0.113.11 — 2026-09-09

**Die Messung ist angekommen, und sie sagt: kein Produktfehler, sondern ein
33 Punkte hoher Behälter.**

Lauf 407, iPad. Das iPhone lief in demselben Lauf vollständig durch. Was die
Prüfung berichtet hat:

    Fenster:                    (0, 0, 1032, 1376)
    Hochtarif vor dem Blättern: (286, 1533, 190, 11)  hittable=false
    Hochtarif danach:           nicht im Baum
    Bildlaufansicht (2):  0: (320, 0, 712, 1376) · 1: (338, 134, 676, 33)

Der Tarifteil steht 157 Punkte unter dem Fensterrand — einen einzigen Wisch
entfernt, in normaler Größe, an der richtigen Stelle. Nichts davon ist kaputt.

Der Griff war falsch. Geblättert wird „von hinten nach vorn", weil ein zuletzt
aufgebautes Blatt oben liegt. Im Bericht ist das zuletzt Aufgebaute aber die
**waagerechte** Zeitraumleiste, 676 × 33. Acht Wische auf 33 Punkten Höhe
bewegen entweder nichts oder schlagen an die Ansicht darunter durch und
schießen weit über das Ziel hinaus — danach war der Text ganz aus dem Baum.

### Behoben

- Ein Behälter, der niedriger als 200 Punkte ist, gilt nicht mehr als
  Blätterfläche. Die Zeitraumleiste fällt damit heraus, die Berichtsseite
  (712 × 1376) ist der erste Griff, und ein Wisch genügt.

## 0.113.10 — 2026-09-09

**„Nicht im Baum" heißt zweierlei, und 0.113.9 hat die beiden verwechselt.**

Der Bericht auf dem iPad war damit in Ordnung — diese Prüfung stand im Lauf 406
nicht mehr unter den gefallenen. Stattdessen fielen drei andere, alle auf dem
iPhone, alle mit „Das Feld fehlt": Nachtpreis, Arbeitspreis, Bruttohinweis.

Der Grund war der Abbruch, den 0.113.9 eingebaut hatte: Fällt das Ziel aus dem
Baum, wird nicht weitergeblättert. Bei einem `Form` ist das falsch herum
gedacht. Ein `Form` baut nur, was sichtbar ist; das Preisfeld weiter unten
existiert erst, **nachdem** man dorthin gewischt hat. Der Abbruch griff also
schon vor dem ersten Wisch — und die Begründung stand seit Langem drei Zeilen
über einer der drei Prüfungen.

### Behoben

- Geblättert wird weiter, solange das Ziel noch nie da war. Erst wenn es
  **einmal** gesehen wurde und dann verschwindet, wird abgebrochen — dann ist
  die Ansicht wirklich abgeräumt, und weitere Wische bewegen einen Bildschirm,
  der mit der Sache nichts mehr zu tun hat.

## 0.113.9 — 2026-09-09

**Die Messung aus 0.113.8 ist beim Aufschreiben umgefallen — und hat damit
genau die Auskunft gegeben, um die es ging.**

Statt der Zahlen stand im Protokoll „Failed to get matching snapshot: No
matches found". `frame` auf einer Abfrage ohne Treffer bricht den Test hart ab.
Der gesuchte Text war wenige Sekunden vorher noch da — `waitForExistence` lief
grün — und beim Aufschreiben des Fehlschlags nicht mehr auffindbar.

Nicht unsichtbar, nicht verdeckt: **nicht mehr gefunden.** Die Begründung stand
im selben Protokoll eine Zeile weiter unten:

    Automation type mismatch: computed Other from legacy attributes
    vs StaticText from modern attribute … ElementBaseType = UILabel

XCUITest hat dasselbe `UILabel` erst als `StaticText` eingeordnet und dann als
`Other`. Eine Abfrage über `staticTexts` findet es damit erst und später nicht
mehr, obwohl es unverändert auf dem Schirm steht. Der Text ist nirgends hin —
die Abfrage nach seiner Art hat ihn verloren.

### Behoben

- Der Bericht wird typunabhängig gesucht, über `descendants(matching: .any)`
  statt über `staticTexts`. Betrifft beide Tarife; beim Niedertarif stand
  derselbe Fehler nur noch nicht ausgelöst da.
- Ein Fehlertext fasst nichts mehr an, was es vielleicht nicht gibt. `lage`
  fragt erst `exists` und schreibt sonst „nicht im Baum". Eine Messung, die
  sich beim Aufschreiben selbst abschießt, kostet den ganzen Lauf.
- Das Blättern hört auf, sobald das Ziel aus dem Baum fällt. Vorher wurde bis
  zu vierzigmal weitergewischt, quer über fünf Behälter — der Zustand, in dem
  das Ziel verloren ging, war danach nicht mehr zu sehen.

### Geändert

- Die Prüfung hält den Rahmen des Textes **vor** dem Blättern fest und meldet
  im Fehlerfall beide Stände. Was sich unterwegs verändert hat, ist damit zu
  sehen und nicht nur, wie es hinterher aussah.
- Der Kommentar zur Vorschau auf dem iPad ist berichtigt: Die Seite wird dort
  nicht kleiner, sondern auf die Inhaltsbreite **größer** als das Fenster
  gerechnet. Deshalb steht der Tarifteil weiter unten.

## 0.113.8 — 2026-09-09

**Fünf Läufe, fünf Erklärungen, kein Ergebnis — deshalb steht in dieser
Fassung eine Messung statt einer sechsten Vermutung.**

Dieselbe Prüfung ist von 0.113.3 bis 0.113.7 gefallen, jedes Mal mit einer
anderen plausiblen Geschichte, und jede kostete eine Stunde gemieteten Mac. In
`ReportView` steht die Lehre seit 0.33.4 wörtlich: nach dem zweiten Fehlversuch
nicht weiterraten, sondern die Ansicht ihre eigenen Zahlen berichten lassen.
Damals hatten vier Vermutungen je einen Lauf gekostet und nichts geklärt; die
eine Messung klärte alles. Diesmal habe ich zu lange gebraucht, um mich daran zu
erinnern.

### Geändert

- Fällt die Prüfung, nennt sie jetzt den Rahmen des Fensters, den Rahmen des
  gesuchten Textes samt `exists` und `hittable`, und die Rahmen aller
  Bildlaufansichten, Sammlungen und Blätter. Damit ist beim nächsten Lauf zu
  **sehen**, ob der Text unter dem Rand liegt, hinter dem Blatt, oder eine
  Größe von null hat.

**Bewusst sonst nichts geändert.** Eine Verhaltensänderung im selben Zug hätte
einen grünen Lauf unerklärlich gemacht — und die nächste Eigenheit des großen
Geräts wieder eine Stunde gekostet.

## 0.113.7 — 2026-09-09

**Ein Fehler in der Korrektur von 0.113.6**, und ein lehrreicher:

```
Failed to swipe up "Zähler auswählen" ScrollView:
No matches found for Element at index 2 from input {(ScrollView, ScrollView)}
```

Die Behälterliste war **einmal** gebaut worden, aus einer Zählung von vorhin.
Eine Abfrage in XCUITest löst sich aber erst beim Benutzen auf: Zwischen dem
Bauen der Liste und dem Wischen ging ein Blatt zu, aus drei Bildlaufansichten
wurden zwei, und der Griff nach der dritten brach den Test hart ab.

### Behoben

- Die Behälter sind jetzt **Vorschriften statt Elemente**: Jede zählt beim
  Aufruf neu, und was es dann nicht gibt, wird übersprungen statt angefasst.

Der iPad-Durchgang steht damit bei **40 von 41**; die eine offene Prüfung ist
seit vier Fassungen dieselbe, und jede Runde hat eine andere Stelle derselben
Wurzel freigelegt.

## 0.113.6 — 2026-09-08

**Dieselbe Falle zum dritten Mal, diesmal in der Blätterhilfe.** Die Meldung
lautete „auch nach dem Blättern nicht zu sehen" — also eine Aussage über das
Produkt. Geblättert worden war aber am falschen Ort.

Die Hilfe wählte ihren Behälter nach **Bauart**: Sammlungen vor
Bildlaufansichten. Auf dem iPad ist die **Seitenleiste** eine Sammlung und liegt
damit vor jeder Bildlaufansicht — auch wenn ein Blatt darüber steht. Gewischt
wurde hinter dem Blatt, und die Vorschau bewegte sich nie.

### Behoben

- Die Hilfe wählt nicht mehr, sondern **probiert durch**. Bildlaufansichten
  zuerst, weil ein Blatt in aller Regel eine ist; bewegt der erste Griff
  nichts, ist der nächste dran. Im guten Fall kostet das nichts, im schlechten
  ein paar Sekunden — gegen einen Lauf von einer Stunde gerechnet.

Der Bericht selbst ist in Ordnung: Die Vorschau liegt in einer vertikalen
Bildlaufansicht und ist vollständig erreichbar. Das Bildschirmfoto zeigt die
Seite lesbar; nur reicht die Höhe eines Formularblatts auf dem iPad nicht für
eine ganze Seite, und der Tarifteil steht deshalb weiter unten.

## 0.113.5 — 2026-09-08

**Der Tipp sitzt jetzt, und der Fehlschlag ist eine Zeile weitergewandert** —
zu einer Prüfung, die es genau für diesen Fall gibt: „Der Hochtarif steht im
Baum, ist aber nicht zu sehen."

Das Bildschirmfoto desselben Laufs sagt, dass er zu sehen ist. Die Berichtsseite
steht auf dem iPad vollständig und gut lesbar da. Das Blatt ist dort nur ein
Formularblatt in der Bildschirmmitte und damit deutlich kürzer als auf dem
Telefon, wo es den ganzen Schirm füllt — der Tarifteil steht schlicht weiter
unten.

### Geändert

- Die Prüfung blättert jetzt zum Tarifteil, bevor sie auf Sichtbarkeit besteht.
  **Ihre Zusage bleibt dieselbe:** erreichbar und dann wirklich zu sehen. Zeigte
  die Vorschau wieder leere Seiten — der Fehler, für den es diese Zeile gibt —,
  käme der Text auch durch Blättern nie in Sicht, und sie fiele wie zuvor.

## 0.113.4 — 2026-09-08

**Auf dem iPad war von siebzehn gefallenen Prüfungen noch eine übrig — und es
war dieselbe Falle wie zwei Fassungen zuvor, nur an einer anderen Stelle.**

```
Failed to not hittable: Button, {{474.0, 134.5}, …}, label: 'Wärmepumpe'
```

Der Name steht zweimal auf dem Schirm: als Auswahl im Berichtsblatt und in der
Zählerauswahl des Verlaufs dahinter. Auf dem Telefon verdeckt ein Blatt alles,
und `firstMatch` traf die gemeinte Zeile. Auf dem iPad schwebt es als
Formularblatt in der Mitte — der gefundene Knopf lag bei x = 474, also **neben**
dem Blatt, im Schirm dahinter.

### Behoben

- Wo eine Prüfung etwas antippt, nimmt sie jetzt den ersten Treffer, der sich
  auch **bedienen** lässt. Dafür gibt es eine gemeinsame Hilfe, denn die Falle
  hat zwei ganz verschiedene Ursachen und ist deshalb zweimal zugeschlagen:
  Eine Kennung vererbt sich an alles in einem Element (dann trifft man das
  Symbol), und hinter einem Blatt bleibt auf großen Schirmen alles ansprechbar
  (dann trifft man den Schirm dahinter). Beide Male lautet die Meldung „not
  hittable" und nennt eine Stelle, die mit der Ursache nichts zu tun hat.

## 0.113.3 — 2026-09-08

**Die iPad-Prüfung steht jetzt fast am Ende des Laufs.** Das ändert nichts
daran, was geprüft wird — nur daran, wie schnell man erfährt, warum sie
gefallen ist.

GitHub gibt das Protokoll eines Auftrags erst heraus, wenn der **ganze**
Auftrag fertig ist. Stand die Prüfung wie bisher in der Mitte, lagen zwischen
dem Fehlschlag und seiner Begründung rund dreißig Minuten Bilderlauf. Bei fünf
Runden hintereinander war das die teuerste Zeile der Datei. Jetzt folgen darauf
noch zwei Schritte von zusammen zwei Minuten.

Doppelt gebaut wird dadurch nichts: `run.sh` legt für das iPad ohnehin einen
Bau an, wenn keiner daliegt, und die Prüfung benutzt ihn weiter. Ein eigenes
Ableseverzeichnis behält sie — sonst zählt der Schritt „Datenschutz-Datei" in
einem Paket, das er nicht meint.

Nebenwirkung, und eine gute: Der Schritt „Datenschutz-Datei im gebauten Paket"
wurde bisher übersprungen, sobald die iPad-Prüfung fiel. Er läuft jetzt in
jedem Fall.

## 0.113.2 — 2026-09-08

**Die Fehlermeldung des iPad-Laufs hat einen Mangel für die Vorlesefunktion
aufgedeckt, nach dem niemand gesucht hat.** Sie lautete:

```
Failed to tap … identifier: 'ziel-Zähler', label: 'gauge.medium'
```

`gauge.medium` ist der Name des Symbols aus dem Zeichensatz von Apple. Er stand
in der Seitenleiste als **Beschriftung** neben dem Wort „Zähler" — wer die App
hört statt sie zu sehen, bekam dort technisches Vokabular vorgelesen. Das
schließt Produktprinzip 6 aus, und aufgefallen ist es nur, weil eine Prüfung
danebengriff.

### Behoben

- Das Symbol in der Seitenleiste ist für die Vorlesefunktion **stumm**, und die
  Zeile ist ein einziges Element. Es ist Schmuck neben einem Wort, das schon
  dasteht.
- Damit greift auch die Prüfung wieder: Vorher waren Symbol und Schrift zwei
  Elemente, die Kennung galt für beide, und der erste Treffer war das Symbol —
  ein Symbol allein nimmt keinen Tipp entgegen. Die Prüfhilfe nimmt zusätzlich
  den ersten Treffer, der sich **antippen lässt**; sie fängt damit die Klasse
  ab und nicht den einen Fall.

## 0.113.1 — 2026-09-08

**Die Kennung war richtig, der Griff danach nicht.** Auf dem iPad meldete der
Lauf: „Failed to tap ziel-Verlauf: Multiple matching elements found", darunter
ein Baum aus neun geschachtelten Elementen.

### Behoben

- Die Seitenleistenzeile wird über `.matching(identifier:).firstMatch` gesucht
  statt über den Zugriff per Index. Beide finden sie — aber der Index verlangt,
  dass es **genau eine** gibt, und eine Kennung an einer Zeile vererbt sich an
  alles, was darin steckt. `kartenstand-Gas` und `forecast-strip` gehen in
  dieser Datei seit jeher den ersten Weg; die Abweichung hat einen Lauf
  gekostet. Dasselbe für `erfassung-schritt`.

Von neunzehn gefallenen Prüfungen auf dem iPad sind damit siebzehn übrig
gewesen: Der Starttest und der Erfassungsschirm mit seinen zwei Zählwerken sind
in 0.113.0 grün geworden. Die verbleibenden siebzehn hängen alle an demselben
Griff.

## 0.113.0 — 2026-09-08

**Der Klick-Dummy kann jetzt Tablet.** Unter dem Gerät steht ein Knopf „Auf dem
Tablet ansehen": Der Rahmen wird breit, an die Stelle der Tab-Leiste tritt die
Seitenleiste mit den drei Zielen, und die Karten der Übersicht stehen im
Raster. Seit 0.112.0 wichen App und Entwurf darin voneinander ab, und das ist
nach Regel 2 ein Fehler und kein Zustand.

Geprüft wird das auch: `check-prototype.mjs` schaltet am Ende jedes Durchgangs
in den breiten Rahmen und sieht nach, ob die Seitenleiste steht, die Tab-Leiste
fort ist, alle drei Ziele da sind, die Karten wirklich nebeneinanderstehen und
der Wechsel über die Seitenleiste ankommt — in Hell und in Dunkel. Ein
nachgezogenes Layout, das niemand prüft, ist keins.

### Behoben

- **Der Bau von 0.112.3 ist gar nicht durchgelaufen.** Eine Umarbeitung hat
  die Variable `zweiter` gelöscht und eine Verwendung vierzig Zeilen weiter
  unten stehen lassen. Behoben, und die Prüfung des Erfassungsschirms sieht an
  dieser Stelle jetzt auf den **Inhalt** der Zeile statt auf ihr Dasein.
- Dass nach dem Sichern die Übersicht wieder dasteht, wird daran geprüft, dass
  das Blatt **weg** ist. Auf dem iPad heißt schon die erste Zeile der
  Seitenleiste „Übersicht", und zwar auch, während das Blatt offen ist — die
  Prüfung war dort erfüllt, bevor irgendetwas gesichert wurde.

### Hinzugefügt

- `scripts/check-verwaiste-namen.py` fängt genau den Fehler oben ab, bevor ein
  Mac dafür anspringt. `swiftc -parse` liest die **Form** und löst keine Namen
  auf; eine gelöschte Variable ist syntaktisch einwandfrei, und der Bau merkt
  es erst nach neunzig Sekunden auf einem gemieteten Rechner. Die Prüfung
  arbeitet am Unterschied zum letzten Stand, lässt Kommentare und Fließtext
  außen vor — sonst schlägt sie bei jedem „zweiter Versuch" an — und behält
  dabei, was in einer Zeichenkette in `\(…)` steht, denn das ist eine echte
  Verwendung.
- Sie hängt in `scripts/pruefen.sh` und in der CI. Dort klont der Lauf jetzt
  zwei Commits statt einem: Ohne Vorgänger gäbe es nichts zu vergleichen, und
  der Schritt wäre grün, ohne etwas angesehen zu haben.

## 0.112.3 — 2026-09-08

**Die Begründung von 0.112.2 war falsch, und das steht hier, bevor irgendetwas
anderes steht.** Dort hieß es, die Seitenleiste starte auf dem iPad zugeklappt
und das sei ein Produktfehler. Sie war offen. Der Beleg, auf den ich mich
gestützt hatte, war ein Knopf „Seitenleiste ausblenden" im
Zugänglichkeitsbaum — den habe ich als Zeichen fürs Zuklappen gelesen. Er sagt
das Gegenteil: Was sich ausblenden lässt, ist eingeblendet.

Herausgekommen ist es durch das Bildschirmfoto desselben Laufs. Es zeigt die
Leiste offen, mit allen drei Zielen, und die Karten daneben im Raster. Drei
Läufe auf einem gemieteten Mac sind vergangen, bevor jemand hingesehen hat.

### Behoben

- **Die drei Ziele in der Seitenleiste tragen eine Kennung** (`ziel-Verlauf`
  und so fort), und die Prüfung greift danach. Vorher wurde geraten, als was
  SwiftUI eine Seitenleistenzeile meldet: als Zelle nicht da, als Knopf nicht
  da — und auf dem Bild war sie die ganze Zeit. Wie eine Zeile gemeldet wird,
  ist nichts, worauf sich eine Prüfung stützen darf.
- **Der Erfassungsschirm trägt eine Kennung für seine Schrittzeile.** Auf dem
  iPad schwebt das Blatt über der Übersicht, und die bleibt ansprechbar: Die
  Prüfung suchte den ersten Text, der mit „Einspeisung" anfängt, und fand die
  Einspeisezeile der Karte dahinter — „Einspeisung 2.555 kWh, ≈ 209,48 €
  vergütet" statt „Einspeisung, Zählwerk 2 von 2". Auf dem Telefon verdeckt
  das Blatt alles, und der Griff ging jahrelang gut.

### Geändert

- **Der Zustandsabzug in Fehlermeldungen sagt jetzt, wenn er abgeschnitten
  ist**, und führt Kennungen mit. Zwei Läufe lang stand in einer Meldung
  „Verlauf ist nicht zu finden", und im Abzug daneben fehlte Verlauf
  tatsächlich — es waren aber genau 40 Einträge, also so viele, wie der Deckel
  zuließ. Ob der Eintrag fehlte oder nur abgeschnitten war, ließ sich nicht
  unterscheiden. Ein Abzug, dem man nicht ansieht, dass er unvollständig ist,
  führt in die Irre statt aus ihr heraus.
- `columnVisibility: .all` bleibt, aber aus einem anderen Grund als in
  0.112.2 behauptet: Es sagt, was gelten soll, statt es der Vorgabe zu
  überlassen.
- Die Prüfung des Erfassungsschirms schaut nach dem Zurückgehen wieder auf den
  **Inhalt** der Zeile. Mit fester Kennung ist sie immer da; ein bloßes
  „existiert" hätte ab jetzt nichts mehr geprüft.

### Offen

- Der Klick-Dummy hat noch kein breites Layout. App und Entwurf weichen seit
  0.112.0 darin voneinander ab — nach Regel 2 ein Fehler, kein Zustand.
- Für den App Store fehlt der iPad-Bildschirmfotosatz. `asc-einreichung.py`
  kennt bisher nur `APP_IPHONE_67`.

## 0.112.2 — 2026-09-08

**Auf dem iPad stand beim Start nur die Übersicht. Verlauf und Zähler lagen
hinter einem Symbol in der Ecke.** Das war kein Prüffehler mehr, sondern ein
Fehler in der App — und er wäre ohne den zweiten Durchgang bis in den App Store
gekommen.

### Behoben

- Die Seitenleiste steht jetzt offen, wenn die App aufgeht
  (`columnVisibility: .all`). Ohne diese Angabe klappt sie die Vorgabe im
  Hochformat zu: Der Zugänglichkeitsbaum enthielt „Verlauf" und „Zähler"
  **überhaupt nicht**, nur einen Knopf „Seitenleiste ausblenden". Auf dem
  Telefon stehen die drei Ziele die ganze Zeit da; auf dem größeren Gerät zu
  verschwinden ist die Sackgasse aus Produktprinzip 4. Zuklappen darf man sie
  weiter — sie fängt nur nicht zugeklappt an.

### Geändert

- Die Begründung an `.navigationSplitViewStyle(.balanced)` behauptete, der
  Stil sorge dafür, dass sich beide Spalten den Platz teilen. Das stimmt
  nicht: Der Stil bestimmt die Aufteilung, *wenn* beide Spalten stehen — ob
  sie stehen, ist eine andere Angabe. Die Zeile ist berichtigt, nicht ergänzt.
- `testAppLaunchesAndOffersItsThreeDestinations` klappt eine zugeklappte
  Seitenleiste bewusst **nicht** auf. Eine Prüfung, die sich selbst hilft,
  deckt genau den Fehler zu, für den es sie gibt — „erreichbar nach einem
  Tipp" ist nicht „da". Beim Wechseln mitten im Ablauf darf die Hilfe
  aufklappen; dort geht es um den Weg, nicht um die Zusage.

### Offen

- Der Klick-Dummy hat noch kein breites Layout. App und Entwurf weichen seit
  0.112.0 darin voneinander ab — nach Regel 2 ein Fehler, kein Zustand.
- Für den App Store fehlt der iPad-Bildschirmfotosatz. `asc-einreichung.py`
  kennt bisher nur `APP_IPHONE_67`.

## 0.112.1 — 2026-09-08

**Die iPad-Prüfung aus 0.112.0 lief, und sie hat drei Dinge gefunden — alle
drei in der Prüfung selbst, keins am Produkt.** Genau dafür war der zweite
Durchgang gedacht.

### Behoben

- **19 von 41 Oberflächenprüfungen fielen auf dem iPad**, jede mit demselben
  Satz: „Die Tab-Leiste kennt den Eintrag Verlauf nicht". Auf einem breiten
  Fenster gibt es seit 0.112.0 keine Tab-Leiste mehr, sondern eine
  Seitenleiste. Der Test hielt damit eine **Bauform** fest, wo die Zusage
  lautet: Von jedem Schirm aus kommt man an alle drei Ziele. Er sucht das Ziel
  jetzt dort, wo das Fenster es hat — in der Tableiste oder in der
  Seitenleiste. Auf dem iPhone ändert sich dadurch nichts; dort war der Lauf
  grün und ist es geblieben.
- **Der Auftrag lief 50 Minuten gegen eine Grenze von 45** und wurde als
  „cancelled" gemeldet, obwohl alle Schritte durch waren. Zwei Durchgänge
  brauchen rund 52 Minuten; die Grenze steht jetzt auf 75. Eine Grenze, die
  immer greift, sagt über den Stand nichts mehr aus.
- **Die dreizehn iPad-Bilder kamen nirgends an.** Sie landen in `build/ipad`,
  und sowohl der Zweig `screenshots` als auch das Artefakt kannten nur
  `build`. Zehn Minuten gemieteter Mac für Dateien, die niemand je zu sehen
  bekam. `publish-shots.sh` nimmt jetzt mehrere Ordner in **einem** Aufruf
  entgegen — zwei Aufrufe hätten einander überschrieben, denn der Zweig wird
  bei jedem Lauf neu geschrieben. Die iPad-Bilder tragen `ipad-` vor dem
  Namen.

### Geändert

- Die Rückfrage vor dem Löschen wird zusätzlich als Sprechblase gesucht: Auf
  dem iPad erscheint ein `confirmationDialog` am auslösenden Knopf, nicht als
  Blatt am unteren Rand.
- Wo eine Prüfung die zweite Zeile einer Liste antippt, greift sie jetzt in
  die **vorderste** Liste. `app.cells` umfasste auf dem iPad auch die drei
  Zeilen der Seitenleiste.
- `testAppLaunchesAndShowsTabs` heißt jetzt
  `testAppLaunchesAndOffersItsThreeDestinations` — der alte Name benannte das
  Bedienelement, der neue die Zusage.

### Offen

- Der Klick-Dummy hat noch kein breites Layout. Seit 0.112.0 weichen App und
  Entwurf darin voneinander ab, und das ist nach Regel 2 ein Fehler und kein
  Zustand.
- Für den App Store fehlt der iPad-Bildschirmfotosatz. `asc-einreichung.py`
  kennt bisher nur `APP_IPHONE_67`.

## 0.112.0 — 2026-09-07

**Die App läuft jetzt auf dem iPad — als eigene Oberfläche, nicht als
vergrößertes Telefon.**

`TARGETED_DEVICE_FAMILY` stand seit 0.37.0 auf `"1"`, und das war richtig: Wer
den Schalter allein umlegt, bekommt eine auf 13 Zoll gezogene
Telefonoberfläche, dazu eine Prüfung durch Apple **auf** einem iPad und eine
Bewertung, die länger steht als der Fehler. Geändert hat sich deshalb zuerst
die Oberfläche.

| Fenster | Navigation | Übersicht |
|---|---|---|
| schmal | Tableiste, wie seit 0.1 | Karten untereinander |
| breit | Seitenleiste mit den drei Zielen | Karten im Raster |

**Entschieden wird nach der Fensterbreite, nicht nach dem Gerät.** Ein iPad im
Splitview ist schmal und bekommt die Telefonoberfläche; ein Fenster ändert
seine Klasse, während die App läuft. Wer `userInterfaceIdiom` fragt, bekommt in
jeder dieser Lagen die falsche Antwort.

Das Raster steht auf `.adaptive(minimum: 320)`: Dieselbe Angabe trägt das ganze
Fenster, die Hälfte und das Drittel, ohne dass irgendwo eine Spaltenzahl
festgeschrieben wäre. Der Grund ist Produktprinzip 3 — eine Karte über tausend
Punkte Breite hat drei Zahlen und viel Nichts dazwischen, und „ist alles im
Rahmen" dauert dann länger als auf dem Telefon.

**Geprüft werden beide Familien, nicht eine.** `scripts/sim.sh` wählt jetzt
wahlweise das neueste iPhone oder das neueste iPad, `test.sh` und `run.sh`
reichen die Wahl durch, und die CI läuft die Oberflächentests zweimal — mit
getrennten Ableseverzeichnissen, sonst zählt der Schritt danach die
Datenschutz-Datei in einem Paket, das er nicht meint. Die iPad-Bilder landen in
`build/ipad`.

Der zweite Durchgang kostet rund fünfzehn Minuten auf einem gemieteten Mac. Er
läuft deshalb in der CI und nicht in der schnellen Schleife: Die Seitenleiste
ändert den Zugänglichkeitsbaum, und ob die Prüfungen dort noch greifen, will
man vor der Auslieferung wissen und nicht aus einer Bewertung.

Das Widget trägt die Familie ab jetzt ausdrücklich statt über die Vorgabe. Eine
Erweiterung, die weniger Geräte trägt als die App, lehnt Apple beim Hochladen
ab, und die Meldung nennt das Widget nicht.

**Was noch fehlt, bevor das iPad im Store steht:** die Bildschirmfotos für den
iPad-Satz in App Store Connect. Der Einreichlauf kennt bisher nur
`APP_IPHONE_67`.

---

## 0.111.0 — 2026-09-07

**Die Texte, die eine Funktion beschreiben, werden jetzt geprüft und nicht nur
gemeint.** Vom Gründer verlangt: Sie müssen professionell wirken und nicht wie
von einer KI klingen.

Die Website wird seit dem 28. August auf Floskeln und Gedankenstriche geprüft.
Die Store-Texte nicht — dabei sind sie die härtere Sorte: Ein Satz auf der
Website ist in zwei Minuten geändert, ein Satz im App Store braucht eine neue
Fassung und eine Prüfung durch Apple.

`scripts/check-store-texte.py` zählt in jedem Textblock von
`docs/09-appstore.md`:

| Was | Schwelle |
|---|---|
| Floskeln aus `scripts/floskeln.txt` | keine |
| Gedankenstriche | einer je 250 Wörter, wie bei der Website |
| Kurze Sätze am Stück | höchstens zwei; drei sind ein Slogan |
| Ausrufezeichen | keins |
| Werbliche Wir-Form | keine |

Die Floskelliste steht ab jetzt **einmal** und wird von beiden Prüfungen
gelesen. Zwei Kopien wären die vierte Stelle in diesem Projekt, an der zwei
Fassungen auseinanderlaufen.

**Und sie hat sofort angeschlagen — in dem Text, der seit dem 4. September im
Laden steht:**

```
Beschreibung: 6 Gedankenstriche auf 636 Wörter (bis 3)
Beschreibung: 5 kurze Sätze am Stück — das ist eine Dreierkette, kein Gedanke
```

Die Kette war „Unbegrenzt viele Zähler. Zähler mit zwei Zahlen. Kosten und
Preise. Den Verbrauchsbericht ohne Schriftzug. Je 1,99 €." Fünf Bruchstücke,
die aussehen wie eine Anzeige. Daraus ist ein Satz geworden, und drei
Gedankenstriche sind Komma, Doppelpunkt und Punkt gewichen. Die Beschreibung
ist damit 3975 Zeichen lang und geht mit der nächsten Fassung hinaus.

**Zwei Fehlalarme desselben Laufs sind ebenfalls behoben**, und das war der
wichtigere Teil: Eine Preisliste ist keine Dreierkette, und „Auf unseren
Servern liegen sie nicht — wir haben keine." ist keine Werbung, sondern der
beste Satz des Textes. Eine Prüfung, die auf dem richtigen Text anschlägt, wird
nach dem zweiten Mal ignoriert.

Gegenprobe mit einem absichtlich generierten Text („Erlebe die smarte Art …!
Wir freuen uns, dir eine umfassende und intelligente Auswertung zu
präsentieren. Verbrauch. Kosten. Kontrolle."): vier Funde, alle vier Wege
greifen.

Die Regeln dahinter stehen im Skill `selbstsprechend`, neuer Abschnitt
„Funktionstexte" — samt der einen, die nur Versionshinweise betrifft: **Nichts
als „neu" verkaufen, was schon beworben war und nur nicht ging.** Deshalb hieß
es bei 1.0.1 „Der Abgleich über iCloud läuft jetzt wirklich" und nicht „Neu:
iCloud-Abgleich".

---

## 0.110.2 — 2026-09-07

**Fassung 1.0.1 ist freigegeben.** Eingereicht am 6. September um 05:53 UTC,
durch nach gut sechsundzwanzig Stunden, ohne Rückfrage:

```
Fassung 1.0.1: READY_FOR_SALE, appVersionState READY_FOR_DISTRIBUTION
reviewSubmissions 68046b63 — submittedDate 2026-09-06T05:53:26, state COMPLETE
```

Damit ist beim Käufer, was seit dem 4. September in der Beschreibung stand und
niemanden erreichte: der iCloud-Abgleich und das Feld auf dem Sperrbildschirm.
Dazu die Kostenspalten für Monat, Quartal und Jahr samt Erklärblatt aus Bau 26.
`AFTER_APPROVAL` hat gehalten — niemand musste einen Knopf drücken.

**Und ein letzter Stolperstein, der beinahe eine Falschmeldung geworden wäre.**
Zum Zeitpunkt der Freigabe gab Apples öffentliches Verzeichnis noch die alte
Fassung zurück:

```
App Store Connect:                READY_FOR_SALE, Einreichung COMPLETE
itunes.apple.com/lookup:          1.0 | 2026-09-04T23:00:15Z
```

Beides zur selben Minute abgefragt. Das Verzeichnis zieht erst binnen Stunden
nach — es ist der Zwischenstand, nicht die Auskunft. Vier Nachschauen lang war
der Lookup der billige Vorabtest, und er hätte diese eine als „noch nicht
durch" gemeldet.

> **Wer zwei Quellen hat, muss sagen, welche gilt.** Die schnellere ist selten
> die richtige, und ein Zwischenstand, den man für einen Befund hält, ist
> genau die Fehlerklasse, an der dieses Projekt schon eine Woche verloren hat.

Nachgetragen in `12-auslieferung.md` (samt der zwei Stellen, die eine zweite
Fassung nicht kannten) und in der Übergabe.

---

## 0.110.1 — 2026-09-06

**Fassung 1.0.1 ist bei Apple.** Eingereicht um 05:53 UTC, mit Bau 32:

```
Fassung 1.0.1: WAITING_FOR_REVIEW, releaseType AFTER_APPROVAL
reviewSubmissions 68046b63 — submittedDate 2026-09-06T05:53:26
   ⇒ beigefügt: appStoreVersions d0e7e473 {'versionString': '1.0.1'}
```

Zwei Fehler dabei gefunden, beide in dem, was **ich** über die Sache gesagt
habe, nicht in dem, was geschah.

**Der Lauf meldete „Fassung 1.0 der Einreichung hinzugefügt".** Hinzugefügt
wurde 1.0.1 — der Satz war fest hineingeschrieben, aus der Zeit, als es nur
eine Fassung gab. Wer das Protokoll liest, glaubt ihm; deshalb ist der
Nachweis nicht aus diesem Satz gekommen, sondern aus der Diagnose, die den
beigefügten Datensatz zeigt. Der Satz nennt jetzt, was tatsächlich hinzugefügt
wurde.

**Und die Fähigkeitsausgabe von gestern zeigt nicht, was ich behauptet habe.**
In 0.109.0 stand, sie mache die fehlende Zuordnung sichtbar
(`APP_GROUPS: ohne Zuordnung ← hier stünde die Kennung`). Am 6. September
gegengeprüft, nachdem Bau 32 mit Berechtigungen durchgegangen war, die
Zuordnung also nachweislich stand:

```
· de.karjoth.pulsemeter: 4 Fähigkeiten
    ICLOUD: [{"key": "ICLOUD_VERSION", "options": [{"key": "XCODE_6"}]}]
    APP_GROUPS: ohne Zuordnung ← hier stünde die Kennung
```

Dieselbe Ausgabe wie im nicht zugeordneten Zustand. Der `settings`-Block trägt
die **Einstellungen** einer Fähigkeit, nicht die Kennungen dahinter — die gibt
Apples Schnittstelle nirgends her. Eine Prüfung, die im richtigen und im
falschen Zustand dasselbe sagt, prüft nichts.

Die Ausgabe bleibt, weil die eingeschalteten Fähigkeiten wirklich dort stehen —
aber sie behauptet nichts mehr über die Zuordnung, und darüber steht jetzt eine
Zeile, die das ausdrücklich sagt. Die Probe darauf ist und bleibt das
Signieren. Berichtigt in `06-uebergabe.md` und `12-auslieferung.md`, wo dieselbe
Behauptung stand.

---

## 0.110.0 — 2026-09-06

**Die Fassung wird jetzt gesagt, nicht geraten.** Voraussetzung für 1.0.1, und
unterwegs eine Falle entschärft, die genau einmal zugeschlagen hätte.

`asc-einreichung.py` hatte `versionString` fest auf `"1.0"`, und beide Skripte
nahmen ansonsten `daten[0]` aus der Liste der Fassungen. Mit einer einzigen
Fassung war das dasselbe. Mit 1.0 im Laden und 1.0.1 daneben ist es eine Wette
auf Apples Sortierung — bei dem einen Ablauf dieses Projekts, der nach außen
wirkt.

Beide suchen die Fassung jetzt **nach Namen**, aus `PULSE_FASSUNG`, und beide
Abläufe fragen beim Start danach. Gibt es sie nicht, nennt der Einreichlauf
alle vorhandenen Fassungen mitsamt Zustand, statt stillschweigend eine andere
anzufassen.

**Und der Text hätte gestimmt und trotzdem der falsche sein können.**
`store_text` nahm den ersten Block unter einer Überschrift. Unter „Neue
Funktionen" stehen sie je Fassung untereinander — 1.0.1 hätte also die
Versionshinweise von 1.0 bekommen, und aufgefallen wäre es niemandem, weil ein
Text ja dasteht. Mit `fuer=` wird der Block hinter „Für <Fassung>:" genommen.
Gegenprobe:

```
1.0     240 Zeichen   Die erste Fassung. Zählerstände eintragen …
1.0.1   525 Zeichen   Der Abgleich über iCloud läuft jetzt wirklich …
9.9       0 Zeichen   (leer)
```

Fehlt der Block, meldet der Lauf das als offenen Punkt — eine Fassung ohne
Versionshinweise geht nicht still durch.

Die Hinweise für 1.0.1 stehen in `docs/09-appstore.md`. Sie sagen bei iCloud
und Sperrbildschirm „läuft jetzt wirklich" und nicht „neu": Beides war in 1.0
eingebaut und beworben und kam nur nicht beim Nutzer an.

---

## 0.109.0 — 2026-09-06

**Bau 32 bringt zum ersten Mal den iCloud-Abgleich und das Feld auf dem
Sperrbildschirm mit.** Belegt, nicht vermutet:

```
Berechtigungen gehen mit: App/PulseMeter.entitlements, Widget/PulseWidget.entitlements
Bau 32 steht bereit, die Testhinweise sind eingetragen.
· Bau 32: VALID — hochgeladen 2026-09-05T22:32
```

Am Code lag es nie. Der Abgleich stand seit Monaten als erste Stufe im
Speicheraufbau und ist nie angesprungen, weil ohne Berechtigung Stufe zwei
greift — derselbe Speicher, nur ohne Abgleich, und ohne ein Wort darüber.

**Gefehlt haben fünf Handgriffe im Portal, und die Anleitung sprach von zwei.**
Das ist der eigentliche Befund dieser Runde. `docs/12-auslieferung.md` sagte
seit dem 29. August „es bleiben also genau zwei Klicks im Portal" und
beruhigend dazu „die Häkchen dafür stehen schon". Beides stimmte — und
zusammen ergaben sie eine falsche Auskunft:

| | |
|---|---|
| Anlegen | zwei Klicks, wie beschrieben |
| **Zuordnen** | drei weitere, an anderer Stelle, **nicht** beschrieben |
| Und danach | das **Save oben rechts**, sonst ist nichts gespeichert |

Das Häkchen an der Fähigkeit setzt das Skript selbst. Wer die App-ID öffnet,
sieht deshalb eine angehakte Zeile — und die Liste dahinter, die sagt *welche*
Gruppe, ist leer und hinter einem zweiten Knopf versteckt. Der Gründer hat den
Schritt zweimal für erledigt gehalten, völlig zu Recht.

Gekostet hat das die Bauten 27 bis 31, acht Tage, und einen Bau im Store, der
zwei beworbene Sachen nicht kann. Nachgetragen ist es jetzt an drei Orten: als
Tabelle mit allen fünf Schritten in `12-auslieferung.md`, als Befund im
Baukasten, und als Prüfmittel in `asc-warum.py`, das die Fähigkeiten roh
ausgibt — zwanzig Sekunden auf Ubuntu statt zwanzig Minuten auf einem
gemieteten Mac.

Dabei noch ein 400 behoben: `bundleIds/{id}/bundleIdCapabilities` gibt es so
nicht, die Fähigkeiten hängen über `include` an der Kennung. Dieselbe Klasse
wie „`limit` gehört nicht an eine Einzelressource" — ein Einwand gegen die
Anfrage, nicht gegen die Sache.

**Offen bleibt der Laden.** Dort steht weiter Bau 25. Der nächste Schritt ist
eine Fassung 1.0.1 mit Bau 32; dafür muss `versionString` in
`asc-einreichung.py` erst von der fest verdrahteten `"1.0"` zu einem
Aufrufwert werden.

---

## 0.108.4 — 2026-09-06

**Die Diagnose zeigt jetzt, was an den App-IDs wirklich hängt.**

Vier Bauten hintereinander scheiterten am selben Satz, und die Einrichtung
meldete dabei durchgehend „ICLOUD stand schon". Beides stimmte: Die *Fähigkeit*
war eingeschaltet, die *Kennung* dahinter nicht zugeordnet — und kein Werkzeug
hat den Unterschied sichtbar gemacht. Wer es wissen wollte, musste einen Bau
von zwanzig Minuten verbrennen.

`asc-warum.py` gibt deshalb die Fähigkeiten beider App-IDs jetzt **roh** aus,
mitsamt ihrem `settings`-Block. Steht dort nichts, druckt es

```
APP_GROUPS: ohne Zuordnung ← hier stünde die Kennung
```

Das ist die einzige Auskunft dazu, die sich von außen holen lässt, und sie
kostet zwanzig Sekunden auf einem Ubuntu-Läufer statt zwanzig Minuten auf
einem gemieteten Mac.

**Zwischenstand dazu:** Nach Bau 31 trägt `de.karjoth.pulsemeter` beides,
Gruppe und Behälter. Offen ist nur noch die Gruppe an
`de.karjoth.pulsemeter.widget`. Gescheitert war es zweimal daran, dass nach
*Configure → Continue* das **Save oben rechts** ausblieb — die Auswahl sieht
danach getroffen aus und ist nicht gespeichert.

---

## 0.108.3 — 2026-09-05

**Warum der offene Handgriff aussieht, als wäre er getan.**

Der Gründer hat die beiden Kennungen angelegt und danach zweimal gefragt, ob
das nicht schon erledigt sei. Es war eine berechtigte Frage, und die Antwort
liegt an uns: Bau 29, wortgleich mit Bau 28:

```
error: Provisioning profile "… App Store" doesn't match the entitlements
file's values for the com.apple.developer.icloud-container-identifiers and
com.apple.security.application-groups entitlements.
```

**Das Häkchen bei „App Groups" und „iCloud" ist gesetzt — von uns.**
`asc-berechtigungen.py` setzt es bei jedem Lauf über die Schnittstelle und
meldet „stand schon". Wer die App-ID im Portal öffnet, sieht deshalb zwei
angehakte Zeilen und hält die Sache für abgeschlossen. Leer ist die Liste
**hinter** dem Knopf *Configure* daneben: welche Gruppe, welcher Behälter. Und
genau die kann das Skript nicht füllen, weil Apple dafür keinen Pfad anbietet.

> Wo ein Skript die halbe Einrichtung übernimmt, beschreibt die Anleitung nicht
> nur den Rest, sondern auch **woran man den Rest erkennt** — sonst sieht
> „halb" wie „ganz" aus.

Nachgetragen in der Übergabe und im Baukasten. Nur Dokumente.

---

## 0.108.2 — 2026-09-05

**Anlegen ist nicht zuordnen.** Bau 28 kam zum ersten Mal bis zum Signieren —
und scheiterte dort mit einer Meldung, die genau sagt, was los ist:

```
Berechtigungen gehen mit: App/PulseMeter.entitlements, Widget/PulseWidget.entitlements

error: Provisioning profile "PulseMeter de.karjoth.pulsemeter App Store"
doesn't match the entitlements file's values for the
com.apple.developer.icloud-container-identifiers and
com.apple.security.application-groups entitlements.
```

Die beiden Kennungen **gibt es** — das war der Schritt davor. Sie hängen nur
nicht an der App-ID, und ein Verteilprofil trägt nur, was die App-ID trägt. Im
Portal sind das zwei getrennte Handgriffe, und der zweite sieht aus wie eine
Wiederholung des ersten.

Zuordnen über die Schnittstelle geht nicht — dieselben 404 wie beim Anlegen,
und dieselbe Ursache: Diese Ressource gibt es dort nicht.

**Damit ist die Kette dort, wo sie hingehört.** Der Bau ist die Probe, die die
Schnittstelle nicht liefern kann, und er hat sie erbracht. Was fehlte, war nur
die Anleitung daneben: Der Lauf schreibt das Bauprotokoll jetzt mit und hängt
bei genau dieser Meldung die Handgriffe an, statt den Xcode-Satz allein stehen
zu lassen.

Nebenbei behoben, und es hätte teuer werden können: `xcodebuild | tee`
verschluckt den Rückgabewert. Ohne `PIPESTATUS` hätte der Schritt ab jetzt als
gelungen gegolten, auch wenn nichts entstanden wäre — ein grüner Lauf ohne Bau
ist schlimmer als ein roter.

---

## 0.108.1 — 2026-09-05

**Mein Torwächter von gestern hing an einer Bedingung, die nie eintreten
kann.** Bau 27 ist daran gescheitert — nachdem der Gründer die beiden
Kennungen im Portal angelegt hatte:

```
Offen — das muss jemand im Portal anklicken:
  · group.de.karjoth.pulsemeter:  keine Schnittstelle (404)
  · iCloud.de.karjoth.pulsemeter: keine Schnittstelle (404)
```

**Der 404 gilt dem Pfad, nicht der Kennung.** App-Gruppe und iCloud-Behälter
gibt es in Apples Schnittstelle nicht; jede Abfrage darauf antwortet 404,
**egal ob sie angelegt sind oder nicht**. Beide landeten trotzdem in der Liste
„offen", und damit konnte `bereit=ja` niemals herauskommen.

Solange das nur eine Warnung war, ist es zwanzig Bauten lang nicht aufgefallen.
In 0.107.2 habe ich daraus einen Torwächter gemacht — und der sperrte damit
jeden Bau aus, für immer, unabhängig davon, was im Portal steht.

> **Eine Bedingung, die nie eintreten kann, sieht aus wie eine, die zu Recht
> nicht eintritt.** Steht genau so seit Wochen im Baukasten. Wer eine Warnung
> zum Fehler befördert, prüft zuerst, ob ihr Signal überhaupt umschlagen kann.

Behoben, und die Unterscheidung ist die eigentliche Änderung:

| | Bedeutet | Zählt gegen `bereit`? |
|---|---|---|
| **Offen** | nachgelesen und fehlt wirklich | ja |
| **Nicht prüfbar** | Apple hat dafür keinen Pfad | **nein** |

Was nicht prüfbar ist, wird weiterhin genannt — nur eben als das, was es ist.
**Die Probe darauf ist das Signieren:** Fehlt eine der beiden Kennungen
wirklich, passt das Verteilprofil nicht zur Berechtigungsdatei und
`xcodebuild archive` bricht ab. Das ist eine Aussage über die Welt; ein 404 auf
einen Pfad, den es nicht gibt, ist keine.

---

## 0.108.0 — 2026-09-05

**Der erste Bau, der den iCloud-Abgleich und das Widget wirklich mitbringt.**

Der Gründer hat die beiden fehlenden Kennungen im Entwicklerportal angelegt —
`group.de.karjoth.pulsemeter` und `iCloud.de.karjoth.pulsemeter`. Das war der
einzige Grund, warum seit Bau 5 jeder Bau ohne Berechtigungsdatei fuhr: Apple
bietet für diese beiden keine Schnittstelle an, sie mussten von Hand angelegt
werden.

Am Code hat sich dafür **nichts** geändert, und das ist der Punkt. Der Abgleich
war die ganze Zeit gebaut — `PulseStore.container(cloudKit: true)` als erste
Stufe, `.automatic` gegen die private Datenbank, das Schema von Anfang an
CloudKit-tauglich (alles optional, `Int64` statt `Double`). Er ist nie
angesprungen, weil Stufe eins ohne Berechtigung scheitert und Stufe zwei
derselbe Speicher ohne Abgleich ist. Eine App, die still das Richtige tut,
sieht genauso aus wie eine, die still nichts tut.

Was dieser Bau also zum ersten Mal kann:

- **Abgleich zwischen zwei Geräten mit derselben Apple-ID.** Zähler,
  Zählwerke, Ablesungen, Tarife, Abrechnungszeiträume. Ohne Konto, ohne
  Schalter, ohne dass jemand etwas einrichtet.
- **Das Feld auf dem Sperrbildschirm.** Ohne App-Gruppe las das Widget im
  app-eigenen Ordner statt im gemeinsamen und blieb dauerhaft leer.

Beides steht seit dem 4. September in der Store-Beschreibung und auf der
Kaufseite. Bis zu diesem Bau war beides ein Versprechen ohne Deckung — jetzt
nicht mehr. Der nächste Schritt ist eine Fassung 1.0.1 in den Store, denn dort
steht noch Bau 25.

Geprüft wird das nicht mehr auf Zuruf: `testflight.yml` hält seit 0.107.2 an,
wenn die Berechtigungen nicht mitgehen. Dieser Lauf ist der erste, der an
diesem Torwächter vorbeikommt, statt ihn auszulösen.

---

## 0.107.3 — 2026-09-05

**Die Website hat einen halben Tag lang behauptet, es gebe die App nicht zu
kaufen — direkt unter einem Abzeichen, das in den Laden führt.** Gefunden hat
das der Gründer, nicht die Prüfsuite.

`appstore-knopf.sh` legt genau **einen** Block um: das Abzeichen. Drei Sätze
drumherum stimmten nur vor der Freigabe, und die hat nie jemand angefasst:

| Wo | Was dort stand |
|---|---|
| Unter den Knöpfen | „Die App ist noch nicht im App Store. Der Entwurf im Browser rechnet aber schon…" |
| Über den Preisen | „Kaufen kann man noch nichts: Die App ist nicht im Store. Die Beträge unten sind die geplanten Preise, keine gültigen." |
| Der auffälligste Knopf | „Jetzt ausprobieren" → auf den Klick-Dummy bei `claude.ai` |

Der Knopf ist **weg**, nicht umgehängt. Das Abzeichen daneben ist die
Aufforderung; ein zweiter, größerer Knopf in einen Entwurf, der nicht das
Produkt ist, nimmt ihr die Wirkung. Der Klick-Dummy bleibt, wofür er da ist:
Arbeitsmittel im Repository.

Die beiden Absätze sind ersetzt, nicht nachgeschärft — sie erklärten, warum es
nichts zu laden gibt, und diese Frage stellt sich nicht mehr. Was jetzt über
den Preisen steht, ist am 5. September auf der Produktseite im Laden
gegengelesen: Alles freischalten 4,99 €, die vier einzelnen je 1,99 €,
Erinnerungen 0,99 €. Also gültige Beträge, keine geplanten.

**Und zwei neue Prüfungen, damit es nicht wieder auseinanderläuft:**

- **Widerspruch.** Führt das Abzeichen in den Laden, darf kein Satz auf der
  Seite das Gegenteil behaupten. Geprüft wird die Übereinstimmung, nicht der
  einzelne Satz.
- **Kein Verweis auf ein Arbeitsmittel.** Keine Seite verlinkt `claude.ai`.

Gegenprobe gemacht: Mit dem alten Stand schlagen beide an und nennen die
Fundstellen. Die Sätze automatisch mitschalten wäre der falsche Weg gewesen —
ein Skript, das Fließtext umschreibt, erzeugt Sätze, die niemand gelesen hat.
Jetzt nennt die Prüfung die Widersprüche, und geschrieben werden sie von Hand.

---

## 0.107.2 — 2026-09-05

**Die App im Laden kann keinen iCloud-Abgleich und kein Widget. Beides ist
gebaut, beides steht in der Store-Beschreibung, und beides ist im
ausgelieferten Bau nicht drin.**

Aufgefallen an einer harmlosen Frage — „wie funktioniert das mit dem
iCloud-Abgleich eigentlich, ich hab's noch nie gesehen". Die Antwort stand in
den Protokollen der Bauten 25 und 26, seit dem 29. August:

```
Offen — das muss jemand im Portal anklicken:
  · group.de.karjoth.pulsemeter:   keine Schnittstelle (404) — im Portal anlegen
  · iCloud.de.karjoth.pulsemeter:  keine Schnittstelle (404) — im Portal anlegen

::warning::Die Berechtigungen stehen noch nicht vollständig.
Berechtigungen bleiben leer.
```

Die **Fähigkeiten** an der App-ID stehen alle. Was fehlt, sind die beiden
**Kennungen** — App-Gruppe und iCloud-Container —, und dafür bietet Apple keine
Schnittstelle. Also fährt jeder Bau ohne Berechtigungsdatei: Stufe eins des
Speichers scheitert, Stufe zwei greift, die App läuft und gleicht nichts ab.
Das Widget liest ohne App-Gruppe im falschen Ordner und bleibt leer.

**Warum es niemandem auffiel.** Der Lauf hat es jedes Mal gesagt — als
`::warning::` unter zwölfhundert Zeilen Bauprotokoll, in einem Lauf, der grün
endete. Und zum Zeitpunkt der Entscheidung war sie richtig: „die zwei Wochen
Eigennutzung sind wichtiger als der Abgleich" (`docs/07-v1-plan.md`). Nur hat
sich die Lage geändert, als 1.0 in den Store ging, und die Warnung ist die
geblieben, die sie war.

> **Eine Warnung, die bei jedem Lauf dasteht, ist keine Warnung mehr.** Sie
> gehört an dem Tag zum Fehler gemacht, an dem ihr Anlass die Bedeutung
> wechselt — sonst wird sie zur Landschaft.

Also: **`testflight.yml` hält jetzt an**, wenn Widget und Abgleich nicht
mitgehen. Wer trotzdem bauen will, setzt beim Start den Haken „Auch bauen, wenn
Widget und iCloud-Abgleich nicht mitgehen" — die Entscheidung bleibt möglich,
sie ist nur nicht mehr die stille Vorgabe.

**Und ein Kommentar, der eine Absicht als Zustand ausgab.** In
`PulseMeterApp.init` stand bei der dritten Speicherstufe: „Der Nutzer sieht in
der Übersicht, dass nichts gesichert wird." Es gibt keine solche Zeile, in
keiner Ansicht. Wer diese Stufe erreicht, verliert seine Eingaben beim Beenden
und erfährt es nicht. Der Kommentar sagt das jetzt; die Stufe bleibt, weil eine
App, die gar nicht startet, schlechter ist, und erreicht hat sie bisher niemand.

Zu tun bleibt, was nur der Gründer kann: die zwei Kennungen unter
<https://developer.apple.com/account/resources/identifiers/list> anlegen.
Danach zieht der nächste Bau die Berechtigungen von selbst an.

---

## 0.107.1 — 2026-09-05

**Mein eigenes Skript hat den Fehler gemacht, den diese Datei seit Wochen
katalogisiert.** Erster Lauf von `zahlen.yml`, jede Analytics-Anfrage:

```
403 FORBIDDEN_ERROR — The API key in use does not allow this request
```

Und was stand am Ende? „Noch keine Zahlen. Das ist erwartbar … Kein Grund, hier
etwas zu reparieren." Grüner Lauf, falsche Aussage. Ein misslungener Aufruf war
wieder zu einer Aussage über die Welt geworden — geschrieben in derselben
Stunde, in der ich die Regel dazu in den Baukasten getippt habe.

Behoben: Der Aufrufmantel zählt jeden Fehlschlag mit, und „nichts gefunden" hat
jetzt zwei Ausgänge.

| Lage | Was dasteht | Rückgabe |
|---|---|---|
| Apple hat geantwortet, Bericht ist leer | „noch keine Zahlen — und diesmal wirklich keine" | 0 |
| 403 auf die Berichte | „Der Schlüssel darf diese Berichte nicht lesen", samt Weg zur Behebung | **1** |
| Andere Fehlercodes | wie viele, welche, und dass der Lauf nichts über die Zahlen aussagt | **1** |

**Der Befund selbst gehört dem Gründer.** Derselbe Schlüssel legt die App an,
pflegt die Käufe und reicht ein — die Analytics-Berichte hängen an seiner
**Rolle**, nicht an der App. Anzuheben in App Store Connect unter Benutzer und
Zugriff › Integrationen; ein Skript kommt da nicht heran. Solange das nicht
passiert ist, sammelt Apple nichts, und jeder Tag zählt.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.107.0 — 2026-09-05

**Aufrufe und Ladungen, ohne sich irgendwo anzumelden.**
`scripts/asc-zahlen.py` und der Ablauf `zahlen.yml` holen die Zahlen aus App
Store Connect: wie oft die App im Store auftauchte, wie oft jemand die
Produktseite geöffnet hat, wie oft sie geladen wurde und wie viele davon
Erstinstallationen waren.

**Warum das nicht bis nächste Woche warten durfte.** Apple sammelt diese Zahlen
erst, wenn man sie anfordert. Ein Bericht mit `accessType: ONGOING` fängt am Tag
der Anforderung an — was davor liegt, kennt er nicht. Wer eine Woche wartet, hat
eine Woche verloren. Die App steht seit gestern Abend im Laden; die Anforderung
gehört also heute gestellt und nicht dann, wenn jemand die erste Zahl sehen
will.

Zweite Nebenbedingung, an die am Tag der Not niemand denkt: Apple **stoppt** die
Anforderung wieder, wenn monatelang keiner die Berichte abruft
(`stoppedDueToInactivity`). Deshalb läuft der Ablauf täglich und nicht nur auf
Zuruf — ein Abruf am Tag hält sie am Leben. Das Skript legt eine fehlende
Anforderung außerdem von sich aus wieder an.

Rückwirkend geht es über `ONE_TIME_SNAPSHOT`, bis 365 Tage zurück; der Knopf
dafür sitzt am Ablauf.

Zwei Dinge, die dabei bewusst so gebaut sind:

- **„Noch keine Daten" ist nicht „0 Ladungen".** Apple stellt einen Tagesbericht
  frühestens am Folgetag bereit. Solange nichts da ist, sagt das Skript genau
  das und schreibt keine Null hin — eine Null wäre eine Aussage, „noch nichts"
  ist eine andere.
- Die Berichte werden **nicht** namentlich festgenagelt. Apple wechselt zwischen
  „App Downloads" und „App Downloads Standard" und zwischen „Impressions" und
  „Impressions Unique Device"; verglichen wird deshalb auf Teilzeichenketten,
  und was nicht erkannt wird, wird mitsamt seinen Spalten aufgezählt statt
  stillschweigend übergangen.

Nur Skripte und Abläufe. Kein App-Code, kein Bau.

---

## 0.106.6 — 2026-09-05

**Zählora ist im App Store.** Seit dem 4. September, 23:00 UTC, kostenlos, in
Deutschland. Gelesen bei Apple selbst, nicht im eigenen Skript:

```
https://itunes.apple.com/lookup?id=6802262743&country=de
Zählora – Zähler & Verbrauch | 1.0 | 2026-09-04T23:00:15Z | Gratis
```

**Und fünf Stunden lang sagte die eigene Website, es sei noch nicht so weit.**
`live-schalten.yml` hat um 00:10 UTC richtig gemerkt, dass die Fassung auf
`READY_FOR_SALE` steht, das Abzeichen umgelegt und gepusht — und ist danach rot
geworden:

```
POST …/actions/workflows/website.yml/dispatches
403 Resource not accessible by integration
```

Ein Push mit dem `GITHUB_TOKEN` löst absichtlich keinen weiteren Ablauf aus.
Deshalb stößt der letzte Schritt die Veröffentlichung selbst an — und genau
dafür fehlte `permissions: actions: write`. Der Commit war da, also sah es
erledigt aus; dass der Lauf danach fehlschlug, hat niemand angesehen. Ergebnis:
Die App stand im Laden, die Seite versprach sie für „bald" — der eine Zustand,
gegen den es diesen Ablauf überhaupt gibt.

Drei Änderungen daraus:

- Die Berechtigung ist ergänzt.
- Die Veröffentlichung hängt jetzt am **umgelegten Knopf**, nicht an der
  Freigabe. Sonst hätte der Stundenplan von der Freigabe an jede Stunde eine
  Veröffentlichung angestoßen, die nichts ändert.
- **Am Ende wird die Seite abgerufen, nicht der Push gezählt.** Zehn Versuche
  über fünf Minuten; findet sich der Verweis auf den Laden nicht, wird der Lauf
  rot und sagt warum. Diese Prüfung läuft weiter stündlich mit — sie hätte den
  Fehler binnen einer Stunde gemeldet.

Die Adresse kommt dabei aus dem `canonical` der Seite. Sie ein viertes Mal
hinzuschreiben wäre genau die Doppelung, die `check-strings.py` sonst
zusammenhält.

Nur Abläufe und Dokumente. Kein App-Code, kein Bau.

---

## 0.106.5 — 2026-09-04

**Ein Zweig, der sich aus der Cloud nicht löschen lässt — und die Meldung sagt
das Gegenteil.**

Regel 4 verlangt, zusammengeführte Arbeitszweige zu löschen. Für
`claude/setup-pruefung-4qyr2u` ging das dreimal nicht, und der Grund stand
verdeckt im Protokoll:

```
error: RPC failed; HTTP 403
send-pack: unexpected disconnect while reading sideband packet
Everything up-to-date
```

Die letzte Zeile liest sich wie Erfolg und ist der Rückfall auf einen zweiten
Versuch. Der Zwischenknoten dieser Umgebung lässt Schreiben zu, aber kein
Entfernen von Zweigen. Am `git ls-remote` nachgesehen: Der Zweig steht
unverändert da.

**Also stehen lassen.** Er ist vollständig in `main` und schadet nicht. Im
Baukasten steht jetzt, dass ein Löschversuch aus der Cloud einmal unternommen
und am `ls-remote` nachgeprüft wird — nicht an der Meldung.

Nur Dokumente. Kein App-Code, kein Bau.

---

## 0.106.4 — 2026-09-04

**Bau 26 liegt in TestFlight, und zum ersten Mal ist das belegt statt vermutet.**

```
Bau 26: VALID — hochgeladen 2026-09-04T10:32
Bau 25: VALID
```

Regel 4 verlangt als Beleg „Bau N: VALID" und ausdrücklich keine Vermutung —
und bis heute konnte das kein Werkzeug beantworten. Der Einreichlauf nennt nur
den Bau **an der Fassung**, und der ist bei einer Fassung in Prüfung der alte.
Ob der frisch hochgeladene durch die Verarbeitung ist, stand nirgends. Die
Diagnose listet jetzt die letzten fünf Bauten mit ihrem Zustand.

Auf Bau 26: die drei Kostenspalten auf der Übersicht und das Erklärblatt
hinter der Abschlagszahl. Zeile in `docs/12-auslieferung.md` nachgetragen, und
die Übergabe zeigt wieder den Stand von heute statt den von vorgestern.

**Nebenbei: sechs Einträge hier hatten keine Umlaute mehr.** Von 0.105.10 an
stand „Pruefung" und „Loesungscenter" in dieser Datei — kein Beschluss, sondern
ein Nebeneffekt davon, dass diese Einträge über die Shell geschrieben wurden.
Zurückgesetzt; der Rest der Datei war nie betroffen.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.106.3 — 2026-09-04

**Der macOS-Lauf war rot, und er hatte in beiden Punkten recht.**

Hier zeigt sich, wofür die Oberflächentests da sind: Unter Linux lässt sich
SwiftUI nicht übersetzen, `swiftc -parse` war sauber, und beide Fehler wären
sonst erst auf dem Telefon aufgefallen.

**Erstens: Ich hatte die Vorlesebeschriftung überschrieben.** Der neue Knopf
auf der Übersichtskarte trug

```swift
.accessibilityLabel("Wie diese Zahl entsteht")
```

und damit war der Betrag weg. Wer die App hört statt sie zu sehen, bekam an
der folgenreichsten Stelle den Namen des Knopfs statt „≈ 288,12 € Guthaben".
Der Test sucht nach „Guthaben" und schlug an. Jetzt steht es als
`accessibilityHint` daneben, und die Zahl bleibt die Beschriftung.

**Zweitens: Die neue Kostenzeile war nicht selbstsprechend.** Es stand nur
„August · 2,83 €" da. Dass es Geld ist, verriet allein das Währungszeichen —
gehört wurde „August, 2,83 €" ohne jeden Zusammenhang. Der Test erwartete eine
Beschriftung, die mit „Kosten" anfängt, und lag damit richtig: Ueber den drei
Zeiträumen steht das Wort jetzt wieder, in beiden Fassungen.

**Und einmal die Prüfung selbst nachgezogen, nicht abgeschwächt.** Der Test
verlangte wörtlich „Kosten bis 1. Mai". Das Enddatum steht jetzt in der
Jahresspalte („bis 1. Mai") statt in einer eigenen Zeile. Geprüft wird deshalb
weiter die Eigenschaft — irgendwo auf der Karte nennt der Betrag sein
Enddatum —, nur nicht mehr am alten Wortlaut. Genau so stand es schon in der
Begründung dieses Tests: sonst hält er den Wortlaut fest statt der Aussage.

---

## 0.106.2 — 2026-09-04

**Eine Antwort im Lösungscenter reicht nicht — und mein Skript hat das
verdeckt.**

Gestern hieß es hier, die Antwort habe die Ablehnung aufgehoben und es brauche
kein erneutes Einreichen. Vierzehn Stunden später, gemessen:

```
Fassung 1.0: READY_FOR_REVIEW     (unverändert)
Bei der Prüfung: UNRESOLVED_ISSUES (unverändert)
```

Nichts hat sich bewegt. `UNRESOLVED_ISSUES` stand in `UNTERWEGS` — der Menge
der Zustände, in denen eine Einreichung schon läuft. Damit meldete jeder Lauf
„steht schon bei der Prüfung. Nichts zu tun", und genau das war falsch: Der
Zustand heißt **Apple wartet auf uns**. Er ist die Aufforderung zu handeln,
nicht der Beleg, dass gehandelt wurde.

Zwei Änderungen, beide klein:

`UNTERWEGS` sind jetzt nur `WAITING_FOR_REVIEW` und `IN_REVIEW`. Und
`vorbereitete()` nimmt eine Einreichung in `UNRESOLVED_ISSUES` mit — sie
enthält die Fassung und die fünf Käufe bereits. Eine neue anzulegen hieße,
die Fassung ein zweites Mal zu vergeben; daran ist am 29. August ein Lauf mit
einer Meldung über die Fassung gescheitert, deren Ursache die Einreichung war.

Damit findet der Einreichlauf die bestehende Einreichung, sieht die Fassung
darin und schickt nur ab — statt etwas Neues anzulegen.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.106.1 — 2026-09-03

**Die App hatte eine Sackgasse, die der Entwurf nicht hat — und der Entwurf
einen Rechenfehler, den niemand sah.**

Der Gründer hat im Klick-Dummy auf „≈ 288,12 € Guthaben" getippt, das Blatt
„Wie diese Zahl entsteht" bekommen und gemerkt: In der App kommt man dort nicht
weiter. Das ist die folgenreichste Zahl der App — wer ihr glaubt, ändert seinen
Abschlag — und ohne Weg dahinter eine Sackgasse (Produktprinzip 4). Der Betrag
auf der Karte ist jetzt ein Knopf, und `App/ExplainView.swift` zeigt die
Herleitung.

**Beim Nachbauen fiel auf, dass das Blatt selbst falsch rechnete.** Auf seinem
Bildschirmfoto standen 947,68 € Arbeitspreis und 154,80 € Grundpreis über einer
Summe von 911,88 €:

```
947,68 + 154,80 = 1.102,48
Erwartete Kosten:   911,88
Unterschied:        190,60
```

Die 190,60 € sind die Einspeisevergütung. `projectedCost` zieht sie ab, das
Blatt nannte sie nirgends. Ein Schirm mit der Überschrift „Wie diese Zahl
entsteht", der einen Schritt verschweigt, ist schlimmer als gar keiner: Er
sieht aus wie eine Herleitung.

Die Zeile steht jetzt da, negativ wie auf einer Rechnung — in beiden Fassungen.

**Und die Aufschlüsselung ist jetzt eine Zusicherung des Rechenkerns, keine
Sache der Oberfläche.** `PrepaymentOutlook.Breakdown` trägt die Posten, und
`sum` muss `projectedCost` ergeben. Zwei Tests halten das fest, einer mit und
einer ohne Anlage. Gegenprobe: Lässt man die Vergütung weg, meldet der Test
`689.47 ≠ 496.90` — dieselbe Form wie auf dem Bildschirmfoto. Im Entwurf prüft
`check-prototype.mjs` dasselbe, indem es die sichtbaren Zeilen addiert; ohne
die Vergütungszeile steht dort `1102.48 = 911.88`.

262 Prüfungen im Entwurf, 238 Tests im Rechenkern.

Der Nachbau in SwiftUI ist hier nicht übersetzbar — `swiftc -parse` ist sauber,
der macOS-Lauf ist der Beleg.

---

## 0.106.0 — 2026-09-03

**Die Übersicht zeigt Kosten für Monat, Quartal und Jahr.**

Vom Gründer verlangt: „wenn man die preise freigeschaltet hat, ich will dann
auch in der übersicht immer die preise sehen auf monats, quartals, jahres
preise." Bis hierher stand auf der Karte eine einzige Zeile — das laufende
Jahr.

Jetzt stehen drei Beträge nebeneinander, und zwar **nebeneinander und nicht
untereinander**: Die Karte trägt schon Stand, Einspeisung und Abschlag; drei
weitere Zeilen hätten sie über die Bildschirmhöhe geschoben, und Produktprinzip
3 verlangt den Überblick ohne Scrollen. Nebeneinander sind sie zudem
vergleichbar, ohne dass der Blick zurückspringt.

**Jeder Betrag wird für seinen eigenen Zeitraum gerechnet.** Den Monat aus dem
Jahr zu teilen wäre die wiederkehrende Fehlerklasse dieses Projekts in
Reinform — ein Zeitraum, den die Daten abdecken, geteilt durch einen, den sie
nicht abdecken. Bei einem Gaszähler läge das im Februar um mehr als das
Doppelte daneben. Widerspruchsfrei sind die drei trotzdem, weil `CostEngine`
den Grundpreis tagesgenau umlegt und nicht je Aufruf.

**Die Beschriftung nennt den Abschnitt beim Namen:** „August", „3. Quartal",
„2026" — nicht seine Art. „Monat" wäre zweideutig: dieser Monat oder je Monat?
Deckt das Jahr nicht von Anfang an, steht dort „seit 3. August" statt der
Jahreszahl; dieselbe Genauigkeit, die die einzelne Zeile schon hatte.

Ohne den Kauf `costsAndTariffs` steht dort **nichts** — geprüft an derselben
Stelle, durch die jeder Betrag muss. Das ist die Lehre aus 0.104.0, wo die
Anzeige daran hing, *ob* Tarife vorliegen, statt daran, ob jemand sie gekauft
hat.

Neu im Rechenkern: `PeriodEngine.runningRange(containing:granularity:)` und
`slot(of:granularity:)` — der **laufende** Abschnitt bis heute, nicht der
volle. Mit dem vollen bekäme der September am 2. September den Grundpreis eines
ganzen Monats.

**Die Gegenprobe hat die Prüfung widerlegt, nicht den Code.** Die erste Fassung
prüfte `Monat ≤ Quartal ≤ Jahr`. Mit einer um einen Monat verschobenen
Quartalsgrenze fing das Quartal im August an, war damit gleich dem Monat, und
`2,83 ≤ 2,83` ging durch. Jetzt steht dort `<`, und die Sabotage fällt.

236 Tests in `PulseCore` (5 neue: alle zwölf Monate gegen ihr Quartal, Silvester,
Neujahr, Verschachtelung), 258 Prüfungen im Entwurf (16 neue).

---

## 0.105.12 — 2026-09-03

**Die Zeile von heute Mittag war falsch, und zwar aus derselben Bequemlichkeit
wie dreimal vorher.**

In 0.105.11 stand, `UNRESOLVED_ISSUES` gehöre „zum alten Vorgang". Grundlage
war eine einzige Zustandsänderung — REJECTED wurde READY_FOR_REVIEW — und der
Rest war dazuerzählt. Vier Stunden später nachgemessen, was die Einreichung
tatsächlich enthält:

```
6 Einträge, alle READY_FOR_REVIEW
· "appStoreVersion": {"data": {"id": "be468160-..."}}
```

Es ist kein alter Vorgang, sondern derselbe, in dem Fassung 1.0 seit dem
2. September liegt. `UNRESOLVED_ISSUES` heißt „Apple hat gefragt und wartet
auf Antwort" — die Antwort liegt seit 14:51 dort.

**Was belegt ist:** Die Fassung ist nicht mehr abgelehnt und liegt in einer
Einreichung. **Was nicht belegt ist:** ob Apple von selbst weiterprüft. Vier
Stunden ohne Bewegung sind kein Beweis dafür; das ist bei Apple eine
gewöhnliche Wartezeit. Die Uebergabedatei sagt jetzt beides getrennt und nennt
den nächsten Schritt, falls sich bis morgen nichts bewegt.

Nur Dokumente. Kein App-Code, kein Bau.

---

## 0.105.11 — 2026-09-03

**Die Antwort im Lösungscenter hat die Ablehnung selbst aufgehoben.**

Der Gründer hat die Bildschirmaufnahme und den Text um 14:51 abgeschickt.
Unmittelbar danach gemessen:

```
Fassung 1.0: READY_FOR_REVIEW     (vorher REJECTED)
Bei der Prüfung: UNRESOLVED_ISSUES
```

Es braucht also **kein** erneutes `--einreichen`; eine Antwort im
Lösungscenter stößt die Prüfung wieder an. Das war vorher offen und ist
jetzt gemessen statt vermutet.

**Die zweite Zeile ist die Falle.** Der Zustand der Einreichung bleibt auf
`UNRESOLVED_ISSUES` stehen — er gehört zum abgeschlossenen Vorgang. Wer nur
darauf sieht, hält die Sache für blockiert. Maßgeblich ist der Zustand der
**Fassung**. Dieselbe Klasse wie schon dreimal in dieser Woche: zwei Angaben,
jede für sich stimmig, und die falsche davon beantwortet die Frage nicht.

Nur Dokumente. Kein App-Code, kein Bau.

---

## 0.105.10 — 2026-09-03

**Apple nimmt nicht jedes Zeichen, und sagt das erst beim Schreiben.**

```
Text for whatsNew contains invalid characters:'[U+2500, U+2713]'
```

Der Lauf, der die Testhinweise nachträgt, brach ab. Nicht am neuen Text — die
beiden Einträge davor zitieren Protokollzeilen, und darin stehen ein
Rahmenstrich und ein Haken. Die Aufbereitung entfernte Auszeichnung und
Backticks, aber keine Zeichen, die Apple verbietet.

**Das ist keine Kosmetik, sondern eine Sperre.** Der Bau wäre ohne
Testhinweise stehen geblieben — genau der Zustand, der hier zehn Bauten lang
unbemerkt war, nur diesmal mit Fehlermeldung.

`nur_erlaubte_zeichen()` bildet die bekannten Fälle auf ASCII ab
(Rahmenstriche, Pfeile, Haken) und wirft alles Uebrige weg, **was es
ausdrücklich meldet**. Stillschweigend zu löschen wäre schlimmer als der
Abbruch: Der Text käme durch und niemand wüsste, dass etwas fehlt.

Gegengeprüft an drei Proben: Protokollzeilen werden lesbar, deutscher Text mit
Umlauten, Euro, Anführungszeichen, Prozent und Gedankenstrich bleibt
unangetastet, ein Emoji fällt mit Meldung heraus. Der Mittelpunkt bleibt
zugelassen — er ist seit zehn Bauten der Aufzählungspunkt.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.105.9 — 2026-09-03

**Apples Rückfrage beantwortet — und dabei einen falschen Satz gefunden, der
seit Wochen bei Apple stand.**

Die Ablehnung ist Richtlinie 2.1 „Information Needed": ein Entwicklerkonto ohne
Prüfhistorie, sieben Fragen, kein Mangel an der App. Sechs davon sind Text und
stehen jetzt in `docs/09-appstore.md`, von wo der Lauf sie ins Feld „Notes"
überträgt; die siebte ist eine Bildschirmaufnahme auf einem echten Gerät, die
nur der Gründer machen kann. Die Schritte dafür stehen daneben.

**Der Text ist jetzt englisch.** Apple fragt auf Englisch; wer in der Sprache
der Frage antwortet, wird sicher verstanden. Die Oberfläche bleibt deutsch —
und die Wörter, die ein Prüfer auf dem Bildschirm sucht, stehen deshalb mit
Umlaut im Text und nicht in Umschrift. Der erste Entwurf hatte „Zaehlora" und
„Uebersicht"; damit wäre der Text an der einen Stelle wertlos gewesen, an der
er zum Bildschirm passen muss.

**Und der alte Text war falsch.** Er sprach von „fünf Einmalkäufe — vier
einzelne Funktionen und ein Bündel". Es sind sechs: fünf einzelne und ein
Bündel. `Entitlement.swift` führt sie namentlich, und die Summe der Einzelnen
ergibt 8,95 €, was mit vier Käufen zu 1,99 € nicht aufgeht. In App Store
Connect standen die ganze Zeit sechs Käufe auf `READY_TO_SUBMIT` — die Zahl im
Text hat ihnen nur nie jemand gegenübergestellt. Dieselbe Klasse wie der
Preisplan gestern: Zwei Angaben, jede für sich stimmig, nie nebeneinander
gehalten.

Jede Aussage im Text ist am Quelltext geprüft: kein einziger `URLSession`-Aufruf
in `App/`, `Packages/`, `Widget/` und `Shared/`, also keine fremden Dienste;
Beträge fest auf Euro in deutscher Schreibweise, also keine regionalen
Unterschiede; keine eigenen Bilddateien, nur Apples SF Symbols. Was **nicht**
darin steht: dass der Bau auf einem echten Gerät geprüft wurde. Das kann nur
der Gründer sagen.

Nur Dokumente. Kein App-Code, kein Bau.

---

## 0.105.8 — 2026-09-03

**Apple hat 1.0 abgelehnt, und die Schnittstelle sagt nicht warum.**

```
Fassung 1.0: REJECTED
Bei der Prüfung: UNRESOLVED_ISSUES
```

Sechs Wege abgefragt, sechs Absagen — `appStoreVersionSubmission`,
`resolutionCenterThreads` an drei Stellen, `resolutionCenterMessages`,
`appStoreReviewAttachments`. Damit ist gemessen und nicht vermutet: **Der
Ablehnungsgrund ist über die Schnittstelle nicht zu bekommen.** Er steht im
Lösungscenter in App Store Connect und kommt per E-Mail, und dorthin kommt nur
der Gründer.

Zwei Dinge am Werkzeug, beide aus diesem Lauf:

**Der Ablehnungsblock steht jetzt am Ende der Diagnose.** Ein Protokoll wird von
hinten gelesen — die Werkzeuge liefern das Ende. Stand er oben, kostete jede
Antwort darauf einen zweiten Lauf.

**`limit` gehört nicht an eine Einzelressource.** Fünf der sechs Wege
antworteten „gibt es nicht", einer mit 400: „The parameter 'limit' can not be
used with this request". Das war ein Einwand gegen meine Anfrage, nicht gegen
den Pfad — ohne den Parameter gefragt, kam die eigentliche Auskunft.

Nur Skripte und Dokumente. Kein App-Code, kein Bau. Bau 25 bleibt in TestFlight
nutzbar, die Käufe bleiben `READY_TO_SUBMIT`, die Preisstufe bleibt gesetzt.

---

## 0.105.7 — 2026-09-02

**Eingereicht. `WAITING_FOR_REVIEW`. Es war die Preisstufe.**

```
✓ Fassung 1.0 der Einreichung hinzugefügt
Eingereicht. Zustand: WAITING_FOR_REVIEW
```

Vier Tage „appStoreVersions … is not in valid state", und die Oberfläche von
App Store Connect sagt es in einem Satz: „Wähle unter ‚Preis' eine Preisstufe
aus." Es war nie eine gewählt.

**Im eigenen Protokoll stand es vom ersten Tag an:**

```
── Preisplan
   v1/apps/6802262743/appPriceSchedule  →  200
   {}
```

Gelesen als „vorhanden, hat eben keine Attribute". Gemeint war: leer. Ein
Preisplan ist ein Objekt ohne eigene Attribute — seine ganze Aussage steckt in
dem, was an ihm hängt. Damit ist es dieselbe Fehlerklasse wie zweimal vorher an
diesem Tag, nur an einer dritten Stelle: eine leere Antwort, die sich wie ein
Befund liest.

Der Einreichlauf zählt jetzt die Preise **im** Plan statt den Plan, setzt die
kostenlose Stufe, wenn keine gewählt ist, und liest das Ergebnis nach, statt
dem 201 zu glauben.

**Ein Nebenfehler, der es fast noch einmal verdeckt hätte.** Der erste Filter
lautete `(preis or "")` — und `0.0 or ""` ist `""`. Ausgerechnet die kostenlose
Stufe, die einzige gesuchte, fiel dadurch heraus. Jetzt als Zahl verglichen und
gegen `0`, `0.0`, `"0"`, `"0.00"`, `"0,00"`, `None` und Unsinn gegengeprüft.

Zwei Lehren in den Baukasten:

> Ein Behälter, den es gibt, ist nicht ein Behälter mit Inhalt. Bei Plan, Satz,
> Einreichung, Liste wird gezählt, **was darin liegt**.

> `or` verschluckt die Null. Ein Vorgabewert per `or` ist überall falsch, wo
> `0`, `""` oder `False` zulässige Werte sind.

Und die teuerste, die keine Zeile Code betrifft: **Meldet die Schnittstelle
einen Zustand, den sie nicht begründet, wird nach dem zweiten Fehlschlag die
Oberfläche angesehen** — nicht nach dem zehnten. Vier Tage Ermittlung gegen
einen Blick von einer halben Minute.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.105.6 — 2026-09-02

**Die drei leeren Felder sind gefüllt, und keines war die Ursache.**

`contentRightsDeclaration`, `usesIdfa` und — nach Rückfrage beim Gründer —
`copyright` stehen jetzt. Der Einreichversuch danach scheitert an derselben
Meldung wie am 29. August. Ein gefundener Fehler ist eben noch nicht der Fehler;
das steht seit dem 29. August im Baukasten und gilt hier gegen mich selbst.

Danach zwei Wege bis zu Ende gegangen und beide zu Ende beantwortet:

- Eine Einreichung hält die Fassung nicht nur über ihre Einträge, sondern auch
  über `appStoreVersionForReview` am Objekt. Dieser Pfad antwortet mit **403** —
  ebenso wie `app`, und die App gibt es zweifelsfrei. Damit ist es keine
  Auskunft über die Fassung, sondern über den Schlüssel.
- Die leere Einreichung `68046b63` lässt sich weder löschen (403) noch
  zurückziehen (409, „Resource is not in cancellable state"). Sie enthält
  nichts und stört nicht.

**Was bleibt, ist über die Schnittstelle nicht erreichbar** und steht in der
Oberfläche von App Store Connect: der App-Privacy-Fragebogen und der
Händlerstatus. `docs/06-uebergabe.md` trägt die Messwerte statt der bisherigen
Vermutung, die dort als Befund gelesen wurde.

Zwei Lehren in den Baukasten, beide teuer bezahlt:

> Eine Anzeige, die Leeres wegfiltert, versteckt genau das, was fehlt.

> Neben jede Abfrage, deren Ergebnis man deutet, gehört eine, von der man weiß,
> dass sie etwas finden muss. Antwortet die genauso, deutet man nichts.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.105.5 — 2026-09-02

**Drei Pflichtangaben standen leer, und die Diagnose hat sie weggefiltert.**

Der Gründer fragte, ob ich etwas falsch mache. Ja — und der Fehler war eine
Zeile Darstellungslogik. Die Diagnose blendet leere Werte aus, damit die Zeilen
lesbar bleiben:

```python
merkmale = {k: v for k, v in attribute.items() if v not in (None, "", [], {})}
```

Ein Pflichtfeld, das niemand ausgefüllt hat, **ist** ein leerer Wert. Es fehlte
in der Ausgabe und sah dadurch aus, als gäbe es das Feld nicht. Drei Tage lang
stand in jedem Protokoll, was gesetzt war, und nie, was fehlte.

Roh ausgegeben, sind es drei:

```
contentRightsDeclaration : null   (an der App)
usesIdfa                 : null   (an der Fassung)
copyright                : null   (an der Fassung)
```

Genau das sind die roten Punkte, die App Store Connect in der Oberfläche neben
den Feldern zeigt — und die die Schnittstelle zu „appStoreVersions … is not in
valid state" zusammenfasst, ohne eines davon zu nennen.

Zwei davon setzt der Einreichlauf jetzt selbst, weil sie nachprüfbare Tatsachen
über die App sind: keine fremden Inhalte, kein Werbe-Identifikator. Den
Rechtevermerk setzt er **nicht** — wem die Rechte gehören und wie er genannt
werden will, sagt der Gründer. Ein plausibel geratener Rechtevermerk wäre
dieselbe Sorte Satz wie das erfundene „Kleinunternehmer" im Impressum.

**Und eine eigene Korrektur, im selben Zug.** Eine Stunde vorher hatte ich hier
das Gegenteil behauptet: Die Fassung liege längst in der Einreichung, mein
Skript könne es wegen eines fehlenden `include` nur nicht sehen. Mit `include`
gefragt, antwortet Apple ausdrücklich `"appStoreVersion": {"data": null}` —
fünfmal. Die Fassung liegt wirklich nicht darin, die fünf Einträge sind die
fünf Käufe. Der `include`-Fehler war echt, aber nicht die Ursache; ich habe
eine gefundene Ursache für die Ursache gehalten, ohne Gegenprobe. Dieselbe
Lehre wie am 29. August, diesmal von der anderen Seite.

Ebenfalls gemessen, damit es nicht wieder geraten wird: ein Bildsatz
(`APP_IPHONE_67`, fünf Bilder, alle fertig), Altersfreigabe vollständig
beantwortet, Texte gesetzt, Bau 25 an der Fassung.

Nur Skripte und Dokumente. Kein App-Code, kein Bau.

---

## 0.105.4 — 2026-08-31

**„Das Repo ist privat" stand seit Wochen in `CLAUDE.md` und war falsch.**

Der Gründer hat widersprochen, und statt zu beharren wurde nachgemessen:

```
"private": false,  "visibility": "public"
```

Die Zeile stand in Regel 1a als Begründung dafür, dass GitHub Pages ausscheide.
Sie ist einmal aus einer Annahme entstanden und hat seither niemand geprüft —
dieselbe Art Satz, die dieses Projekt schon dreimal Zeit gekostet hat.

### Geändert

- Die Zeile in `CLAUDE.md` ist ersetzt, nicht ergänzt. An ihrer Stelle steht,
  was gemessen wurde, und die Folge daraus: **Der ganze Umweg aus Regel 1 ist
  verhandelbar.** Über GitHub Pages gäbe es eine feste Adresse für den
  Klick-Dummy statt eines neuen Artifacts je Veröffentlichung — ohne
  Anmeldemaske, mit Historie über die Commits, ohne dass je ein Link
  weiterzugeben wäre. Umgestellt ist nichts: Das ist eine Entscheidung des
  Gründers, keine Nebenwirkung einer Korrektur.
- Dazu, was ein öffentliches Repository sonst heißt: Strategie, Preisfindung,
  Umsatzannahmen und die vollständige Fehlerhistorie sind öffentlich lesbar.
  Für dieses Projekt vertretbar — und der Grund, warum private Kontaktdaten
  ausdrücklich nur in GitHub-Geheimnissen liegen. Diese Trennung war schon
  vorher richtig; jetzt ist sie notwendig.
- `docs/06-uebergabe.md` nennt die Sichtbarkeit und den Einstiegsverweis oben,
  damit eine fremde Sitzung ihn ohne Umweg weitergeben kann.

_Nur Dokumente. Kein App-Code, kein Bau._

---

## 0.105.3 — 2026-08-30

**Die Übergabedatei war zwanzig Tage und siebzig Versionen alt, und nichts
zeigte auf sie.**

`docs/06-uebergabe.md` ist die Datei, aus der eine kalt startende Sitzung den
laufenden Zustand erfährt. Sie stand auf „Stand: 2026-08-10, Version 0.34.1"
und behauptete unter anderem, Paywall und StoreKit fehlten noch — die sind seit
0.90.1 im Store. Eine Sitzung, die sie gelesen hätte, wäre falsch informiert
gewesen.

**Der Grund, warum sie liegenblieb, steht in ihr selbst nicht drin:** In
`CLAUDE.md` kam sie mit keinem Wort vor. Eine kalte Sitzung bekommt `CLAUDE.md`
zugestellt und erfuhr daraus nicht, dass es einen Startpunkt gibt. Ein
Dokument, auf das nichts zeigt, wird nicht gelesen und deshalb auch nicht
gepflegt.

### Geändert

- `docs/06-uebergabe.md` vollständig neu geschrieben, auf den Stand vom
  30. August: wo die Arbeit steht, die eine Sperre und was zu tun ist, sobald
  sie fällt, die fünf Befunde des Audits, die Fehlerklassen, und wie Mac und
  Cloud zusammenarbeiten. Dazu ein eigener Abschnitt **„Das Wissen zum
  Mitnehmen"** mit den vier Skills, ihrer Übertragbarkeit und dem einen Befehl,
  der sie kopiert.
- `CLAUDE.md` zeigt jetzt an erster Stelle des Abschnitts „Wo was liegt" darauf
  — mit dem Unterschied in einem Satz: Diese Datei sagt, *wie* gearbeitet wird,
  die andere, *wo es gerade steht*.
- Die Dateiliste dort nennt außerdem `docs/09-appstore.md`,
  `docs/12-auslieferung.md` und `.claude/skills/`. Alle drei fehlten, und alle
  drei sind das, was eine neue Sitzung als Erstes sucht.

_Nur Dokumente. Kein App-Code, kein Bau. Alle Pfade nachgeprüft, dass sie
existieren._

---

## 0.105.2 — 2026-08-30

**Die Sperre hat einen Namen, und ein Bildschirmfoto hat ihn geliefert.**

Der Gründer hat die Seite `Agreements → Compliance` geschickt. Genau ein
Eintrag steht dort nicht auf aktiv:

| | Stand |
|---|---|
| Verträge für kostenlose und gebührenpflichtige Apps | Aktiv |
| Bankkonto | Aktiv |
| Beide Steuerformulare | Aktiv |
| DAC7-Richtlinie | Aktiviert am 29.08. |
| **Gesetz über digitale Dienste, 27 Länder** | **In Prüfung seit 27.08.** |

Damit ist die Vermutung aus 0.102.4 belegt genug, um danach zu handeln — der
Gegenbeweis wäre erst die Einreichung nach der Freigabe.

### Geändert

- **`sie kosten fünf Minuten` war für einen der beiden Punkte falsch.** Der
  Baukasten führte Datenschutz-Fragebogen und Händlerstatus als ein Paar mit
  demselben Aufwand. Ausfüllen kostet bei beiden fünf Minuten; **gelten** tut
  der Fragebogen sofort und der Händlerstatus erst, wenn Apple geprüft hat. Bei
  uns über drei Tage, und der Starttermin ist daran verstrichen. Die Zeile ist
  geändert, nicht ergänzt.
- `docs/09-appstore.md` bekommt denselben Befund am Punkt selbst: was in der
  Compliance-Tabelle zu sehen ist, welche Meldung dabei herauskommt, und dass
  diese Meldung den Händlerstatus mit keinem Wort erwähnt.

Die Lehre für das nächste Vorhaben steht jetzt an beiden Orten: Der
Händlerstatus wird als **Erstes** eingetragen, Wochen vor dem geplanten Start.
Er ist der einzige Punkt der ganzen Auslieferung, den man nicht durch Arbeit
beschleunigen kann.

_Nur Dokumente. Kein App-Code, kein Bau._

---

## 0.105.1 — 2026-08-30

**An der Fassung 1.0 hing der falsche Bau, und niemand hätte es gesehen.**

Aufgefallen an einer Zeile im Protokoll des Einreichungsversuchs, die wie eine
Erfolgsmeldung aussieht:

```
✓ Bau 24 hängt schon an der Fassung
```

Bau 24 ist der Stand **vor** den Korrekturen von gestern. Er verschenkt über
den Knopf „Beispieldaten anlegen" drei von fünf Käufen und hat kein
Sperrbildschirm-Widget — das die Store-Beschreibung inzwischen bewirbt. Bau 25
steht seit gestern Abend als VALID in TestFlight.

Wäre die Prüfung bei Apple in dieser Zeit durchgegangen, hätte der Laden Bau 24
bekommen: mit dem Loch in der Monetarisierung und mit einer Beschreibung, die
etwas verspricht, das dieser Bau nicht kann.

### Behoben

- `bau_anhaengen()` bestätigte einen vorhandenen Bau, statt ihn zu
  **vergleichen**. Jetzt wird immer der neueste taugliche ermittelt und
  getauscht, wenn ein älterer hängt. Das ist „vorhanden ist nicht richtig" in
  der teuersten Ausprägung: Nichts wird rot, die Zeile liest sich als Erfolg.
- **Die Buildnummer wird gerechnet, nicht sortiert.** Die Abfrage lief mit
  Apples `sort=-version`, und `version` ist eine Zeichenkette. Nachgerechnet:
  absteigend sortiert ergibt `['9', '7', '25', '24']` — beim fünfundzwanzigsten
  Bau hätte der neunte gewonnen. Die Auswahl geschieht jetzt lokal über den
  Zahlenwert. Dieselbe Regel wie beim Sortierfehler in `alle()`: Eine
  Sortierung, die man nicht selbst nachvollzogen hat, ist eine Annahme.

_Gegengeprüft mit einer Liste aus 9, 24, 25 und 7: Die Zeichenkettensortierung
wählt 9, die neue Auswahl 25. `check-namen.py` grün._

_Am Zustand bei Apple ändert das nichts: Die Einreichung scheitert weiter an
`appStoreVersions ... is not in valid state`, seit dem 29. August unverändert.
Der nächste Versuch hängt aber Bau 25 an, statt Bau 24 zu bestätigen._

---

## 0.105.0 — 2026-08-29

**Der Baukasten beschrieb das Gerüst und keine einzige Prüfung.**

Nachgesehen auf die Frage des Gründers, ob das Wissen für eine zweite App
bereitliegt. Antwort: die Lehren ja, die Werkzeuge nein.

- Die Tabelle „Die Teile" nannte `pruefen.sh`, `mac-start.sh`, `melden.sh` und
  die Abläufe — **keine der elf Prüfungen**, die darin laufen. Dabei ist jede
  davon aus einem Schaden entstanden und trägt ihren Anlass im eigenen Kopf.
- `scripts/neues-projekt.sh` kopierte Skills, Melder und Push-Haken. In das
  erzeugte `pruefen.sh` schrieb es `check-strings.py` als **auskommentiertes
  Beispiel**. Ein neues Vorhaben fing bei null an.

### Hinzugefügt

- **Die Tabelle „Die Prüfungen"** im Baukasten: alle elf mit dem, was sie
  fangen, was es ohne sie gekostet hat, und wie übertragbar jede ist.
- `neues-projekt.sh` bringt die vier ohne Projektbezug jetzt mit
  (`check-strings`, `check-namen`, `check-sicherheit`, `check-trefferflaechen`)
  und trägt sie in das erzeugte `pruefen.sh` ein. `check-versprechen.py` kommt
  als Vorlage nach `scripts/vorlagen/`.
- Zwei Lehren von heute: **jedes Store-Feld nennt seine Zeichengrenze in der
  eigenen Überschrift** und wird von dort geprüft, und **eine Gegenprobe wird
  zurückgenommen, nicht zurückgesetzt** — `git checkout <datei>` nimmt nicht
  die letzte Änderung zurück, sondern alle. Mir sind dabei heute drei
  ungespeicherte Korrekturen abhandengekommen.

### Behoben

Zwei Fehler, gefunden beim Ausprobieren der Übertragung selbst:

- **`neues-projekt.sh` legte den Ordner im Quell-Repo an.** Ein relatives Ziel
  löste sich gegen das Quellprojekt auf, weil das Skript vorher dorthin
  wechselt. Wer im Heimatverzeichnis `neues-projekt.sh zweitapp` tippte, bekam
  die zweite App **innerhalb** der ersten, mit eigenem `git init` — ein Depot
  im Depot. Jetzt entsteht sie beim Aufrufer, und ein Ziel im Quellprojekt
  wird abgelehnt.
- **`check-sicherheit.sh` hätte in einem neuen Projekt neun grüne Haken über
  ungelesenen Code gemeldet.** Die Ordnerliste ist projektspezifisch, `grep -r`
  über nicht existierende Pfade findet nichts, und nichts ist kein Treffer. Sie
  bricht jetzt ab und sagt, was zu tun ist. Der erste Prüflauf eines neuen
  Projekts ist deshalb rot — mit Absicht, und die Abschlussliste sagt es vorher.

_231 Tests in PulseCore, alle grün. Klick-Dummy und Website geprüft. Die
Übertragung selbst ausprobiert: ein Projekt aufgesetzt, den erzeugten Prüflauf
gestartet, beide neuen Wächter gegengeprüft. Kein App-Code berührt._

---

## 0.104.2 — 2026-08-29

**Die App-Store-Beschreibung hatte dieselben drei falschen Zusagen wie die
Website — und lag schon bei Apple.**

Der Audit vom 29. August hat die Website Satz für Satz gegen den Quelltext
gehalten. Die Store-Texte standen nicht auf dieser Liste, obwohl sie aus
denselben Behauptungen gebaut sind und obwohl sie der Text sind, den ein Käufer
liest, bevor er zahlt.

### Behoben

- „bei der Heizung sogar Heizperiode gegen Heizperiode" — gibt es nicht. Steht
  jetzt als das da, was es gibt: der Vergleich auf demselben Ausschnitt, und
  der Abrechnungsstichtag für Bericht und Vorschau.
- „Monatlich, vierteljährlich oder wann du willst" — es sind vier feste
  Rhythmen. Dafür steht dort jetzt das Feld auf dem Sperrbildschirm, das es
  seit 0.104.0 wirklich gibt.
- „Du entfernst die App, und die Daten sind weg" — gilt nicht für die
  iCloud-Kopie. Derselbe Satz wie auf der Startseite, dieselbe Korrektur.

### Und die Beschreibung war zu lang

Nach der Korrektur stand sie bei **4152 Zeichen**. Apple erlaubt 4000 und
lehnt darüber ab — am Ende einer Einreichung, nicht davor. Gekürzt auf 3966.

Darunter stand seit Monaten eine von Hand gepflegte Zahl („3844 Zeichen"), die
mit dem nächsten Satz falsch geworden wäre. Sie ist weg. Stattdessen zählt
`check-strings.py` mit: Jedes Feld trägt seine Grenze in der eigenen
Überschrift („max. 4000 Zeichen", „max. 30 Zeichen"), und die Prüfung liest sie
von dort und misst den Block darunter. Gegengeprüft mit 200 Zeichen zu viel —
sie schlägt an.

_231 Tests in PulseCore, alle grün. Klick-Dummy, Website und Zeichenketten
geprüft. Kein App-Code berührt; diese Version endet in `main`._

_**Die Texte liegen schon bei Apple** und werden mit dem Ablauf „Einreichung"
nachgezogen._

---

## 0.104.1 — 2026-08-29

**Bau 25 steht in TestFlight, und der Starttag ist aufgeschrieben.**

Belegt aus dem Protokoll, nicht vermutet: `Bau 25: VALID` und
`Bau 25 steht bereit, die Testhinweise sind eingetragen`. Der Hinweistext kam
diesmal aus dem Änderungsprotokoll seit Bau 24 — der Schritt, der zehn Bauten
lang stillschweigend nichts geschrieben hatte.

### Geändert

- **Meine Aussage über `live-schalten.yml` war falsch, und die Korrektur steht
  jetzt dort, wo sie hingehört.** Ich hatte gemeldet, der Ablauf feuere nicht:
  Um 16:13 UTC standen null Läufe da, obwohl er seit 12:12 mit `23 * * * *` auf
  `main` liegt. Eine halbe Stunde später hatte er gefeuert — um 16:47, nicht
  um :23, und danach wieder nicht. Aus „bisher nicht" war „tut es nicht"
  geworden.

  Der Kommentar im Ablauf sagte „fragt stündlich nach". Er sagt jetzt, was
  gemessen ist: einmal in sechs Stunden. GitHub reiht geplante Läufe bei Last
  ein und lässt sie aus.

### Hinzugefügt

- **`docs/12-auslieferung.md` bekommt einen Abschnitt „Der Starttag".** Zwei
  Handgriffe, je eine Minute, samt dem Weg über `Run workflow` und der Prüfung
  danach an der Seite selbst. Ein Ablauf, auf den man sich nicht verlassen
  kann, gehört in eine Anleitung, nicht in eine Hoffnung.
- **Zwei Bildschirmfotos: die Übersicht ohne Kauf**, hell und dunkel
  (`-pulse-frei`). Von den bisherigen Bildern vor dem Kauf zeigten alle den
  Zähler-Schirm oder die Kaufseite; die Übersicht gab es nur als Pro. Genau
  dort saß der Fehler aus 0.104.0, und ein Bild davon hätte ihn an dem Tag
  gezeigt, an dem er entstand.
- Der Baukasten bekommt „Ein Zeitplan bei GitHub ist keine Zusage" —
  einschließlich des Teils, der wehtut: Ein ausgebliebener Lauf ist kein
  Befund, sondern ein fehlender, und für eine Aussage über einen Zeitplan
  braucht es mehrere Fenster.

_231 Tests in PulseCore, alle grün. Klick-Dummy und Website geprüft, hell und
dunkel. Kein App-Code berührt — diese Version endet in `main` und braucht
keinen eigenen Bau. Die zwei neuen Bildschirmfotos entstehen erst im nächsten
Lauf auf einem Mac; unter Linux ist das nicht zu prüfen._

---

## 0.104.0 — 2026-08-29

**Der Knopf „Beispieldaten anlegen" verschenkte drei von fünf Käufen.**

Er steht im leeren Startzustand, ist in jedem Auslieferungsbau erreichbar und
legt vier Zähler an — mit Photovoltaik, Doppeltarif, Gas-Umrechnung, Arbeits-
und Grundpreisen und Abschlägen. Danach war „Weitere Zähler" überschritten,
„Tag- und Nachtstrom" in Gebrauch und „Kosten und Preise" offen. Dauerhaft.

Die eigentliche Ursache war eine Zeile, die sinnvoll aussieht:

```swift
if tariffs.isEmpty && !purchase.allows(.costsAndTariffs) { … }
```

Die Kostenanzeige fragte, **ob Tarife vorliegen** — nicht, ob jemand sie
gekauft hat. Wer welche hat, sieht Beträge. Beispieldaten legen welche an.

### Behoben

- Ohne den Kauf lädt die App gar keine Tarife mehr in die Ansicht. Damit
  entfallen Kosten, Abschlagsvorschau, Einspeisevergütung und die Beträge im
  Bericht an **einer** Stelle statt an vier. Die eingetragenen Preise bleiben
  gespeichert; nach dem Kauf ist alles unverändert wieder da.
- Der Preiseditor im Zählerformular hing an derselben Ausnahme („wer schon
  einen Tarif hat, behält ihn"). Ihre Begründung war, dass sonst
  unberichtigbare Beträge auf der Übersicht stünden — die stehen jetzt nicht
  mehr da, also ist die Ausnahme entfallen.
- Der Entwurf hatte denselben Fehler in eigener Gestalt: Er fragte
  `if (m.price)`, und alle seine Beispielzähler haben einen Preis. Gegenprobe
  mit dem alten Verhalten: **zwölf Beträge** standen einem Nutzer ohne Kauf auf
  der Übersicht.
- Im Entwurf stand zweimal „Alle vier zusammen" — geschrieben, als es vier
  waren. Die Anzahl wird jetzt gezählt.

### Hinzugefügt

**Das Widget gibt es jetzt auf dem Sperrbildschirm.** Die Website versprach
„ein Feld auf dem Sperrbildschirm", und die Erweiterung kannte nur
`systemSmall` und `systemMedium` — also den Startbildschirm. Gefunden hat es
ein Audit der Website gegen den Quelltext.

- `accessoryRectangular`: Name, Zahl, darunter die Auskunft. Fällt die Ablesung
  an, steht dort die Fälligkeit statt des Zeitraums.
- `accessoryInline`: die eine Zeile neben der Uhr. Der Satz entsteht in
  `WidgetSummary.Meter.inlineSummary(number:)` und ist damit ohne Simulator
  geprüft — Fälligkeit vor Zahl, „noch nie abgelesen" statt „seit 0 Tagen",
  und das „≈" bleibt auch auf dem engsten Platz stehen (Produktprinzip 7).
- `accessoryCircular` fehlt mit Absicht: Ein Ring will einen Anteil zeigen, und
  „wie viel des Jahres ist verbraucht" ist keine Zahl, die diese App kennt.

### Geändert

- `docs/04-monetarisierung.md`: Die Regel „Gesperrt ist das Anlegen, nie das
  Benutzen" stand ohne Einschränkung da und hat genau diese Tür geöffnet. Sie
  gilt für Zähler und Ablesungen — die Arbeit des Nutzers. Ein Euro-Betrag ist
  keine Eingabe, sondern das Erzeugnis der gekauften Leistung und hängt am
  Kauf.

_231 Tests in PulseCore, alle grün (3 neue für die Sperrbildschirm-Zeile).
242 Prüfungen im Entwurf, hell und dunkel (8 neue: ohne Kauf kein Betrag auf
der Übersicht, mit Kauf wieder da). Gegengeprüft, dass die neuen Prüfungen mit
dem alten Verhalten rot werden._

_**Ungeprüft: der Sperrbildschirm selbst.** `accessoryRectangular` und
`accessoryInline` sind ohne Xcode weder baubar noch anzusehen; geprüft ist nur
der Satz, den sie anzeigen. Zu erwarten wäre ein Fehler beim Zuschnitt — der
Streifen ist zwei Zeilen hoch, die Ansicht setzt drei — oder bei
`containerBackground`, das für diese Familien durchsichtig sein muss. Beides
zeigt sich im ersten Simulatorlauf._

---

## 0.103.1 — 2026-08-29

**Die Hilfeseite verkaufte etwas als kostenlos, das 0,99 € kostet.**

Gefunden hat es ein Audit der Website gegen den Quelltext, nicht eine Prüfung.
Auf `zaehlora.pages.dev/hilfe` stand seit 0.100.0:

```
Kostenlos bleiben: … der Vorjahresvergleich, Erinnerungen und der Export.
… Jedes Stück 1,99 €, alle vier zusammen 4,99 €.
```

Erinnerungen kosten seit 0.100.0 0,99 €, und es sind fünf Freischaltungen. Die
Preisseite derselben Website stand richtig. Zwei öffentlich erreichbare Seiten
widersprachen sich also beim Preis, und die falsche war die großzügigere.

### Warum es niemandem auffiel

`check-strings.py` hält die Adresse an drei Orten zusammen, `check-website.mjs`
prüft Aufbau und Ton. Den Betrag prüfte nichts. Eine Zahl, die an zwei Orten
steht und nur an einem gepflegt wird, wandert auseinander; das ist keine
Nachlässigkeit, sondern die Bauart.

### Behoben

- Die Antwort auf „Was kostet was?" nennt Erinnerungen zu 0,99 €, vier Stücke
  zu je 1,99 € und alle fünf zusammen zu 4,99 €.
- Das FAQ-Markup lag auf der Startseite, der sichtbare Text auf der
  Hilfeseite — zwei Fassungen derselben Antwort, und genau die zum Preis lief
  auseinander. Es steht jetzt auf der Seite, die es beschreibt, und trägt alle
  elf Fragen statt fünf.

### Hinzugefügt

- `scripts/check-versprechen.py`, in `pruefen.sh` und damit in der CI. Es liest
  `Entitlement.swift` und hält dagegen: jeden Betrag auf der Website, die
  Summe der Einzelkäufe, die Anzahl der Freischaltungen als Wort („alle fünf")
  und die kostenlose Zählergrenze. Dazu die FAQ Wort für Wort gegen den
  sichtbaren Text. Gegengeprüft: Mit dem alten Stand schlägt es an, mit
  einem eingeschleusten falschen Preis ebenfalls.

### Geändert

Vier Aussagen auf der Startseite, die mehr behaupteten, als die App tut:

- **Heizperiode.** „Bei Gas und Fernwärme wird Oktober bis April gegen Oktober
  bis April verglichen" — das gibt es nicht. `PeriodEngine.Granularity` kennt
  Monat, Quartal und Jahr, sonst nichts, und keine Verzweigung auf die
  Zählerart. Was es gibt, ist der frei setzbare Abrechnungsstichtag; davon
  redet die Karte jetzt.
- **Zeitraum des Berichts.** „Frei wählbar" — es sind sechs Vorgaben. Sie
  stehen jetzt einzeln da.
- **Erinnerungen.** „Zum selbst gewählten Termin" — es sind vier feste
  Rhythmen und achtzehn Uhr. Steht jetzt so da.
- **Löschen und Server.** „Du entfernst die App, und die Daten sind weg" gilt
  nicht für die iCloud-Kopie, und „die App fragt nirgendwo an" ist wörtlich
  falsch: StoreKit, CloudKit und die stille Mitteilung reden mit Apple. Die
  Datenschutzerklärung sagte beides längst richtig; die Startseite widersprach
  ihr.

_228 Tests in PulseCore, alle grün. Website und Klick-Dummy in Hell und Dunkel
geprüft. App-Build und Oberflächenprüfungen nicht ausgeführt — sie brauchen
Xcode, und diese Version fasst keinen App-Code an._

---

## 0.103.0 — 2026-08-29

**Die alte Adresse stand noch da — als zweite, vollständige Website.**

Gefunden hat es der Gründer mit einer Frage, nicht eine Prüfung: „ist die alte
wieder heruntergenommen?" Ich hatte es angenommen. Nachgemessen:

```
zaehlora.pages.dev     200  Zählora — Zählerstände erfassen, Kosten verstehen
pulsemeter.pages.dev   200  Zählora — Zählerstände erfassen, Kosten verstehen
```

Und der alte Stand trug ein `canonical` auf **sich selbst**. Damit sieht eine
Suchmaschine zwei Seiten mit gleichem Inhalt, von denen jede sich zum Original
erklärt — sie entscheidet dann selbst, welche sie behält. Genau die Falle, über
die seit 0.95.7 ein Absatz im Leitfaden steht; ich bin an der anderen Seite
derselben Sache wieder hineingelaufen.

### Umgeleitet statt abgeschaltet
`pulsemeter.pages.dev` bekommt ein `_redirects` mit `301` auf die neue Adresse.
Abschalten wäre die schlechtere Lösung: Jeder Verweis, der irgendwo auf die
alte Adresse zeigt, liefe ins Leere. Mit der Umleitung landet er auf der
passenden neuen Seite — `:splat` überträgt den ganzen Pfad, `/datenschutz`
kommt also auf `/datenschutz` an und nicht auf der Startseite.

### Und geprüft, nicht angenommen
Der Ablauf ruft die alte Adresse nach dem Hochladen selbst auf und bricht ab,
wenn dort keine Weiterleitung steht. Eine Umleitung, die man nur eingerichtet
hat, ist keine.

---

## 0.102.1 bis 0.102.3 — 2026-08-29

**Der erste Einreichungsversuch scheiterte, und die Meldung zeigte auf die
falsche Sache.**

```
appStoreVersions with id '…' is not in valid state.
This resource cannot be reviewed, please check associated errors to see why.
```

**Meine erste Erklärung war falsch, und sie hat zwei Läufe gekostet.** Ich
hielt eine zweite, vorbereitete Einreichung für die Ursache — die Fassung hänge
schon darin. Nach dem Aufräumen kam derselbe Fehler an einer nachweislich
leeren Einreichung wieder. Die Fassung ist also wirklich nicht prüfbar, und der
Grund steht nur in der Oberfläche von App Store Connect.

Übrig bleiben zwei Kandidaten, und beide sind Dinge, die kein Schlüssel
erledigen kann: der **Datenschutz-Fragebogen** („Welche Daten erfasst die
App?") und der **Händlerstatus** nach dem Digitale-Dienste-Gesetz. Beide sind
harte Sperren vor der Einreichung, und beide standen auf keiner unserer Listen
— der Fragebogen ist etwas anderes als die Datenschutz-URL, die längst gesetzt
ist.

**Was auf dem Weg dorthin trotzdem echte Fehler waren** und behoben ist:

- **`sort=-submittedDate` war ein stiller Filter.** Eine Einreichung, die noch
  nicht abgeschickt ist, hat kein Absendedatum — genau die also, nach denen
  gesucht wurde. Sie blieb unsichtbar, und das Skript legte eine zweite an.
  Gefragt wird jetzt ohne Sortierung, und eine vorbereitete Einreichung wird
  wiederverwendet.
- `READY_FOR_REVIEW` ist aus der Liste „ist schon unterwegs" heraus. Es heißt
  „angelegt und bereit zum Abschicken", nicht „bei der Prüfung" — es hätte
  jede zweite Einreichung verhindert.
- **Ein Fehlschlag räumt seine Leiche weg.** Die angelegte Einreichung blieb
  leer stehen und sah für jeden späteren Lauf aus wie eine laufende. Zwei
  standen schon da; `--aufraeumen` entfernt Einreichungen ohne Einträge.

### Neu: `scripts/asc-warum.py`
Apple sagt „sieh dir die zugehörigen Fehler an" und nennt keinen. Über die
Schnittstelle gibt es keine Liste davon. Das Skript fragt deshalb ab, was sich
abfragen lässt, und gibt es roh aus — App, Eintrag, Fassung, Bau, Prüfangaben,
Datenschutz-Fragebogen, laufende Einreichungen. Genau dieser Ausdruck hat die
zweite Einreichung sichtbar gemacht.

**Ein 404 ist dort die Auskunft, kein Fehler.** Der Name des
Datenschutz-Fragebogens war dreimal geraten und dreimal falsch; Apple antwortet
darauf mit „The relationship does not exist", und das ist eine Aussage über die
Anfrage, nicht über die App.

---

## 0.102.0 — 2026-08-29

**Einreichen und Livegehen laufen jetzt über Abläufe, nicht über Klicks.** Vom
Gründer angeordnet: „reiche alles ein und mache alles bereit."

### Einreichen
`scripts/asc-einreichen.py` hängt drei Dinge hintereinander, die in der
Oberfläche unsichtbar sind: den Bau an die Fassung, einen Eintrag an die
Einreichung, und erst ein zweiter Aufruf schickt sie los. Wer das klickt, sieht
einen Knopf und merkt nicht, wenn der erste Schritt fehlt — **der Bau an der
Fassung ist genau der, den man vergisst**, und die Meldung erwähnt ihn dann
nicht.

- **Zwei Schlösser.** Der Ablauf läuft nur auf Zuruf und verlangt, dass das
  Wort `einreichen` eingetippt wird. Es ist der einzige Schritt in diesem
  Projekt, den ein Fehlgriff nach außen trägt.
- **Umkehrbar, solange die Prüfung nicht durch ist.** `--zurueckziehen` nimmt
  sie zurück, danach lässt sich alles ändern.
- Läuft schon eine Einreichung, meldet das Skript das und tut nichts. Zweimal
  einreichen zu wollen ist der häufigste Fall, wenn jemand unsicher ist.

### Livegehen
Auf der Website steht „Bald im App Store". Sobald Apple freigibt, ist das
falsch — und zwar in die unangenehme Richtung: Die App ist da, und die eigene
Seite verleugnet sie. Den Verweis vorher zu setzen wäre schlimmer; er führte auf
eine Fehlseite.

Dazwischen liegen Stunden, in denen jemand einen Befehl tippen müsste. Am
Starttag steht dieser Punkt ganz unten auf der Liste. `live-schalten.yml` fragt
deshalb stündlich nach, legt den Knopf um, committet und stößt die
Veröffentlichung an.

- **Nur in eine Richtung.** Zurück geht es von Hand. Ein Ablauf, der von selbst
  wieder abschaltet, wäre bei einem kurzen Aussetzer der Schnittstelle eine
  Website, die den Laden verleugnet.
- **Ein Fehlschlag ist kein „nein".** Antwortet Apple nicht, bleibt der Knopf
  wie er ist — statt aus einer nicht erreichbaren Schnittstelle die Aussage „ist
  nicht im Laden" zu machen. Dieselbe Verwechslung hat heute schon einmal
  „verkäuflich in 0 Ländern" gemeldet.
- **`PENDING_DEVELOPER_RELEASE` zählt nicht als im Laden.** Apple hat dann
  freigegeben und wartet auf einen Knopfdruck; die App ist noch nicht drin.
- Gefragt wird nach **irgendeiner** Fassung im Verkaufszustand, nicht nach der
  neuesten. Sonst schlüge der Knopf bei der zweiten Fassung um, während die noch
  geprüft wird.

---

## 0.101.3 — 2026-08-29

**Die Datenschutz-Datei im gebauten Paket war eine Annahme.** In
`09-appstore.md` stand sie sechs Wochen lang als „angenommen und nicht
geprüft": Die Datei liegt seit 0.55.0 in `App/` und `Widget/`, ob XcodeGen sie
als Ressource mitnimmt, hat nie jemand nachgesehen.

Vor dem Verkaufsstart ist eine Annahme über eine Datei, die Apple verlangt, die
falsche Sorte Zuversicht — und der Build steht in der CI ohnehin schon da. Sie
wird jetzt nach jedem App-Bau gesucht, mit Pfad im Protokoll; fehlt sie, bricht
der Lauf ab.

---

## 0.101.2 — 2026-08-29

**Bau 24 lag schon in TestFlight, als der Schritt danach abbrach.**

```
NameError: name 're' is not defined. Did you forget to import 're'?
```

`asc-testflight.py` benutzt `re` an sechs Stellen und importierte es nicht. Der
Bau ist oben, der gemietete Mac ist bezahlt, die Nummer verbraucht — gefehlt
haben am Ende die Testhinweise.

**Kein bestehender Haken konnte das sehen.** Die Datei ist syntaktisch
fehlerfrei; `ast.parse` prüft die Grammatik, und ein fehlender Import ist keine
Grammatikfrage. Der Fehler entsteht erst beim Ausführen, in einem Zweig, den
nur ein echter Bau erreicht.

### Neu: `scripts/check-namen.py`
Sucht mit `pyflakes` nach Namen, die kein Import und keine Zuweisung kennt.
Läuft in `pruefen.sh` und in der CI, dauert eine Sekunde. Gegengeprüft, indem
der Import noch einmal entfernt wurde: sieben Treffer, Rückgabe 1.

**Ungenutzte Importe sind ausdrücklich kein Fehler.** Sie kosten nichts, und
eine Prüfung, die über Aufräumarbeiten meckert, wird abgeschaltet. Gemeldet
wird nur, was beim Ausführen abbricht.

**Und pyflakes fehlen zu lassen, ist ebenfalls ein Fehler** — kein
Überspringen. Eine Prüfung, die sich still abschaltet, meldet danach für immer
grün.

---

## 0.101.1 — 2026-08-29

**Die neue Länderprüfung meldete „verkäuflich in 0 Ländern" — und lag falsch.**
Richtig gezählt, falsch geschlossen: Die leere Liste kam aus der eigenen
Anfrage. `filter[available]` gibt es an dieser Stelle nicht, Apple antwortete
mit 400, und der Zähler zählte anschließend brav nichts.

Das ist dieselbe Verwechslung, über die im Baukasten seit heute früh ein
Abschnitt steht — und ich bin am selben Tag hineingelaufen, beim Schreiben
genau der Prüfung, die den Fehler finden sollte.

### Geändert
- Gefragt wird ohne Filter; ausgewertet wird das Feld `available` je Land.
- **Schlägt die Abfrage fehl, steht Apples Einwand im Protokoll** statt einer
  gezählten Null. Eine Prüfung, die aus einem Fehlschlag eine Aussage über den
  Laden macht, ist schlimmer als keine: Sie klingt wie ein Befund.

---

## 0.101.0 — 2026-08-29

**Zwei Punkte vor dem Start, die bisher nur auf Vorhandensein geprüft wurden.**
Der Gründer will morgen live gehen; damit werden zwei Zeilen wichtig, die
bislang grün waren, ohne etwas auszusagen.

### Verkäuflich in wie vielen Ländern
Bisher stand dort „Verfügbarkeit in Ländern (Antwort 200)" — also nur, ob Apple
auf die Frage antwortet. **Genau dieser Eintrag war bei 0.87.0 schon einmal
vorhanden und leer:** Die App war in keinem einzigen Land verkäuflich, und
nichts wurde rot. Gezählt wird jetzt, und Deutschland muss darunter sein — es
ist der Laden, für den die Texte geschrieben sind.

### Was nach der Freigabe passiert
Neu und keine Prüfung, sondern eine Auskunft: `AFTER_APPROVAL` heißt, die App
geht sofort nach der Prüfung in den Laden; `MANUAL` heißt, sie wartet auf einen
Knopfdruck. Der Unterschied ist ein Tag, und wer morgen live sein will, sollte
wissen, welches von beidem eingestellt ist. Die Zeile steht deshalb unter „kann
nur der Gründer" — sie ist eine Entscheidung, kein Mangel.

---

## 0.100.1 — 2026-08-29

**Der Lauf legte sechs Käufe an und meldete fünf.** Gezählt hatte er richtig —
`de.karjoth.pulsemeter.reminders` steht zu 0,99 €, in 175 Ländern, mit
angenommenem Prüfbild und Zustand `READY_TO_SUBMIT`. Nur der Schlusssatz war
abgetippt: „Alle fünf Käufe stehen."

Dieselbe Fehlerklasse wie die Prüfung des Entwurfs eine Version zuvor, und
diesmal an einer Stelle, die niemand rot macht: Ein falscher Satz über ein
richtiges Ergebnis. Die Zahl kommt jetzt aus der Tabelle.

---

## 0.100.0 — 2026-08-29

**Erinnerungen kosten 0,99 €.** Vom Gründer angeordnet, damit das Bündel
deutlicher lohnt. Es wirkt: Die Summe der Einzelkäufe steigt von 7,96 € auf
**8,95 €**, das Bündel bleibt bei **4,99 €** — vorher knapp die Hälfte, jetzt
44 % darunter.

**Der Zeitpunkt war die Bedingung.** Eine kostenlose Funktion kostenpflichtig
zu machen ist vor dem Verkaufsstart eine Preisentscheidung und danach ein
Wegnehmen. Gekauft hat noch niemand. Versprochen war es allerdings schon: in
der Store-Beschreibung, auf der Website, im Kaufblatt der App und im
Monetarisierungspapier. Alle vier sind mitgezogen — sonst stünde dort eine
Zusage, die die App nicht hält.

### Warum 0,99 € und nicht 1,99 €
Die Erinnerung ist der einzige Kauf, vor dem niemand steht, weil ihm etwas
fehlt — er steht davor, weil er weiß, dass er es sonst vergisst. Das ist ein
schwächerer Antrieb als eine erreichte Grenze und trägt keine zwei Euro. Sie
steht deshalb **vorn** in der Liste: der billigste Einstieg, und der einzige,
den jemand tätigt, ohne angestoßen zu sein.

### Wo die Sperre sitzt
- Nicht am Schalter, sondern beim **Planen**. Ein Bestand geplanter
  Mitteilungen überlebt sonst den Kauf, der ihn erlaubt hat — nach einer
  Rückerstattung käme monatelang weiter eine Meldung. `Reminders.reschedule`
  löscht **vor** der Prüfung: Wer nicht mehr darf, hat danach nichts mehr
  anstehen.
- Auf dem Zähler-Schirm steht ungekauft eine Zeile mit Schloss und Preis statt
  eines ausgegrauten Schalters. Ein toter Schalter sagt nur, dass etwas nicht
  geht; diese Zeile sagt, was es ist, was es kostet, und führt dorthin
  (Produktprinzip 4).

### Drei Prüfungen haben angeschlagen, und alle drei zu Recht
1. **`suggestedPrice` musste „größer als 0,99 €" sein.** Genau diesen Preis
   bekamen die Erinnerungen. Die Grenze bleibt dieselbe Zahl, ist jetzt aber
   erlaubt statt verboten — 0,99 € ist der billigste Preis, den der App Store
   kennt.
2. **Das Bündel zählte fünf Zeilen auf, erlaubt waren vier.** Ausgenommen ist
   jetzt nur das Bündel, und begründet: Es nennt genau die Stücke, die es
   ersetzt. Zu kürzen hieße, einen Kauf zu verschweigen, den jemand mitbezahlt.
3. **„Erinnerungen an fällige Ablesungen" enthielt das Wort „Ablesung".** Eine
   Prüfung wacht darüber, dass Ablesungen und Historie nie verkauft werden. Sie
   hatte recht: Der Titel las sich, als stünde das Ablesen zum Verkauf. Er
   heißt jetzt **„Erinnerung, wenn ein Zähler dran ist"** — geändert wurde der
   Titel, nicht die Prüfung.

### Neu geprüft
- `canRemind` gegen alle vier Bestände: ohne Kauf, einzeln, im Bündel, und mit
  einem fremden Kauf.
- **Nichts, was als dauerhaft kostenlos beworben wird, darf zugleich ein Kauf
  sein.** Genau dieser Widerspruch stand einen Commit lang da, und beide
  Stellen waren für sich stimmig.
- Die Prüfung des Entwurfs zählte „alle vier Einzelkäufe" ab. Sie nimmt die
  Zahl jetzt aus dem Modell — sie schlug an, prüfte aber den Zähler statt die
  Sache.

---

## 0.99.1 — 2026-08-29

**Fünf Stellen, an denen der alte Name noch sichtbar war.** Gefunden nicht
durch Erinnern, sondern durch einen Durchlauf über alle versionierten Dateien
mit anschließendem Sortieren nach Kennung, Kommentar und Anzeige.

- `Aufs-iPhone.command` begrüßte den Gründer mit „PulseMeter aufs iPhone". Das
  ist der einzige der fünf Funde, den wirklich jemand zu sehen bekam.
- Zwei Entwurfsseiten in `docs/entwuerfe/` trugen ihn im Titel und in der
  Kopfmarke.
- Die Tonfall-Beispiele in `CLAUDE.md` führten ihn in der **Vorbild**-Spalte:
  „PulseMeter zeigt dir, wie sich dein Verbrauch entwickelt." Ein Mustersatz,
  der den falschen Namen vormacht, ist schlimmer als gar keiner.
- Zwei Skill-Beschreibungen.

**Nicht angefasst,** und das ist die eigentliche Arbeit an so einem Durchgang:
Bundle-ID und Kauf-Kennungen, das Xcode-Ziel `PulseMeter` samt Schema und
Zertifikatsname, die Module, das Repository, der Name des Cloudflare-Tokens —
und drei Kommentare, die eine **frühere** Beschriftung wörtlich zitieren.
Historie umzuschreiben, damit ein Suchlauf sauber aussieht, macht die Datei
hübscher und die Erklärung falsch.

### Gemessen, nicht geglaubt
Alle sechs Seiten unter der neuen Adresse abgerufen: `/`, `/datenschutz`,
`/hilfe`, `/impressum`, `/sitemap.xml`, `/robots.txt` — jede antwortet mit 200,
jede nennt `canonical` auf `zaehlora.pages.dev`, keine trägt den alten Namen im
sichtbaren Text.

---

## 0.99.0 — 2026-08-29

**Die Website steht auf `zaehlora.pages.dev`.** Vom Gründer angeordnet, und er
hat recht: Die Adresse war das einzige am alten Namen, das ein Nutzer je zu
sehen bekam. Ein Datenschutzlink auf `pulsemeter.pages.dev` unter einer App
namens Zählora sieht aus wie ein Versehen — oder wie eine fremde Seite.

### Umgezogen
- `canonical`, `og:url`, `og:image` und die JSON-LD-Angabe auf allen sechs
  Seiten, dazu `sitemap.xml` und `robots.txt`.
- Das Pages-Projekt heißt jetzt `zaehlora`; der Ablauf legt es beim nächsten
  Lauf selbst an, wie schon beim ersten Mal.
- Datenschutz- und Support-URL bei Apple ziehen mit, weil sie aus derselben
  Konstante kommen.

### Nachgezogen, weil sonst niemand hinsieht
- Über der Anleitung stand „PulseMeter · Anleitung". Im selben Zug ist der
  Cloudflare-Schritt darin richtiggestellt: Er beschrieb noch das Verbinden
  über „Connect to Git", das zweimal gescheitert ist — den Rest erledigt der
  Ablauf mit zwei Geheimnissen.
- Der Absender der Zweig-Commits und die Kopfzeile von `stil.css`.

### Neue Prüfung
**Die Adresse steht an drei Orten**, und jeder für sich wäre stimmig gewesen:
`canonical` in den Seiten, `WEBSITE` in `asc-einreichung.py`,
`--project-name` in `website.yml`. `check-website.mjs` vergleicht nur die
Seiten untereinander — dass der Ablauf woanders hochlädt oder Apple die alte
Adresse bekommt, hätte es nicht gemerkt. `check-strings.py` hält jetzt alle
drei zusammen und nennt bei Abweichung alle drei Werte.

### Was den alten Namen behält
Bundle-ID, die fünf Kauf-Kennungen, die Module `PulseCore`, `PulseData`,
`PulseUI`, das Xcode-Ziel und das Repository. Vom Gründer bestätigt: „ids
müssen wir nicht anpassen, die sind ja schon und ist unnötig aufwand."

---

## 0.98.6 — 2026-08-29

**Die Adresse für die Prüfung darf eine andere sein als die im Impressum.** Der
Gründer hat für die Prüfung `steffenkj@gmx.de` genannt; Website, Hilfe und
Impressum führen weiter die iCloud-Adresse.

Beides ist zulässig und kein Widerspruch: Der rechtliche Kontakt und der, unter
dem ein Prüfer nachfragt, müssen nicht derselbe sein. **Am Impressum wurde
nichts geändert** — das ist ein Rechtstext und eine Entscheidung des Gründers,
kein Nebeneffekt.

### Geändert
- Neues Geheimnis `ASC_KONTAKT_MAIL`. Steht es, gilt es; sonst bleibt es bei
  der Adresse aus dem Impressum. Ein Rückfall, der nichts kaputtmacht, wenn
  niemand es setzt.
- Auch diese Adresse liegt nicht im Repository. Sie ist zwar weniger heikel als
  eine Telefonnummer, aber sie steht nirgends öffentlich — und was nicht
  öffentlich ist, wird nicht durch eine Datei dazu gemacht.

---

## 0.98.5 — 2026-08-29

**Apple fragt zweimal nach Kontaktangaben, und nur eine Antwort bleibt
privat.** Aufgekommen durch die Frage des Gründers, ob die Nummer für die
Prüfung „nur für Apple intern" sei. Ja — und genau deshalb war zu klären, wo
die andere herauskommt.

| Feld | Wer sieht es |
|---|---|
| App Review Information | nur der Prüfer bei Apple |
| Händlerangaben nach dem Digitale-Dienste-Gesetz | **öffentlich** auf der Produktseite in der EU |

Beide wollen Name, Telefon und E-Mail. Wer sie verwechselt, gibt eine private
Nummer in ein Feld, das sie veröffentlicht.

### Nachgetragen
- `docs/09-appstore.md` führt den Händlerstatus als eigenen Punkt: was Apple
  verlangt, was davon öffentlich wird, wo es eingestellt wird und dass Apple
  Apps in EU-Ländern aus dem Verkauf nimmt, wenn nichts angegeben ist.
- **Und dass kein Skript ihn nachsehen kann.** Die Schnittstelle von Apple
  bietet dafür nichts an; „Einreichung nachsehen" wird ihn nie melden, weder
  grün noch rot. Ein Punkt, den die Prüfung nicht sehen kann, gehört
  ausdrücklich in die Liste für Menschen — sonst hält ihn ein grüner Lauf für
  erledigt.
- Ob der Gründer Händler ist, entscheidet er. Das Dokument nennt Apples
  Merkmale und trifft die Einordnung nicht (CLAUDE.md, „Keine Annahmen in
  Texten, die jemand anderes liest" — dieselbe Regel wie beim Impressum).

Nur Dokumente. Diese Version endet in `main`.

---

## 0.98.4 — 2026-08-29

**Apple nimmt den Kontakt nur vollständig.** Der Versuch aus 0.98.3, Name und
E-Mail allein einzutragen, kam mit 409 zurück:

```
You must provide a value for the attribute 'contactPhone' with this request
```

Damit steht bei Apple bis zur Telefonnummer **gar kein** Kontakt — auch nicht
die beiden Angaben, die längst bekannt sind.

### Geändert
- Die Nummer kommt aus dem Geheimnis `ASC_KONTAKT_TELEFON` und nicht aus dem
  Repository. Eine private Telefonnummer gehört in keine Datei, die später
  einmal öffentlich stehen könnte — der Ablauf reicht sie durch wie den
  Apple-Schlüssel.
- Ohne die Nummer schreibt der Lauf den Kontakt **erst gar nicht** und meldet
  eine Zeile, statt in einen 409 zu laufen und danach das Falsche zu behaupten.
- **Ein Punkt statt drei.** Die Aufteilung aus 0.98.3 war gut gemeint und hier
  falsch: Drei getrennte Zeilen hätten Fortschritt gemeldet, den es bei Apple
  nicht gibt. Wo die Gegenseite nur ganz annimmt, ist ein Punkt richtig.
- `setzen()` erkennt jetzt auch den dritten Einwand. Die ersten beiden nennen
  ein Feld, das **mitgeschickt** wurde — falscher Typ, nicht änderbar; dieser
  nennt eines, das **fehlt**, und dann hilft weder Umdrehen noch Weglassen. Er
  wird als das gemeldet, was er ist: eine fehlende Angabe, mit Namen.

`docs/09-appstore.md` nennt den Handgriff: ein Geheimnis anlegen, den Lauf mit
Häkchen starten.

---

## 0.98.3 — 2026-08-29

**Der Kontakt für die Prüfung kommt aus dem Impressum.** Vom Gründer als Quelle
benannt: „kontakt kennst du von meinem impressum der homepage". Damit sind Name
und E-Mail bestätigte Angaben und keine Annahme mehr.

### Geändert
- `--fuellen` trägt **Steffen Karjoth** und die Adresse aus dem Impressum bei
  Apple ein. Gelesen wird der `<address>`-Block, nicht abgetippt: Zweimal
  hingeschrieben laufen beide auseinander, und im Impressum steht die Fassung,
  die rechtlich gilt.
- **Eine Zeile je Feld statt einer für alles.** Solange „Kontakt — Name,
  Telefon, E-Mail" ein einziger Punkt war, verdeckte die fehlende
  Telefonnummer, dass zwei der drei Angaben längst dastanden. Wer die Zeile
  las, hielt drei Dinge für offen statt eines.
- `check-strings.py` prüft den `<address>`-Block mit. Der Leser gibt bei jeder
  Abweichung leere Felder zurück — dieselbe stille Falle wie bei den
  Store-Texten einen Commit zuvor, und diesmal vorher zugehalten.

### Bleibt offen
Die **Telefonnummer** steht nicht im Impressum, und § 5 DDG verlangt sie dort
auch nicht. Sie wird nicht erfunden. Apple will sie beim Einreichen; sie ist
damit der einzige verbliebene Punkt am Store-Eintrag.

---

## 0.98.2 — 2026-08-29

**Die Hinweise an die Prüfung standen nur im Dokument.** Der Lauf trug sie
nirgends ein und fragte auch nicht danach. Fünfzehn Punkte standen grün, und
dieser fehlte — kein Fehler, keine rote Zeile, nur eine Lücke, die niemandem
abging.

Der Text sagt einem Prüfer, dass die App kein Konto braucht und wo die Zahlen
herkommen. Ohne ihn startet er eine leere App und bewertet eine leere App.
Genau davor warnt der Absatz unter dem Text seit Wochen, während der Text
selbst nie ankam.

### Behoben
- `--fuellen` überträgt jetzt den Block aus `docs/09-appstore.md`, und der
  Leser zählt seine Zeichen — was nicht geprüft wird, fällt beim nächsten Mal
  wieder still aus.
- **Der Textleser fand die Überschrift gar nicht.** Er suchte ausschließlich
  nach `###`; dieser eine Block steht unter `## 5. Hinweise für die Prüfung`,
  mit Nummer davor. Er gab dann keinen Fehler zurück, sondern einen leeren
  Text. Jetzt greift er von der zweiten bis zur vierten Ebene, Nummer
  eingeschlossen.
- Name, Telefon und E-Mail bleiben ausdrücklich draußen. Das sind Angaben über
  den Gründer, und die werden nicht erfunden.

### Nachgeführt
`docs/09-appstore.md` führte „Datenschutzerklärung und Support-Seite müssen ins
Netz" noch als offen. Beide stehen seit 0.95.7 und sind bei Apple eingetragen.

---

## 0.98.1 — 2026-08-29

**Die fünf Bildschirmfotos landen jetzt wirklich beim App Store.** Der
Einreichungslauf holt sie aus dem Zweig `screenshots` und meldete fünfmal
„liegt nicht im Zweig" — obwohl sie dort lagen.

### Behoben
- **`--strip-components=1` schnitt genau den Ordner weg, den es behalten
  sollte.** Das Archiv führt `store/…`, gestrippt landete alles direkt in
  `build/`, und `build/store` blieb leer. Die Beobachtung des Laufs war
  richtig, die vermutete Ursache falsch: Nicht der Zweig war leer, sondern der
  Ort, an dem nachgesehen wurde.
- Der Schritt **zählt jetzt und meldet die Zahl**, statt stillschweigend
  weiterzulaufen. Null Bilder ergeben eine Warnung im Lauf, nicht erst fünf
  Fehlzeilen zwei Schritte später.

---

## 0.98.0 — 2026-08-28

**Die App heißt jetzt Zählora.** Vom Gründer gewählt: „Zählora – Zähler &
Verbrauch", 28 von 30 erlaubten Zeichen. Vorher „PulseMeter".

Vorher geprüft, nicht angenommen: In der Suche des deutschen App Store gibt es
keine App dieses Namens — weder mit Umlaut noch als „Zaehlora" oder „Zahlora".

### Geändert
- **Umbenannt, wo ein Nutzer hinsieht:** Homescreen, sieben Texte in der App,
  das Widget, der Verbrauchsbericht samt Wasserzeichen und Dateinamen, die
  sechs Seiten der Website, der Entwurf und alle Dokumente.
- **Der Untertitel im Store ist mitgezogen:** aus „Zähler ablesen, Kosten
  sehen" wurde **„Strom, Gas und Wasser ablesen"**. Beide alten Wörter stehen
  seit der Umbenennung schon im Namen, und Apple wertet jedes Feld einmal —
  dasselbe Wort zweimal ist ein verschenktes Suchfeld.
- **„Mit Pro werden es beliebig viele"** ist raus. Ein „Pro" gibt es seit den
  Einzelkäufen nicht mehr; der Satz stand seit Wochen falsch da. Im Entwurf
  trug das Kaufblatt aus demselben Grund noch den festen Titel „Pro", während
  die App längst den Namen des Kaufs zeigte — eine Abweichung nach Regel 2.

### Was den alten Namen behält, und mit Absicht
Die Bundle-ID `de.karjoth.pulsemeter`, die fünf Kauf-Kennungen, die Module
`PulseCore`, `PulseData`, `PulseUI`, das Xcode-Ziel, das Repository und die
Adresse `pulsemeter.pages.dev`. **Kein Nutzer sieht davon etwas**, und eine
Kauf-Kennung zu ändern hieße, jedem Käufer seinen Kauf zu nehmen. Wer das
trotzdem umziehen will, braucht einen neuen App-Eintrag bei Apple — und muss es
tun, bevor jemand kauft. Steht als Absatz oben in `CLAUDE.md`.

### Hinzugefügt
- **Eine Prüfung, die den alten Namen fängt.** Nicht auf Dateiebene, sondern in
  den Zeichenketten: alles zwischen Anführungszeichen in Swift und der sichtbare
  Text von Website und Entwurf. Kennungen sind ausgenommen und benannt.

  Beim Schreiben hat die bestehende Zeichenkettenprüfung zugeschlagen: ein
  deutsches öffnendes Anführungszeichen, mit einem geraden geschlossen, mitten
  in einem f-String. Fünfter Fang derselben Art — diesmal an mir.

**Nichts davon geht in den Store.** Die App steht bei Apple weiter auf „In
Vorbereitung", und in keinem Skript gibt es einen Aufruf, der einreicht oder
veröffentlicht.

---

## 0.97.1 — 2026-08-28

Vom Gründer: „das mit dem Keller stört mich und mag ich nicht."

### Geändert
- **Der Keller ist raus, an 22 Stellen.** Website, App-Store-Beschreibung,
  zwei Hinweistexte in der App, der Entwurf, sechs Kommentare im Quelltext,
  zwei Dokumente und drei Testnamen. Wo jemand steht, heißt jetzt **„am
  Zähler"**.
- **Und aus `CLAUDE.md`, wo er als Vorbild stand.** Dort war er unter „konkrete
  Orte" empfohlen, und genau deshalb kam er überall wieder. Eine Formulierung,
  die in der Anleitung steht, schreibt sich von selbst weiter.

Er war außerdem falsch: In einer Wohnung hängt der Zähler im Flur, bei manchen
außen am Haus. Was gemeint war, bleibt stehen — schlechtes Licht, eine Hand
frei, kalte Finger.

Aus „ABLESEN, BEVOR DAS LICHT AUSGEHT" in der Store-Beschreibung ist „ZEHN
SEKUNDEN AM ZÄHLER" geworden. Die alte Überschrift war ein Bild ohne Inhalt.

---

## 0.97.0 — 2026-08-28

Vom Gründer: „Die Texte dürfen nicht nach KI oder Werbeagentur klingen. Schreibe
so, wie ein Mensch einem anderen Menschen die App erklären würde."

### Geändert
- **Die Startseite hatte 25 Gedankenstriche auf 1150 Wörter**, einen alle 46.
  Jetzt keinen. Der Strich schiebt an jeden Satz noch einen Nachsatz und lässt
  den Text atemlos klingen; ein Punkt oder ein Doppelpunkt tut es fast immer.
  Auch die Hilfeseite und die beiden Ratgeber sind durch.
- **Drei Überschriften waren austauschbar.** „Verbrauch, Vorjahr und Kosten auf
  einem Bildschirm" ist eine Dreierkette und sagt nichts, was nicht auf jede
  Verbrauchs-App passt. Jetzt: „Du siehst sofort, ob mehr zusammenkommt als
  letztes Jahr". Aus „Wir sehen deine Zählerstände nicht. **Nie.**" ist der
  erste Satz allein geworden — das nachgeschobene Wort macht die Aussage nicht
  wahrer. Und aus „Ein paar Euro, einmal. Kein Abo." wurde „Du kaufst einmal,
  was dir fehlt".
- **„Geschätztes ist gekennzeichnet"** heißt jetzt **„Wenn PulseMeter einen Wert
  schätzt, siehst du das"** — der Vorschlag kam wörtlich vom Gründer und ist
  besser, weil jemand darin vorkommt.
- Der Vorspann sagt zuerst, was man tut, und dann, was die App tut: „Du trägst
  deinen Zählerstand ein, PulseMeter macht den Rest."
- „Tracking" ist raus, an drei Stellen. „Keine Werbung, keine Auswertung" und
  „Nichts zählt mit" sagen dasselbe auf Deutsch.

### Hinzugefügt
- **Zwei Prüfungen, die den Rückfall verhindern.** Höchstens ein Gedankenstrich
  je 250 Wörter, Titel und Fußzeile ausgenommen; dazu eine Liste von Wörtern,
  die auf jede App passen und über keine etwas sagen — „smart", „intelligent",
  „nahtlos", „mühelos", „erlebe", „entdecke" und ein paar mehr.

  Die Regel „jeder Satz begründet sich selbst mit einem Gedankenstrich" stand
  in `CLAUDE.md` schon lange. Die Seite hatte trotzdem 25. **Eine Regel, die
  niemand zählt, wird nicht befolgt.**

407 Prüfungen für die Website, vorher 394.

---

## 0.96.4 — 2026-08-28

Vom Gerät, mit Bildschirmfoto: ein leerer grauer Kasten über dem Knopf „Jetzt
ausprobieren". Kein Text, kein Apfel.

### Behoben
- **Eine CSS-Variable, die es nicht gibt.** Im Stil des App-Store-Abzeichens
  stand `var(--bg)`; die Datei kennt `--ground`, `--raised` und `--surface`.
  Der Browser meldet so etwas **nicht** — ein `var()` auf einen unbekannten
  Namen fällt auf den geerbten Wert zurück. Im Dunkeln war das fast dasselbe
  Weiß wie der Grund, und die Deckkraft von 55 % machte daraus den grauen
  Kasten. Der Text war die ganze Zeit da, nur unsichtbar.
- Der Wartezustand ist jetzt eine ruhige Karte statt eines gedimmten schwarzen
  Abzeichens: lesbar in beiden Erscheinungsbildern, ohne Deckkraft — die dämpft
  auch die Schrift.

### Hinzugefügt
- **Eine Prüfung, die jede benutzte CSS-Variable gegen die definierten hält.**
  Zehn Zeilen, und sie hätte das hier vor dem Veröffentlichen gefunden. Von 393
  Prüfungen sah keine etwas, weil alle nach Text, Überlauf und Kontrast fragen
  — und der Text war ja da.

Im Baukasten steht die verallgemeinerte Form: **Wo eine Sprache einen
unbekannten Namen still auflöst statt abzubrechen, gehört eine Prüfung daneben,
die die Namen gegeneinander hält.**

---

## 0.96.3 — 2026-08-28

**14 von 17 Punkten stehen.** Beschreibung, Schlagworte, Werbetext,
Altersfreigabe mit 27 Angaben, Support- und Marketing-Adresse — alles
eingetragen. Es fehlen die Bildschirmfotos.

### Hinzugefügt
- **Die Bildschirmfotos gehen jetzt mit hoch**, in der Reihenfolge, in der sie
  auf der Store-Seite stehen sollen: Übersicht, Ablesen, Verlauf, Bericht,
  Zähler. Angemeldet, übertragen, bestätigt — dieselben drei Züge wie beim
  Prüfbild der Käufe. Ein zweiter Lauf lädt nichts doppelt hoch.
- **Die CI legt sie dafür in voller Größe ab.** Bisher landeten im Zweig
  `screenshots` nur auf 1000 Pixel verkleinerte Fassungen; die genügen zum
  Ansehen, aber Apple will die echte Auflösung des Geräts, und ein
  hochskaliertes Bild sieht man ihm an. Der Zweig führt beide.

### Behoben
- **„Neue Funktionen fehlt" stand als Mangel da und war keiner.** Apple lehnt
  das Feld bei einer ersten Fassung ab, und das zu Recht: Es gibt nichts, was
  neu wäre. Eine Liste, die verlangt, was gar nicht sein darf, ist unbrauchbar.

**Was jetzt nur noch der Gründer liefern kann:** Name, Telefon und E-Mail als
Kontakt für die Prüfung.

---

## 0.96.2 — 2026-08-28

Name, Untertitel, Datenschutz-URL und beide Kategorien stehen — **8 von 17
Punkten**, vorher 5. Zwei Einwände blieben, und beide hatten eine genaue
Ursache.

### Behoben
- **Ein Großbuchstabe.** Das Muster suchte `attribute '…'` klein geschrieben.
  Apple schreibt einmal „Unexpected json type provided for attribute
  'messagingAndChat'" und einmal „**A**ttribute 'whatsNew' cannot be edited" —
  dasselbe Wort, zwei Schreibweisen. Der zweite Einwand blieb deshalb ungehört,
  und mit ihm fielen Beschreibung, Schlagworte und Werbetext.
- **Felder, die eine Adresse wollen, bekommen keine Stufe.** Die Altersfreigabe
  brach mit „must be a valid RFC 3986 URI" ab, und diesmal nannte Apple das
  Feld nicht. Alles mit `Url` oder `Uri` im Namen bleibt jetzt außen vor — und
  der Lauf schreibt die Feldnamen mit ins Protokoll, damit beim nächsten Mal
  nicht wieder geraten werden muss.

### Geändert
- **Support- und Marketing-Adresse sind keine Punkte für den Gründer mehr.**
  Sie standen dort, solange die Website nicht veröffentlicht war. Sie steht.

---

## 0.96.1 — 2026-08-28

Name, Untertitel und die Datenschutz-URL stehen in App Store Connect. Zwei
Einwände kamen zurück, und beide nannten das Feld, an dem es lag.

### Behoben
- **Der Aufruf geht jetzt auf Apples Einwand ein, statt ihn zu melden.**
  `Expected a BOOLEAN but got STRING` an `messagingAndChat` → das Feld wird
  umgedreht. `Attribute 'whatsNew' cannot be edited at this time` → es wird
  weggelassen und der Rest trotzdem eingetragen.

  Beides ließe sich mit abgetippten Listen erschlagen — welche Felder
  Wahrheitswerte sind, und dass die erste Fassung keine Versionshinweise
  annimmt. Solche Listen veralten still. Apple sagt es ohnehin in jedem
  Einwand.
- **Der Leser widersprach sich zweimal selbst.** „Kategorien: UTILITIES,
  FINANCE" gesetzt, zwei Zeilen später „Hauptkategorie: —" — die Listenantwort
  führt Beziehungen nur als Verweis. Und „Fassung 1.0 stand schon" gegen „es
  gibt noch keine Fassung": Der Füller fragte mit `filter[platform]`, der Leser
  sortierte mit `sort=-versionString` und bekam nichts Brauchbares. Beide
  fragen jetzt gleich.

Im Baukasten steht die Regel dazu: **Nennt der Fehler das Feld, beantwortet der
Aufruf ihn.** Das überlebt jede Umbenennung, die eine abgetippte Liste nicht
überlebt hätte.

---

## 0.96.0 — 2026-08-28

Der Einreichungs-Lauf hat zum ersten Mal geantwortet, und die Antwort war
brauchbar: **5 steht, 4 offen, 1 braucht den Gründer.**

### Hinzugefügt
- **`asc-einreichung.py --fuellen`** trägt ein, was aus dem Repository kommt:
  Name, Untertitel, Datenschutz-URL, die beiden Kategorien, die Altersfreigabe,
  die Fassung 1.0 und deren deutsche Texte — Beschreibung, Schlagworte,
  Werbetext, Versionshinweise, Support- und Marketing-Adresse.

  **Die Texte stehen weiter nur in `docs/09-appstore.md`.** Sie ins Skript zu
  kopieren hieße, zwei Fassungen zu führen, und die laufen auseinander — heute
  dreimal passiert. Gelesen wird der Block hinter der jeweiligen Überschrift.
- Der Ablauf „Einreichung nachsehen" hat einen Schalter dafür. Ohne ihn liest
  er weiter nur.

### Behoben
- **Der Leser hielt eine leere Altersfreigabe für eine beantwortete.** Er
  meldete „Altersfreigabe beantwortet (0 Angaben)" — null Angaben heißt nicht
  beantwortet. Dieselbe Fehlerklasse, über die seit heute ein eigener Abschnitt
  im Baukasten steht, und ich bin beim Schreiben dieses Lesers hineingelaufen.

**Die Datenschutz-URL ist kein Punkt für den Gründer mehr.** Sie stand als „kann
nur er" auf der Liste, weil die Seite nicht veröffentlicht war. Sie ist es jetzt:
`https://pulsemeter.pages.dev/datenschutz`.

---

## 0.95.8 — 2026-08-28

**Der Lauf war grün und hatte nichts getan.** Fünfmal stand im Protokoll „Preis
stand schon" — bei Apple standen weiter 2,99 € und 9,99 €, in der App die neuen
1,99 € und 4,99 €.

### Behoben
- **Nachgelesen wurde die Existenz eines Preisplans, nicht der Preis.** Damit
  war jede spätere Preisänderung unsichtbar: Der Lauf sah einen Plan, meldete
  Erfolg und ließ die alten Beträge stehen. Gemerkt hätte es ein Käufer, der
  einen anderen Preis sieht als angeschrieben.

  `preis_jetzt()` liest jetzt den tatsächlichen Betrag und vergleicht ihn.
  Weicht er ab, wird er gesetzt, und das Protokoll sagt es: „war 2,99 €, soll
  1,99 € sein — wird geändert."
- Im Baukasten steht die Regel als eigener Abschnitt: **„Vorhanden" ist auch
  nicht „richtig".** Die Stufe nach „vorhanden ist nicht wirkt", und die
  teurere — weil nichts rot wird.

---

## 0.95.7 — 2026-08-28

**Die Website steht.** `https://pulsemeter.pages.dev` antwortet, und der erste
Aufruf der fertigen Seite hat sofort etwas gezeigt, das kein Lauf und keine
Prüfung sehen konnte.

### Behoben
- **Cloudflare Pages kürzt `.html` weg.** `/datenschutz.html` wird nicht
  ausgeliefert, sondern leitet mit 308 auf `/datenschutz`. Damit zeigte jedes
  `canonical` auf eine Adresse, die weiterleitet, und die Sitemap meldete fünf
  Adressen an, die es so nicht gibt. Google hält `canonical` für die Wahrheit;
  ein Widerspruch dort kostet Sichtbarkeit — genau die Falle, vor der die
  eigene Anleitung seit Wochen warnt.

  `website-fertig.sh` schreibt Verweise, `canonical`, `og:url` und Sitemap im
  **Auslieferordner** auf Adressen ohne Endung um. Im Repository bleiben die
  `.html`: Sonst ließe sich die Seite lokal nicht mehr durchklicken, und die
  Prüfung fände ihre Verweise nicht.
- Das Umschreiben zählt danach nach. Bleibt ein `.html`-Verweis stehen, bricht
  es ab, statt eine halb umgestellte Seite auszuliefern.

**Gemessen, nicht vermutet:** `/bilder/` liefert die Startseite und keine
Dateiliste — die Ablage steht nicht offen.

---

## 0.95.6 — 2026-08-28

**Die Geheimnisse des Gründers sind angekommen.** Der Lauf fiel nicht an der
Anmeldung, sondern danach: `Project not found`. Das Token hatte sich bei
Cloudflare ausgewiesen, es gab nur kein Pages-Projekt namens `pulsemeter`.

### Hinzugefügt
- **`scripts/cloudflare-projekt.sh`** legt das Projekt an, wenn es fehlt. Von
  Hand ist das zweimal schiefgegangen — einmal über „Connect to Git" mit
  `Could not detect a directory to deploy`, einmal weil danach kein Projekt
  existierte. Ein Schritt, den ein Token erledigen kann, gehört nicht auf eine
  Klickliste. `Cloudflare Pages: Edit` darf das ohne Zusatzrechte.

### Geändert
- Die Anleitung hat einen Schritt weniger: Konto, Token, Geheimnisse. Das
  Projekt steht jetzt unter „Und was du nicht tun musst".

---

## 0.95.5 — 2026-08-28

Der erste Lauf der Website-Veröffentlichung fiel nach 39 Sekunden mit
`Cannot find package 'playwright'`. Das sah nach einem Fehler in der Prüfung
aus und war einer im Aufruf.

### Behoben
- **Die Version des Prüfbrowsers stand an drei Orten.** `ci.yml` und
  `pruefen.sh` sagten 1.62.1, der neue Ablauf 1.47.0 — und er installierte
  obendrein nur den Browser, nicht das Paket. `scripts/chromium-holen.sh` ist
  jetzt die eine Stelle; alle drei rufen sie auf.

  Dritter Fall derselben Form an einem Nachmittag: Was zweimal dasteht, steht
  früher oder später verschieden. Im Baukasten steht das jetzt als eigener
  Abschnitt, mit allen drei Fällen nebeneinander.
- Der Eintrag zu 0.95.4 fehlte hier. Nachgetragen.

---

## 0.95.4 — 2026-08-28

### Geändert
- **Der Hoster in der Datenschutzerklärung steht ohne Klammern.** Er war
  geplant, aber nicht bestätigt, und was dort steht, ist ein Rechtstext.
  Bestätigt hat der Gründer ihn nicht mit einem Wort, sondern mit einer
  Handlung: Konto bei Cloudflare, Pages-Projekt, Token ausgestellt und im
  Repository hinterlegt.
- Damit ist kein `PLATZHALTER` mehr im Quelltext der Website — 394 Prüfungen
  statt 393, und der Veröffentlichungsablauf lässt die Seite durch.

---

## 0.95.3 — 2026-08-28

Cloudflares eigener Bau ist gescheitert: `Could not detect a directory to
deploy`. Der Befehl bekam nie gesagt, welchen Ordner er hochladen soll.

### Behoben
- **Zwei Wege, die dasselbe tun sollten, taten es nicht.** Der Zweigweg nahm
  `EINTRAGEN.md` und `CLOUDFLARE.md` heraus — die Anschrift des Gründers und
  die Einrichtungsanleitung —, der Upload über wrangler hätte beide **ins Netz
  gestellt**. Aufgefallen beim Nachsehen, nicht durch einen Fehlschlag: Der
  Upload lief nie, weil die Geheimnisse fehlten.

  `scripts/website-fertig.sh` ist jetzt die eine Stelle, an der entschieden
  wird, was ausgeliefert wird. Beide Wege rufen sie auf, und sie bricht ab,
  wenn im Auslieferordner noch eine Markdown-Datei liegt.
- Der Upload nimmt den Auslieferordner statt `docs/website/`, setzt
  `--branch=main` (sonst wäre es eine Vorschau statt der Produktionsfassung)
  und `--commit-dirty=true`.

### Geändert
- **Die Anleitung führt jetzt über ein Token, nicht über Cloudflares Bau.**
  Nicht wegen des Tippfehlers, sondern wegen der Arbeitsteilung: Baut
  Cloudflare selbst, liegt der Fehler in einer Kiste, an die von hier aus
  niemand herankommt. Baut GitHub, steht der Befehl im Repository und lässt
  sich ändern. Vom Gründer so verlangt: „ich will, dass du alles für mich
  automatisierst."
- Welches Token: **Account › Cloudflare Pages › Edit**, sonst nichts. Nicht die
  Vorlage „Edit Cloudflare Workers" — die darf viel mehr, und ein Token, das
  mehr darf als nötig, kann mehr kaputtmachen.
- Der Zweig `website` bleibt und steht jetzt im Repository. Er ist der zweite
  Weg, und er zeigt schwarz auf weiß, was zuletzt die Prüfung bestanden hat.

---

## 0.95.2 — 2026-08-28

Vom Gerät: „der Link geht nicht, bin am Handy."

Er ging nicht, weil die GitHub-App **überhaupt keinen Einstellungsbereich hat.**
Geheimnisse lassen sich dort in keiner Ansicht eintragen, und die App fängt den
Verweis darauf ab, ohne ihn zeigen zu können. Die Anleitung führte damit an
eine Tür, die es auf dem Gerät des Gründers nicht gibt.

### Hinzugefügt
- **Der Zweig `website`.** Der Ablauf legt die geprüften Seiten dort in die
  Wurzel, und Cloudflare Pages hängt sich daran. Damit braucht die Einrichtung
  **kein einziges Geheimnis im Repository** — sie läuft vollständig im
  Cloudflare-Dashboard, und das öffnet im Browser des Telefons.

  **Der alte Einwand bleibt beantwortet.** Cloudflares Anbindung ans Repository
  war abgelehnt worden, weil dann auch online ginge, was `check-website.mjs`
  nicht durchgelassen hat. Der Zweig entsteht erst **nach** der Prüfung —
  Cloudflare sieht nie den Hauptzweig, sondern immer nur das, was durchgekommen
  ist.
- `_headers` im Zweig: kein `nosniff`-Rateverhalten, kein fremder Rahmen,
  Referrer nur bei gleicher Herkunft.

### Geändert
- `docs/website/CLOUDFLARE.md` beginnt jetzt mit dem Weg, der am Telefon
  funktioniert — zwei Schritte statt vier. Der Token-Weg steht darunter, mit
  dem Satz dazu, warum er dort nicht geht.

**Die Anleitungen gehen nicht mit online.** `EINTRAGEN.md` und `CLOUDFLARE.md`
werden aus dem Zweig entfernt: Sie gehören ins Repository, nicht auf eine
öffentliche Adresse.

---

## 0.95.1 — 2026-08-28

Vom Gründer: „die Website muss ich ja jetzt hosten — hilf mir das so weit es
geht automatisieren. Und ein Link direkt zum App Store mit so einem
Apple-Button, wie man ihn kennt."

### Hinzugefügt
- **Das App-Store-Abzeichen** in der Kopfzeile der Startseite, in der Form, die
  jeder kennt: schwarz, abgerundet, Apfel links, zwei Zeilen rechts. Nachgebaut
  und nicht von Apple geladen — die Seite holt grundsätzlich nichts von fremden
  Servern, und das gilt auch für ein Bild, das bequem wäre.

  **Es führt noch nirgendwohin, und das mit Absicht.** Die App ist nicht im
  Store; ein Abzeichen „Laden im App Store", das auf eine Fehlseite führt, ist
  genau das Versprechen, das dieses Projekt sich verbietet. Bis dahin steht
  dort „Bald im App Store". Am Starttag ein Befehl:
  `scripts/appstore-knopf.sh an` — er tauscht den ganzen markierten Block, nicht
  ein Wort darin, und beide Zustände sind geprüft.
- **„Website veröffentlichen"** — ein Ablauf, der `docs/website/` bei jeder
  Änderung an `main` zu Cloudflare Pages schiebt. Vorher läuft
  `check-website.mjs`; was die Prüfung nicht durchlässt, geht nicht online.
  Deshalb ein eigener Ablauf und nicht Cloudflares Anbindung ans Repository:
  Dort läge der Auslöser bei Cloudflare, und die Prüfung hätte kein Wort
  mitzureden.
- **`docs/website/CLOUDFLARE.md`** — die Einrichtung in vier Schritten, alles
  im kostenlosen Tarif, mit den Klicks statt mit Verweisen auf Handbücher.

**Fehlen die zwei Geheimnisse, bricht der Ablauf nicht ab.** Er prüft die
Seite, meldet „Cloudflare ist noch nicht eingerichtet" und ist fertig. Ein
roter Lauf, der nichts bedeutet, gewöhnt einem das Hinsehen ab.

---

## 0.95.0 — 2026-08-28

Vom Gründer: „setze alles auf 1 € für den Start und 5 € für das Bündel."

### Geändert
- **Jede Freischaltung kostet 1,99 €, alle vier zusammen 4,99 €.** Vorher
  standen dort 2,99 € / 3,99 € und 9,99 € im Bündel.

  **1 € und 5 € gingen nicht, und das war rechnerisch:** Es gibt vier
  Einzelkäufe. Zu je einem Euro wären das vier zusammen — ein Bündel für fünf
  wäre teurer als alles einzeln, und die App zeigt die Ersparnis an. Sie stünde
  negativ da. Der Gründer hat 1,99 / 4,99 gewählt: Einstieg unter zwei Euro,
  Bündel spart 37 %. Eine bestehende Prüfung verlangt zwischen 20 und 60 % —
  sie greift weiter.
- **„Kosten und Preise" kostet nicht mehr einen Euro mehr als die anderen.**
  Der Aufschlag war von innen gedacht: Dort steckt am meisten drin. Wer die
  Kaufseite ansieht, liest vier Zeilen und stolpert über die eine, die aus der
  Reihe fällt.

### Website
- **Preise, Bericht und Widget nachgezogen.** Die Seite war vom 16. August und
  kannte den Verbrauchsbericht nur als Fußnote, das Widget gar nicht und die
  Kaufübersicht nicht. Der Bericht hat jetzt einen eigenen Abschnitt mit Bild:
  Zeitraum frei wählbar, ansehen und drucken kostenlos, Schriftzug bis zum Kauf.
- **Alle Bildschirmfotos ersetzt** — die alten zeigten die App vor dem
  Einkaufswagen und der Preiszeile. Die neuen stammen aus dem CI-Lauf von
  heute 17:02.
- **Für Suchmaschinen:** Angebot und die fünf häufigsten Fragen als
  strukturierte Daten, damit die Antworten im Ergebnis selbst stehen können.
  Der Wortlaut kommt aus der Hilfeseite — kein zweiter Text, der auseinander
  läuft. Dazu Verweise mitten im Text auf die beiden Ratgeber statt nur in der
  Fußzeile, und Datenschutz im Satz, den Google anzeigt.
- **Ein Satz ist wieder rausgeflogen**, bevor er online ging: „Eine zu niedrig
  angesetzte Abschlagszahlung kostet das Zwanzigfache." Klingt gut, hat niemand
  gemessen.

### Behoben
- Die Platzhalter-Prüfung der Website hielt die eckigen Klammern in den
  strukturierten Daten für eine offene Textlücke. Sie sieht jetzt nur noch an,
  was im Browser als Text erscheint.

**Offen bleibt genau eine Stelle:** der Name des Hosters in `datenschutz.html`.
Das ist ein Rechtstext, und was dort steht, wird nicht angenommen.

---

## 0.94.0 — 2026-08-28

Vom Gerät benannt, mit Bildschirmfoto: „nenne das ‚Alle Funktionen
freischalten'." Und danach: „mache alles bereit für den Release auf den App
Store."

### Hinzugefügt
- **„Einreichung nachsehen"** — ein Lauf, der App Store Connect fragt, was für
  die Einreichung noch fehlt, und die Antwort dreiteilt: was steht, was ich
  mache, was nur der Gründer liefern kann. Er schreibt nichts und kostet
  Sekunden.

  Der Anlass: Die Liste in `docs/09-appstore.md` wurde von Hand gepflegt und
  war beim Nachsehen falsch. StoreKit stand als offen, obwohl die fünf Käufe
  seit Tagen bereit sind und sich in TestFlight kaufen lassen — nach dieser
  Liste hätte man Arbeit gemacht, die längst getan war. Von Hand bleibt jetzt
  nur, was keine Schnittstelle kennt: Entscheidungen, Angaben über Menschen,
  Messungen am Gerät.

### Geändert
- **Die Zeile heißt jetzt „Alle Funktionen freischalten".** Vorher stand dort
  „Was PulseMeter noch kann" — eine Umschreibung, die alles Mögliche meinen
  kann: eine Anleitung, eine Merkmalsliste, ein Blick in die Zukunft. Sie sagt
  jetzt, was passiert, wenn man tippt.
- **Die Überschrift „FREISCHALTEN" darüber ist weg.** Das Wort stand danach
  zweimal untereinander, und zweimal dasselbe ist nicht doppelt so deutlich,
  sondern nur doppelt. Den Abstand, den die Überschrift mitbrachte, behält die
  Zeile.

Geprüft: 234 Prüfungen im Entwurf (vorher 228) — der Name, die fehlende
Überschrift und der Stand an der Zeile —, dazu dieselbe Zusicherung in der
Oberflächenprüfung.

---

## 0.93.3 — 2026-08-28

Bau 23 ging mit dem Satz **„Neuer Stand zum Ausprobieren."** zu den Testern.
Das war die Vorgabe des Ablaufs, und weil sie von selbst dastand, sah der
Schritt „Testhinweise eintragen" grün aus und meldete „die Testhinweise sind
eingetragen". Dieselbe Fehlerklasse wie zehn Bauten ganz ohne Text, nur
höflicher verpackt.

### Geändert
- **Ohne Text nimmt der Ablauf jetzt das Änderungsprotokoll** — und zwar alles,
  was seit der Version im letzten Bau dazugekommen ist. Die Grenze steht in der
  Tabelle in `docs/12-auslieferung.md`; ihre Zeile entsteht **nach** dem Bau,
  also steht beim Bau noch der Vorgänger obenauf. Auszeichnung wird entfernt,
  Aufzählungen bleiben, bei 4000 Zeichen wird gekürzt.
- Die Vorgabe im Ablauf ist leer statt gefüllt. Ein Feld, das gefüllt aussieht
  und nichts sagt, wird nicht nachgesehen.

### Hinzugefügt
- **„Testhinweise nachtragen"** — ein eigener Ablauf auf Linux, der Hinweise zu
  einem beliebigen Bau setzt oder ändert. Ohne Nummer nimmt er den letzten.
  Vorher hätte eine Zeile Text einen neuen Bau gekostet: einen gemieteten Mac,
  zwanzig Minuten und eine verbrauchte Buildnummer. Dieselbe Lehre wie bei
  „Einrichtung bei Apple" — was nur mit Apple spricht, hängt nicht an einem Bau.

Nur Werkzeug: Diese Version geht nach `main` und nicht nach TestFlight.

---

## 0.93.2 — 2026-08-28

### Behoben
- **Die Kostenzeile im Verlauf öffnete den falschen Kauf.** Wer auf „Kosten und
  Preise" tippte, bekam ein Blatt zu sehen, das den Bericht anbot. Ursache
  waren zwei Zustände für eine Sache: ein Schalter „Blatt auf" und daneben eine
  Merkstelle für das Produkt. Beide wurden im selben Atemzug geschrieben, und
  das Blatt ging mit dem Stand von vorher auf.
- Dasselbe Muster steckte im **Zählerformular**, dort mit zwei möglichen
  Produkten — „Mehrere Zählwerke" und „Kosten und Preise" — und damit mit
  demselben Schaden. Beide Stellen hängen das Blatt jetzt am Produkt auf
  (`sheet(item:)`), nicht an einem Schalter daneben.
- `ProductID` ist dafür `Identifiable`. Die Notiz, das gehe nicht, weil die
  Kennung eine Anforderung der Oberfläche in den Rechenkern trüge, ist gestrichen:
  `Identifiable` steht in der Standardbibliothek, nicht in SwiftUI.

### Geändert
- Die Prüfhilfe `oeffne` meldet beim zweiten Versuch nicht mehr das Falsche.
  Vorher tippte sie stumpf ein zweites Mal, lief gegen das inzwischen offene
  Blatt und meldete „not hittable" — eine Aussage über die Zeile, die mit der
  Ursache nichts mehr zu tun hatte. Kommt sie an den Knopf nicht mehr heran,
  hat sie ihn getroffen; dann steht jetzt da, dass der Anker ausblieb, und was
  auf dem Schirm stand.

**Der Prototyp hatte recht.** Dort steht das Produkt seit jeher am Knopf
(`data-unlock="costsAndTariffs"`) und nicht in einer Merkstelle daneben — die
App wich davon ab, nicht umgekehrt.

---

## 0.93.1 — 2026-08-28

### Behoben
- Die neue Prüfung fiel, und meine Vermutung dazu war falsch. Sie lautete: die
  Kennung sitzt am falschen Element. Das Protokoll sagte etwas anderes, und es
  sagte es in seinem ersten Wort — **`T:Übersicht`**: Der Test hatte den
  Wechsel in den Verlauf gar nicht gemacht.
- Dahinter lag der eigentliche Befund. Die Beispieldaten bringen **Tarife**
  mit, auch mit `-pulse-frei`. Damit zeigte die App einem angeblich
  kostenlosen Nutzer Beträge — auf der Übersicht stand `Kosten bis 27. August,
  502,68 €` —, und die neue Sperre konnte nicht greifen, weil sie genau dann
  erscheint, wenn keine Tarife da sind.
- `-pulse-ohne-preise` legt den Zustand jetzt her, um den es geht: Zähler und
  Ablesungen vollständig, Beträge nirgends.

**Dass vorhandene Tarife ohne Kauf weiter rechnen, bleibt so.** Es ist dieselbe
Regel wie bei den Zählern über der Grenze: Was schon da ist, bleibt benutzbar.
Neu eintragen lässt sich ohne Kauf nichts.

---

## 0.93.0 — 2026-08-28

Vom Gerät gemeldet: „so sieht es ein User bisher nicht und würde es
wahrscheinlich nie kaufen."

### Hinzugefügt
- **Im Verlauf steht jetzt, dass es Kosten gibt — und was sie kosten.** Der
  Umschalter „Menge / Kosten" erscheint erst, wenn Tarife vorliegen, und Tarife
  lassen sich erst mit dem Kauf eintragen. Für einen kostenlosen Nutzer gab es
  Kosten damit **nirgends**: nicht als Sperre, nicht als Preis, gar nicht. Die
  einzige Stelle, an der davon je die Rede war, lag im Zählerformular — und
  dorthin geht niemand, der nur seine Zahlen ansieht.

  Dieselbe Antwort wie dort seit 0.40.0, nur an der Stelle, an der Menschen
  wirklich sind: eine Zeile mit Titel, einem Satz und dem Preis. Kein Banner —
  sie verschwindet nach dem Kauf.
- **Ein Einkaufswagen an der Zeile zur Kaufübersicht.** Ohne Zeichen liest sie
  sich wie eine weitere Einstellung; mit ihm sieht man in einer Zehntelsekunde,
  worum es geht.
- Das Kaufblatt im Verlauf zeigt jetzt den Kauf, auf den getippt wurde. Es
  stand fest auf dem Bericht — was niemandem auffiel, weil es bis hierher
  keinen Aufrufer hatte.

### Behoben
- **Im Entwurf zeichnete der Kaufzustand-Schalter drei Zeilen nicht mit.** Nach
  dem Umschalten blieben der Stand an der Kaufzeile, das Preisschild am Bericht
  und die neue Kostensperre stehen und behaupteten etwas anderes als der Rest
  des Schirms. Aufgefallen, weil die neue Prüfung genau diesen Weg ging.

Geprüft: 228 Prüfungen im Entwurf (vorher 220), dazu eine neue
Oberflächenprüfung — dass die Zeile im Verlauf steht, ihren Preis nennt und auf
das richtige Kaufblatt führt.

---

## 0.92.1 — 2026-08-28

### Behoben
- Die neue Prüfung suchte die Zeile zur Kaufübersicht unter `otherElements`.
  Auf dem Schirm stand sie — als **Knopf**: `accessibilityElement(children:
  .combine)` über einem Knopf ergibt einen Knopf, und welcher Typ dabei
  herauskommt, hängt am Inhalt und nicht an der Absicht.
- Ein Helfer sucht jetzt über die Kennung und lässt den Typ offen. Eine
  Prüfung, die den Typ festlegt, prüft die Zusammenfassung von SwiftUI statt
  die App.

Dieselbe Klasse wie an diesem Tag schon mehrfach: **eine Annahme, die man
messen kann, aber nicht gemessen hat.** Der Fehlschlag hat sie diesmal von
selbst ausgeschrieben — die Liste der sichtbaren Beschriftungen stand im
Protokoll, und darin war die Zeile mit `K:` markiert.

---

## 0.92.0 — 2026-08-28

Vom Gründer vor dem Start verlangt: „das alles kaufen ist noch nicht klar, da
soll nicht so viel Fließtext, sondern einfach nur die klaren Stichpunkte, was
alles enthalten ist."

### Hinzugefügt
- **Eine Kaufübersicht, erreichbar ohne an eine Grenze zu stoßen.** Bis hierher
  öffnete sich die Kaufseite ausschließlich vor einer Sperre — wer wissen
  wollte, was die App überhaupt kann, fand nirgends eine Antwort. Der Weg ist
  eine Zeile am Ende des Zähler-Schirms: „Was PulseMeter noch kann", mit dem
  Stand daneben („Noch 2 von 4 offen", „Alles freigeschaltet"). Kein vierter
  Tab — ein Tab ist ein Ort, an dem man ständig vorbeikommt, und ein Laden
  gehört dorthin nicht.
- Dort steht alles nebeneinander und ist **direkt kaufbar**: das Bündel oben,
  darunter die vier Einzelkäufe mit Haken bei dem, was schon offensteht, und
  darunter, was dauerhaft nichts kostet.
- **`ProductID.includes`** — was in einem Kauf steckt, als zwei bis drei
  Stichpunkte statt eines Absatzes. Der erklärende Satz bleibt, wo er trägt:
  auf dem Kaufblatt vor genau der Sperre, an der jemand gerade steht.
- **`ProductID.alwaysFree`** nennt jetzt auch den **Abgleich zwischen Geräten**.
  Er ist seit 0.55.0 gebaut und läuft in jedem Bau mit — genannt wurde er
  nirgends, und was niemand nennt, bemerkt niemand. Er bleibt kostenlos: Ihn
  nachträglich zu sperren hieße, etwas wegzunehmen, das schon da war.

### Behoben
- **Der Bericht stand zweimal auf demselben Schirm** — einmal im Menü
  „Herunterladen" als fertige Datei, einmal als eigene Zeile darunter. Vom
  Gründer benannt: „das mit dem Bericht ist glaub doppelt." Das Menü heißt
  jetzt **Tabellen** und enthält die zwei CSV-Dateien; der Bericht ist ein
  Dokument mit Zeitraum und Vorschau und hat seine eigene Zeile.

  Beide früheren Einwände bleiben erfüllt: 0.62.2 kam von „gar kein Weg zur
  Datei" — den gibt es weiterhin, nur einmal statt zweimal.
- **Im Entwurf fehlte die Berichtszeile ganz**, während sie in der App seit
  0.62.2 stand. Eine Abweichung nach Regel 2, aufgefallen erst, als der
  doppelte Eintrag im Menü wegfiel und der Weg zum Bericht plötzlich abriss.

### Entfernt
- `PDFAusgabe` — der Transfertyp hinter dem doppelten Menüeintrag. Er hatte
  nach dem Aufräumen keinen Aufrufer mehr.

Geprüft: 21 Zugriffsprüfungen im Rechenkern, 220 im Entwurf (vorher 204), dazu
zwei neue Oberflächenprüfungen — dass die Übersicht ohne Sperre erreichbar ist
und alle fünf Käufe zeigt, und dass das Tabellenmenü ohne den Bericht auskommt.

---

## 0.91.0 — 2026-08-28

**Es geht.** Vom Gerät gemeldet: „ok geht jetzt, ist zwar in dollar aber ok."
Nach drei Tagen liefert StoreKit die fünf Käufe mit Preisen aus.

### Hinzugefügt
- **Die Reihenfolge, in der ein Kauf einzurichten ist** — im Baukasten,
  Abschnitt 5. Von unten nach oben zu suchen hat drei Tage gekostet; von oben
  nach unten einzurichten kostet zwanzig Minuten: Verträge, Preisplan der App,
  **Verfügbarkeit der App**, dann erst der Kauf, das Prüfbild und das
  Nachlesen des Zustands.
- **Punkt 3 war der Blocker, und er ist der unauffälligste.** Die fünf Käufe
  standen vollständig auf `READY_TO_SUBMIT` — und die App gab es in keinem
  Land. Ein Kauf in einer App, die in keinem Laden existiert, hat keinen Laden,
  in dem er angeboten werden könnte.
- **Nach dem Setzen nicht sofort nachmessen.** Zwischen „Verfügbarkeit gesetzt"
  und „Preise stehen auf dem Telefon" lagen mehrere Stunden. Ein Nachmessen
  nach zehn Minuten hätte die richtige Änderung fälschlich verworfen.
- **Die Währung kommt vom Gerät, nicht vom Entwickler.** Dollar statt Euro ist
  kein Konfigurationsfehler: Angezeigt wird der Laden der angemeldeten
  Apple-ID. Zu prüfen unter Einstellungen → App Store, im TestFlight zusätzlich
  unter Einstellungen → Entwickler → Sandbox Apple Account. Die hinterlegten
  Beträge sind davon unberührt — ein Preispunkt gilt in allen Ländern, Apple
  rechnet ihn je Laden um. Deshalb steht in der App nie ein fester Betrag,
  sondern der des Stores, und der eigene Vorschlag trägt ein „ca.".
- Zwei Einträge in Abschnitt 7: das `try?`, das die Antwort des Stores
  verschluckte, als fünfter Fall derselben Fehlerklasse — und **„Wer nur dort
  sucht, wo der Fehler auftritt, findet ihn nicht"**: Bei jedem Fehlschlag
  mitfragen, worin das Fehlgeschlagene steckt und ob das vollständig ist.

---

## 0.90.1 — 2026-08-28

### Behoben
- Die neue Prüfung fiel — und ihre eigene Ausgabe hat gesagt, warum. Auf der
  Kaufseite im Simulator standen **`$2.99` und `$8.99`**: echte Preise aus der
  Sandbox, in Dollar, weil der Simulator in der US-Region läuft. Der Store
  liefert unsere fünf Käufe also sehr wohl aus. Im Test stand als Begründung
  „im Simulator gibt es keinen Store" — eine Annahme, aufgeschrieben
  ausgerechnet in der Version, die die Regel dagegen eingeführt hat.
- `-pulse-ohne-store` setzt den Fall jetzt, statt ihn von der Umgebung zu
  erwarten: Der Startschalter hängt `UnavailablePurchaseGateway` ein, und die
  Prüfung verlangt die Befundzeile dort, wo wirklich nichts geliefert wird.

**Und der Nebenbefund wiegt schwerer als der Fehler:** Ein Bau, der heute
gegen Apples Sandbox läuft, bekommt die Käufe mit Preisen. Was auf dem Telefon
fehlt, fehlt also nicht bei Apple.

---

## 0.90.0 — 2026-08-28

### Behoben
- **Die Kaufseite sagt jetzt, warum sie nichts anbietet.** Der Vertrag für
  gebührenpflichtige Apps ist aktiv, Bank und beide Steuerformulare auch — der
  Gründer hat es belegt. Damit war mein letzter Kandidat erledigt, und die
  Ursache liegt weiter im Dunkeln. Also endet das Raten dort, wo die Antwort
  ohnehin liegt:

  ```swift
  if let geladen = try? await Product.products(for: kennungen) {
  ```

  Dieses `try?` war die teuerste Zeile der App. Es legt zwei Sachverhalte unter
  einen Wert — „der Store hat einen Fehler geworfen" und „der Store kennt
  keine unserer fünf Kennungen" —, beide enden in einer leeren Liste. Jetzt
  wird der Fehler gefangen und aufgeschrieben, und die Anzahl gezählt.
- Der Hinweisstreifen sagte „Kaufen geht, sobald PulseMeter im App Store ist".
  Das war eine Behauptung: In TestFlight lässt sich sehr wohl kaufen. Er sagt
  jetzt, was zutrifft — der Store liefert gerade keine Käufe aus —, und darunter
  steht, was der Store geantwortet hat.

### Hinzugefügt
- `PurchaseGateway.storeDiagnosis` und eine Oberflächenprüfung, die verlangt,
  dass die Zeile dasteht, wenn nichts zu kaufen ist. Über die Kennung geprüft,
  nicht über den Wortlaut — was der Store antwortet, soll sich ändern dürfen.

Dieselbe Fehlerklasse wie an diesem Tag schon viermal, jetzt im eigenen Code:
**„Konnte ich nicht fragen" und „die Antwort ist nein" dürfen nie gleich
aussehen.** Sie stand im Baukasten, während sie hier in einer Zeile schlief.

---

## 0.89.0 — 2026-08-28

### Hinzugefügt
- **Was in TestFlight mit Käufen wirklich geht — nachgeschlagen statt
  behauptet.** Der Gründer hat den wunden Punkt getroffen: „geht überhaupt
  kaufen in TestFlight? rate niemals." Drei Tage lang stand in jedem Lauf „In
  einem TestFlight-Bau lassen sie sich kostenlos ausprobieren", ohne dass ich
  das je geprüft hätte. Es stimmt — TestFlight-Bauten laufen gegen die Sandbox,
  der Kauf kostet nichts, `READY_TO_SUBMIT` genügt, weder App noch Kauf müssen
  genehmigt sein, ein Sandbox-Zugang ist nicht nötig. Aber es war eine Annahme,
  und sie trug die ganze Suche.
- Die Tabelle dazu steht jetzt in Abschnitt 5 des Baukastens, zusammen mit den
  zwei Ursachen, die eine leere Produktliste erfahrungsgemäß wirklich
  verursachen: die **Verfügbarkeit der App** und der **Vertrag für bezahlte
  Apps**. Beide liegen außerhalb des Kaufs — deshalb sucht man sie zuletzt.
- Der Befund aus 0.88.x ist dort ebenfalls festgehalten: `appAvailabilityV2`
  antwortet mit 404, wenn die App in keinem Land verfügbar ist, und die
  Länderkennungen müssen beim Anlegen wörtlich `${AFG}` lauten.

### Behoben
- `testExistingMetersStayUsableWithoutPro` fiel im Lauf zu 0.88.1 mit „Der
  Ziffernblock erschien nicht" — bei unverändertem App-Code. Die Stelle tippte
  nackt auf „Stand eintragen" und prüfte danach. Für genau diesen Fall gibt es
  seit Längerem `oeffne()`: Es tippt ein zweites Mal, wenn der erste Tipp nicht
  ankam, und schreibt bei einem Fehlschlag auf, was stattdessen zu sehen war.
  Der Helfer war da, diese eine Stelle benutzte ihn nur nicht. Sechs weitere
  Stellen tippen noch nackt; sie kommen dran, wenn sie fallen.

### Geändert
- Neue Regel in Abschnitt 7: **Die Voraussetzung wird zuerst geprüft, nicht
  zuletzt.** Was die Suche trägt, wird belegt, bevor gesucht wird — und solange
  es nicht belegt ist, steht es als Annahme da, nicht als Satz im Protokoll, den
  beim zehnten Lesen niemand mehr hinterfragt.

---

## 0.88.1 — 2026-08-28

### Behoben
- Apple hat die Kennung der eingebetteten Länder abgelehnt:

  ```
  409 — The provided included entity id '$AFG' has invalid format.
        For inline creation, the id must be a local id with the
        format '${local-id}'.
  ```

  Geschrieben war `f"${gebiet['id']}"`. In einem f-String ist `$` ein
  gewöhnliches Zeichen und die geschweifte Klammer der Platzhalter — heraus kam
  `$AFG` statt `${AFG}`. Dieselbe Klasse wie der Backtick im Here-Dokument
  einen Tag zuvor: **ein Zeichen, das in zwei Sprachen zugleich etwas
  bedeutet.**

---

## 0.88.0 — 2026-08-28

### Behoben
- **Die App war in keinem Land verfügbar.** Das ist der Befund, auf den zwei
  Tage zugelaufen sind. Apple sagt es wörtlich:

  ```
  appPriceSchedule: 1
  appAvailabilityV2: 404 — There is no resource of type
                     'appAvailabilities' with id '6802262743'
  ```

  Der Preisplan der App steht, ihre Verfügbarkeit nicht. Eine App, die es in
  keinem Laden gibt, hat auch keinen Laden, in dem ein Kauf angeboten werden
  könnte — StoreKit gibt dann nichts zurück, und die Kaufseite bleibt ohne
  Knopf. Die Verfügbarkeit der **Käufe** half dabei nicht: Sie beschreibt, wo
  ein Kauf gälte, wenn es die App dort gäbe.
- `app_verfuegbar()` setzt sie über `POST /v2/appAvailabilities`, mit
  denselben Ländern wie die Käufe, und läuft **vor** den Käufen.

Das veröffentlicht nichts. Die App steht auf `PREPARE_FOR_SUBMISSION` und
bleibt dort; Verfügbarkeit ist eine Angabe, keine Einreichung.

Und es ist dieselbe Lehre wie beim Prüfbild, nur eine Ebene höher: **Wer nur
dort sucht, wo der Fehler auftritt, findet ihn nicht.** Fünf Käufe waren
vollständig — die Ursache lag an der App, nach der niemand gefragt hatte.

---

## 0.87.1 — 2026-08-28

### Behoben
- Die neue Aufstellung hat sich an drei Stellen selbst blind gemacht.
  `appPriceSchedule`, `appAvailabilityV2` und die Lizenzvereinbarung sind
  **Einzelstücke, keine Listen** und antworten auf `limit` mit 400. Im
  Protokoll stand dreimal „nicht lesbar (400)" — das sah nach einer Auskunft
  von Apple aus und war ein Fehler in der Abfrage. Ausgerechnet die beiden
  Felder, wegen derer die Aufstellung geschrieben wurde: Preis und
  Verfügbarkeit der App.

Dieselbe Fehlerklasse wie in 0.79.1 und 0.82.1, zum dritten Mal in anderer
Verkleidung: **„konnte ich nicht lesen" und „ist nicht gesetzt" dürfen nicht
gleich aussehen** — und ein Fehler auf meiner Seite darf nicht wie eine Antwort
der Gegenseite aussehen. Steht in Abschnitt 6 des Baukastens.

---

## 0.87.0 — 2026-08-27

### Hinzugefügt
- **Die Diagnose fragt jetzt eine Ebene höher.** Vom Gerät gemeldet: „ich kann
  immer noch nicht in TestFlight kaufen" — bei fünf Käufen auf
  `READY_TO_SUBMIT`, angenommenem Prüfbild, gesetztem Preis und gesetzter
  Verfügbarkeit. Damit kann die Ursache nicht mehr am Kauf liegen.
  `was_die_app_fuehrt()` schreibt aus, was Apple über die **App** führt: alle
  Merkmale und zu `appPriceSchedule`, `appAvailabilityV2`, `appStoreVersions`,
  `appInfos`, `builds`, `inAppPurchasesV2` und der Lizenzvereinbarung jeweils,
  ob es sie gibt und mit welcher Antwort.
- `PULSE_DIAGNOSE=1` lässt die Aufstellung **auch dann** laufen, wenn alles
  grün aussieht. Der bisherige Weg schrieb nur bei einem nicht lieferbaren Kauf
  etwas aus — also genau dann nicht, wenn man es jetzt braucht. Der Ablauf
  „Einrichtung bei Apple" setzt die Variable.

Verträge — bezahlte Apps, Bank, Steuer — hat Apples Schnittstelle nicht. Bleibt
die Aufstellung ohne Befund, ist das der letzte verbliebene Kandidat, und er
lässt sich nur im Browser ansehen.

---

## 0.86.0 — 2026-08-27

### Hinzugefügt
- **Der Baukasten trägt sich jetzt selbst auf, ohne Shell.** Der Anlass war ein
  Satz des Gründers, der die beiden Versionen davor entwertet hat: „ich starte
  aber am Handy immer neue Projekte/Chats mit neuen Repos." `--einrichten` und
  `neu` laufen auf einem Mac in einer Shell — vom Telefon nützt beides nichts.
  Abschnitt 0 der Skill sagt deshalb jetzt zuerst, was in einem **leeren**
  Repository zu tun ist: das Gerüst anlegen, bevor die erste Zeile Code
  entsteht, mit einer Tabelle, welche Datei welchen Inhalt trägt. Es braucht
  dafür kein Skript und kein anderes Repository.
- Die Beschreibung der Skill löst auf genau diesen Fall aus — eine Sitzung in
  einem Repository ohne `CLAUDE.md` und ohne `scripts/pruefen.sh`.
- Eine Tabelle, wo eine Sitzung die Datei überhaupt findet. Nachgelesen, nicht
  vermutet: Eine Cloud-Sitzung lädt die Skills des claude.ai-Kontos und die des
  geklonten Repositories — `~/.claude/skills` liest sie **nicht**. Wer vom
  Telefon anfängt, hat damit genau einen Weg ohne Vorarbeit: die Skill einmal
  ins Konto laden.
- Die Zeile, die am leichtesten vergessen wird: Die Skill gehört **auch dann**
  in das neue Repository committet, wenn sie aus dem Konto ohnehin gilt. Sonst
  hat sie niemand, der klont, und kein Prüflauf.

### Geändert
- Der Anhang zum Aufsetzen mit Shell steht jetzt hinter dem Fall ohne Shell.
  Die Reihenfolge folgt dem, was tatsächlich häufiger vorkommt.

---

## 0.85.0 — 2026-08-27

### Hinzugefügt
- **`scripts/neues-projekt.sh --einrichten`** — einmal je Rechner, danach ist
  bei einem neuen Vorhaben nichts mehr zu tun. Verlangt hatte der Gründer, dass
  der Baukasten automatisch gilt, „ohne manuelles Tun". Ein Aufruf setzt drei
  Dinge, und jedes deckt eine Lücke der anderen zwei:
  - den **Verweis** unter `~/.claude/skills` — gilt in jedem Projekt auf diesem
    Rechner;
  - einen Block in **`~/.claude/CLAUDE.md`** — diese Datei wird in *jeder*
    Sitzung gelesen, auch in der ersten Minute eines leeren Ordners, also genau
    dann, wenn noch nichts dasteht, was eine Skill auslösen könnte. Darin die
    Anweisung, in einem Projekt ohne `pruefen.sh` oder `CLAUDE.md` zuerst das
    Gerüst aufzusetzen;
  - die Funktion **`neu`** in der Shell, damit „neues Projekt" nicht heißt, an
    ein Skript in einem fremden Repository zu denken. `neu wasserwacht` legt
    den Ordner an, setzt das Gerüst auf, springt hinein und startet Claude.
- Beide Blöcke stehen zwischen Marken und werden bei einem zweiten Durchlauf
  **ersetzt**, nicht angehängt. Sonst trüge eine `.zshrc` nach vier
  Einrichtungen vier Fassungen derselben Funktion.

### Behoben
- Ein Backtick im Kommentar eines Here-Dokuments, das in einer
  Kommandoersetzung steht, wird trotz Rückstrich ein zweites Mal ausgewertet
  und reißt alles bis zum nächsten Backtick mit hinein. Die Fehlermeldung zeigte
  auf eine Zeile weit unterhalb der Ursache. Steht als zweiter Beleg in
  Abschnitt 7 des Baukastens: **erzeugter Code hat zwei Lagen Anführung, und
  die zweite sieht man nicht.**
- `neu` gab einen Fehlschlag zurück, wenn auf dem Rechner kein `claude` liegt —
  obwohl das Projekt vollständig dastand.

---

## 0.84.0 — 2026-08-27

### Hinzugefügt
- **`scripts/neues-projekt.sh`** — der Baukasten kommt von selbst in ein neues
  Vorhaben, statt von Hand kopiert zu werden. Gefragt hatte der Gründer, ob
  sich das nicht automatisiert an jeden Projektstart hängen lässt.
  - `--ueberall` legt einen **Verweis** unter `~/.claude/skills` an. Damit gilt
    der Baukasten in jedem Projekt auf diesem Rechner, sofort und ohne
    Neustart. Ein Verweis und keine Kopie, weil eine Kopie am Tag der
    Erstellung richtig wäre und danach still veraltet.
  - `<ordner> <name>` setzt ein Projekt auf: die drei Skills, `melden.sh`,
    `publish-shots.sh` und der Push-Haken unverändert, dazu ein Gerüst für
    `pruefen.sh`, ein Arbeitsablauf mit getrennter Nebenläufigkeit je Auftrag,
    `CLAUDE.md`, `CHANGELOG.md` und die Übergabe-Vorlage. Vorhandene Dateien
    werden nie überschrieben, sondern benannt und übersprungen.
  - `--trocken` zeigt nur, was geschähe, und legt nichts an.
- **Abschnitt 0 im Baukasten:** wo Claude Code Skills sucht und was daraus
  folgt. Gemessen an der Dokumentation, nicht vermutet: `~/.claude/skills` gilt
  für alle Projekte auf einem Rechner, `<projekt>/.claude/skills` für das
  Repository — und **nur das Zweite erreicht eine Cloud-Sitzung.** Der Verweis
  im Heimverzeichnis nützt am Mac und nirgends sonst.

### Behoben
- Das Gerüst setzte das Ausführbit in der Kopierphase, in der die erzeugten
  Dateien noch gar nicht existierten. Das neue Projekt scheiterte beim
  allerersten Aufruf mit „Permission denied" — beim Lesen sah das Skript
  richtig aus, ein Durchlauf in einen Wegwerfordner hat es in zehn Sekunden
  gezeigt. Steht als Lehre in Abschnitt 7 des Baukastens: **Ein Skript, das
  etwas erzeugt, wird ausgeführt, nicht gelesen.**

---

## 0.83.0 — 2026-08-27

### Hinzugefügt
- **Der Baukasten:** `.claude/skills/projekt-baukasten/SKILL.md` sammelt das
  gesamte Vorgehen in einer Datei — wie ein Projekt aufgebaut, dokumentiert und
  konzipiert wird, wie ohne Mac über einen macOS-Läufer bis in TestFlight
  ausgeliefert wird, was Apples Schnittstelle bei Berechtigungen und Käufen
  wirklich beantwortet, welche zwei Fehlerklassen immer wiederkommen und wie
  ermittelt wird, wenn etwas nicht geht. Vom Gründer verlangt: das Gelernte
  soll in anderen Sitzungen zur Verfügung stehen, statt jedes Mal neu
  herausgefunden zu werden. Die Datei ist deshalb in sich geschlossen und gilt
  auch ohne dieses Repo.
- **Regel 1c in `CLAUDE.md`:** Was einen Lauf, einen Bau oder mehr als eine
  Stunde gekostet hat, wird im Baukasten nachgetragen — im selben Commit wie
  die Änderung, ohne Aufforderung. Auch die Vermutung, die falsch war.

### Geändert
- Die Kette der In-App-Käufe steht jetzt an **einer** Stelle. `docs/12` und
  `docs/08` verweisen darauf, statt sie ein zweites Mal zu erzählen. Zwei
  Stände derselben Auskunft sind schlimmer als einer — dieselbe Regel, nach der
  Prototyp und Rechenkern nicht auseinanderlaufen dürfen.

---

## 0.82.5 — 2026-08-26

**Apple hat den Grund genannt: `IMAGE_INCORRECT_DIMENSIONS`.**

Damit endet die Suche. Das Prüfbild lag auf `FAILED`, und der Code sagt warum:
640 × 1000 ist **größer** als das dokumentierte Mindestmaß und trotzdem falsch.
Apple nimmt keine Mindestgröße, sondern eine Liste echter iPhone-Auflösungen.

Welche davon für ein Prüfbild gilt, steht nirgends verbindlich. Also entscheidet
das Skript es nicht mehr: Es legt das Bild in sechs Gerätemaßen an, lädt hoch,
wartet auf Apples Urteil und behält das erste, das angenommen wird. Angenommen
wurde **1242 × 2208**; dasselbe Maß gilt dann für die übrigen vier Käufe.

Danach stehen alle fünf auf `READY_TO_SUBMIT` und werden von StoreKit
ausgeliefert.

---

## 0.82.4 — 2026-08-26

**Zwei Namen für eine Beziehung, und hochgeladen ist nicht angenommen.**

Die Diagnose aus 0.82.3 lieferte zwei Befunde.

`iapAvailability` kam mit 404 zurück, während `iapPriceSchedule` sich lesen
lässt. Die Abkürzung gibt es für die Verfügbarkeit nicht — sie heißt
`inAppPurchaseAvailability`. Mit dem falschen Namen hielt das Skript sie für
ungesetzt, legte sie bei jedem Lauf neu an und meldete jedes Mal Erfolg.

Und das Prüfbild: Die Datei existiert, sobald sie angemeldet ist — mehr hatte
die alte Prüfung nicht gefragt. Ob die Bytes ankamen und die Maße gültig sind,
steht in `assetDeliveryState`. Ein Bild in `FAILED` ist da und zählt trotzdem
nicht.

Drittes Mal an einem Tag, dass „ist da" für „funktioniert" genommen wurde.
Beide Nachlesungen stellen jetzt die zweite Frage.

---

## 0.82.3 — 2026-08-26

**Apple nennt das fehlende Feld nicht, also werden alle aufgeschrieben.**

Das Prüfbild lag bei allen fünf Käufen, der Zustand stand unverändert auf
`MISSING_METADATA`. Das war die zweite Vermutung nach der Vereinbarung für
bezahlte Apps, und sie war ebenso falsch.

Apples Schnittstelle nennt einen Zustand, nie das Feld dahinter. Das Skript
schreibt deshalb alles aus, was es über den ersten nicht lieferbaren Kauf
führt — jedes Merkmal, und zu jeder Beziehung, ob sie existiert und mit welcher
Antwort. Die Lücke wird aus dem Vergleich sichtbar statt aus einem Bauchgefühl.

---

## 0.82.2 — 2026-08-26

**Das Prüfbild, hochgeladen über die Schnittstelle.**

Apple will zu jedem Kauf ein Bildschirmfoto sehen, das zeigt, wo im Programm er
vorkommt. Das Skript lädt es jetzt hoch, in den drei Zügen, die Apple verlangt:
Platz reservieren, Bytes an die genannte Adresse schicken, Vollzug mit
Prüfsumme melden.

Das Bild ist die Kaufseite aus dem letzten CI-Lauf, aus dem Zweig
`screenshots` — ein neues zu erzeugen bräuchte einen Simulator und damit einen
Mac.

---

## 0.82.1 — 2026-08-26

**Die Existenz nachzulesen ist nicht dasselbe wie den Zustand nachzulesen.**

Vom Gerät gemeldet: „ne kann nichts kaufen im TestFlight."

Alle fünf Käufe waren angelegt und standen in der Liste — das Nachlesen sagte
es, und es beantwortete die falsche Frage. StoreKit liefert einen Kauf nur in
bestimmten Zuständen aus; `MISSING_METADATA` heißt, Apple wartet noch auf
etwas, und die App bekommt das Produkt nie zu sehen.

Dasselbe Muster wie bei den Berechtigungen in 0.79.1. Das Nachlesen meldet
jetzt den Zustand jedes Kaufs und sagt ausdrücklich, wenn StoreKit ihn nicht
ausliefert.

---

## 0.82.0 — 2026-08-26

**Die fünf Käufe legt jetzt ein Lauf an, nicht die Hand.**

Vom Gründer verlangt: „kannst du das nicht für mich alles über eine API oder
ähnliches anlegen?"

`scripts/asc-kaeufe.py` spricht dieselbe Schnittstelle an, über die schon
Zertifikat, Profile und die Häkchen an der App-ID laufen. Je Kauf vier Schritte:
anlegen, deutsche Beschriftung, Preis, Verfügbarkeit.

**Der Grund, es nicht abtippen zu lassen, ist die Produkt-ID.** Sie ist das
Einzige an einem Kauf, das für immer feststeht — ein umbenannter Kauf ist für
jeden Käufer ein verlorener Kauf. Im Skript kommt sie aus derselben Regel wie in
der App: `de.karjoth.pulsemeter.` plus dem Namen in Kleinbuchstaben. Ein
Tippfehler kann dort nicht entstehen.

**Was dabei entsteht, ist ein Entwurf und nichts Verkauftes.** Ein neu
angelegter Kauf steht auf „Bereit zum Senden": sichtbar in der Sandbox und damit
in jedem TestFlight-Bau, dort kostenlos. Verkauft wird erst mit der Einreichung
der App. Preise, Namen und Beschreibungen lassen sich jederzeit ändern.

Zwei Dinge, die beim Schreiben aufgefallen sind:

- **Store-Texte sind eine andere Textsorte als App-Texte.** Apple lässt 30
  Zeichen für den Anzeigenamen und 45 für die Beschreibung; die Sätze aus
  `ProductID.explanation` sind länger. Also eigene, kurze Fassungen — und aus
  „Tag- und Nachtstrom, Einspeisung" (32) wird „Nachtstrom und Einspeisung":
  Der Anzeigename ist zugleich ein Suchfeld (10-sichtbarkeit.md), und die beiden
  Wörter, nach denen jemand sucht, bleiben stehen.
- **Der Zeichenketten-Prüfer hat den ersten Entwurf angehalten.** Ein deutsches
  Anführungszeichen, mit einem geraden geschlossen, mitten in einer f-Zeichenkette
  — genau die Fehlerklasse, für die es ihn seit 0.60.2 gibt. Vierter Treffer.

Wie bei den Berechtigungen gilt: Der Lauf bricht nie ab, jeder Schritt wird
einzeln benannt, und am Ende wird nachgelesen statt geglaubt — eine 201 sagt,
dass Apple die Anfrage angenommen hat, nicht dass der Kauf danach in der Sandbox
steht.

Der Ablauf heißt jetzt „Einrichtung bei Apple" und trägt beides.

---

## 0.81.2 — 2026-08-26

**Bau 20 steht in TestFlight.**

„Bau 20: VALID", mit Testhinweisen. Er trägt die Jahresansicht aus 0.81.0 und
die berichtigte Jahreszahl aus 0.81.1. Die Zeile steht in
`docs/12-auslieferung.md`.

Zwanzig Bauten in zehn Tagen, davon vier gescheiterte ganz am Anfang. Was seit
Bau 5 gescheitert ist, waren zwei Prüfungen und ein Fehler in der App — kein
einziges Mal die Auslieferung selbst.

---

## 0.81.1 — 2026-08-26

**„Woher 2.026 kommt" — eine Jahreszahl mit Tausendertrenner.**

Lauf 240 meldete:

```
Die Überschrift nennt nicht das gezeigte Jahr: Woher 2,026 kommt
```

Diesmal lag die App falsch und nicht die Prüfung. `Text("Woher \(daten.jahr)
kommt")` baut aus dem Zeichenkettenliteral einen `LocalizedStringKey`, und der
formatiert eine eingesetzte Ganzzahl nach Gebietsschema. Auf dem Läufer wurde
daraus „2,026", auf einem deutschen Gerät stünde „2.026".

Eine Jahreszahl ist keine Menge. Sie bekommt keinen Tausendertrenner, und
`String(...)` um die Zahl herum verhindert es.

**Die Falle ist unauffällig, und genau deshalb steht sie hier.** Ein paar Zeilen
weiter unten geht dieselbe Jahreszahl durch `legendDot(text: "\(daten.jahr)")`
— dort ist der Parameter eine Zeichenkette, es gibt keinen
`LocalizedStringKey`, und die Zahl bleibt unangetastet. Zwei Schreibweisen, die
gleich aussehen, und nur eine davon formatiert.

Gefunden hat es die Oberflächenprüfung aus 0.81.0, beim ersten Lauf. Die drei
Male davor lag eine neu geschriebene Prüfung falsch; dieses Mal die App.

---

## 0.81.0 — 2026-08-26

**Unter dem Jahr steht jetzt, woher es kommt.**

Vom Gerät gemeldet: „die Funktion bei Jahren unten ist nicht verständlich. ich
habe ja alle Informationen oben die mich auf Jahresbasis eigentlich
interessieren."

Er hat recht, und zwar grundsätzlich. Oben stehen die Jahre bereits als Balken
nebeneinander — das **ist** der Jahresvergleich. Die Karte darunter sagte
dasselbe ein zweites Mal und musste dafür den Zeitraum auf das kürzen, was alle
Jahre abdecken. Daher die zwei verschiedenen Zahlen für dasselbe Jahr, über die
er einen Tag vorher gestolpert ist. 0.80.0 hat die Beschriftung repariert; hier
fällt der Anlass weg.

An ihre Stelle treten die **zwölf Monate des gezeigten Jahres**, das Vorjahr als
Balken dahinter, und ein Satz über die Verteilung: „Januar, Februar und März
tragen 50 % vom bisher Gemessenen."

Die große Zahl oben sagt *wie viel*. Das hier sagt *woher* — und das ist das
Einzige, woraus sich etwas ableiten lässt. Wer sieht, dass drei Wintermonate die
Hälfte tragen, weiß, wo Sparen etwas bringt und wo nicht.

**Und es ist der einzige Weg zu den Monaten eines vergangenen Jahres.** Der
Verlauf baut seine Monatsabschnitte immer für das laufende Jahr; die Monate von
2025 waren in der ganzen App nirgends zu sehen. In der Jahresansicht einen
älteren Balken anzutippen zeigt jetzt dessen zwölf Monate.

Drei Dinge, die beim Bauen aufgefallen sind:

- **Der Nenner ist das Gemessene, nicht das Jahr.** Bei einem angebrochenen Jahr
  wären „50 % des Jahres" eine Aussage über einen Zeitraum, den die Zahlen nicht
  abdecken. Dann heißt es „vom bisher Gemessenen". Unter vier Monaten fällt der
  Satz ganz weg — „Januar trägt 100 %" ist keine Auskunft über eine Verteilung.
- **`shortSlotName` fragte die Ansicht nach dem Maßstab, nicht den Abschnitt.**
  Solange alle gezeigten Abschnitte aus dem eingestellten Maßstab stammen, ist
  das dasselbe. Diese Karte bricht es: Die Ansicht steht auf „Jahr", die
  Abschnitte sind Monate — alle zwölf Balken hätten dieselbe Jahreszahl
  getragen.
- **Die Prüfung im Entwurf hat den eigenen Vergleich erwischt.** Sie meldete
  „86 gegen ≈ 86,0 m³": Beim Wegwerfen der Nicht-Ziffern wird aus „86,0" die
  860. Die Zahlen stimmten, der Vergleich nicht. Verglichen wird jetzt als Zahl.

**Der Entwurf bekommt die Karte mit** — und damit schließt sich die Lücke, durch
die 0.80.0 gefallen ist: Bis hierher blendete er den Block im Jahresmaßstab aus,
es gab dort nichts zu prüfen, und deshalb konnte in der App fünf Versionen lang
„Jahresvergleich" über einem halben Jahr stehen. Sechs neue Prüfungen halten die
Karte fest, darunter die wichtigste: Die zwölf Monate müssen sich auf die Zahl
über dem Diagramm summieren. Tun sie es nicht, beschreibt eine von beiden etwas
anderes.

Ein Unterschied zur App bleibt und ist im Entwurf benannt: Sein Jahresdiagramm
kennt keine Auswahl — zwei feste Balken —, deshalb zeigt die Karte dort immer
das laufende Jahr.

---

## 0.80.1 — 2026-08-26

**Bau 19 steht in TestFlight, und die Häkchen sind bestätigt.**

Der Lauf für 0.80.0 ist durch: „Bau 19: VALID", mit Testhinweisen. Die Zeile
steht in `docs/12-auslieferung.md`.

Derselbe Lauf hat die offene Frage aus 0.79.1 beantwortet, und zwar zweimal
unabhängig — einmal im Bau, einmal im eigenen Ablauf auf Linux:

```
· de.karjoth.pulsemeter: APP_GROUPS stand schon
· de.karjoth.pulsemeter: ICLOUD stand schon
· de.karjoth.pulsemeter: PUSH_NOTIFICATIONS stand schon
· de.karjoth.pulsemeter.widget: APP_GROUPS stand schon
· de.karjoth.pulsemeter: nachgelesen, alles steht
· de.karjoth.pulsemeter.widget: nachgelesen, alles steht
```

Die drei Berechtigungen sitzen also wirklich an der App-ID. Das „fehlt
weiterhin" aus Bau 18 war ausschließlich die blinde Stelle im Nachlesen, die
0.79.1 behoben hat — nichts an Apples Seite hatte sich geändert.

Offen bleiben genau die zwei Stellen, für die es keine Schnittstelle gibt
(beide 404): die App-Gruppe `group.de.karjoth.pulsemeter` und der Behälter
`iCloud.de.karjoth.pulsemeter`. Sind sie im Portal angelegt und zugeordnet,
meldet der nächste Lauf `bereit=ja` und nimmt die Berechtigungsdateien von
selbst mit — Widget und iCloud-Abgleich kommen dann ohne weiteres Zutun.

---

## 0.80.0 — 2026-08-26

**„Jahresvergleich" stand über einem halben Jahr.**

Vom Gerät gemeldet: „beim Jahresvergleich passt doch etwas nicht? der ungefähr
unten kann doch nicht weniger sein wie oben ist und Prognose."

Auf seinem Schirm stand oben „2026 · aus 237 von 365 Tagen · ≈ 1.652 kWh" und
darunter in der Karte „2026 · ≈ 1.032 kWh". Er hat recht, dass das nicht
zusammengeht — und beide Zahlen sind richtig.

Verglichen wird der Ausschnitt, den **alle** gezeigten Jahre abdecken. Sein
Vorjahr reicht nicht bis in den August, also ist der gemeinsame Ausschnitt
kürzer als die 237 Tage oben, und 1.032 kWh sind der Verbrauch in genau diesem
kürzeren Stück. Das ist die Regel aus 0.72.0, und sie bleibt: Acht Monate gegen
zwei Tage sind kein Vergleich.

Falsch war die Beschriftung. „Jahresvergleich" verspricht ein Jahr, „2026"
daneben auch — und dieselbe Jahreszahl stand oben über einer größeren Zahl.

Die Karte heißt jetzt nach dem Ausschnitt, den sie vergleicht: **„1. Januar bis
24. August"**. Die Jahreszahlen bleiben in den Zeilen, wo sie hingehören.

**Und das ist keine neue Regel, sondern eine übersehene Stelle.** Genau dafür
gibt es diese Funktion seit 0.71.0, als „August" über einer Zahl stand, die drei
Tage meinte. Monat und Quartal bekamen damals ihren Ausschnitt in die
Überschrift. Die Jahresansicht kehrte eine Zeile vorher zurück — `case .year:
return "Jahresvergleich"` — und behielt ihre falsche. Der Kommentar unter dem
Diagramm behauptet seither, der Ausschnitt stehe in der Überschrift; für zwei
von drei Maßstäben stimmte das.

- Eine Oberflächenprüfung hält jetzt alle drei fest: Über einem angebrochenen
  Ausschnitt darf kein ganzes Jahr stehen. Sie liest die Überschrift über eine
  Kennung statt über den Wortlaut, damit sie eine Umformulierung überlebt.
- **Warum der Entwurf das nicht gefunden hat:** Er blendet die Vergleichskarte
  im Jahresmaßstab aus — „der Monatsvergleich hat im Jahresmaßstab keine
  Entsprechung". Damit gibt es dort nichts, was hätte falsch beschriftet sein
  können. Das ist ein Auseinanderlaufen nach Regel 2 und die Erklärung dafür,
  dass diese eine Zeile fünf Versionen überlebt hat.

---

## 0.79.1 — 2026-08-26

**„Konnte ich nicht lesen" sah aus wie „ist nicht da".**

Bau 18 hat die Frage aus 0.79.0 beantwortet, und die Antwort ist zweigeteilt.

Apple hat alle vier Häkchen angenommen — `APP_GROUPS`, `ICLOUD` und
`PUSH_NOTIFICATIONS` an der App, `APP_GROUPS` am Widget, jedes mit 200. Für
**App-Gruppen und iCloud-Behälter** gibt es keine Schnittstelle: beide
Abfragen kamen mit 404 zurück. Das ist jetzt gemessen und nicht mehr geraten,
und es bleibt genau bei den zwei Klicks im Portal, die 0.79.0 vorhergesagt hat.

Danach meldete das Skript trotzdem „fehlt weiterhin APP_GROUPS, ICLOUD,
PUSH_NOTIFICATIONS". Das war ein Fehler in ihm selbst: Beim Nachlesen gab es
bei einer Fehlantwort eine **leere Menge** zurück, und leer heißt für den
Aufrufer „nichts eingeschaltet". Ob Apple nichts hatte oder ob die Frage nicht
beantwortet wurde — beides sah gleich aus.

Das ist die wiederkehrende Fehlerklasse dieses Projekts, diesmal ohne
Zeiträume: zwei verschiedene Sachverhalte unter einem Wert.

- Das Nachlesen sagt jetzt beides — ob gelesen werden konnte und was dastand.
  Ging es nicht, steht das als fehlende **Auskunft** da, nicht als fehlende
  Berechtigung, mit beiden Statuscodes daneben.
- Zwei Wege werden versucht, weil nicht feststeht, welchen Apple für diese
  Beziehung anbietet: die Beziehung selbst und die eingebettete Fassung. Der
  erste, der antwortet, gilt.
- **Eigener Ablauf `berechtigungen.yml`.** Das Skript spricht nur HTTP — kein
  Xcode, kein Simulator, kein Mac. Bisher lief es nur im TestFlight-Lauf mit,
  und damit kostete jeder Versuch daran einen gemieteten Mac und eine
  Buildnummer. Jetzt läuft es auf Linux, in Sekunden, so oft man will. Im
  TestFlight-Lauf bleibt derselbe Schritt als Selbstheilung stehen — zwei Orte,
  dasselbe Skript.

Bau 18 steht in TestFlight, mit Testhinweisen.

---

## 0.79.0 — 2026-08-25

**Die Häkchen an der App-ID setzt der Lauf jetzt selbst.**

Auf die Frage „kannst du mir das nicht irgendwie automatisch setzen?": ja, den
Teil, den Apple über seine Schnittstelle anbietet — und der Rest wird benannt
statt vermutet.

App-Gruppe, iCloud und Push müssen an der App-ID freigeschaltet sein, sonst
lehnt Apple das Verteilprofil ab, und die Meldung sagt nicht, welche der drei
fehlt. Bisher stand im Plan, das sei Handarbeit im Portal.

`scripts/asc-berechtigungen.py` steht nun vor dem Anlegen der Profile und
schaltet `APP_GROUPS`, `ICLOUD` (mit CloudKit) und `PUSH_NOTIFICATIONS` über
dieselbe Schnittstelle frei, über die schon Zertifikat und Profile kommen.

Zwei Stellen sind ungewiss, und sie stehen als ungewiss da: Ob Apples
öffentliche Schnittstelle **App-Gruppen und iCloud-Behälter** anlegen und einer
App-ID zuordnen lässt, ist nicht dokumentiert. Das Skript versucht es, kostet
dafür zwei Anfragen, und schreibt hin, was Apple geantwortet hat. Das ist mehr
wert als ein Absatz, der behauptet, es ginge nicht.

- **Der Lauf kann daran nicht scheitern.** Was sich nicht setzen lässt, landet
  in einer Liste zum Anklicken samt Link, und der Bau fährt wie zuvor mit
  leeren Berechtigungen. Die App läuft dann vollständig; nur Widget und
  iCloud-Abgleich bleiben aus, und für beides gibt es im Code einen Rückfall.
- **Nachgelesen, nicht geglaubt.** Eine 201 sagt, dass Apple die Anfrage
  angenommen hat — nicht, dass die App-ID danach kann, was die
  Berechtigungsdatei verlangt. Am Ende wird die App-ID noch einmal abgefragt.
  Nur wenn dort wirklich alles steht, meldet das Skript `bereit=ja`.
- **Erst dann ziehen die Berechtigungsdateien mit.** `xcodebuild` bekommt sie
  aus dem Ergebnis des Schritts davor statt aus einer Annahme. Ein Bau, der auf
  einer Vermutung signiert, scheitert zwanzig Minuten später an einer Meldung,
  die den Grund nicht nennt — genau so gingen die Läufe 1 bis 4 verloren.
- Damit hängt der Bau nicht mehr an fünf Klicks im Portal, sondern höchstens an
  zweien: der Gruppe und dem Behälter, falls Apple sie nicht über die
  Schnittstelle anlegt.

---

## 0.78.1 — 2026-08-24

**Der Test hielt zwei Zählwerke gegeneinander.**

Lauf 232 meldete: „Stand 47.481,68 kWh, 23. August 2026" ist gleich „Stand
47.481,68 kWh, 23. August 2026" — die Übersicht zeige weiter den gelöschten
Stand.

Beide Zahlen waren richtig. Die neue Oberflächenprüfung löschte beim
Stromzähler, und der hat **zwei** Zählwerke: Bezug und Einspeisung. Die
Ablesungsliste zeigt beide, die oberste Zeile war die der Einspeisung, und die
Karte nennt den Stand des ersten Zählwerks. Der war zu Recht unverändert.

Das ist die wiederkehrende Fehlerklasse dieses Projekts in neuer Verkleidung:
Bisher standen zwei verschiedene **Zeiträume** gegeneinander, hier zwei
verschiedene **Zählwerke**. Beide Seiten müssen dasselbe beschreiben.

Geprüft wird jetzt am Gaszähler — ein Zählwerk, damit gibt es die Verwechslung
nicht. Und vor der eigentlichen Frage steht eine neue Zusicherung: dass
überhaupt gelöscht wurde. Ohne sie spräche ein Fehlschlag von einer Ansicht,
die nicht nachzieht, während in Wahrheit nichts passiert ist — und dann sucht
man an der falschen Stelle.

Zum dritten Mal in Folge lag eine neu geschriebene Oberflächenprüfung falsch
und nicht die App. Das ist keine Entschuldigung, sondern der Grund, warum sie
auf einem Gerät laufen muss: Was sie über den Schirm annimmt, stimmt erst, wenn
ein Simulator es bestätigt hat.

---

## 0.78.0 — 2026-08-24

**Jede Änderung erreicht jeden Schirm.**

Vom Gerät verlangt: „stelle sicher dass die Zahlen und Grafiken sich auch immer
aktualisieren wenn neue Zähler eingaben kamen. egal ob einer aus der historie
gelöscht oder geändert wurde oder ein ganz neuer zählerstand hinzu kommt."

Er beschreibt keinen Einzelfall, sondern die Bauweise. Jeder der drei Schirme
lud in seinem eigenen `onAppear` und danach nur noch dann, wenn ein Blatt, das
**er** aufgemacht hatte, sich wieder schloss. Das genügt, solange eine Änderung
nur den Schirm angeht, auf dem sie passiert — und das trifft auf keine einzige
zu. Wer im Verlauf eine Ablesung löscht, ändert damit den Stand auf der
Übersichtskarte und die Zeile in der Zählerliste mit. Die beiden erfuhren davon
erst, wenn iOS sie aus eigenem Antrieb neu baute.

Neu ist ein gemeinsames Signal: `Datenstand`, ein Zähler, der hochgeht und
sonst nichts bedeutet. Die Blätter melden sich darüber statt beim Aufrufer, und
alle drei Schirme laden darauf hin neu. Ein Weg statt drei — zwei Wege wären
zwei Gelegenheiten, dass einer etwas ausrechnet, was der andere nicht kennt.

Der Entwurf hat das von jeher richtig gemacht: Er zeichnet nach jeder Änderung
alles neu. Genau deshalb ist der Fehler nur in der App entstanden, und genau
deshalb steht die Prüfung dafür jetzt an beiden Orten.

- `scripts/check-aktualisierung.py` liest die iOS-Quellen und besteht auf drei
  Regeln: Jeder Schirm mit Zahlen lädt auf das Signal hin neu, jedes ändernde
  Blatt meldet sich darüber, und niemand lädt daran vorbei. Gegen den Stand von
  Bau 17 gehalten meldet sie genau die sieben Lücken, die es dort gab — und
  keine falsche.
- Ihr erster Lauf schlug auf einen Kommentar an, in dem `load()` als Erklärung
  stand, warum dort gerade **nicht** geladen wird. Kommentare werden jetzt
  ausgeblendet, Zeilennummern bleiben. Eine Prüfung, die auf Fließtext anspringt,
  ist binnen Tagen weggeklickt; dieselbe Erfahrung steht schon in 0.60.2.
- Zwei Oberflächenprüfungen für die Kreuzwege: eine gelöschte Ablesung erreicht
  Übersicht und Zählerliste, ein neu eingetragener Stand erreicht den Verlauf.
  Verglichen wird am **Stand**, nicht am Jahresverbrauch — ein Zählwerk läuft
  vorwärts, also ist der vorletzte Wert zwangsläufig ein anderer als der letzte.
  Beim Jahresverbrauch wäre dasselbe nur wahrscheinlich, und eine Prüfung, die
  meistens stimmt, ist keine.
- Fünf Prüfungen im Entwurf für denselben Weg, in Hell und Dunkel: Ein auf der
  Übersicht eingetragener Stand bewegt Karte und Verlaufskopf (≈86,0 → 336,0 m³),
  und nach dem Löschen steht die Karte wieder auf ≈86,0.
- `Trefferflächen` und `Aktualisierung` laufen jetzt auch in der CI. Sie standen
  bisher nur in `pruefen.sh` — genau das Auseinanderlaufen, vor dem CLAUDE.md
  warnt. Sie hängen am Linux-Auftrag, der sofort einen Läufer bekommt, statt am
  Mac in der Warteschlange.

---

## 0.77.0 — 2026-08-24

**Ist und Erwartung, jetzt auch beim Jahr.**

Vom Gerät gemeldet: „ich möchte aber auch den Forecast haben wie viel Verbrauch
aufs Jahr ist mit der aktuellen Prognose und Verbrauch bisher im Jahr. so wie
bei Quartal und Monat. immer den Ist darstellen und den Forecast."

### Hinzugefügt
- **Die Leiste unter dem Diagramm steht auch in der Jahresansicht.** Links, was
  feststeht, rechts, was bis Silvester erwartet wird, dazwischen der Balken, wie
  weit das Jahr ist — dieselbe Leiste wie bei Monat und Quartal, nur über
  365 Tage. Darunter, worauf die Erwartung beruht.
- Der Balken des laufenden Jahres bekommt seine schraffierte Verlängerung, und
  die Legende nennt sie „erwartet" — genau wie im Monatsbild.

### Behoben
- **Die Hochrechnung war beim Jahr ausdrücklich abgeschaltet.** Im Code stand
  `granularity != .year` mit der Begründung, eine Verlängerung am letzten Balken
  wäre „ein vierter Balken, den es nicht gibt". Das war schon beim Schreiben die
  falsche Frage: Die Erwartung steht nicht im Balken, sondern in der Leiste
  darunter — die es genau deshalb gibt, weil eine Zahl in einen elf Punkte
  breiten Balken nicht passt.
- Eine Prüfung im Klick-Dummy verlangte dieses Verhalten sogar ausdrücklich
  („In der Jahresansicht steht die Monatszeile nicht"). Sie ist umgedreht und
  prüft jetzt das Gegenteil, samt der Bedingung, dass die Leiste dort vom
  **Jahr** spricht und nicht von einem Monat — ein Monatsname über einer
  Jahreszahl wäre die falsche Beschriftung, und die ist in diesem Projekt schon
  dreimal aufgefallen.

_182 Prüfungen im Klick-Dummy, hell und dunkel. Nachgerechnet: 1.607 kWh
gemessen aus 214 von 365 Tagen, ≈ 2.787 kWh erwartet. PulseCore vollständig
grün._

---

## 0.76.2 — 2026-08-24

### Geändert
- **Fertig heißt ab jetzt: in TestFlight.** Als Dauerauftrag erteilt — „mach es
  dass du immer alles ohne meine weiteren Anweisungen alles grün und dann auf
  main so dass es in TestFlight ist." Regel 4 in `CLAUDE.md` endete bisher bei
  `main`; sie geht jetzt bis auf das Telefon und verlangt den Beleg „Bau N:
  VALID" aus dem Protokoll statt einer Vermutung.
- Dazu geschrieben, was **nicht** gebaut wird: Eine Version, die nur Dokumente,
  Prüfskripte oder den Klick-Dummy anfasst, endet in `main`. Jeder Bau kostet
  einen gemieteten Mac und verbraucht eine Nummer — mehrere Versionen dürfen in
  einem Bau zusammenkommen.
- Bei einem roten Lauf wird behoben und von vorn begonnen, statt auf eine
  Freigabe zu warten. Die ist erteilt.
- `CronCreate` steht als Ausweichweg für die Nachschau daneben: `send_later`
  hat gestern zweimal eine Genehmigung verlangt, und eine Kette, die daran
  hängen bleibt, ist genau das, was dieser Auftrag abstellen soll.

_Nur Arbeitsregeln. Kein neuer Bau: Build 16 ist der aktuelle._

---

## 0.76.1 — 2026-08-24

### Geändert
- Build 16 liegt seit 10:36 UTC in TestFlight, verarbeitet und mit
  Testhinweisen. Die Zeile dazu steht in `docs/12-auslieferung.md`.

_Nur Dokumente. Kein neuer Bau: Build 16 ist der aktuelle._

---

## 0.76.0 — 2026-08-23

**Über alle Jahre summiert niemand.**

Vom Gerät gemeldet, Jahresansicht: „auf Jahresbasis macht es keinen Sinn über
alle Jahre die Summe. damit fängt ja keiner was an und daran werden ja keine
Analysen gemacht. das kann weg und auf Jahresbasis einfachsten bleiben."

Dort stand „2024 bis 2026, zusammen · unvollständig" über ≈ 1.880 kWh — eine
Zahl, die keine Frage beantwortet. Verbrauch vergleicht man Jahr gegen Jahr,
und dafür stehen die Balken schon nebeneinander.

### Geändert
- **In der Jahresansicht steht jetzt das laufende Jahr**, mit seiner eigenen
  Zahl und der Angabe, aus wie vielen Tagen sie stammt: „2026 · aus 214 von 365
  Tagen". Ein angetippter Balken ersetzt sie durch dieses Jahr — wie in 0.74.0
  für Monat und Quartal.
- Bei **Monat und Quartal bleibt die Summe des laufenden Jahres.** Dort ist sie
  die Klammer um die zwölf beziehungsweise vier Balken darunter und beantwortet
  die Frage „wie viel bisher dieses Jahr".
- **Im Klick-Dummy stand an derselben Stelle die Hochrechnung fürs Jahresende.**
  Auch das ist weg: Die große Zahl ist jetzt das Gemessene, in App und Entwurf
  dieselbe. Die Erwartung bleibt sichtbar — als schraffierter Teil des Balkens,
  wo sie sich nicht mit einer Messung verwechseln lässt (Produktprinzip 7).

### Hinzugefügt
- Drei Prüfungen im Klick-Dummy und eine Oberflächenprüfung in der App, die
  ausdrücklich verlangen, dass dort **kein** „zusammen" und **kein** „bis"
  mehr steht.

_178 Prüfungen im Klick-Dummy, hell und dunkel. Nachgerechnet: 2026 steht bei
1.607 kWh aus 214 von 365 Tagen — dieselbe Zahl, die die Übersichtskarte für
das Jahr zeigt. PulseCore vollständig grün._

---

## 0.75.3 — 2026-08-23

### Geändert
- Build 15 liegt seit 16:58 UTC in TestFlight, verarbeitet und mit
  Testhinweisen — er trägt 0.74.0 und 0.75.0 zusammen. Die Zeile dazu steht in
  `docs/12-auslieferung.md`, deren Kopf jetzt wieder den aktuellen Stand nennt.

_Nur Dokumente. Kein neuer Bau: Build 15 ist der aktuelle._

---

## 0.75.2 — 2026-08-23

### Behoben
- **Die Prüfung zählte die sichtbaren Zeilen, nicht die Ablesungen.** Lauf 222
  meldete „sollten es 18 sein, die Zeile sagt 22". Beide Zahlen stimmten:
  `app.cells.count` gab 19, weil eine Liste nur zeichnet, was auf den Schirm
  passt — vorhanden waren 23. **Das Löschen selbst hat gestimmt**, 23 wurden 22.
  Gezählt wird jetzt an der Zeile „Alle Ablesungen, N Einträge", und die stimmt
  unabhängig davon, wie weit jemand gescrollt hat.

Zweimal hintereinander ist dieselbe neue Prüfung gefallen, und beide Male lag es
an ihr und nicht am Produkt. Das ist keine Entschuldigung, sondern der Grund,
warum eine Oberflächenprüfung dazugehört: Was sie über den Bildschirm annimmt,
stimmt erst, wenn ein Gerät es bestätigt hat.

---

## 0.75.1 — 2026-08-23

### Behoben
- **Die neue Oberflächenprüfung griff zu weit.** Lauf 221 fiel an einer Zeile
  meiner eigenen Prüfung: `app.buttons["Löschen"]` fand mehrere Treffer, weil
  „Löschen" auch die Wischgeste an jeder Zeile der Liste dahinter heißt. Gesucht
  wird jetzt **innerhalb** der Rückfrage. Am Produkt lag es nicht — alles davor
  war grün: Die Zeile öffnete die Ablesung, der Ändern-Schirm stand, der Weg
  zum Löschen war da.

_Nebenbei belegt: Die beiden Messzeiten aus 0.73.1 stehen jetzt im Protokoll,
wo sie hingehören — „MESSUNG Öffnen eines Zählers: 2,08 s" und „MESSUNG
Startzeit bis zur ersten Zahl: 6,58 s"._

---

## 0.75.0 — 2026-08-23

**Eine Ablesung lässt sich berichtigen.**

Vom Nutzer verlangt: „ich benötige noch eine Option dass man historische
Zählerstände ändern und löschen kann. dies soll in der Liste alle Ablesungen
möglich sein."

Bis hierher war die Liste eine Anzeige. Wer sich vertippte, sah den falschen
Wert für immer — und es bleibt nicht bei einer Zeile: Eine falsche Ziffer
verschiebt **beide** angrenzenden Zeiträume, den davor und den danach.

### Hinzugefügt
- **Jede Zeile in „Alle Ablesungen" führt zum Ändern.** Wert, Tag und Uhrzeit
  lassen sich berichtigen; danach rechnet der Verlauf sofort neu.
- **Löschen**, mit Rückfrage. Die Rückfrage nennt nicht das Wort
  „unwiderruflich", sondern die Folge: Der Verbrauch davor und danach wird neu
  gerechnet. Zusätzlich über das Wischen nach links — der schnelle Weg für den,
  der ihn kennt, mit derselben Rückfrage.
- Sechs Prüfungen im Klick-Dummy und eine Oberflächenprüfung in der App: Zeile
  öffnen, Ziffer ändern, sichern, löschen — und danach nachzählen.

### Geändert
- **Geändert wird auf demselben Schirm, auf dem erfasst wird**: dieselbe
  Zählwerk-Optik, derselbe Ziffernblock, dieselbe Plausibilitätsprüfung. Ein
  Textfeld daneben wäre ein zweiter Weg für dieselbe Sache — und der einzige
  Ort in der App, an dem ein Zählerstand nicht wie ein Zählwerk aussieht.
- „Sichern" bleibt gesperrt, solange nichts anders ist als vorher. Ein Knopf,
  der nichts ändert, ist eine Zusage, die er nicht einlöst.

### Behoben
- **Die Plausibilitätsprüfung vergleicht mit dem Vorgänger des gewählten Tages,
  nicht mit der zuletzt erfassten Ablesung.** Beim Eintragen ist das dasselbe —
  ein neuer Stand liegt hinter allem. Beim Ändern eines alten Standes ist es
  das nicht: Der Satz „liegt unter dem letzten Wert" spräche sonst über eine
  Ablesung, die Monate später kommt. `ConsumptionEngine` hielt es im Rechenkern
  immer schon richtig; der Klick-Dummy zog nach.
- Die Gerätekennung wandert mit dem Tag. Wer eine Ablesung über einen
  Zählerwechsel hinweg verschiebt, hängt sie sonst an das falsche Gerät — und
  der erklärte Rücksprung gälte wieder als Fehler.

_172 Prüfungen im Klick-Dummy, hell und dunkel. PulseCore vollständig grün.
`PulseData` ist unter Linux nicht baubar; geändert wurde dort nichts — Ändern
und Löschen gehen über `save(_:fractionDigits:)` und `delete(readingID:)`, die
es beide schon gab._

---

## 0.74.0 — 2026-08-23

**Die große Zahl folgt dem Finger.**

Vom Gerät gemeldet: „wenn ich hier oben im Monat die Balken anklicke will ich
direkt oben sehen wie viel ich verbraucht habe. gerade wird das ganze Jahr
angezeigt. das will ich aber auf Monatsebene gar nicht sehen."

Er hat recht. Wer einen Balken antippt, sieht die Auswahl im Balken und die
Vergleichszahlen — unterhalb des Bildschirmrands. Die große Zahl darüber blieb
die Jahressumme.

### Geändert
- **Ein angetippter Abschnitt steht über dem Diagramm**, mit Namen und Zahl:
  „Juli 2026 · 173 kWh". Gilt für Monat, Quartal und Jahr. Noch einmal
  antippen hebt die Auswahl auf, dann steht wieder die Summe da.
- Ist der Abschnitt angebrochen, sagt die Beschriftung, aus wie vielen Tagen
  die Zahl stammt: „August 2026 · aus 22 von 31 Tagen". Dieselbe Wendung wie in
  den Vergleichszeilen — „August" allein verspricht einen ganzen Monat.
- Ein Abschnitt ohne Ablesung zeigt „—" und „keine Ablesung" statt einer Null.
  Eine Null wäre die Aussage „nichts verbraucht", und die hat niemand gemacht.
- **Die Summe bekommt ihr ≈, wenn eine Interpolation darin steckt.** Sie stand
  bis hierher ohne Zeichen da. Nach dieser Änderung hätte ausgerechnet ein
  angetippter Monat mit „≈" neben einer Summe ohne gestanden, in der er
  enthalten ist (Produktprinzip 7).

### Hinzugefügt
- Jeder Balken trägt eine Kennung (`periodbar-7`). Über die Beschriftung war er
  nicht anzusprechen: „J" tragen Januar, Juni und Juli gemeinsam.
- Eine Oberflächenprüfung, die Juli antippt, den Monat oben erwartet und die
  Auswahl wieder aufhebt — nur beides zusammen belegt, dass die Zahl der
  Auswahl folgt und nicht bloß einmal umspringt. Dazu fünf Prüfungen im
  Klick-Dummy: Summe ohne Auswahl, Monat mit Auswahl, Tagesangabe am laufenden
  Monat, „—" ohne Ablesung.

_162 Prüfungen im Klick-Dummy, hell und dunkel. PulseCore vollständig grün.
Die Oberflächenprüfung läuft erst auf dem macOS-Läufer._

---

## 0.73.2 — 2026-08-22

### Behoben
- Build 14 steht in der Auslieferungstabelle mit 20:01 statt 20:03. Zwei
  Minuten ändern an nichts, was jemand daraus abliest — aber die Tabelle ist
  das einzige, woran sich eine Rückmeldung vom Gerät später festmachen lässt,
  und eine Zahl darin, von der ich weiß, dass sie nicht stimmt, macht die
  daneben unglaubwürdig.

_Nur ein Dokument. Prüflauf wie gehabt, kein neuer Bau: Build 14 bleibt der
aktuelle und liegt verarbeitet in TestFlight._

---

## 0.73.1 — 2026-08-22

### Geändert
- Build 14 trägt 0.72.2 und 0.73.0 zusammen nach TestFlight; die Zeile dazu
  steht in `docs/12-auslieferung.md`.
- **Die beiden gemessenen Zeiten stehen jetzt im sichtbaren Protokoll.**
  `scripts/test.sh` filtert die Konsole auf Testzeilen, und beide Messungen
  fielen durch das Sieb — Startzeit seit 0.66.0, Öffnungsdauer seit 0.72.2.
  Sie standen nur in `build/xcodebuild-test.log` im Artefakt, also dort, wo sie
  niemand ansieht. Beide heißen jetzt `MESSUNG …`, und der Filter lässt dieses
  Wort durch. Aufgefallen beim Nachsehen: Im Protokoll von Lauf 213 stand keine
  der beiden Zahlen.

_Belegt aus Lauf 213 und 214: `testAMeterRowOpensWhereverItIsTapped` und
`testTappingAMeterCardOpensItsHistory` auf dem macOS-Läufer grün, 14,4 Sekunden
die erste. 152 Prüfungen im Klick-Dummy, PulseCore vollständig grün._

---

## 0.73.0 — 2026-08-22

**Die Karte führt in den Verlauf.**

Vom Gerät gemeldet: „wenn man beim zähler irgendwo hinklickt passiert aktuell
nichts. nur wenn man auf zähler eintragen geht." Stimmt — und die Sparkline
trug seit ihrem ersten Tag den Kommentar „Wer den Wert braucht, tippt die Karte
an". Antippen ließ sie sich nie.

### Hinzugefügt
- **Ein Tipp auf die Karte auf der Übersicht öffnet den Verlauf dieses
  Zählers.** Die ganze Fläche über der Fußzeile gilt: Name, Zeitraum, Zahl,
  Einheit, Erläuterung, Linie. Ein Winkel oben rechts sagt vorher, dass es
  weitergeht — er ist zugleich der Knopf, über den VoiceOver dorthin kommt.
- Der Verlauf übernimmt den angetippten Zähler und wirft den ausgewählten
  Abschnitt weg. Ein Balken, der beim Wechsel stehen bleibt, zeigte sonst den
  Ausschnitt eines anderen Zählers — die wiederkehrende Fehlerklasse dieses
  Projekts, diesmal in der Navigation.
- Drei Prüfungen im Klick-Dummy und eine Oberflächenprüfung in der App, beide
  auf die **Zahl** gerichtet und nicht auf den Winkel: Wer nur die eigens
  gebaute Schaltfläche trifft, beweist nichts über die Fläche darum herum.

### Geändert
- Die Fußzeile der Karte bleibt außen vor. Dort sitzen „Stand eintragen" und
  der Erklärknopf des Abschlags; eine Tippfläche über einem Knopf ist eine
  Falle, und im Klick-Dummy wäre es ein Knopf im Knopf.
- Im Klick-Dummy wirft jetzt auch der Zählerwähler den gewählten Monat weg —
  die App hielt es längst so, der Entwurf nicht. Regel 2 gilt in beide
  Richtungen.

_152 Prüfungen im Klick-Dummy, hell und dunkel. PulseCore vollständig grün.
Die neue Oberflächenprüfung läuft erst auf dem macOS-Läufer — unter Linux gibt
es keinen Simulator._

---

## 0.72.2 — 2026-08-22

**„Geht erst beim 3. Mal tippen."**

Vom Gerät gemeldet, Zähler-Schirm: ein hartes Zögern beim Öffnen eines Zählers,
und die Zeile ging erst nach mehreren Versuchen auf. Zwei Ursachen, beide echt.

### Behoben
- **Eine Zeile war nur dort antippbar, wo sie etwas zeichnete.** Der Knopf
  spannt sich über die ganze Breite, aber `.buttonStyle(.plain)` reicht nur so
  weit wie sein Inhalt — und zwischen „Strom" und dem Pfeil steht nichts.
  Getroffen hat also, wer den Namen traf; wer auf die Mitte der Zeile tippte,
  tippte ins Leere. Sechs Knöpfe hatten das, darunter der meistbenutzte der
  App: **„Stand eintragen"**, wo nur der Schriftzug reagierte, nicht die Zeile,
  und die **Löschtaste** im Ziffernblock, wo nur das Symbol reagierte, nicht
  die Taste. Alle sechs haben jetzt eine Trefferfläche in ihrer vollen Größe.
- **Die Plausibilitätsprüfung holte bei jedem Tastendruck die gesamte
  Ablesehistorie aus dem Speicher.** Bei drei Jahren täglicher Werte sind das
  über tausend Sätze, zwischen dem Druck auf eine Ziffer und ihrem Erscheinen.
  Sie wird jetzt einmal je Zählwerk geholt und behalten — sie ändert sich
  während des Tippens nicht.
- **Der Zähler-Schirm lud jede Ablesung jedes Zählers, um sie zu zählen.**
  Gebraucht werden eine Zahl und ein Datum je Zähler. Neu holt er beides direkt
  (`readingCount`, `lastReading`) und lädt nichts. Dasselbe beim Öffnen eines
  Zählers: Ob für Einspeisung oder Nachtstrom Werte vorliegen, war die Frage —
  geladen wurden sie alle. Der Schirm wurde damit langsamer, je länger jemand
  die App benutzt; genau so hat es sich angefühlt.

### Hinzugefügt
- `scripts/check-trefferflaechen.py`, mitgeprüft von `scripts/pruefen.sh`:
  Findet Knöpfe, die sich über mehr Fläche spannen, als sie zeichnen, und weder
  einen eigenen Hintergrund noch `.contentShape(Rectangle())` haben. Gegen den
  ausgelieferten Stand von Build 13 meldet sie **genau die sechs**, die dieser
  Eintrag behandelt. Sichtbar war der Fehler nicht — der Knopf sieht richtig
  aus, VoiceOver liest ihn richtig vor, die Trefferflächenmessung misst den
  Klick-Dummy. Gefunden hat ihn ein Mensch mit einem Daumen.
- Eine Oberflächenprüfung, die eine Zählerzeile **nicht** in der Mitte antippt,
  sondern kurz vor dem rechten Rand — in der Fläche, die tot war. Ein Test, der
  die Mitte trifft, hätte den gemeldeten Fehler nie gesehen. Sie schreibt die
  Öffnungsdauer ins Protokoll, ohne Schranke: eine Zahl, aus der ein Verlauf
  wird, wie beim Startzeit-Test.
- `PulseData` wird jetzt mitgeparst. Unter Linux ist es nicht baubar — deshalb
  war eine falsche Klammer darin bis hierher erst auf dem gemieteten Mac zu
  sehen.

### Geändert
- Der Kommentar im Klick-Dummy, „Antippbar wie in der App: Jede Zeile führt zum
  Bearbeiten", stimmt wieder. Der Entwurf hatte von Anfang an einen echten
  Knopf über der ganzen Zeile; die App hatte ihn nur zum Schein. Eine Abweichung
  zwischen beiden ist ein Fehler, kein Zustand (Regel 2) — hier war der Entwurf
  im Recht. Zwei Prüfungen halten ihn dabei: Die Zeile muss 44 Punkt hoch sein,
  und ein Klick kurz vor ihrem rechten Rand muss den Zähler öffnen.

_146 Prüfungen im Klick-Dummy, 393 auf der Website, 27 zur Bedienbarkeit,
PulseCore vollständig grün. Die neue Trefferflächenprüfung läuft mit. Was unter
Linux nicht geht: `PulseData` bauen und die App im Simulator — die neue
Oberflächenprüfung läuft erst auf dem macOS-Läufer._

---

## 0.72.1 — 2026-08-22

### Geändert
- Build 13 (0.72.0) steht seit 17:47 UTC in TestFlight, verarbeitet und mit
  Testhinweisen. Die Zeile dazu steht in `docs/12-auslieferung.md` — ohne sie
  ließe sich eine Rückmeldung vom Gerät später keinem Stand mehr zuordnen.
- Im selben Dokument war der Absatz über die Testhinweise mitten im Codeblock
  weitergelaufen; jetzt steht der Text wieder außerhalb.

_Nur Dokumente. 236 Tests in PulseCore und 142 Prototyp-Prüfungen unverändert
grün, Prototyp in Hell und Dunkel geprüft. Kein neuer TestFlight-Lauf: An der
App ändert sich nichts, Build 13 bleibt der aktuelle._

---

## 0.72.0 — 2026-08-22

**Acht Monate gegen zwei Tage sind kein Prozentwert.**

Auf dem Gerät des Gründers, Jahresansicht seines Stromzählers:

```
Jahresvergleich          ≈ +8.657 % gegenüber Vorjahr
2026  ████████████████   1.532 kWh
2025  ▏                  ≈ 18 kWh
2024                     keine Daten
```

Seine Frage: „warum ist da ungefähr 18 bei 2025? das ist nicht verständlich."

Beide Zahlen stimmen. 1.532 kWh sind acht gemessene Monate 2026. Die 18 kWh
stammen aus den wenigen Tagen, die seine allererste Ablesung im Ausschnitt
abdeckt. Der Prozentwert dazwischen ist keine Aussage, sondern die
wiederkehrende Fehlerklasse dieses Projekts in ihrer reinsten Form: ein Zeitraum,
den die Daten abdecken, gegen einen, den sie nicht abdecken.

### Der Prozentwert verschwindet, wenn er nichts bedeutet

`approximateChange` liefert jetzt nur noch etwas, wenn beide Seiten den
Ausschnitt **ähnlich weit** abdecken — die kürzere mindestens halb so weit wie
die längere. Wer im Vorjahr zur Monatsmitte statt zum Ersten abgelesen hat,
behält seinen Vergleich. Wer zwei von zweihundert Tagen abdeckt, hat keinen.

Ein ≈ hätte hier nicht geholfen. Es kennzeichnet eine **Schätzung**; hier stand
aber keine Schätzung, sondern ein Vergleich zweier Dinge, die sich nicht
vergleichen lassen. So etwas wird nicht gekennzeichnet, sondern weggelassen.

Statt der Zahl steht jetzt **„Zu wenig Vorjahr zum Vergleichen"** — und nicht
das bisherige „Kein Vergleich möglich". Die beiden Fälle sind verschieden: Mal
fehlt das Vorjahr ganz, mal deckt es nur ein paar Tage ab. Wer das falsche Wort
liest, sucht einen Fehler, wo eine Ablesung fehlt.

### Und die Zeile sagt, wie viele Tage sie meint

`2025 · ≈ 18 kWh` verspricht ein Jahr und liefert zwei Tage — derselbe Fehler
wie „August" über einer Dreitageszahl, zwei Versionen vorher. Deckt eine Zeile
weniger als die Hälfte des Ausschnitts ab, steht die Deckung jetzt darunter:
**„aus 12 von 31 Tagen"**. Damit ist die Zahl richtig beschriftet, und der
Erklärsatz, den es nie gab, wird auch nicht gebraucht.

Die Zahl selbst bleibt stehen. Sie zu verschweigen wäre der Rückschritt auf
0.64.1, den der Gründer damals zu Recht gemeldet hat.

### Geprüft

Zwei Tests im Rechenkern, an genau seinem Fall nachgebaut: zwei Ablesungen im
August 2025, ein Jahr Pause, dann laufend 2026 — kein Prozentwert. Und die
Gegenprobe: ein Vorjahr, das zwei Wochen später anfängt, behält seinen. Im
Klick-Dummy drei weitere, die den Fall in der Ansicht erzeugen und wieder
aufräumen: kein Prozentzeichen, der richtige Grund, und die Tagesangabe an der
knappen Zeile. 142 Prüfungen im Entwurf.

## 0.71.2 — 2026-08-22

**Build 12 liegt in TestFlight — und zum ersten Mal steht auch etwas bei den
Testern.**

`scripts/asc-testflight.py` aus 0.70.0 war unter Linux nur syntaktisch geprüft;
gegen Apples Schnittstelle war es nie gelaufen. Beim ersten echten Durchgang hat
es gehalten. Zwei Minuten für Warten und Eintragen, und im Protokoll steht:

```
Bau 12: VALID
Bau 12 steht bereit, die Testhinweise sind eingetragen.
```

Damit ist der Vorsatz eingelöst, den der Ablauf seit dem ersten Tag gegeben und
elf Bauten lang nicht gehalten hat: Wer den Bau in TestFlight öffnet, liest
jetzt, was neu ist.

Build 12 trägt 0.71.0 — die Vergleichskarte nennt ihren Ausschnitt (`1.–3.
August` statt `August`), weniger Text darunter, und die Vorschau für den
laufenden Monat gilt für alle Zähler.

Die Auslieferungstabelle in `docs/12-auslieferung.md` ist auf Stand: zwölf
Bauten, fünf davon gescheitert oder abgebrochen, jeder mit Grund.

## 0.71.1 — 2026-08-22

**Build 10 liegt in TestFlight — und Build 11 ist ein Fehler, der in die Tabelle
gehört.**

Der Eintrag, für den die Tabelle aus 0.69.2 überhaupt gebaut wurde, ist der
zweite:

| Build | Version | Ergebnis | |
|---|---|---|---|
| 10 | 0.69.2 | ✓ | Der laufende Monat als eigene Leiste |
| 11 | 0.69.2 | ✗ | Abgebrochen — derselbe Stand ein zweites Mal geschickt |

Was passiert war: Eine geplante Nachschau hatte Build 10 bereits angestoßen. Ich
habe nicht nachgesehen, ob schon etwas läuft, und denselben Commit ein zweites
Mal in den Ablauf geschickt. Abgebrochen, bevor er hochgeladen hat — zwei
identische Bauten in TestFlight wären Rauschen, und die Nummer wäre für nichts
verbraucht gewesen.

Der Fehler ist genau der Fall, gegen den die Tabelle steht: Hätte ich sie vorher
gelesen, hätte dort gestanden, dass Build 10 aus 0.69.2 schon läuft. Sie ist
deshalb kein Protokoll, sondern eine Vorbedingung — **vor dem Anstoßen
nachsehen, nicht danach eintragen.**

Auch festgehalten: Die Uhr im Prüfcontainer geht gut drei Stunden nach. Für
Zeitangaben zählt, was der Zeitplan sagt, nicht `date -u`.

## 0.71.0 — 2026-08-22

**Die Überschrift sagt, was die Zahl meint. Der Erklärsatz kann weg.**

Vier Rückmeldungen vom Gerät, und die erste ist die wichtigste.

### Die 11 kWh waren richtig, die Überschrift war falsch

Über der Vergleichskarte stand **August**, darunter **≈ 11 kWh** — und der
Gründer hielt die Zahl für einen Fehler. Sie war keiner: Verglichen wurden
1. bis 3. August, in jedem Jahr derselbe Ausschnitt, weil der August 2026 erst
so weit reicht. Erklärt hat das ein Satz weiter unten.

Genau das ist der Fehler. **Eine Zahl, die eine Erklärung braucht, ist falsch
beschriftet.** Die Karte heißt jetzt **1.–3. August**, und damit stimmt alles,
was daneben steht, ohne einen einzigen erklärenden Satz.

Was sich dabei ausdrücklich **nicht** ändert: Verglichen werden weiter gleich
lange Ausschnitte. Eine Hochrechnung neben gemessene Vorjahre zu stellen wäre
die wiederkehrende Fehlerklasse dieses Projekts — zwei Seiten, die verschiedene
Sachverhalte beschreiben. Was der Monat wird, steht in der Leiste darüber
(≈ 115 kWh erwartet); wie er sich gegen frühere Jahre schlägt, steht hier, Tag
für Tag vergleichbar.

### Weniger Text

Unter der Vergleichskarte standen vier Sätze. Jetzt zwei kurze: „5,58 kWh pro
Tag, im Vorjahr 6,58. 3,79 € statt 4,47 €." Der Ausschnitt steht in der
Überschrift, das ≈ erklärt sich in drei Wörtern.

Die Abschnittsüberschrift „Gleicher Monat, andere Jahre" beschrieb korrekt, was
passiert, und klang wie ein Datenbankfeld. Sie heißt jetzt **„Damals im August"**
— mitwandernd mit dem gewählten Abschnitt, „Die Jahre davor" in der
Jahresansicht.

### Die Vorschau gilt für alle Zähler

Im Klick-Dummy war sie nur beim Strom zu sehen. Nicht, weil die Rechnung am
Zähler hing — sie war schon immer je Zähler —, sondern weil nur der Stromzähler
in den Beispieldaten bis in den laufenden Monat abgelesen war. Wasser,
Wärmepumpe und Wallbox werden jetzt ebenfalls am 3. August abgelesen; Gas bleibt
absichtlich überfällig, es ist der Fall, an dem der Fällig-Zustand sichtbar wird.

Gegengeprüft, Zähler für Zähler: Strom ≈ 115 kWh, Wasser ≈ 9 m³, Wärmepumpe
≈ 135 kWh, Wallbox ≈ 124 kWh, Gas keine — richtig, denn dort fehlt seit Mai eine
Ablesung.

### Verankert statt einmalig behoben

Auf ausdrücklichen Wunsch: `.claude/skills/selbstsprechend/SKILL.md`. Die Regel
darin ist eine einzige — *wenn ein Text erklären muss, was daneben steht, stimmt
die Beschriftung nicht* — mit dem Fall dieser Version als Beleg, Regeln für
Überschriften, einer Reihenfolge zum Kürzen und drei Fragen vor dem
Veröffentlichen. In `CLAUDE.md` steht der Kern samt Verweis.

## 0.70.0 — 2026-08-22

**Was bei den Testern steht, steht jetzt auch wirklich dort.**

Der Gründer: „mache alles ready dass es in testflight auch live geht." Also
nachgesehen, was einen Bau tatsächlich aufhalten kann — und einen gebrochenen
Vorsatz gefunden.

Der TestFlight-Ablauf fragt seit dem ersten Tag nach einem Hinweis, wörtlich:
„Was ist neu? Steht später bei den Testern." Der Text wurde entgegengenommen und
**nirgends verwendet**. Zehn Bauten lang stand bei den Testern nichts. Das ist
genau die Sorte Versprechen, die dieses Projekt sich selbst verbietet — nur
stand es diesmal im eigenen Werkzeug statt in einem App-Store-Text.

`altool --upload-app` lädt nur hoch. Die Testhinweise hängen nicht am Paket,
sondern am Bau in App Store Connect, und dorthin führt nur die Schnittstelle.
`scripts/asc-testflight.py` geht diesen Weg: warten, bis Apple den Bau
verarbeitet hat, dann die Lokalisierung `de-DE` anlegen oder ändern, dann melden,
dass der Bau bereitsteht.

Dauert die Verarbeitung länger als zwanzig Minuten, endet das Skript **grün**
mit einem Hinweis. Der Bau kommt trotzdem an; ein roter Lauf für etwas, das
niemand beheben kann, wäre eine Meldung, auf die keine Handlung folgt — und
solche Meldungen liest nach drei Tagen niemand mehr.

### Was nicht blockiert, obwohl es danach aussieht

- **Ausfuhr-Verschlüsselung.** `ITSAppUsesNonExemptEncryption` steht seit jeher
  als `false` in `App/Info.plist`. Ohne diesen Schlüssel bliebe jeder Bau auf
  „Missing Compliance" stehen und wäre für niemanden installierbar. Der Text am
  Ende des Ablaufs behauptete das Gegenteil — Apple frage einmal nach — und ist
  korrigiert.
- **App-Gruppe, iCloud, Push.** Weiter nicht freigeschaltet, weiter kein
  Hindernis: Die App läuft vollständig, nur das Widget bleibt leer und der
  Abgleich aus. Der Rückfall dafür ist im Code gebaut.
- **Externe Tester.** Dafür bräuchte es eine Beta-Prüfung durch Apple. Der
  Ablauf stößt sie bewusst nicht an — das ist eine Entscheidung, keine
  Automatisierung. Für die interne Gruppe steht der Bau nach der Verarbeitung
  sofort bereit.

Die Grenze dieses Stands ist ehrlich zu nennen: Das Skript ist unter Linux nur
syntaktisch geprüft, gegen die Schnittstelle von Apple lief es hier nie. Erster
echter Durchgang ist der nächste TestFlight-Lauf.

## 0.69.2 — 2026-08-22

**Ein Test, der am Wortlaut hing. Und zwei Lücken in der Dokumentation.**

### Behoben

Der Lauf zu 0.69.1 hat gebaut und ist an einer Zusicherung gescheitert:

```
LaunchTests.swift:543: XCTAssertTrue failed —
Der laufende Monat nennt seinen voraussichtlichen Verbrauch nicht
```

Der Oberflächentest suchte einen Text, der mit „Voraussichtlich" beginnt. Genau
diesen Satz hat 0.69.0 durch die Leiste ersetzt. Der Test hat also richtig
angeschlagen — nur nicht auf einen Produktfehler, sondern auf meine eigene
Nachlässigkeit: Wer die Darstellung ändert, ändert die Prüfung mit.

Er sucht jetzt über eine **Kennung** statt über den Wortlaut
(`forecast-strip`). Das ist nicht bequemer, sondern richtiger: Die Leiste ist
für die Bedienhilfen ein Element mit einem Satz als Beschriftung, und eine
Kennung überlebt jede Umformulierung. Geprüft wird weiter, was zählt — das ≈,
das Wort „gemessen" und die Tagesgrundlage.

### Dokumentation

Der Gründer: „stelle auch sicher dass du alle änderungen und release
dokumentierst." Nachgesehen statt behauptet — und zwei Befunde:

**Alle 126 Versionen mit eigenem Commit haben einen Eintrag in dieser Datei.**
Acht weitere Einträge (0.1.0 bis 0.8.0) beschreiben den ersten Wurf, der in
einem Commit steckt. Keine Lücke.

**Was ausgeliefert wurde, stand nirgends.** `CHANGELOG.md` sagt, was sich
geändert hat, nicht, was auf einem Telefon gelandet ist — und das ist eine
andere Frage: Nicht jede Version geht nach TestFlight, und die Buildnummer dort
ist die Laufnummer des Arbeitsablaufs, nicht die Version. `docs/12-auslieferung.md`
hat jetzt die Tabelle „Was wann in TestFlight lag", rückwirkend gefüllt für alle
zehn Läufe, mit den vier gescheiterten und ihren Gründen. Ohne sie lässt sich
„bei mir sieht das anders aus" nicht mehr zuordnen.

**Die Release-Skill nannte drei Stellen für die Versionsnummer und ließ die
wichtigste aus:** `MARKETING_VERSION` in `project.yml`, zweimal, App und Widget.
Das ist die Zahl, die in TestFlight steht. Wer sie vergisst, liefert einen neuen
Stand unter der alten Nummer aus, und niemand sieht es, weil alle anderen
Stellen stimmen. Die Liste steht jetzt auf fünf Stellen, mit einem Einzeiler zum
Nachprüfen — und der Ablauf hat einen neunten Schritt: nach jedem
TestFlight-Lauf die Zeile nachtragen.

## 0.69.1 — 2026-08-22

**Eine Umbenennung, ein vergessener Aufrufer.**

Der Lauf zu 0.69.0 ist am App-Build gescheitert:

```
App/HistoryView.swift:571:13: error: cannot find 'SchraffurFeld' in scope
```

Beim Umbenennen von `SchraffurFeld` auf `HatchSwatch` habe ich die Deklaration
erwischt und eine von zwei Verwendungsstellen. Die Legende der Diagrammkarte rief
weiter den alten Namen auf.

Dass es die Prüfung unter Linux nicht gefunden hat, ist keine Lücke, sondern die
bekannte Grenze: `swiftc -parse` liest die Datei und prüft **keine** Namen. Ein
unbekannter Typ ist kein Syntaxfehler. Dieselbe Klasse wie 0.62.1 (`register?.unit
?? ""`), und wieder war der erste echte Compiler der auf dem Prüfrechner.

Was daraus folgt, ist keine neue Prüfung, sondern eine Handregel: Nach einer
Umbenennung wird der alte Name einmal über das ganze Verzeichnis gesucht. Das
kostet eine Zeile und hätte hier zwanzig Minuten gespart. Einen halben
Typprüfer nachzubauen, damit ein Container das findet, wofür es einen Compiler
gibt, wäre der falsche Aufwand.

## 0.69.0 — 2026-08-22

**Der laufende Monat bekommt eine eigene Leiste.**

Vier Anläufe, die erwartete Menge an den Balken zu schreiben, sind an derselben
Sache gescheitert: Ein Monatsbalken ist elf Punkte breit, die Zahl dreißig. Blass
in der Zählerfarbe, grau, schraffiert mit Deckel, zuletzt auf einem Schild mit
Zeiger — jedes Mal traf sie Gitterlinien oder Nachbarbalken, und jedes Mal war
die Antwort des Gründers dieselbe: passt nicht ins Bild.

Statt einen fünften Anlauf zu nehmen, standen drei Vorschläge nebeneinander, als
klickbare Muster mit echten Zahlen (`docs/entwuerfe/prognose-varianten.html`):
die Zahlen unter dem Diagramm, die Zahl an der Achse, oder eine eigene Leiste in
voller Breite. Der Gründer hat die Leiste gewählt.

Unter dem Diagramm steht jetzt:

```
11 kWh gemessen                        ≈ 115 kWh erwartet
████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
August · 2 von 31 Tagen · nach dem Verlauf deines Vorjahres
```

Links, was feststeht. Rechts, was erwartet wird. Dazwischen, wie weit der Monat
ist — eine Auskunft, die im Jahresbild überhaupt nicht vorkam. Dieselbe
Bildsprache wie im Diagramm darüber: voll heißt gemessen, schraffiert heißt
nicht gemessen.

Im Diagramm selbst steht keine Ziffer mehr. Die Schraffur bleibt, sie zeigt den
Rest des Monats; der Maßstab braucht dafür keinen Kopfraum mehr, weil nichts
mehr über den Balken steht. Die Legende bleibt, wie sie war — ausdrücklich so
gewünscht: „Trotzdem würde ich gerne die legende haben wie hier schonmal war,
dann ist es leichter zu verstehen."

`ForecastStrip` in PulseUI ist der Baustein dazu. Für die Bedienhilfen bleibt es
ein Satz statt vier Bruchstücke — eine Leiste, die in Teilen vorgelesen wird,
ergibt keine Auskunft.

Zwei Prüfungen sind neu und halten fest, was hier leicht auseinanderläuft: dass
der volle Teil der Leiste zum Verhältnis der beiden Zahlen passt (eine Leiste,
die halb voll aussieht, während daneben ein Zehntel steht, glaubt man eher als
die Zahl), und dass im Diagramm keine Ziffer mehr schwebt.

Die englischen Namen sind nachgezogen: `Hatching` und `HatchSwatch` statt der
deutschen Fassung von gestern — CLAUDE.md sagt, Bezeichner sind englisch.

## 0.68.3 — 2026-08-22

**Die erwartete Zahl bekommt ein Schild.**

Die Schraffur saß, die Zahl nicht: „besser nur sieht das noch nicht gut aus mit
dem ungefähr zahl. Das geht außerhalb der boxen und passt nicht stimmig ins
bild."

Das Maßverhältnis war das Problem. Ein Monatsbalken ist elf Punkte breit, die
Zahl dreißig. Frei über der Fläche gesetzt, überschnitt sie Gitterlinien und den
Nachbarbalken und sah aus, als sei sie dort liegengeblieben — richtig platziert
und trotzdem falsch.

Ein Überhang von zwanzig Punkten lässt sich nicht wegrechnen. Er lässt sich nur
zu etwas machen, das aussieht, als sei es so gemeint. Die Zahl steht jetzt auf
einem **Schild**: Fläche in der Farbe der Karte, ein Hauch vom Ton des Zählers,
darunter ein kurzer Zeiger auf seinen Balken. Damit deckt sie ab, was hinter ihr
liegt, statt sich damit zu überschneiden, und der Zeiger sagt, wozu sie gehört.
An den Rändern rutscht das Schild ins Bild hinein; der Zeiger bleibt über seinem
Balken stehen und wandert innerhalb des Schilds mit.

Die Prüfung misst jetzt das Schild statt der Schrift — die Fläche ist das
Breiteste am Ganzen und das, was am Rand anstoßen würde. Dazu eine zweite: dass
die Zahl überhaupt auf einer Fläche steht und nicht frei im Diagramm.

## 0.68.2 — 2026-08-22

**Schraffiert heißt: hier wurde nichts abgelesen.**

Auch 0.68.1 hat der Gründer im Entwurf abgelehnt, und diesmal mit einem Satz,
der den Fehler genau benennt: „für mich macht es den eindruck dass prognose
einmal im oberen diagramm das graue ist, dann horizontale linie und dann das
ungefähr zeichen das versteh ich nicht."

Zwei Fehler, und beide sind meine.

**Grau war besetzt.** In diesem Diagramm heißt Grau seit jeher „Vorjahr" — die
Balken hinter den farbigen sind das Vorjahr. Auf seinem Bildschirmfoto stand die
graue Hochrechnung für August direkt neben den grauen Balken für September bis
Dezember und war von ihnen nicht zu unterscheiden. Ich habe die Farbe frei
geglaubt, weil ich auf die Prognose geschaut habe und nicht auf das Bild.

**Drei Zeichen für eine Sache.** Fläche, Deckelstrich und ≈-Zahl sagten
dasselbe. Wer drei Signale sieht, sucht drei Bedeutungen.

Die Antwort stand längst im eigenen Haus: Die Jahresansicht zeichnet ihre
Hochrechnung **schraffiert**, und dieselbe Schraffur markiert im Monatsbild
geschätzte Mengen. Sie ist keine dritte Farbe, sondern eine Aussage über die
Fläche — hier wurde nichts abgelesen —, und sie funktioniert über jeder Farbe.

Damit steht das Diagramm auf drei Zeichen, die sich nicht überschneiden:

| Was man sieht | Was es heißt |
|---|---|
| Voll in der Farbe des Zählers | gemessen |
| Schraffiert in derselben Farbe | nicht gemessen — erwartet oder geschätzt |
| Grau | Vorjahr |

Der Deckelstrich ist weg: Wo die Schraffur aufhört, endet die Erwartung. Die
Zahl bleibt, sie sagt etwas anderes als die Fläche — nicht wie weit, sondern wie
viel.

Die Legende benennt die Schraffur mit dem Wort, das im gerade gezeigten Bild
stimmt: „erwartet", wenn nur die Hochrechnung schraffiert ist, „geschätzt",
sobald auch geschätzte Monate dabei sind, „hochgerechnet" in der Jahresansicht.
Ein Wort, das für den einen Fall passt und für den anderen nicht, wäre schlimmer
als gar keins.

In der App gibt es die Schraffur jetzt auch — `Schraffur` und `SchraffurFeld` in
PulseUI, letzteres für die Legende, damit dort dasselbe Muster steht wie im
Balken und nicht ein Farbklecks, der etwas anderes behauptet.

## 0.68.1 — 2026-08-22

**Farbe heißt gemessen. Grau heißt erwartet.**

0.68.0 hat der Gründer im Entwurf angesehen und abgelehnt, bevor es ein Gerät
erreicht hat: „gefällt mir nicht. […] es muss klar sein welche zahl fix schon
ist und welche prognose für den laufenden monat ist. das prognose laufende monat
soll eher dezent sein und so grau integriert und das richtige farbe der reale
wert bisher. es soll alles in den grafiken sein und nicht außerhalb rausgehen
oder so."

Drei Einwände, und alle drei treffen.

**Die Verlängerung war blass in der Farbe des Zählers.** Dieselbe Farbe in zwei
Helligkeiten sagt „dasselbe, nur schwächer". Gemessen und hochgerechnet sind
aber nicht dasselbe in schwächer, sondern zweierlei. Die Verlängerung ist jetzt
grau, und die Farbe gehört allein dem, was wirklich abgelesen wurde. In der
Legende steht ein vierter Eintrag: „erwartet".

**Die Zahl ragte aus dem Bild.** Sie hing am Balken und durfte über ihre Spalte
hinausstehen — bei zwölf Monaten ist eine Spalte gut zwanzig Punkte breit, da
passt keine dreistellige Zahl hinein. Die Begründung („rechts vom laufenden
Monat ist ohnehin leer") war richtig und trotzdem die falsche Antwort: Auf einem
schmalen Gerät steht sie im Dezember halb außerhalb. Sie liegt jetzt über der
ganzen Zeichenfläche, bekommt einen Platz von drei Spalten und wird an den
Rändern hineingeschoben. Eine neue Prüfung misst das nach — Kasten der Zahl
gegen Kasten des Bildes, links, rechts und oben.

**Es stand nur eine Zahl da, und zwar die gerechnete.** Wie viel im laufenden
Monat schon feststeht, musste man aus der Höhe des farbigen Balkens schätzen.
Unter der Karte stehen jetzt beide, jede mit ihrem Wort: „Bisher 11 kWh
gemessen, voraussichtlich ≈ 115 kWh bis Ende August — nach dem Verlauf deines
Vorjahres, gerechnet aus 2 von 31 Tagen."

Zwei weitere Prüfungen im Entwurf halten fest, was hier die eigentliche Aussage
ist: dass die Verlängerung grau ist und das Gemessene farbig.

## 0.68.0 — 2026-08-22

**Die erwartete Zahl steht am Balken.**

Der Gründer, nachdem er 0.67.2 auf dem Telefon hatte: „ich will dass man das
voraussichtliche des monats in dem balken grafik direkt sehen kann."

Bisher stand die Zahl nur im Satz unter der Karte. Im Bild selbst war die
Erwartung eine blasse Fläche — die sagt „da kommt noch was", aber nicht wie
viel. Wer aufs Diagramm schaut, schaut nicht nach unten.

Über dem Deckel der Hochrechnung steht jetzt `≈ 190`. Mit dem Zeichen, weil die
Zahl gerechnet ist und nicht gemessen (Produktprinzip 7). Ohne Einheit: Die
steht groß über der Karte, und zwölf Monate nebeneinander lassen keinen Platz
für sie. Der Maßstab bekommt Luft nach oben, sobald eine Hochrechnung im Bild
ist — sonst säße die Zahl über dem Kartenrand. Ist ein anderer Abschnitt ohnehin
höher, ändert sich am Bild nichts.

Die Zahl darf über ihre Spalte hinausragen. Eine Spalte ist bei zwölf Monaten
gut zwanzig Punkte breit, da steht keine dreistellige Zahl drin. Das geht, weil
der laufende Abschnitt immer der letzte mit Daten ist: Rechts von ihm liegt
leerer Platz.

Für die Bedienhilfen ändert sich nichts — die erwartete Menge steckte schon in
der Ansage des Balkens. Die neue Zahl ist dort ausgeblendet, zweimal vorgelesen
wäre einmal zu viel.

### Endlich ein Bild davon

Neu sind `screenshot-vorschau-light` und `-dark`: derselbe Verlauf, aber am
zuletzt abgelesenen Zähler. Die bisherigen Verlaufsbilder zeigen den Gaszähler,
der in den Beispieldaten absichtlich überfällig ist — an dem gibt es nichts
hochzurechnen, und deshalb war die Vorschau auf keinem einzigen Bild zu sehen.
Der Startschalter dafür wählt den Zähler mit der jüngsten Ablesung und nicht
einen mit festem Namen: Ein Name in der App, den nur ein Datensatz kennt, ist
eine Falle für später.

Im Klick-Dummy dasselbe, dazu zwei Prüfungen: dass genau **eine** erwartete Zahl
am Balken steht, und dass es dieselbe ist wie im Satz darunter. Zwei Zahlen, die
dasselbe meinen und auseinanderlaufen, wären schlimmer als eine.

## 0.67.2 — 2026-08-21

**Der Wachstumstest hat sich selbst gemessen statt den Rechenkern.**

Der Lauf zu 0.67.1 stand rot, und zwar an einer Prüfung, die mit 0.67.1 nichts
zu tun hatte: „Vierfache Datenmenge kostet das 10,1-fache" — Grenze 10,0.
Daneben, auf demselben Stand, kam derselbe Test auf 3,3.

Der Fehler saß in der Messung. Verglichen wurden zwei **einzelne** Zeitnahmen,
und die kleinere lag bei einer halben Millisekunde — da misst man den Taktgeber
mit. Kommt dem Prüfrechner in der größeren Messung irgendetwas dazwischen,
schnellt das Verhältnis hoch, ohne dass sich am Code etwas geändert hätte.

Jetzt wird jede Größe fünfmal gemessen und die **Bestzeit** genommen. Nicht der
Mittelwert: Eine Messung kann durch fremde Last nur größer werden, nie kleiner
— der Mittelwert bildet also die Auslastung des Rechners ab, das Minimum die
Arbeit des Codes. Und gemessen wird an 2.000 gegen 8.000 Ablesungen statt an
500 gegen 2.000, damit auch die kleinere Zahl deutlich über dem Rauschen liegt.

Damit steht das Verhältnis bei 4,0 bis 4,1 — bei vierfacher Datenmenge also
genau linear. Die Grenze konnte von 10 auf **6** runter: linear ist vier,
`n log n` knapp fünf, quadratisch sechzehn. Eine Grenze, die zu hoch liegt,
findet nichts; eine, die zu knapp liegt, schlägt grundlos an. Beides führt
dazu, dass die Prüfung nach drei Tagen niemand mehr liest.

Am Rechenkern selbst ist nichts geändert.

## 0.67.1 — 2026-08-21

**Die Beispieldaten lesen den Zähler auch im laufenden Monat ab.**

0.67.0 war grün, und auf dem Bildschirmfoto aus der Prüfung war von der neuen
Prognose trotzdem nichts zu sehen. Nicht weil sie fehlte, sondern weil die
Beispieldaten sie nicht auslösen konnten: Jeder Zähler wurde dort am Ersten
jedes Monats abgelesen und danach nicht mehr. Im laufenden Monat stand damit
genau ein Zählerstand — und ein einzelner Stand ergibt keinen Verbrauch, also
auch keine Strecke, auf der eine Hochrechnung stehen könnte.

Derselbe Fehler, der im Klick-Dummy schon gefunden war, saß auch in den Daten
der App. Er ist harmlos für den Nutzer und gefährlich für die Prüfung: Ein Bild
ohne Prognose sieht genauso aus wie ein Bild, auf dem die Prognose kaputt ist.

Die Beispielzähler werden jetzt zusätzlich **gestern** abgelesen — anteilig zum
Monatsverlauf, mit denselben sieben Prozent unter dem Vorjahr wie der Rest der
Reihe. Am Monatsersten und -zweiten entfällt es, dann gibt es noch keine
Strecke. Der überfällige Gaszähler bleibt überfällig; er ist der Fall, an dem
sich der Fällig-Zustand zeigt.

### Geprüft statt bebildert

Neu ist ein Oberflächentest, der den Stromzähler im Verlauf auswählt und den
Prognosesatz nachweist — samt „≈" und samt der Tagesangabe, aus der er
gerechnet ist (Produktprinzip 7). Das ist die stärkere Prüfung: Das
Bildschirmfoto vom Verlauf zeigt den Gaszähler, und der wird dort auch bleiben.

## 0.67.0 — 2026-08-18

**Der laufende Monat sagt, was voraussichtlich zusammenkommt.**

Der Gründer, mit einem Bildschirmfoto vom 21. August: „ich will dass man da so
gar sieht, wie viel man wahrscheinlich im laufenden Monat verbrauchen wird."

Er hat recht, und der Mangel war größer als er aussah. Auf dem Bild steht für
August ein Balken über 580 kWh — drei Wochen. Ob der Monat teuer wird, sagt er
nicht. Und im Klick-Dummy fehlte der laufende Monat ganz: Ein Balken entstand
erst, wenn der Monat abgeschlossen war. Ausgerechnet der Monat, wegen dem man
den Schirm öffnet, war leer.

### Im Diagramm

Der laufende Abschnitt bekommt eine blasse Verlängerung bis zur erwarteten
Menge, mit einem Deckel obendrauf, der sagt, wo die Erwartung endet. Das
Gemessene bleibt kräftig davor stehen — man sieht auf einen Blick, wie viel
schon feststeht und wie viel noch kommt.

Gezeichnet wird die Erwartung **hinter** dem Gemessenen, vom Boden an. Zwei
Stücke übereinanderzusetzen wäre das Naheliegende und das Falsche: Beim
kleinsten Rundungsunterschied klaffte eine Fuge, und eine Fuge in einem Balken
liest sich als Lücke in den Daten.

### Und als Satz darunter

> Voraussichtlich ≈ 115 kWh bis Ende August — nach dem Verlauf deines
> Vorjahres, gerechnet aus 3 von 31 Tagen.

Drei Angaben, und jede hat einen Grund. Das **≈**, weil die Zahl gerechnet ist
und nicht gemessen (Produktprinzip 7). Die **Grundlage**, weil es einen
Unterschied macht, ob da eine Beobachtung an dir steht oder eine Annahme über
dich. Und die **Tage**, weil eine Hochrechnung aus drei Tagen sich morgen
deutlich verschiebt — wer die Grundlage sieht, kann das einordnen. Ohne diesen
Halbsatz liest sich „115 kWh" so fest wie eine Ablesung.

### Über den ganzen Zähler, nicht über ein Zählwerk

`ForecastEngine.forecast(meteringPoint:readings:period:today:)` ist neu. Die
bestehende Fassung rechnet ein **Zählwerk** hoch; der Balken daneben ist bei
Doppeltarif aber die **Summe** aus Hoch- und Niedertarif. Eine Prognose, die nur
das erste Zählwerk fortschreibt, stünde neben einem Balken, der beide zeigt, und
wäre bei zwei gleich großen Zählwerken um die Hälfte zu klein. Das ist die
wiederkehrende Fehlerklasse dieses Projekts in ihrer zweiten Gestalt: nicht zwei
Zeiträume nebeneinander, sondern zwei verschiedene Sachverhalte.

Genannt wird die **schwächste** Grundlage aller Zählwerke — sie bestimmt, wie
sehr man der Summe trauen darf. Und die Summe darf nie unter dem liegen, was
schon gemessen ist; eine Prognose unter dem Ist wäre keine.

Nur bei Monat und Quartal. Bei „Jahr" stehen drei Jahre nebeneinander, und eine
Verlängerung am letzten wäre dort ein vierter Balken, den es nicht gibt.

### Geprüft

Drei neue Prüfungen im Rechenkern: Doppeltarif summiert sich (620 statt 310),
die Hochrechnung liegt nie unter dem Gemessenen, ein abgeschlossener Monat wird
nicht hochgerechnet. Sechs im Entwurf: Die Zeile steht da, trägt ein ≈, nennt
ihre Tage und ihre Grundlage, liegt nicht unter dem Ist — und erscheint in der
Jahresansicht nicht. 120 Prüfungen im Entwurf statt 114.

Dazu eine Änderung an den Beispieldaten: Der Stromzähler wird jetzt am 3. August
abgelesen statt am 1. Ohne einen gemessenen Tag im laufenden Monat hätte die
Erwartung nichts, worauf sie sich stützt — und der Entwurf hätte gezeigt, wie es
aussieht, wenn es die Sache nicht gibt.

---

## 0.66.0 — 2026-08-18

**Prüfen, bevor jemand von Hand prüft — und zwar breit.**

Bisher rechnete jede Prüfung einen Fall von Hand nach. Das ist genau, deckt aber
nur ab, woran jemand gedacht hat. Diese Fassung dreht das um: Sie erzeugt
**hunderte Zähler** aus allen Kombinationen, die das Modell zulässt, und prüft an
jedem dieselben Sätze, die für jede richtige Rechnung gelten müssen.

### Der Fund, für den sich das schon gelohnt hat

Beim **ersten Lauf** meldete die neue Prüfung:

```
Szenario 1: month 2 vergleicht verschieden lange Zeiträume: [30, 29]
Szenario 1: year 1  vergleicht verschieden lange Zeiträume: [149, 150]
```

Ein Vergleich stellte 30 Tage gegen 29. Ursache ist der Schalttag: Wurden beide
Enden eines Ausschnitts um ein Jahr verschoben, kam je nach Jahr ein Tag mehr
oder weniger heraus — und der 29. Februar rutscht dabei auf den 28. Ein Tag von
dreißig sind drei Prozent, mehr als die Veränderungen, die diese App anzeigt.

Das ist die wiederkehrende Fehlerklasse aus CLAUDE.md im Kleinen. Jetzt bleibt
der **Anfang** kalendarisch verankert — sonst verglichen wir bei einem saisonalen
Zähler Januar gegen Februar — und das **Ende ergibt sich aus der Länge**.

### Was der Szenarien-Generator abdeckt

Sparte, ein bis drei Zählwerke, Doppeltarif, Einspeisung, Zähl- und
Intervallmodus, vier bis sieben Stellen, null bis drei Nachkommastellen,
Ablesetakte von täglich bis vierteljährlich, Lücken bis 25 %, Zählerwechsel
mitten in der Reihe, Überlauf am Kapazitätsende, geschätzte Ablesungen,
Uhrzeiten, drei Jahre samt Schaltjahr. Der Zufall ist gesät: Ein Fehlschlag
wiederholt sich und nennt den Fall beim Namen.

Geprüft werden Invarianten, keine ausgedachten Zahlen: kein negativer Verbrauch;
zwölf volle Monate ergeben das Jahr; drei volle Monate ein Quartal; ein
Abschnitt ohne Daten trägt keine Menge; die Eingabereihenfolge ändert nichts;
der Export verliert keine Zeile; **jeder** Vergleich stellt gleich lange
Ausschnitte an derselben Stelle des Jahres gegenüber; und eine Ablesung, die
genau auf der Interpolationslinie liegt, verschiebt den Verbrauch nicht.

### Nicht-funktional: Bedienbarkeit und Geschwindigkeit

Neu ist `scripts/check-nichtfunktional.mjs`. Es misst am Klick-Dummy, was keine
Zusicherung über Zahlen abdeckt:

- **Trefferflächen.** 44 × 44 Punkte für alles, was für sich steht; 30 für
  Bedienelemente in einer Gruppe — Apples eigener Segmentwähler ist 32 hoch, und
  eine Prüfung, die das als Fehler meldet, meldet einen Fehler an iOS.
- **Kontrast** nach WCAG 2.2 AA, in Hell **und** Dunkel, gegen den tatsächlich
  gezeichneten Untergrund.
- **Namen für die Vorlesefunktion** an jeder Fläche.
- **Zeiten**, im Browser gemessen: erster Schirm, Verlauf zeichnen, Zähler
  wechseln, Tabelle, Bericht.
- **Die Produktprinzipien 2 bis 4, gezählt statt behauptet:** drei Berührungen
  bis zur gesicherten Ablesung, erste Karte ohne Scrollen im Bild, keine Karte
  ohne Weg.

Dazu Zeitgrenzen im Rechenkern gegen zehn Jahre tägliche Ablesungen an einem
Doppeltarifzähler — 7.306 Stück. Alles bleibt weit darunter (Verlauf 172 ms,
Bericht 14 ms, Export 96 ms), und ein zusätzlicher Widerhaken fängt
quadratisches Wachstum: Vierfache Datenmenge kostet das 3,3-fache, nicht das
Sechzehnfache.

### Was die Messung gefunden hat

**102 Stellen unter dem Kontrastmaß in Hell, 83 in Dunkel** — und 80 % davon
waren *eine* Farbe: die Beschriftungsfarbe `--ink-3`, mit 3,0:1 statt 4,5:1 auf
Weiß. Dazu der Akzentton als Schrift (3,4:1) und die Zählerfarben in Sätzen wie
„Seit 12 Tagen fällig".

Behoben, und zwar ausgerechnet statt geschätzt: Beide Textstufen sind so weit
verschoben, dass 4,6:1 herauskommt, bei gleichem Farbton; die Hierarchie bleibt
mit 16:1, 7,9:1 und 5,2:1 erkennbar. Für Akzent und Zählerfarben gibt es jetzt
eine **Schriftfassung** neben der Flächenfassung — ein Balken darf leuchten, ein
Satz bei 14 Punkten nicht. In der App genauso: `PulseColor.tintInk` und
`PulseColor.resourceInk(_:)`.

Dazu zwei kleine Maße: Der Sichern-Knopf war 43 Punkte hoch statt 44, der
Segmentwähler 29 statt 32.

### Und ein Fund an der Prüfung selbst

Der erste Anlauf der Berührungszählung meldete einen Fehler, wo keiner war: Er
nahm den erstbesten Zähler, und das war ein Doppeltarifzähler — der braucht zu
Recht zwei Eingaben. Prinzip 2 spricht vom Normalfall. Ebenso hat die Messung
der Trefferflächen zuerst Knöpfe in **geschlossenen** Bögen mitgemessen und den
Entwurfs-Umschalter, den es in der App nicht gibt.

Das ist der Preis dieser Art Prüfung und der Grund, warum jede Grenze hier
begründet dasteht: Eine Prüfung, die grundlos anschlägt, liest nach drei Tagen
niemand mehr.

---

## 0.65.1 — 2026-08-17

**Sechs Läufe lang die falsche Ursache vermutet.**

`testAddingAMeterFromTheMetersTab` ist zum siebten Mal gefallen — und diesmal
stand die Ursache in der Meldung:

```
LaunchTests.swift:503: Failed to synthesize event: Neither element nor any
descendant has keyboard focus. TextField, placeholderValue: 'Name'
```

Das Feld war da, der Tipp kam an, das Blatt stand offen. Nur der **Fokus** stand
noch nicht, als `typeText` losschrieb. Die Vermutung hieß sechs Läufe lang „der
Tabwechsel hakt", und als offene Rechnung stand seit 0.60.3 „dem Wechsel einen
dritten Versuch geben". Beides hätte nichts geändert.

Getippt wird jetzt über einen Helfer, der auf die **Tastatur** wartet statt auf
das Feld: Sie erscheint genau dann, wenn der Fokus steht. Kommt sie nicht, wird
noch einmal getippt — mehr Wiederholungen verlängern nur den Fehlschlag. Vier
Stellen im Test benutzen ihn, nicht nur die eine, die gefallen ist.

Was daran zu lernen war: Ein Wackler, der siebenmal auftritt, ist keiner. Die
ersten sechs Male stand in der Meldung „Die Schaltfläche ist nicht da" — eine
Folge, keine Ursache. Erst der Lauf, der bis zur Tastatur kam, hat die Ursache
benannt. Eine Wiederholung, die den Fehlschlag nur verschiebt, verdeckt genau
diese Meldung.

---

## 0.65.0 — 2026-08-17

**Drei Funde aus dem ersten echten Gebrauch — und der erste ist der schlimmste.**

### Die Balken hingen an der Decke

Auf den Bildschirmfotos des Gründers steht kein einziger Balken auf der
Grundlinie. Sie hängen am oberen Rand und wachsen nach unten; im Jahresdiagramm
schwebt der 2025-Balken frei in der Luft. Ein Diagramm, das so aussieht, ist
keine Auskunft, sondern eine Irreführung.

Der Grund ist eine Zeile Layout: Ein `GeometryReader` setzt seinen Inhalt oben
links ab, **in dessen eigener Größe**. Der Stapel mit dem Balken ist aber nur so
hoch wie der Balken — bei 30 von 140 Punkten also 30 —, und `alignment: .bottom`
richtet dann innerhalb dieser 30 Punkte aus. Der Balken steht also unten in
seiner eigenen kleinen Kiste, und die Kiste klebt oben.

Den Hinweis gab eine Merkwürdigkeit im Bild: Der **ausgewählte** Abschnitt sah
richtig aus. Dessen blasse Fläche hat keine feste Höhe, füllt die 140 Punkte —
und damit stand sein Balken plötzlich unten. Ein Bild mit einem richtigen und
elf falschen Balken.

Warum das keine Prüfung gefunden hat: Die Oberflächenprüfungen lesen den Baum,
nicht die Geometrie, und auf den CI-Bildern sind die Balken fast so hoch wie das
Diagramm — da fällt der Unterschied zwischen „oben verankert" und „unten
verankert" kaum auf. Bei vier Ablesungen mit sehr verschiedenen Höhen fällt er
sofort auf.

### „2026" stand zweizeilig

„202" und darunter „6". Die Jahresspalte war 38 Punkte breit, und das reicht nur
bei kleiner Schrift. Sie wächst jetzt mit der Schriftgröße mit, und wenn das
nicht genügt, wird die Zahl kleiner statt zweizeilig.

### Ein angebrochenes Vorjahr ist jetzt ein Vergleich

„Ich will schon auch einen Vergleich haben, wenn es nur ein angebrochenes
vorheriges Jahr gibt" — und das ist der Normalfall: Wer im Mai anfängt, hat vom
Vorjahr nie einen vollen Monat. Bisher stand dann dreimal „keine Daten"
untereinander, beim laufenden Jahr eingeschlossen.

Zwei Änderungen, und beide halten die Grundregel dieses Projekts ein:

1. **Der Ausschnitt wird gekürzt, statt den Vergleich abzusagen.** Verglichen
   wird, was *beide* Jahre abdecken — 1. bis 12. Mai gegen 1. bis 12. Mai, und
   darunter steht, welcher Ausschnitt gemeint ist. Nicht gekürzt wird für einen
   Stummel: Bleibt weniger als ein Viertel des Abschnitts übrig, hieße „Mai"
   plötzlich vier Tage.
2. **Geschätzte Zahlen werden gekennzeichnet, nicht verschwiegen.** Eine Zahl,
   die zwischen zwei weit auseinanderliegenden Ablesungen herausgeschnitten ist,
   verschwand bisher ganz. Jetzt steht sie mit einem ≈ davor da, und ein Satz
   sagt, was das Zeichen heißt. Produktprinzip 7 verlangt die Kennzeichnung —
   das Verschweigen verlangt es nicht.

Dazu kommt, was die Ablesungstage angeht, eine Berichtigung im Rechenkern: Wie
weit ein Jahr einen Ausschnitt abdeckt, lässt sich **nicht** an
`coveredRange` ablesen. Zwischen dem 12. Mai 2025 und dem 1. Mai 2026 liegt
formal alles „innerhalb der Reihe", und der halbe Mai 2025 wäre damit gedeckt —
aus einer Geraden über elf Monate. Gefragt werden jetzt die Ablesungstage selbst.

`compareAcrossYears` gibt es weiterhin dreimal, aber nur noch eine Rechnung
dahinter; die drei Fassungen reichen ihre Zeitreihe durch. Drei neue Prüfungen
halten die Fälle fest: gekürzt, nicht gekürzt wegen eines leeren Jahres, nicht
gekürzt wegen eines Stummels. 211 Prüfungen in PulseCore, 108 im Entwurf.

---

## 0.64.1 — 2026-08-17

**Die Messung hat geantwortet, und der Wähler spricht jetzt Deutsch.**

`breite=404 maßstab=0.679 rahmen=404×572` — das steht im Bildschirmfoto des
Laufs zu `e864906`, auf demselben 440 Punkte breiten Gerät, auf dem vorher 237
gemessen wurden. Der `GeometryReader` um die Bildlaufansicht misst, was das Blatt
hergibt, und nichts, was er selbst bestimmt. Die Vorschau des Berichts ist damit
so breit wie der Schirm und lesbar.

Die Messzeile ist wieder heraus. Sie hat in zwei Läufen mehr geklärt als vier
Vermutungen davor — dieselbe Erfahrung wie in 0.33.4, und deshalb steht sie in
`docs/08-baukasten.md`.

**Und ein Fehler, den erst das Bild gezeigt hat:** Unter dem Ziffernblock stand
„8/17/26" und „5:46 PM". Der Datumswähler nimmt die Einstellung des Geräts, und
im Prüflauf ist die amerikanisch. Jede andere Datumsangabe dieser App wird
ausdrücklich mit `de_DE` gesetzt; dieser eine Ort war die Ausnahme. Jetzt nicht
mehr — „17.08.26" und „17:46".

---

## 0.64.0 — 2026-08-17

**Datum und Uhrzeit beim Eintippen — und damit mehr als eine Ablesung am Tag.**

Bis 0.63.0 stand unter dem Sichern-Knopf ein Satz: „Datum: heute, 17. August
2026". Unveränderlich. Eine Ablesung von gestern ging nicht, und zwei am selben
Tag unterschieden sich nur im Erfassungszeitpunkt — einer Zahl, die niemand
sieht.

Jetzt steht dort eine Zeile mit Datum und Uhrzeit, vorbelegt auf jetzt. Wer
nichts anfasst, merkt von ihr nichts; die 60 Sekunden und die drei Berührungen
bleiben. Wer morgens und abends abliest, bekommt zwei Einträge, die sich
unterscheiden — und wer eine Ablesung nachträgt, wählt den Tag, an dem sie
entstanden ist.

### Der Tag rechnet, die Uhrzeit ordnet

`TimeOfDay` ist neu in PulseCore: Stunde und Minute, ohne Sekunden, ohne
Zeitzone, gespeichert als Minuten seit Mitternacht. Getrennt von `CalendarDay`,
weil beide verschiedene Fragen beantworten — der Tag ist die Grundlage jeder
Berechnung (ADR-004), die Uhrzeit sagt nur, welche von zwei Ablesungen desselben
Tages die spätere ist.

`chronological()` benutzt sie: Bei gleichem Tag entscheidet die Uhrzeit, wenn
**beide** eine tragen. Sonst weiter der Erfassungszeitpunkt. Die Uhrzeit der
einen gegen die Erfassung der anderen zu stellen wäre wieder ein Vergleich
zweier verschiedener Dinge — eine nachgetragene Ablesung von gestern Abend wurde
heute erfasst.

An der Rechnung ändert sich nichts: Zwei Ablesungen an einem Tag tragen **beide**
bei, so wie am Tag eines Zählerwechsels. Eine Prüfung hält das ausdrücklich fest
— 10 kWh morgens und 15 kWh abends sind 25 kWh.

### Was noch mitmusste

- **Die Plausibilitätsprüfung urteilt über den gewählten Tag**, nicht über heute.
  Eine Zahl von vor drei Tagen gegen den heutigen Zeitraum zu bewerten wäre die
  wiederkehrende Fehlerklasse dieses Projekts, hier in der Eingabe.
- **Die Gerätekennung kommt vom gewählten Tag.** Bei einer nachgetragenen
  Ablesung von vor einem Zählerwechsel wäre die heutige die falsche, und der
  Rechenkern hielte den erklärten Rücksprung für einen Fehler.
- **Die Liste der Ablesungen zeigt die Uhrzeit**, wo eine angegeben wurde. Zwei
  Zeilen mit demselben Datum und verschiedenen Zahlen sähen sonst nach einem
  doppelten Eintrag aus.
- **Der CSV-Export bekommt eine Spalte „Uhrzeit"** — aber nur, wenn wenigstens
  eine Ablesung eine trägt. Eine leere Spalte ist eine Frage ohne Anlass.
- **Der Klick-Dummy hat die Zeile ebenfalls**, mit echten Feldern statt des alten
  Satzes „antippen zum Ändern", der nichts tat. Und er sortiert die Reihe nach
  dem Einfügen: Eine nachgetragene Ablesung hing sonst hinten und hätte jeden
  Abschnitt danach falsch gerechnet.
- **Ein Feld in der Speicherung**, optional und ohne Vorgabe, damit SwiftData und
  CloudKit es leichtgewichtig übernehmen. Alles, was vorher gespeichert wurde,
  bleibt gültig und trägt keine Uhrzeit — „an diesem Tag".

### Die Vorschau des Berichts: der Kreisschluss ist gefunden

Die Messzeile aus 0.63.0 hat geantwortet: `breite=237 maßstab=0.399` auf einem
440 Punkte breiten Gerät. Zusammen mit dem Lauf davor — dort standen rund 50
Punkte, die Seiten waren unlesbar — ergibt das das Bild: **dieselbe Fassung, zwei
Ergebnisse.** Ein Kreisschluss mit zwei Ruhelagen, keine zwei Fehler.

Der Messfühler saß am Hintergrund der Bildlaufansicht, und deren Breite hängt am
Inhalt — der Inhalt sind die Seiten, deren Breite aus der Messung kommt. Jetzt
liegt der `GeometryReader` **um** die Bildlaufansicht: Seine Breite kommt vom
Blatt und hängt an nichts, was darin entschieden wird.

Die Messzeile bleibt diesen einen Lauf noch stehen — sie soll bestätigen, dass
dort nun rund 404 Punkte ankommen. Danach geht sie heraus.

---

## 0.63.0 — 2026-08-17

**Der Bericht ist jetzt eine Datei.**

Der Gründer über das neue Herunterladen-Menü: „gar kein Weg zur Datei". Er hatte
recht. Zwei Einträge lieferten eine CSV-Datei ins Teilen-Blatt, der dritte machte
einen Schirm mit Auswahl und Vorschau auf — in einem Menü, das „Herunterladen"
heißt, ist das ein Bruch im Versprechen.

„Verbrauchsbericht als PDF" gibt jetzt die PDF-Datei heraus, genau wie die zwei
Tabellen daneben: `PulseMeter-Bericht-Gas-2026-08-16.pdf`, sechs Seiten,
ungekauft mit Wasserzeichen und mit „(mit Wasserzeichen)" im Eintrag, bevor
jemand sie verschickt. Genommen wird der Zeitraum, den der Berichtsschirm auch
voreinstellt — der erste zum Abrechnungsrhythmus dieses Zählers.

Die Zeile „Verbrauchsbericht" unter dem Menü bleibt: Dort steht die Wahl von
Zeitraum und Umfang, und dort ist die Vorschau. Wer nur die Datei will, braucht
sie nicht mehr.

### Eine Zusammenstellung, zwei Ausgänge

`ReportComposer` ist neu und enthält, was vorher in `ReportView.build()` stand:
Ablesungen, Tarife und Abschläge einsammeln und `ReportBuilder` füttern. Der
Kommentar an der alten Stelle warnte davor, das zu verdoppeln — „zwei Fassungen,
die früher oder später verschiedene PDFs liefern" —, und diese Warnung war der
Grund, warum der Eintrag überhaupt einen Schirm aufmachte. Eine gemeinsame
Stelle löst beides.

Dazu `ReportPDF.data(_:watermarked:)`: dasselbe Dokument ohne Umweg über eine
Datei im Zwischenordner. `write(to:)` und `data(_:)` zeichnen durch dieselbe
private Funktion, es gibt also weiterhin genau einen Zeichenweg.

### Gerechnet beim Laden, gezeichnet beim Teilen

Der Bericht wird zusammengestellt, wenn der Verlauf lädt — das ist Lesen aus dem
Speicher und dauert Millisekunden. Gezeichnet werden die sechs A4-Seiten erst,
wenn ein Ziel für die Datei gewählt ist. Wäre es umgekehrt, hätte das Menü beim
Aufklappen gestockt, und das war genau der Fehler aus 0.62.0.

Liegt für den Zeitraum keine Ablesung vor, bleibt der Eintrag ein Knopf zum
Berichtsschirm — dort steht der Satz, warum es nichts zu berichten gibt. Ein
Eintrag, der je nach Datenlage da ist oder fehlt, erklärt sich nicht mehr selbst
(Produktprinzip 4).

### Eine Messzeile für die Vorschau

Auf dem Bildschirmfoto aus dem Lauf zu `9445365` stehen die sechs Seiten der
Vorschau wieder als schmale Rahmen mitten auf dem Schirm — dieselbe Erscheinung
wie in 0.33.4, obwohl der damalige Grund behoben ist. Statt zu raten schreibt
die Ansicht jetzt Breite, Maßstab und Rahmengröße ins Bild, so wie damals; nur
im Bildschirmfoto-Lauf, hinter `-pulse-bericht`. Der nächste CI-Lauf sagt, was
wirklich gemessen wird. Diese Zeile geht wieder heraus, sobald die Zahl bekannt
ist.

### Was hier nicht geprüft ist

Dass aus dem Menü wirklich eine lesbare PDF-Datei herauskommt, kann keine
Prüfung dieses Projekts zeigen: Der Rechenkern kennt kein Papier, und die
Oberflächenprüfung klappt das Menü absichtlich nicht auf — was darin steht,
zeichnet iOS in einem eigenen Fenster. Die Gegenprobe ist der nächste
TestFlight-Bau auf dem Gerät des Gründers.

---

## 0.62.2 — 2026-08-17

**Der Entwurf hat den Knopf jetzt auch.**

0.62.0 hat die zwei Marken „Ablesungen" und „Auswertung" in der App durch einen
Knopf „Herunterladen" mit Auswahl ersetzt — im Klick-Dummy standen sie noch da.
Zwei Oberflächen, die dasselbe anders zeigen, sind nach Regel 2 ein Fehler und
kein Zustand.

Im Entwurf ist es jetzt derselbe Weg: ein Knopf mit Pfeil-nach-unten unter dem
Diagramm **und** unter der Tabelle, dahinter ein Bogen mit drei Einträgen —
Ablesungen als CSV, Auswertung als CSV, Verbrauchsbericht als PDF. Ungekauft
steht „(mit Wasserzeichen)" dahinter und der Preis daneben; der Bericht bleibt
offen, er ist nur gezeichnet.

Der Bericht stand vorher **im** Exportbogen, also hinter einer der beiden
Marken. Wer den Bericht wollte, musste eine Tabelle antippen. Diese Zeile ist
weg, der Bericht steht jetzt gleichberechtigt in der Auswahl.

### Geprüft

`scripts/check-prototype.mjs` prüft die drei Einträge namentlich und geht auf
dem neuen Weg zum Bericht — 96 statt 94 Prüfungen, hell und dunkel. Die alte
Wegbeschreibung wäre stumm grün geblieben: Sie klickte `[data-export]`, und das
gibt es auf dem Blatt nicht mehr. Erst der Zeitablauf hat es gezeigt.

---

## 0.62.1 — 2026-08-17

**Die Einheit ist keine Zeichenkette.**

Der Bau von 0.62.0 ist nach 52 Sekunden gescheitert, an einer Zeile:

```
App/HistoryView.swift:719:38: error: binary operator '??' cannot be applied
to operands of type 'MeasurementUnit?' and 'String'
```

Beim Umbau auf die verzögerte Ausgabe war aus `register?.unit.symbol ?? ""`
ein `register?.unit ?? ""` geworden. `TableExport.breakdown` nimmt keine
Zeichenkette, sondern eine `MeasurementUnit`. Jetzt behält die Auswertung
Zählwerk und Zähler als Ganzes und prüft sie erst in der Ausgabe — dasselbe
Muster, das die Ablesungen schon verwenden.

### Was daran zu lernen war

`swiftc -parse` über die geänderten Dateien ist **keine Übersetzung**. Es liest
die Datei, es prüft keine Typen — und die CI-Stufe „Syntax der iOS-Quellen"
tut genau dasselbe. Ein Fehler dieser Art kann in einem Linux-Container nicht
auffallen; SwiftUI und SwiftData gibt es hier nicht. Der erste echte Übersetzer
läuft auf dem macOS-Läufer, und das bleibt so.

Was die Oberflächentests zum neuen Menü sagen, ist damit weiterhin offen: Der
Bau ist gescheitert, bevor ein Test gelaufen ist.

---

## 0.62.0 — 2026-08-17

**Der Export ist ein Knopf mit Auswahl — und schreibt keine Dateien mehr beim
Zeichnen.**

Zwei Rückmeldungen aus dem ersten echten Gebrauch, beide am selben Bildschirm.
Das ist der Punkt, den `07-v1-plan.md` als produktivsten benennt, und er hat
beim ersten Anlauf geliefert.

### Behoben — „lädt ziemlich lange"

`readingsFile` und `breakdownFile` waren **berechnete Eigenschaften im
Bildaufbau**. Jede Neuauswertung des Verlaufsschirms hat damit zwei CSV-Dateien
gebaut **und atomar auf die Platte geschrieben** — beim Blättern, beim
Umschalten von Monat auf Quartal, und beim Antippen von „Alle Ablesungen", weil
auch das nur einen Zustand umsetzt. Zwei Dateisystemschreibvorgänge, bevor das
Blatt aufging.

Dateien als Nebenwirkung des Zeichnens zu schreiben ist unabhängig von der
Geschwindigkeit falsch gebaut. Der neue Typ `CSVAusgabe` ist `Transferable`:
Die Beschreibung ist billig, der Inhalt entsteht erst, wenn das Teilen-Blatt
ihn anfordert.

⚠️ **Nicht gemessen.** Das ist eine Diagnose aus dem Quelltext; ein Linux-Container
hat keinen Simulator. Ob die Verzögerung ganz daran hing, sagt erst das Gerät.

### Geändert — „verstehe nicht, was dahinter ist"

Zwei gleich aussehende Kacheln „Ablesungen" und „Auswertung", ohne einen Satz
dazu, und beim Antippen kam unerwartet ein Teilen-Blatt. Produktprinzip 4
verlangt, dass sich jede Fläche erklärt — diese zwei taten es nicht. Dazu hieß
„Ablesungen" auf demselben Schirm zweierlei: eine Liste zum Ansehen und eine
Datei zum Verschicken.

An ihrer Stelle steht **ein** Knopf, **Herunterladen**, mit Pfeilsymbol und
einer Auswahl:

- **Ablesungen als CSV** — eine Zeile je eingetippter Zahl
- **Auswertung als CSV** — eine Zeile je Zeitraum, der gerechnete Verbrauch
- **Verbrauchsbericht als PDF** — mit dem Zusatz „(mit Wasserzeichen)", solange
  er nicht freigeschaltet ist

Die Dateiart steht jetzt **im Eintrag**, nicht nur in der Endung. Und
`exportedContentType: .commaSeparatedText` sagt es auch dem System — vorher hing
das allein am Dateinamen, und je nach Ziel kam die Tabelle als Textdatei an.

### Zwei Dinge, die schon stimmten

Bei der Durchsicht geprüft, statt sie neu zu bauen:

- **Die Endung war schon `.csv`** — `PulseMeter-<Zähler>-Ablesungen.csv`. Neu
  ist der ausdrückliche Dateityp, nicht die Endung.
- **Der Bericht war schon herunterladbar, mit Wasserzeichen, und der Kauf nimmt
  es weg** — samt Neuschreiben der Datei nach dem Kauf. Gefehlt hat nur, dass
  er im Ausgang auftauchte.

### Warum der Bericht den Schirm öffnet statt hier ein PDF zu bauen

Er braucht eine Wahl: Zeitraum und Zähler. Die Logik dafür steht vollständig in
`ReportView` — Wasserzeichen, Neuschreiben nach dem Kauf, Teilen. Sie im Menü
zu wiederholen hieße, zwei Fassungen zu pflegen, die früher oder später
verschiedene PDFs liefern.

### Nachgezogen

`testTheReportIsWatermarkedAndTheExportNeverCosts` prüft jetzt den Zugang
(`Herunterladen`) statt der zwei Einträge. Was im Menü steht, zeigt iOS in einem
eigenen Fenster; eine Prüfung, die es aufklappt, prüft die Menüdarstellung von
iOS und nicht diese App.

---

## 0.61.0 — 2026-08-17

**PulseMeter läuft in TestFlight — und der Weg dorthin ist aufgeschrieben.**

Am 17. August um 10:28 UTC: „UPLOAD SUCCEEDED with no errors". Kein Kabel, kein
Xcode auf dem Rechner des Gründers, kein Klick im Entwicklerportal. Gebaut,
signiert und hochgeladen hat ein macOS-Läufer bei GitHub, gestartet mit einem
Knopf im Browser.

Gebraucht hat das **fünf Läufe**. Vier sind an je einem echten Befund
gescheitert, und keiner davon stand in einer Anleitung, die vorher gelesen
worden wäre.

### Hinzugefügt

- **`docs/12-auslieferung.md`** — das Gegenstück zum Baukasten. Der Baukasten
  beschreibt, wie geprüft wird; dieses Dokument, wie ausgeliefert wird. Inhalt:
  die Reihenfolge, die funktioniert (mit gemessenen Zeiten), die sechs Befunde
  in der Reihenfolge, in der sie zuschlagen, sechs Kleinigkeiten, die je einen
  Lauf kosten, und die fünf Dateien, die das Ganze tragen.

  Die Befunde, kurz:
  1. **Die Bundle-ID gehört nicht auf eine fremde Domain.**
     `com.pulsemeter.app` war belegt. Und die Entscheidung fällt **vor** allem
     anderen — danach kostet sie jeden Käufer seinen Kauf.
  2. **`xcodebuild archive` mit automatischer Signierung holt ein
     *Development*-Profil**, und das braucht ein registriertes Gerät. Ohne
     Kabel kann dieser Weg nie durchgehen. Ausweg: manuelle Signierung mit
     App-Store-Profilen aus der Schnittstelle.
  3. **Bauvorgaben auf der Kommandozeile gelten für alle Ziele** — also je
     Ziel in der Projektdatei, über Variablen.
  4. **Berechtigungen brauchen Häkchen an der App-ID.** Die erste Auslieferung
     darf ohne sie fahren, wenn der Code den Ausfall aushält.
  5. **Nie das voreingestellte Xcode nehmen.** 16.4 war gesetzt, 26.3 lag
     daneben, und Apple verlangt 26.
  6. **Hochgeladen ist nicht testbar.** Exportbestimmungen, Gruppe, Tester,
     Zuweisung — vier Dinge, jedes hält den Bau unsichtbar. Sich selbst als
     Tester einzutragen war der letzte Stolperstein.

- Verweise aufeinander in `08-baukasten.md` und in der README.

### Was das Vorgehen gelehrt hat, und es steht dort auch so

**Zweimal war meine Vermutung falsch und das Protokoll richtig** — einmal bei
`-configuration Release`, einmal bei der Ursache des roten Oberflächentests. Aus
einer Meldung eine Erklärung zu bauen und danach zu handeln hat mehr gekostet
als das Lesen.

**Ein schneller Fehlschlag ist billig.** 80 bis 130 Sekunden je Lauf — da lohnt
Probieren statt Grübeln. Deshalb steht die Zugangsprüfung als erster Schritt.

**Zwei rote Läufe mit derselben Meldung sind kein Fortschritt.** Dann ist die
Ursache nicht im Code.

---

## 0.60.3 — 2026-08-17

**Drei übersetzte Zwischendateien waren mitgewandert.**

`scripts/__pycache__/*.pyc` landete in 0.60.1 im Commit — Nebenprodukt der
Übersetzungsprüfung, die ich zum Aufspüren der Anführungszeichen-Fehler von
Hand aufgerufen hatte. Erzeugte Dateien gehören nicht ins Repository; dieselbe
Regel, aus der `PulseMeter.xcodeproj` draußen bleibt.

### Behoben

- Die drei Dateien sind aus der Verwaltung genommen, `__pycache__/` und `*.pyc`
  stehen in `.gitignore`.
- `check-strings.py` übersetzt jetzt in einen Ordner, der sich danach selbst
  auflöst, statt in einen Pfad aus `tempfile.mktemp()`. Der ließ bei jedem Lauf
  eine Datei liegen.

### Und der rote Lauf zu 0.60.0 ist geklärt

Es war ein **Wackler**, kein Rückschritt: `testAddingAMeterFromTheMetersTab`
fiel am Tabwechsel, und der Lauf zu 0.60.1 — derselbe Code, dieselben
Berechtigungen — ist grün. Damit sind 0.60.0 und 0.60.1 in `main`.

**Dieser Test ist jetzt zum fünften Mal gefallen** (0.34.0, 0.36.0, 0.53.0,
0.54.1, 0.60.0). Der Helfer `wechsel(zu:in:)` tippt zweimal; unter drei
parallelen Simulatoren reicht das offenbar nicht immer. Das ist die nächste
Kleinigkeit, die Geld kostet, und sie gehört behoben — nicht wieder mit einer
längeren Uhr, sondern mit einem dritten Versuch.

---

## 0.60.2 — 2026-08-17

**Apple nimmt kein iOS-18-SDK mehr an.**

Lauf 4 kam weiter als alle davor: Der App-Eintrag stand, Apple hat die IPA
**angenommen** und dann bei der Prüfung abgelehnt.

    Validation failed (409) SDK version issue. This app was built with the
    iOS 18.5 SDK. All iOS and iPadOS apps must be built with the iOS 26 SDK
    or later, included in Xcode 26 or later.

Der Läufer stand auf Xcode 16.4. Das ist kein Fehler im Projekt, sondern eine
Frist, die verstrichen ist.

### Geändert

- **Neuer erster Schritt „Xcode wählen"** in `testflight.yml`: listet auf, was
  auf dem Läufer liegt, wählt die höchste Fassung und setzt sie über
  `xcode-select`. Reicht keine, hält der Lauf **dort** an und nennt die
  vorhandenen Versionen — sonst rät man beim nächsten Versuch am Läuferbild
  vorbei und verbrennt weitere zwanzig Minuten.

### Und die Fehlerklasse, die heute viermal zugeschlagen hat

Ein deutsches Anführungszeichen unten, ein **gerades** oben. Zweimal in einem
Python-Skript, zweimal in einem Workflow — und im YAML fällt es erst auf dem
Läufer auf.

**Der erste Versuch, das zu prüfen, war falsch.** Eine Suche nach dem Muster
fand 24 Stellen, von denen keine einzige schadete: In einem Kommentar ist das
Zeichen harmlos. Eine Prüfung, die so oft grundlos anschlägt, liest nach drei
Tagen niemand mehr — dieselbe Lehre wie bei den wackligen Oberflächentests.

`check-strings.py` prüft deshalb nicht das Zeichen, sondern die **Folge**:

- übersetzt jedes Skript unter `scripts/*.py`,
- lädt jede Workflow-Datei als YAML,
- und schickt **jeden `run:`-Block durch `bash -n`**.

Gegengeprüft mit je einem echten Bruch in beiden Sprachen; beide wurden
gefangen. Der zweite Fall ist der teure: Er hätte sonst wieder einen Lauf
gekostet.

---

## 0.60.1 — 2026-08-17

**Ohne Gerät gibt es kein Entwicklungsprofil — und `archive` will genau das.**

Lauf 2 scheiterte an derselben Meldung wie Lauf 1: „Your team has no devices
from which to generate a provisioning profile." Die Kennung war diesmal in
Ordnung, `-configuration Release` war übergeben — und es half nichts. Meine
Erklärung in 0.60.0 war falsch.

**Der wirkliche Grund.** `xcodebuild archive` mit `CODE_SIGN_STYLE=Automatic`
besorgt sich ein **Development**-Profil und signiert erst beim Ausführen auf
Verteilung um. Die Profilart hängt nicht an der Konfiguration. Und ein
Entwicklungsprofil verlangt mindestens ein registriertes Gerät — das Konto hat
keins, weil es kein Kabel gibt. Dieser Weg konnte nie durchgehen.

### Hinzugefügt

- **`scripts/asc-profil.py`** — legt App-Store-Profile für App und Widget über
  dieselbe Schnittstelle an, über die auch das Zertifikat kam, und legt sie in
  den Ordner, den `xcodebuild` liest. Kein Gerät, kein Anmeldefenster, kein
  Klick im Portal.

  Eine Falle steckt schon drin: **Apple filtert `filter[identifier]` als
  Präfix.** Die Abfrage nach `de.karjoth.pulsemeter` liefert auch
  `de.karjoth.pulsemeter.widget` mit — wer das erste Ergebnis nimmt, signiert
  die App mit dem Profil des Widgets. Es wird deshalb genau verglichen.

### Geändert

- **Manuelle Signierung**, `PROVISIONING_PROFILE_SPECIFIER` je Ziel über
  `$(PULSE_PROFILE_APP)` und `$(PULSE_PROFILE_WIDGET)`. Leer als Vorgabe, damit
  Simulator und CI wie bisher automatisch signieren.
- **Die Berechtigungen bleiben bei diesem Bau leer**, gesteuert über
  `$(PULSE_ENTITLEMENTS_APP)` und `$(PULSE_ENTITLEMENTS_WIDGET)`. App-Gruppe,
  iCloud und Push müssten an der App-ID im Portal freigeschaltet sein, sonst
  lehnt Apple das Profil ab. **Das ist eine bewusste Verkürzung, keine
  Nachlässigkeit:** Ohne sie läuft die App vollständig, nur das Widget bleibt
  leer und der Abgleich aus — und für beides gibt es im Code einen Rückfall,
  der genau dafür gebaut wurde. Die zwei Wochen Eigennutzung, an denen alles
  hängt, können sofort anfangen (`07-v1-plan.md`, Abschnitt 5).
- Die Ausfuhrvorgaben nennen die Profile namentlich und stehen auf `manual`.

### Nebenbei, dieselbe Fehlerklasse wie schon zweimal

Ein deutsches Anführungszeichen mit **geradem** Schlusszeichen —
`„Zertifikat anlegen"` — hat die Python-Zeichenkette beendet. Genau davor warnt
`CLAUDE.md`, und es ist das dritte Mal. `check-strings.py` sieht nur
Swift-Quellen; hier hat der Übersetzer es gefangen.

---

## 0.60.0 — 2026-08-17

**`com.pulsemeter.app` war bei Apple schon vergeben.**

Der erste TestFlight-Lauf ist gescheitert, und die Meldung ließ keinen Zweifel:
„The app identifier `com.pulsemeter.app` cannot be registered to your
development team because it is not available." Ein anderes Team hält die
Kennung. Kein Schalter hilft da — sie muss eine andere werden.

**Der Zeitpunkt ist der glücklichste, den es dafür gibt.** In App Store Connect
existiert noch keine App und kein Kauf; ab dem Moment, in dem der erste Kauf
angelegt ist, wäre dieselbe Änderung nicht mehr möglich, ohne jeden Käufer zu
verlieren (`10-sichtbarkeit.md`, Abschnitt 4).

### Geändert

- **Die Kennung heißt jetzt `de.karjoth.pulsemeter`** — an 27 Stellen in einem
  Zug: `project.yml` (App, Widget, Oberflächentests, Präfix), beide
  Berechtigungsdateien, `WidgetBridge.appGroup`,
  `ProductID.storeIdentifier`, `AccessPolicyTests`, `scripts/run.sh` und fünf
  Dokumente. Daraus folgen App-Gruppe `group.de.karjoth.pulsemeter`,
  iCloud-Container `iCloud.de.karjoth.pulsemeter` und fünf neue
  Kauf-Kennungen.

  Umgekehrte Namensschreibweise auf den Gründer statt auf eine Domäne: Wer
  `pulsemeter.de` nicht besitzt, sollte die Kennung nicht darauf bauen — genau
  daran ist die alte gescheitert.

- **`-configuration Release` beim Archivieren.** Ohne die Angabe nahm der Lauf
  `Debug`, und Xcode suchte daraufhin ein **Development**-Profil. Die zweite
  Meldung des Fehlschlags sagte das auch, nur nicht offensichtlich: „Your team
  has no devices from which to generate a provisioning profile." Für einen
  Store-Bau braucht es kein Gerät, sondern ein Verteilprofil — und das gibt es
  nur zur Release-Konfiguration.

- **`aps-environment` kommt aus `$(APS_ENVIRONMENT)`**, gesetzt je
  Konfiguration in `project.yml`: `development` normal, `production` in
  Release. Fest eingetragen wäre einer der beiden Wege immer falsch — der
  Gerätebau braucht das eine, der Store-Bau das andere.

### Was der Fehlschlag wert war

Er hat zwei Dinge gezeigt, die kein Nachdenken gezeigt hätte: dass die Kennung
belegt ist, und dass die Archivkonfiguration fehlte. **Und er hat bewiesen,
was funktioniert** — „Zertifikat einlesen" lief durch. Das PKCS#12-Bündel aus
`zertifikat.yml`, `security import`, `set-key-partition-list`: alles drei hielt
beim ersten Versuch auf echter Hardware.

---

## 0.59.1 — 2026-08-16

**Die Anleitung verlinkt jetzt, wohin sie schickt.**

„App Store Connect › Users and Access › Integrations" ist eine Wegbeschreibung.
Wer mitten in der Arbeit steckt, will keinen Weg, sondern das Ziel.

### Geändert

- **Elf direkte Verweise** in `docs/go-live-anleitung.html`: der Schlüssel bei
  App Store Connect, die Team-ID unter Membership, die Geheimnisse und das
  Token bei GitHub, die zwei Abläufe, die Zertifikatsliste, die Apps-Übersicht,
  TestFlight im App Store, Cloudflare. Alle öffnen in einem neuen Tab — sonst
  ist die Anleitung weg, gerade wenn man sie braucht.
- **Eine Sammlung am Ende**, dieselben Ziele beieinander, jedes mit dem
  Schritt daneben, zu dem es gehört.
- Verweise nach außen sind **unterstrichen und tragen einen Pfeil**. Farbe
  allein unterscheidet bei einer Rot-Grün-Schwäche nichts, und auf einem
  Telefon will man sehen, was ein Ziel ist, bevor man danach greift.

### Was dabei nicht weggefallen ist

**Die Namen der Bereiche stehen weiter im Text.** Apple und GitHub bauen ihre
Oberflächen um; ein Verweis, der ins Leere führt, lässt jemanden ratlos zurück,
wenn daneben nicht steht, wonach er suchen soll. Ein Hinweis am Ende nennt
zusätzlich die Ebene darüber.

Eine neue Prüfung im Bauskript hält fest, dass **jeder** äußere Verweis
`target="_blank"` und `rel="noopener"` trägt — 24 sind es, keiner schlampig.

---

## 0.59.0 — 2026-08-16

**Das Zertifikat wird einmal angelegt und bleibt dann liegen.**

In 0.58.0 stand die Zertifikatsgrenze noch als Unschönheit in der Anleitung:
Jeder TestFlight-Lauf startet auf einem frischen Rechner, Xcode legt dort ein
neues Signaturzertifikat an, und nach dem dritten ist Schluss. Der Gründer
wollte nicht ständig wechseln müssen — zu Recht. Eine Automatisierung, die alle
drei Läufe Handarbeit im Portal verlangt, ist keine.

### Hinzugefügt

- **`.github/workflows/zertifikat.yml`** — einmal starten, danach ein Jahr
  Ruhe. Erzeugt Schlüsselpaar und Antrag, holt das Verteilzertifikat über die
  Schnittstelle von App Store Connect, schnürt ein PKCS#12-Bündel und legt es
  als Repository-Geheimnis ab. Läuft auf Linux, weil dabei nichts gebaut wird.

- **`scripts/asc-zertifikat.py`** — der Teil, der mit Apple spricht. Zählt
  vorher den Bestand und warnt, statt zu raten: Ob die Grenze bei drei liegt,
  hängt an der Art der Mitgliedschaft, und Apple lehnt den vierten mit einer
  eindeutigeren Meldung ab, als eine geratene Regel es könnte. Für die zwei
  häufigsten Ablehnungen — Grenze erreicht, Schlüssel ohne Rechte — steht ein
  ganzer Satz da, was zu tun ist.

- **`scripts/gh-geheimnis.py`** — schreibt das Ergebnis direkt ins Repository.
  Viertausend Zeichen Base64 aus einem Protokoll abzutippen, auf einem Telefon,
  wäre keine Automatisierung; und ein privater Schlüssel, der durch die
  Zwischenablage geht, liegt danach in der Zwischenablage. GitHub nimmt
  Geheimnisse ohnehin nur **versiegelt** entgegen — der Klartext verlässt den
  Lauf nie.

- **`testflight.yml` liest das Zertifikat ein**, wenn eines hinterlegt ist, und
  legt sonst weiter selbst eines an. Eigener Schlüsselbund, nicht der
  Anmeldebund. Dazu die zwei Zeilen, ohne die es klemmt:
  `set-key-partition-list`, sonst fragt `codesign` nach einem Kennwort und
  wartet bis zur Zeitgrenze, und `-legacy` beim Schnüren, weil OpenSSL 3 sonst
  ein Format erzeugt, das der Schlüsselbund von macOS je nach Version nicht
  öffnet — mit der Meldung „MAC verification failed", die nach falschem
  Kennwort aussieht und keins ist.

### Geprüft, nicht behauptet

Die ganze Kette lief hier durch, mit einem selbstsignierten Zertifikat
anstelle von Apples: Antrag erzeugen, DER einlesen, PKCS#12 schnüren, mit dem
Kennwort wieder öffnen — und mit einem falschen Kennwort scheitern. Die
Versiegelung für GitHub wurde gegen ein selbst erzeugtes Schlüsselpaar geprüft:
3.356 Zeichen hinein, 4.540 versiegelt, entsiegelt identisch.

Was hier **nicht** prüfbar war: der Aufruf bei Apple und `security import` auf
einem macOS-Läufer.

### Ein Zugeständnis

Damit der Lauf die Geheimnisse selbst schreiben darf, braucht er ein
Personal Access Token als `GH_PAT` — fein granuliert, nur dieses Repository,
nur „Secrets: Read and write". Wer das nicht vergeben will, bekommt die Werte
als Artefakt und trägt sie von Hand ein; der Ablauf sagt das dann auch. Ein
Token mit Schreibrecht auf Geheimnisse ist nicht nichts, und diese Wahl gehört
dem Gründer, nicht mir.

---

## 0.58.0 — 2026-08-16

**Es geht doch ohne eigenen Mac. Ich hatte das zu schnell verneint.**

Auf die Frage, ob das nicht auch vom Telefon aus ginge, war meine erste
Antwort im Kern „nein, iOS-Apps brauchen Xcode". Das stimmt — und ist trotzdem
die falsche Auskunft, denn **dieses Projekt hat längst einen Mac**: `ci.yml`
baut die App bei jedem Push auf `macos-15`. Gefehlt haben nur zwei Dinge, und
beide gehen headless: signieren und hochladen.

### Hinzugefügt

- **`.github/workflows/testflight.yml`** — baut, signiert und lädt nach
  TestFlight. Gestartet über Actions › Run workflow, also mit einem Knopf im
  Browser; das geht auch vom Telefon. Zurück kommt die App über die
  TestFlight-App aufs Gerät. **Kein Kabel, kein Xcode, kein Mac.**

  Der Kern ist `-allowProvisioningUpdates` zusammen mit einem
  App-Store-Connect-Schlüssel statt eines Anmeldefensters: Xcode legt App-ID,
  App-Gruppe, iCloud-Container, Zertifikat und Profil selbst an.

- **Vier Schritte A bis D** in `docs/go-live-anleitung.html`, plus ein Abzweig
  direkt unter dem Vorspann — die Frage „habe ich überhaupt einen Mac" gehört
  vor den ersten Schritt und nicht auf halbe Strecke.

### Drei Fallen, die schon eingebaut sind

- **Die Zugangsprüfung steht als erster Schritt**, nicht als letzter. Fehlt
  eines der vier Geheimnisse, sagt der Lauf das nach zehn Sekunden mit Namen.
  Sonst liefe er zwanzig Minuten und scheiterte an einer `altool`-Meldung, die
  nicht verrät, welches fehlt.
- **Die Buildnummer kommt aus `github.run_number`.** App Store Connect nimmt
  jede Nummer nur einmal an; zweimal `1` hochzuladen scheitert im allerletzten
  Schritt.
- **Nach drei, vier Läufen ist die Zertifikatsgrenze erreicht.** Jeder Lauf
  startet auf einem frischen Rechner und legt dafür ein neues Verteilzertifikat
  an; erlaubt sind drei. Das ist eine echte Unschönheit dieses Weges und steht
  deshalb in der Anleitung, samt der Stelle im Portal, an der man die alten
  widerruft.

### Was der Weg kostet

Zwanzig Minuten je Bau statt zwei, und danach prüft Apple noch einmal fünf bis
dreißig Minuten. `scripts/aufs-handy.sh` bleibt der schnellere Weg, wenn ein
Mac und ein Kabel dastehen. Er ist nur eben keine Voraussetzung mehr.

---

## 0.57.0 — 2026-08-16

**Eine Anleitung zum Abarbeiten, nicht zum Nachschlagen.**

`07-v1-plan.md` begründet, warum die Reihenfolge so ist. Wer am Mac sitzt und
das Telefon in der Hand hat, braucht das nicht — er braucht den nächsten
Befehl.

### Hinzugefügt

- **`docs/go-live-anleitung.html`** — elf Schritte, in vier Abschnitten nach
  dem, was gerade dran ist: heute am Mac, diese Woche nebenher, eine ruhige
  Stunde, zum Schluss. Je Schritt ein Befehl zum Kopieren, eine Zeitangabe und
  — wo es erfahrungsgemäß hakt — was dann zu tun ist.

  **Die Ortsmarke ist die eigentliche Auskunft:** Terminal, iPhone oder
  Browser. Der Aufwand steckt nicht in den Befehlen, sondern im Wechsel
  dazwischen, und wer weiß, dass die nächsten drei Schritte alle im Browser
  passieren, macht sie am Stück.

  Nach Schritt 4 steht ausdrücklich „hier kannst du aufhören": Die zwei Wochen
  Eigennutzung laufen dann schon, alles Weitere kann warten. Das ist der
  Unterschied zwischen einer Liste, die man abarbeitet, und einer, vor der man
  zurückschreckt.

  Farben, Maße und Ton kommen aus `docs/website/stil.css` — es sollen nicht
  zwei Gestaltungen nebeneinanderstehen. In sich geschlossen, keine fremde
  Anfrage, hell und dunkel, ab 320 Pixel.

### Zwei Fehler beim Bauen, beide gemessen statt geraten

- **172 Pixel Überlauf bei 320 Pixel Breite.** Ein Grid-Element steht auf
  `min-width: auto` und schrumpft nicht unter seinen Inhalt; die langen
  Produktkennungen im Befehlsblock zogen die Spalte auf 492 Pixel. Das
  `overflow-x: auto` am Block griff nie, weil dort gar nichts überlief.
- **Danach noch 10 Pixel.** `docs/website/datenschutz.html` im Fließtext — ein
  Pfad ohne Leerzeichen bricht nirgends um. `overflow-wrap: anywhere`.

Beide Male hat erst das Ausmessen der Elementkanten gesagt, was los war. Ein
zweiter Blick auf den Quelltext hätte weder das eine noch das andere gefunden.

---

## 0.56.0 — 2026-08-16

**Alles, was sich automatisieren lässt, läuft jetzt aus einem Befehl.**

Auf „ich will dass das alles automatisiert von dir passiert": Drei Dinge kann
kein Skript — das Programm kaufen, die Käufe in App Store Connect anlegen und
die App zwei Wochen benutzen. Der Rest ist jetzt Code, und der Weg durchs
Entwicklerportal fällt ganz weg.

### Hinzugefügt

- **`scripts/go-live.sh`** — die Kette aus `07-v1-plan.md` Abschnitt 5, in
  einem Befehl, jeder Schritt einzeln geprüft. Hält beim ersten echten Problem
  an und sagt, was zu tun ist, statt weiterzulaufen. `--pruefen` sieht nur
  nach. Läuft unter Linux so weit, wie es ohne Xcode geht, und benennt den
  Rest.

  Die nützlichste Prüfung darin ist die kleinste: **Die App-Gruppe steht an
  drei Stellen** — `WidgetBridge.swift` und die zwei Berechtigungsdateien —
  und muss überall gleich lauten. Läuft eine weg, bleibt das Widget dauerhaft
  leer, ohne Fehlermeldung und ohne Absturz. Gegengeprüft.

- **`App/PulseMeter.entitlements`** und **`Widget/PulseWidget.entitlements`**.
  App: App-Gruppe, iCloud-Container, CloudKit — und `aps-environment`, weil
  SwiftData Änderungen aus iCloud über eine stille Mitteilung meldet. Ohne die
  gleicht die App nur beim Start ab, und das zweite Gerät zeigt tagelang alte
  Zahlen. Das ist die eine Berechtigung über die zwei aus `11-sicherheit.md`
  hinaus; sie ist dort jetzt begründet. Widget: nur die App-Gruppe.

  **Der Gang ins Entwicklerportal entfällt damit.**
  `-allowProvisioningUpdates` in `aufs-handy.sh` registriert App-ID,
  App-Gruppe und iCloud-Container beim ersten Bau selbst.

- **`App/StoreKitGateway.swift`** — der Kauf, hinter dem Protokoll, das seit
  0.35.0 dasteht. Fünf Produkte laden, kaufen, wiederherstellen, Preise aus
  dem Store, und ein Beobachter auf `Transaction.updates` für Käufe, die
  woanders passiert sind.

- **`Purchase.synchronise(with:)`** — und das ist der Punkt, an dem es hätte
  falsch werden können. `apply(_:)` **legt zusammen**, weil nach einem
  einzelnen Kauf nur das eben Bestätigte zurückkommt und der Nutzer sonst bei
  jedem weiteren Kauf alle vorherigen verlöre. Der Abgleich mit
  `Transaction.currentEntitlements` muss das Gegenteil tun und **ersetzen**:
  Dort steht der vollständige Bestand, und was fehlt, fehlt mit Grund. Wer
  hier zusammenlegt, verschenkt dauerhaft, was einmal erstattet wurde
  (`11-sicherheit.md`, Abschnitt 5). Startschalter gewinnen weiterhin, damit
  Bildschirmfotos einen festen Zustand zeigen.

### Geändert

- **iCloud ist an — in drei Stufen, nicht als Schalter.** `cloudKit: true`
  einfach zu setzen wäre falsch gewesen: Im Simulator und in der CI gibt es
  keine Berechtigung, der Aufbau schlüge fehl, und die alte zweite Stufe fiel
  auf einen **flüchtigen** Speicher zurück. Die App liefe und würde nichts
  sichern; jede Oberflächenprüfung, die eine Ablesung einträgt, wäre rot, und
  der Grund stünde nirgends. Die zweite Stufe ist jetzt derselbe Speicher ohne
  Abgleich.
- **`PurchaseGateway` ist `@MainActor`.** Zwei der vier Mitglieder sind
  synchron, weil eine Ansicht sie beim Zeichnen fragt, und beim Zeichnen gibt
  es kein `await`.
- **Die Berechtigungen stehen je Ziel in `project.yml`**, nicht auf der
  Kommandozeile: Eine Bauvorgabe dort gilt für alle Ziele auf einmal, und das
  Widget bekäme die iCloud-Berechtigung der App, die seine Kennung nicht hat.

### Was hier nicht geprüft werden konnte

**Unter Linux lief kein Compiler über diese Dateien** — nur `swiftc -parse`,
und das prüft die Form, nicht die Namen. `StoreKitGateway` ruft eine
Schnittstelle auf, die es hier nicht gibt. Der erste macOS-Lauf ist damit die
erste echte Übersetzung, und die wahrscheinlichsten Stellen stehen in der
Nachschau: die `@MainActor`-Umstellung des Protokolls, der Beobachter im
Konstruktor und die Berechtigungen je Ziel im Simulatorbau.

---

## 0.55.0 — 2026-08-16

**Das Privacy-Manifest ist da — der einzige Pflichtpunkt, der nie am
Developer Program hing.**

Er stand seit Mai in der Liste und wartete hinter dem Engpass, obwohl er nicht
dahinter gehört: Eine Plist im Bündel braucht kein Programm.

### Hinzugefügt

- **`App/PrivacyInfo.xcprivacy`** und **`Widget/PrivacyInfo.xcprivacy`**. Zwei
  Dateien, weil Apple je Bündel liest — eine Erweiterung ist nicht vom Manifest
  der App abgedeckt.

  Inhalt der App: kein Tracking, keine Tracking-Domänen, keine erfassten
  Daten. Als einzige begründungspflichtige Schnittstelle `UserDefaults` mit
  Grund **CA92.1** — Zugriff nur auf die Voreinstellungen dieser App, für den
  Kaufzustand in `Purchase.swift`. Nicht `1C8F.1`: Das gälte für eine
  App-Gruppe, und die wird dafür nicht benutzt. Der Kommentar in der Datei
  sagt, wann das zu wechseln ist.

  Das Widget deklariert **keine** solche Schnittstelle, und das ist
  nachgesehen: Es liest über `WidgetBridge` eine Datei, und
  `FileManager.containerURL` gehört nicht dazu.

- **Neunte Prüfung in `scripts/check-sicherheit.sh`.** Sie liest die beiden
  Manifeste als Plist und verlangt: gültiges Format, `NSPrivacyTracking`
  falsch, keine Tracking-Domänen, keine erfassten Daten, alle vier Schlüssel
  vorhanden.

  **Warum den Inhalt und nicht die Anwesenheit.** Der teure Fehler ist nicht
  das fehlende Manifest — das meldet Apple beim Hochladen. Teuer ist das
  widersprüchliche: Manifest und Fragebogen sagen Verschiedenes, das fällt
  erst in der Prüfung auf, und dann ist eine Runde weg.

  Gegengeprüft: einmal mit `NSPrivacyCollectedDataTypeDeviceID` im Manifest,
  einmal mit einer abgeschnittenen Plist. Beide Male hat sie angeschlagen.

### Was bewusst **nicht** dabei ist

**Die `.entitlements`.** Sie sind der nächste Punkt und werden trotzdem hier
nicht angelegt: Eine Berechtigungsdatei, die auf eine im Entwicklerportal noch
nicht angelegte Kennung zeigt, lässt die Signierung scheitern — und die
Fehlermeldung sagt nicht, welche der drei Kennungen fehlt. Sie gehören in
denselben Arbeitsgang wie das Anlegen von App-ID, App-Gruppe und
iCloud-Container, auf einem Rechner, der danach sofort bauen kann.

### Geändert

- **`docs/07-v1-plan.md`**: Die Reihenfolge nach der Freischaltung ist jetzt
  begründet und nicht nur nummeriert. Kennungen anlegen kommt vor allem
  anderen; **die App aufs Telefon kommt vor CloudKit und StoreKit**, weil die
  zwei Wochen Eigennutzung erst dann anfangen können und die beiden anderen
  zusammen eine Woche dauern.
- `docs/09-appstore.md` und `docs/11-sicherheit.md` führen den Punkt als
  erledigt, mit dem einen Rest: ob die Datei im gebauten Bündel landet, zeigt
  erst der Gerätebau.

---

## 0.54.1 — 2026-08-16

**Ein verlorener Tipp, zum vierten Mal — und diesmal an einer Stelle, die nie
angefasst wurde.**

Der Lauf zu 0.53.0 ist rot geworden: `testAddingAMeterFromTheMetersTab` mit
„Das Namensfeld fehlt". 0.53.0 hat **keine einzige Swift-Zeile** geändert — nur
Dokumente, die Website und ein Shell-Skript. Dieselbe App war eine Stunde
vorher grün. Es war also kein Rückschritt, sondern derselbe Wackler wie in
0.34.0 und 0.36.0: Der Tipp auf „Zähler hinzufügen" ging unter Last verloren,
das Blatt kam nie, und das Feld fehlte nicht — es war nicht da.

### Behoben

- **Neuer Helfer `oeffne(_:bis:in:_:)`** in `AppUITests/LaunchTests.swift`:
  tippen, nachsehen, ob der Anker da ist, sonst noch einmal tippen. Das ist
  genau die Lehre, die seit 0.36.1 für die Tab-Leiste im Code steht — sie galt
  nur dort, weil dort der erste Fehlschlag war. Jetzt gilt sie auch fürs
  Öffnen eines Blatts.
- **Zwei Aufrufstellen** benutzen ihn: `testAddingAMeterFromTheMetersTab` und
  `testFirstMeterThenFirstReadingThenConsumption`. Beide griffen vorher direkt
  aufs Namensfeld.

Der Anker ist bewusst die Navigationsleiste „Neuer Zähler" und **nicht** das
Namensfeld: Das Feld ist die Aussage dieser Tests. Wäre es zugleich die
Bedingung fürs Wiederholen, prüfte sich der Test selbst.

### Warum nicht einfach länger warten

Weil das in 0.34.1 schon versucht wurde — alle Wartezeiten von fünf auf zehn
Sekunden — und es danach wieder fiel. Ein Element, das nicht existiert, weil
der Schirm gar nicht offen ist, erscheint auch nach einer Minute nicht. Länger
warten kostet nur Zeit und findet nichts.

---

## 0.54.0 — 2026-08-16

**Der Go-Live-Plan stand noch auf dem Stand vom 10. August.**

Auf die Frage „was fehlt noch für go live" war die ehrliche erste Antwort: Der
Plan weiß es selbst nicht mehr. Dort stand „App-Store-Material: nicht
angefangen" — geschrieben, bevor `09-appstore.md`, die Website, die
Bildschirmfotos und die Sicherheitsprüfung existierten. Ein Plan, der die
eigene Arbeit nicht kennt, führt in die falsche Reihenfolge.

### Geändert

- **`docs/07-v1-plan.md`** neu am Code nachgesehen, nicht fortgeschrieben.
  Sechs Punkte fallen weg, keiner kommt dazu: Icon und Asset-Katalog,
  App-Store-Texte, Bildschirmfotos im Pflichtmaß, Datenschutzerklärung und
  Support-Seite als Text, die Sicherheitsprüfung.
- **Die Reihenfolge ist geteilt** in „vor dem Programm" und „danach". Zwei
  Punkte warten auf niemanden: die Veröffentlichung der Website (die
  Datenschutz-URL ist ein Pflichtfeld in App Store Connect) und
  `PrivacyInfo.xcprivacy` — eine Plist im Bündel, die kein Programm braucht.
  Beide standen bisher hinter dem Engpass, obwohl sie nicht dahinter gehören.
- **„Die App benutzen" steht jetzt vor StoreKit**, nicht daneben. Sie hat
  bisher am meisten gefunden, und sie braucht das Telefon, nicht den Kauf.
- **Der Zeitrahmen** geht von vier bis sechs auf **drei bis fünf Wochen ab
  Freischaltung** — das Material fällt als Engpass weg. Der Vorbehalt bleibt
  wörtlich derselbe: Die App lief noch nie auf einem echten Gerät.
- **„Was am meisten unterschätzt wird"** ist nicht mehr das Material, sondern
  der **iCloud-Abgleich**. Er ist nie gelaufen, trägt laut ADR-002 den
  Einmalkauf, und eine SwiftData-Schemamigration über CloudKit ist keine
  Einstellung, sondern eine eigene Testrunde.

---

## 0.53.0 — 2026-08-16

**Das Datenschutzversprechen steht jetzt vorn — und es ist geprüft.**

Der Gründer: „wichtig ist mir auch dass rüber kommt, dass keine daten erhoben
werden […] stelle das sicher dass wir das auch wirklich machen wenn wir das
versprechen." Der zweite Teil ist der wichtigere, und deshalb kam er zuerst.

### Geprüft, bevor etwas versprochen wurde

Die Zusagen halten. Nachgesehen, nicht angenommen:

- **Kein Netzverkehr, keine fremden Pakete, keine Protokollausgabe** — die
  bestehenden Prüfungen greifen und sind grün.
- **Der Export hängt an keinem Kauf.** `ProductID` kennt keinen Eintrag dafür,
  `AccessPolicy.canUse` gibt immer `true` zurück, die Ausgabezeile in
  `HistoryView` ist an keine Berechtigung gebunden, und `AccessPolicyTests`
  hält beides mit `testExportIsNeverForSale` fest.
- **iCloud nutzt `.automatic`**, also die private Datenbank des Nutzers.

### Hinzugefügt

- **Zwei neue Prüfungen in `scripts/check-sicherheit.sh`** (jetzt acht):
  - **Kein Analyse-, Werbe- oder Absturzberichtsbaustein** —
    `AppTrackingTransparency`, `AdSupport`, `SKAdNetwork`, Firebase, Sentry,
    Mixpanel, Amplitude, Bugsnag, Crashlytics, TelemetryDeck, PostHog.
  - **iCloud nur privat** — `cloudKitDatabase` darf nie `.public` oder
    `.shared` sein.

  Beide sind **gegengeprüft**: `import Sentry` und `cloudKitDatabase: .public`
  wurden absichtlich eingebaut, beide Prüfungen schlugen an, danach zurück.
  Eine Prüfung, die nie ausschlägt, beweist nichts.

### Geändert

- **Die Startseite** sagt es jetzt zweimal. Unter den Knöpfen drei Zusagen
  (kein Konto, keine Werbung und kein Tracking, deine Zahlen bleiben bei dir),
  und weiter unten ein eigener Abschnitt mit sechs Karten: kein Konto, keine
  Server, kein Tracking, deine eigene iCloud, Export dauerhaft kostenlos,
  Löschen heißt gelöscht. Die Überschrift heißt „Wir sehen deine Zählerstände
  nicht. Nie." — nicht „Datenschutz".
- **Der Absatz nennt, warum man das glauben kann:** dass ein Skript im
  Quelltext bei jeder Änderung mitprüft, und was es prüft.
- **`docs/09-appstore.md`**: „Keine Daten erfasst" — die Kennzeichnung des
  Stores — steht jetzt in der Beschreibung, dazu „Löschen heißt gelöscht".
  3.844 von 4.000 Zeichen.
- **`docs/11-sicherheit.md`** und die README-Tabelle führen die zwei neuen
  Prüfungen.

### Gelernt

Ein Versprechen auf einer Website ist eine Aussage über den Quelltext. Wer es
schreibt, ohne nachzusehen, hat geraten — und ein Absturzmelder wird nicht aus
Böswilligkeit eingebaut, sondern weil er nützlich ist. Genau deshalb gehört
jede solche Zusage an eine Prüfung, die den Tag überlebt, an dem sie
geschrieben wurde.

---

## 0.52.0 — 2026-08-16

**Die Startseite erzählt nicht mehr, wie die Eingabe aussieht.**

Rückmeldung des Gründers: „das interessiert user nicht." Zu Recht. Dass Ziffern
von rechts einlaufen und Nachkommastellen rot bleiben, ist eine
Gestaltungsentscheidung — für den, der die App noch nicht hat, ist es nichts.
Auf einer Produktseite steht, was jemand davon hat, nicht wie es innen gebaut
ist.

### Geändert

- **`docs/website/index.html` neu aufgebaut.** Reihenfolge jetzt Überblick →
  Kosten → Erfassen → besondere Fälle → Daten → Preise: erst der Nutzen, dann
  der Weg dorthin. Jeder der drei großen Abschnitte hat eine Liste mit drei
  belegbaren Punkten statt einer Beschreibung der Oberfläche.
  - **Überblick:** Vergleich auf gleicher Grundlage, gekennzeichnete
    Schätzungen, jede Zahl antippbar.
  - **Kosten:** Hochrechnung, die den Winter kennt; Abschlagsvergleich mit
    Betrag; Preiswechsel getrennt gerechnet.
  - **Erfassen:** Der Punkt ist die Prüfung beim Eintippen, nicht das Aussehen
    des Feldes — ein Wert unter dem letzten Stand oder weit über dem Üblichen
    wird hinterfragt, solange man noch am Zähler steht.
- **Zwei neue Karten** bei den besonderen Fällen: **Zählerüberlauf** (ein
  sechsstelliger Zähler fängt wieder bei null an) und **Heizperiode statt
  Kalenderjahr**. Beides rechnet der Kern seit Langem, und beides stand
  nirgends. Dafür sind „Erinnerungen" und „Bericht und Export" aus dem Raster
  heraus — sie stehen jetzt dort, wo sie hingehören.
- **Der Abschnitt „Datenschutz" heißt „Deine Daten"** und nennt konkret, was
  herauskommt: Tabelle, PDF-Bericht, Abgleich über die eigene iCloud.
- **Der Vorspann** sagt in einem Satz, was die App führt und was sie zeigt.
- **`docs/09-appstore.md`**: derselbe Absatz dort ebenso. Die Beschreibung
  liegt jetzt bei 3.612 von 4.000 Zeichen.

Nichts davon ist eine neue Behauptung: Jeder Punkt hat seine Entsprechung in
`PulseCore` — `ConsumptionEngine.plausibility`, `ForecastEngine`,
`PeriodEngine`, die Überlaufbehandlung in `ConsumptionResult`.

---

## 0.51.1 — 2026-08-16

**Der Umsatzsteuer-Abschnitt ist raus statt leer.**

Vom Gründer bestätigt: Er hat keine Umsatzsteuer-Identifikationsnummer. § 5 DDG
verlangt sie nur, *soweit vorhanden* — also gehört dort nichts hin, und schon
gar keine leere Zeile.

### Entfernt

- **Der Abschnitt „Umsatzsteuer"** in `docs/website/impressum.html`, samt des
  Platzhalters `[USt-IdNr. eintragen]`. An seiner Stelle steht ein Kommentar,
  der begründet, warum dort nichts steht — sonst trägt die nächste Sitzung
  wieder etwas Plausibles ein. Genau so ist bis 0.49.0 „Kleinunternehmer nach
  § 19 UStG" hineingeraten.

### Geändert

- **`docs/website/EINTRAGEN.md`**: Der Punkt wandert von „offen" nach
  „erledigt", mit dem Vermerk, dass eine spätere USt-IdNr. als eigener
  Abschnitt zurückkommt. Offen ist damit nur noch der Name des Hosters.
- Der verbliebene Platzhalter heißt jetzt `PLATZHALTER 1 von 1`.

Auf die Preise wirkt sich nichts aus: Bei App-Verkäufen in der EU ist Apple
der Verkäufer gegenüber dem Kunden und führt die Umsatzsteuer ab.

---

## 0.51.0 — 2026-08-16

**Auf der Website stand noch der alte Zähler.**

Die Ziffernwalzen sind seit 0.46.0 weg, die Bilder auf der Startseite zeigten
sie trotzdem — sie stammten aus einem Lauf davor. Und weil die Bilder alt
waren, war es der Text daneben auch: Er beschrieb ein Zählwerk an der Wand,
das es in der App nicht mehr gibt. Dieselbe Beschreibung stand außerdem noch
in der App-Store-Fassung. Vom Nutzer bemerkt, nicht von einer Prüfung.

### Geändert

- **Alle sechs Bilder** unter `docs/website/bilder/` neu aus dem Zweig
  `screenshots` geholt (Stand 03fc1eb). Die Erfassung zeigt jetzt das, was die
  App tatsächlich anzeigt: `00.000,000`, blasse Stellen für das, was noch
  fehlt, rote Nachkommastellen und die Schreibmarke.
- **Der Text auf der Startseite** und beide Bildbeschreibungen beschreiben die
  Eingabe von rechts nach links statt der Walzen.
- **`docs/09-appstore.md`**: derselbe Satz in der Beschreibung ersetzt. Die
  Beschreibung liegt damit bei 3.633 von 4.000 Zeichen.

### Gelernt

Ein Screenshot altert lautlos. Er wird nicht rot, er bricht nichts, und je
länger er liegt, desto selbstverständlicher sieht er aus. Der Text daneben
altert mit — wer die Bilder tauscht, muss die Sätze mitlesen, sonst beschreibt
die Seite weiter ein Gerät, das niemand mehr sieht.

---

## 0.50.0 — 2026-08-16

**Die Website beantwortet jetzt Fragen, die Leute wirklich eintippen.**

Auszeichnungen sind schnell gesetzt und bringen für sich genommen wenig.
Gefunden wird eine Seite, weil sie eine Frage beantwortet — und solche Seiten
gab es hier bisher nicht. Beides ist jetzt da.

### Hinzugefügt

- **Zwei Antwortseiten**, genau auf die Suchabsichten aus
  `10-sichtbarkeit.md`, Abschnitt 7:
  - `gas-in-kwh.html` — „Kubikmeter in Kilowattstunden umrechnen". Mit der
    Formel, einem Beispiel zum Nachrechnen (250 m³ → 2.702 kWh) und den drei
    Fehlern, die dabei am häufigsten passieren. Der erste davon ist die
    Faustformel „mal zehn", die je nach Gasqualität um mehrere Prozent
    danebenliegt.
  - `abschlag-zu-hoch.html` — „Abschlag zu hoch? So rechnest du es nach".
    (Jahresverbrauch × Arbeitspreis + Grundpreis) ÷ 12, mit einem Beispiel, bei
    dem 130 statt 91 € im Monat rund 470 € im Jahr vorstrecken.
  Beide sind von der Hilfeseite und aus dem Fuß der Startseite verlinkt — eine
  Seite, auf die nichts zeigt, findet weder Mensch noch Suchmaschine.
- `robots.txt` und `sitemap.xml` mit fünf Adressen. Das Impressum steht
  bewusst **nicht** drin: Es trägt `noindex` und soll erreichbar sein, nicht
  auffindbar. Eine Adresse anzumelden und gleichzeitig auszuschließen wäre ein
  widersprüchliches Signal.
- Open Graph und Twitter Cards auf allen Seiten — nicht fürs Ranking, sondern
  damit ein geteilter Link nicht als nackte Adresse ankommt.
- Ein JSON-LD-Block auf der Startseite (`SoftwareApplication`), der sagt, was
  das Ding ist, für welches System und in welcher Sprache.

### Behoben

- **Der Namensraum der Sitemap war falsch.** Dort stand `sitemap.org` statt
  `sitemaps.org` — mit s. Google hätte die Datei stillschweigend verworfen, und
  wir hätten sie für erledigt gehalten. Gefunden beim Nachprüfen mit einem
  XML-Parser, nicht mit dem Auge. Eine Prüfung hält den Namensraum jetzt fest.

### Geändert

- `scripts/domain-setzen.sh` stellt jetzt auch `og:url`, `og:image`, die
  JSON-LD-Adresse sowie `robots.txt` und `sitemap.xml` um. Ohne das wären nach
  einem Domainwechsel genau die Dateien stehen geblieben, die eine Suchmaschine
  als Erstes liest. Gegengeprüft: einmal auf `pulsemeter.de` und zurück, alle
  Stellen wandern mit.
- Die Prüfung deckt jetzt **sechs** Seiten ab statt vier und vergleicht die
  Adresse in `robots.txt` und `sitemap.xml` gegen die der Seiten.

_Die Wirkung ist **nicht gemessen** und kann es vor der Veröffentlichung auch
nicht sein. Was hier steht, ist die Umsetzung der Wette aus
`10-sichtbarkeit.md`; nachprüfbar wird sie vier Wochen nach dem Onlinegehen
über Impressionen und Seitenaufrufe._

---

## 0.49.0 — 2026-08-16

**Im Impressum stand eine Behauptung, die niemand aufgestellt hatte.**

„Kleinunternehmer im Sinne von § 19 Umsatzsteuergesetz" — ich hatte das
geschrieben, weil es bei einem Einzelentwickler plausibel klingt. Der Gründer
hat am 16. August bestätigt, dass es **nicht** zutrifft. Eine falsche Angabe
zur Umsatzsteuer im Impressum ist kein Schönheitsfehler.

### Behoben

- Der Satz ist ersatzlos raus. An seiner Stelle steht ein Platzhalter für die
  Umsatzsteuer-Identifikationsnummer, die § 5 DDG **soweit vorhanden** verlangt.
- Die Startseite sagte „Bald im App Store". Das ist eine Absicht, keine
  Tatsache. Jetzt: „Die App ist noch nicht im App Store."
- Auf der Preisliste steht jetzt dabei, dass sich noch nichts kaufen lässt und
  die Beträge die **geplanten** Preise sind. Preise für ein Produkt, das man
  nicht erwerben kann, sind sonst eine stillschweigende Zusage.
- Der Stand der Datenschutzerklärung ist auf den 16. August gesetzt — er stand
  auf dem 14., obwohl der Text seither dreimal geändert wurde.

### Hinzugefügt

- **Eine Regel in `CLAUDE.md`:** Was über den Gründer, sein Gewerbe, seine
  Anschrift oder seine Zahlen behauptet wird, muss von ihm bestätigt sein.
  Sonst wird es weggelassen — ein fehlender Absatz ist harmlos, ein falscher
  nicht — oder es steht als markierter Platzhalter da. In `docs/` darf eine
  Annahme stehen, wenn sie als solche gekennzeichnet ist. Rechtstexte sind
  keine Textsorte, in der sich etwas plausibel ergänzen lässt.
- Eine Prüfung dazu: **Jede eckige Klammer im sichtbaren Text braucht einen
  `PLATZHALTER`-Kommentar.** Ohne sie könnte `[USt-IdNr. eintragen]` online
  gehen, weil der Kommentar beim Bearbeiten verlorenging und die Zählung dann
  auf null steht.

### Nachgetragen

- Zur Umsatzsteuer und den Preisen, als überprüfbare Tatsache statt als
  Vermutung: Bei App-Verkäufen in der EU ist **Apple der Verkäufer** gegenüber
  dem Kunden und führt die Umsatzsteuer ab. Die Beträge in
  `04-monetarisierung.md` sind das, was der Kunde zahlt, und bleiben es —
  unabhängig davon, was im Impressum steht.

_Website-Prüfungen erweitert, 94 Prüfungen des Klick-Dummys, 198 Tests in
PulseCore, 6 Sicherheitsprüfungen — alle grün._

---

## 0.48.3 — 2026-08-16

**Im Impressum stand ein Kommentarrest als Text.**

### Behoben

- Beim Entfernen des Platzhalters in 0.48.2 blieb die zweite Zeile eines
  zweizeiligen HTML-Kommentars stehen — ein `-->` ohne Anfang. Der Browser
  zeigt so etwas als **Text** an: Über der Anschrift stand „Ohne ladungsfähige
  Anschrift darf diese Seite nicht online gehen. -->", mitten im Impressum.
  Genau auf der Seite, die Vertrauen herstellen soll.
- Keine der 231 Prüfungen sah es. Überschrift, Verweise, Überlauf, fremde
  Anfragen — alles war in Ordnung. Deshalb gibt es jetzt eine 232.: **Die
  Kommentarzeichen jeder Seite müssen paarweise auftreten.** Sie hätte den
  Fehler im selben Lauf gefangen, in dem er entstand.

_Gefunden beim Nachsehen des eigenen Handgriffs, nicht durch eine Prüfung — und
das ist der Grund, warum es die neue Prüfung jetzt gibt. 232 Website-Prüfungen,
94 Prüfungen des Klick-Dummys, 198 Tests in PulseCore, 6 Sicherheitsprüfungen._

---

## 0.48.2 — 2026-08-16

**Die Anschrift steht. Von den vier Platzhaltern ist noch einer übrig — und
der wartet auf Cloudflare, nicht auf eine Entscheidung.**

### Geändert

- Impressum und Datenschutzerklärung tragen Name und ladungsfähige Anschrift,
  an beiden Stellen wortgleich. Damit ist die Seite in dem Punkt vollständig,
  an dem eine deutsche Website sonst abmahnfähig wäre.
- `docs/website/EINTRAGEN.md` neu gefasst: Was erledigt ist, steht als
  erledigt da; offen ist nur noch der Name des Hosters in Abschnitt 7 der
  Datenschutzerklärung. Sobald Cloudflare Pages steht, sind dort die eckigen
  Klammern zu entfernen — und dann prüft
  `PULSE_WEBSITE_LIVE=1 node scripts/check-website.mjs` als **Fehlschlag**,
  ob wirklich keiner mehr offen ist.

### Offen und ausdrücklich vermerkt

- Im Impressum steht „Kleinunternehmer im Sinne von § 19 Umsatzsteuergesetz".
  Das ist eine **Annahme**, keine geprüfte Angabe. Trifft sie nicht zu, gehört
  dort die Umsatzsteuer-Identifikationsnummer hin — und es betrifft dann auch
  die Preise in `04-monetarisierung.md`, die als Bruttopreise gedacht sind.

_231 Website-Prüfungen, 94 Prüfungen des Klick-Dummys, 198 Tests in PulseCore,
6 Sicherheitsprüfungen — alle grün._

---

## 0.48.1 — 2026-08-15

**Die Kontaktadresse steht. Von drei offenen Stellen ist eine weg.**

### Geändert

- `geschult-atome.6r@icloud.com` ist auf der Hilfeseite, im Impressum und in
  der Datenschutzerklärung eingetragen — eine Adresse aus Apples
  „E-Mail-Adresse verbergen". Sie leitet weiter, hält die private Adresse aus
  dem öffentlichen Impressum und lässt sich abschalten, falls Werbung darüber
  kommt.
- Die Platzhalter sind neu gezählt: `n von 3` statt `n von 4`. Offen bleiben
  die Anschrift im Impressum, dieselbe Anschrift in der Datenschutzerklärung —
  sie **müssen** übereinstimmen, sonst fällt es genau dann auf, wenn es
  unangenehm ist — und der Name des Hosters, sobald Cloudflare Pages steht.

_231 Website-Prüfungen, 94 Prüfungen des Klick-Dummys, 198 Tests in PulseCore,
6 Sicherheitsprüfungen — alle grün. Ohne Anschrift darf die Seite weiterhin
nicht online: Ein Impressum ohne ladungsfähige Anschrift ist abmahnfähig._

---

## 0.48.0 — 2026-08-15

**Die Website bekommt erst einmal eine kostenlose Adresse — und der Wechsel
kostet später einen Befehl.**

Der Gründer will mit `pulsemeter.pages.dev` anfangen statt mit einer eigenen
Domain. Vernünftig, solange die Entscheidung umkehrbar bleibt: Die Adresse
steht in vier `canonical`-Zeilen, und eine **halb** umgestellte Website ist
schlimmer als eine mit der falschen Adresse. Suchmaschinen halten `canonical`
für die Wahrheit und werfen weg, was auf eine fremde Adresse zeigt.

### Hinzugefügt

- `scripts/domain-setzen.sh` — setzt alle vier Seiten in einem Zug um, zeigt
  ohne Argument nur an, was eingetragen ist, und **weigert sich**, wenn die
  Seiten schon auseinanderlaufen. Ersetzt wird ausschließlich innerhalb der
  `canonical`-Zeilen; ein stumpfes Suchen und Ersetzen über die ganze Datei
  träfe auch Fließtext.
- Eine Prüfung in `check-website.mjs`: Alle Seiten müssen auf **dieselbe**
  Adresse zeigen. Sie merkt, wenn es doch jemand von Hand versucht hat.

### Geändert

- Eingetragen ist jetzt `pulsemeter.pages.dev` statt `pulsemeter.de`.
- Die Kontaktadresse ist wieder ein Platzhalter. `hallo@pulsemeter.de` gibt es
  ohne Domain nicht, und eine Support-Seite mit toter Adresse ist schlimmer als
  keine. Vorgesehen ist stattdessen eine Adresse aus Apples „E-Mail-Adresse
  verbergen" — sie leitet weiter, hält die private Adresse aus dem Impressum
  und lässt sich abschalten, wenn Werbung kommt. Der Weg dorthin steht Schritt
  für Schritt in `docs/website/EINTRAGEN.md`.

_Ausdrücklich **nicht** empfohlen und nirgends eingetragen: Freenom-Adressen
(`.tk`, `.ml`, `.ga`). Sie sind bei Spam-Filtern verbrannt und werden ohne
Vorwarnung eingezogen. Eine ehrliche Subdomain trägt weiter als eine billige
Domain._

_231 Website-Prüfungen, 94 Prüfungen des Klick-Dummys, 198 Tests in PulseCore,
6 Sicherheitsprüfungen — alle grün._

---

## 0.47.0 — 2026-08-15

**Sicherheitsprüfung über die ganze App. Zwei Funde, beide behoben.**

Das Ergebnis vorweg: Die Fläche ist ungewöhnlich klein. Kein `URLSession`,
keine fremden Pakete, keine Zwischenablage, keine Protokollausgabe, keine
eigenen URL-Schemata, keine ATS-Ausnahmen, keine Berechtigungstexte für Dinge,
die es nicht gibt. Das ist kein Zufall, sondern ADR-002 — was es nicht gibt,
kann nicht falsch konfiguriert werden. Alles steht in `docs/11-sicherheit.md`.

### Behoben

- **Ein Zählername konnte in einer Tabellenkalkulation zur Formel werden.** Der
  CSV-Export fasste Felder korrekt ein, neutralisierte aber keine
  Formelzeichen. Ein Zähler namens `=HYPERLINK("http://…")` ist in der Datei
  nur Text; beim Öffnen in Excel, Numbers oder LibreOffice wird daraus eine
  Formel, die **beim bloßen Ansehen der Tabelle läuft**. Einfassen allein hilft
  nicht — auch `"=1+1"` wird ausgewertet. Beginnt ein Textfeld jetzt mit `=`,
  `+`, `-`, `@`, Tabulator oder Wagenrücklauf, steht ein Apostroph davor.
  Zahlen und Daten bleiben unberührt.
  Heute gering — der Nutzer tippt seine Namen selbst. Ab der Vermieter-Fassung
  mittel: Dort tippt der eine, und der andere öffnet.
- **Die Startschalter lagen im ausgelieferten Programm.** An neun Stellen stand
  `ProcessInfo.processInfo.arguments.contains("-pulse-…")`; zwei davon sind
  scharf — `-pulse-reset` löscht alle Ablesungen, `-pulse-pro` schaltet jeden
  Kauf frei. Sie waren in jeder Konfiguration übersetzt. Von außen setzen ließen
  sie sich auf einem gewöhnlichen iPhone nicht, also keine offene Tür — aber
  eine Tür ohne Grund. Alle Abfragen laufen jetzt über `App/Startschalter.swift`
  und geben im `Release`-Bau `false` zurück.

### Hinzugefügt

- `docs/11-sicherheit.md`: die vollständige Prüfung mit Datum — was behoben
  wurde, was angesehen und für richtig befunden, was mangels Gegenstand
  entfällt, und was erst mit dem Developer Program prüfbar wird (StoreKit-Belege,
  CloudKit-Rechte, `.entitlements`, Privacy-Manifest, Systemprotokolle am Gerät).
- `scripts/check-sicherheit.sh` — sechs Prüfungen, eine Sekunde, eingehängt in
  `scripts/pruefen.sh` und in die CI. Sie hält fest, was **nicht** da sein darf.
  Gegengeprüft: Mit einer eingeschmuggelten `URLSession`-Zeile schlägt sie an,
  ohne sie nicht. Eine Prüfung, die immer grün ist, prüft nichts.
- Zwei Tests in `TableExportTests`: ein Name wird nie zur Formel, und ein
  gewöhnliches „Strom" bleibt unangetastet — die Heilung darf nicht schlimmer
  sein als die Krankheit.

_198 Tests in PulseCore, 94 Prüfungen des Klick-Dummys, 230 Website-Prüfungen,
6 Sicherheitsprüfungen — alle grün._

---

## 0.46.0 — 2026-08-15

**Die Zahl läuft jetzt von rechts ein — und Stromzähler führen zwei
Nachkommastellen.**

Aus den drei Entwürfen von 0.45.0 hat der Gründer B gewählt. Die sechs Walzen
sind damit Geschichte: Es steht eine große Zahl da, die Ziffern rutschen von
rechts herein, die Tausenderpunkte setzen sich selbst, die Nachkommastellen
bleiben rot wie am Gerät. Der Grund war Tempo — sechs Rollen einzeln zu drehen
dauert im Keller länger, als eine Zahl einzutippen.

### Geändert

- Das Zählwerk in `PulseUI` und im Klick-Dummy gleichzeitig umgebaut. Noch
  nicht getippte Stellen stehen **blass da statt zu fehlen**: So sieht man auf
  einen Blick, wie viele Ziffern das Gerät hat. Ein Strich zeigt, wo die
  nächste Ziffer landet; bei eingeschalteter Bewegungsreduzierung blinkt er
  nicht.
- Tausenderpunkte werden **von rechts** gezählt. Sonst wandern sie, während
  die Zahl wächst, und das Auge verliert die Stelle, an der es gerade war.
- **Stromzähler stehen jetzt auf zwei Nachkommastellen** statt einer, ebenso
  Photovoltaik, Wallbox, Speicher und Fernwärme. Mechanische Ferraris-Zähler
  haben eine rote Ziffer, elektronische führen zwei — und die hängen inzwischen
  in den meisten Kellern. Wer nur eine Stelle eintragen kann, rundet bei jeder
  Ablesung. Wasser und Gas bleiben bei drei, Heizöl bei null. Die Zahl ist eine
  Vorbelegung und steht an jedem Zählwerk einzeln.

### Behoben

- `testTheCounterAnnouncesItsValue` verglich die vorgelesene Zeichenkette mit
  `123` und prüfte damit in Wahrheit die Nachkommastellen des zuerst gefundenen
  Zählers — vorgelesen wird je nach Gerät „12 Komma 3" oder „0 Komma 123". Die
  Prüfung hätte bei jeder Änderung an den Vorbelegungen fallen können, ohne
  dass etwas kaputt gewesen wäre. Sie vergleicht jetzt nur die Ziffern.

### Hinzugefügt

- Zehn neue Prüfungen am Klick-Dummy (jetzt **94**): Tausenderpunkte an der
  richtigen Stelle, zwei rote Nachkommastellen, blasse Stellen für das, was
  noch fehlt, und der Strich, der nach dem Löschen zurückkommt.
- `testTheCounterFillsFromTheRight` in den Oberflächenprüfungen: Die zuletzt
  getippte Ziffer landet hinten, und die Zahl wird mit keinem Anschlag kürzer.
  Eine Zahl, die um eine Stelle verrutscht, macht aus 41.312,74 eben 4.131,27 —
  und das fiele erst bei der Abrechnung auf.

_196 Tests in PulseCore, 94 Prüfungen des Klick-Dummys, 230 Website-Prüfungen —
alle grün. Die Oberflächenprüfungen brauchen einen Mac und laufen in der CI._

---

## 0.45.0 — 2026-08-15

**Drei Entwürfe für die Zählereingabe, alle drei zum Anfassen.**

Dem Gründer gefällt die heutige Eingabe nicht ganz. Statt einer Beschreibung
liegen jetzt drei Vorschläge da, die man durchtippen kann — eine Eingabe
beurteilt man nicht nach dem Aussehen, sondern danach, wie sie sich beim
sechsten Zeichen anfühlt.

### Hinzugefügt

- `docs/entwuerfe/zaehlereingabe.html` mit drei Varianten am selben Beispiel
  (Strom, letzter Stand 18.472,3 kWh, 34 Tage her) und derselben
  Plausibilitätsprüfung wie in `PulseCore`:
  - **A — Walzen wie am Gerät.** Jede Stelle eine Rolle zum Ziehen oder
    Antippen. Man überträgt nicht, man dreht nach. Dafür am langsamsten.
  - **B — Zahl läuft von rechts ein.** Eine große Zahl, Tausenderpunkte setzen
    sich selbst, die Nachkommastelle bleibt rot. Am schnellsten, aber ein
    Zahlendreher fällt erst am Ergebnis auf.
  - **C — Nur, was sich geändert hat.** Die vorderen Stellen stehen schon da;
    getippt wird der Rest, vier Zeichen statt sechs. Der Verbrauch steht
    daneben, während man tippt. Nach einem Zählerwechsel greift der Vorschlag
    nicht — dafür gibt es den Weg zurück zur ganzen Zahl.
- `scripts/check-entwuerfe.mjs`: klickt alle drei durch, in Hell und Dunkel bei
  360 und 1280 Pixeln. Getippte Zahl, Verbrauchszeile, gesperrtes Sichern bei
  einem Rückwärtsstand, kein Überlauf, keine JavaScript-Fehler. **Nicht** in
  `scripts/pruefen.sh` eingehängt: Entwürfe verschwinden wieder, sobald
  entschieden ist, und sollen die tägliche Prüfung nicht überdauern.

_Kein Eingriff in App oder Prototyp — nur ein Entscheidungshilfsmittel. 230
Website-Prüfungen, 84 Prüfungen des Klick-Dummys, 196 Tests in PulseCore
unverändert grün; die Entwürfe selbst grün in vier Kombinationen aus
Erscheinungsbild und Breite._

---

## 0.44.0 — 2026-08-15

**Die App-Store-Texte sprechen jetzt dieselbe Sprache wie die Website.**

Sie waren als Letztes noch im alten Register — und sie sind der Text, den jeder
liest, der die App findet.

### Geändert

- Beschreibung, Werbetext und Versionshinweise neu geschrieben. Die
  Abschnitte heißen nach dem, was der Leser davon hat: „ABLESEN, BEVOR DAS
  LICHT AUSGEHT", „DIE NACHZAHLUNG SIEHST DU IM OKTOBER", „WIR WISSEN NICHT,
  WIE VIEL STROM DU VERBRAUCHST". Die Beschreibung ist von rund 2900 auf 3581
  Zeichen gewachsen und liegt damit weiter unter der Grenze von 4000.
- **Nicht** umgeschrieben: Name, Untertitel und Schlagwortfeld — die werden
  durchsucht, nicht gelesen. Ein hübscherer Untertitel, der `Zähler` und
  `Kosten` verliert, kostet mehr, als er einbringt. Ebenso wenig die Hinweise
  an die Prüfung: Ein Prüfer will wissen, wo er tippen muss, und sonst nichts.
- Das Schlagwortfeld in `09-appstore.md` stand noch auf der alten Liste, die
  mit `zählerstand`, `stromzähler`, `ablesen` und `verbrauch` begann. Alle vier
  stehen bereits in Name und Untertitel; ein Viertel des Feldes ging dafür
  drauf. Jetzt steht dort dieselbe Liste wie in `10-sichtbarkeit.md`.

### Behoben

- **Diese Liste war 101 Zeichen lang.** In 0.42.0 steht „99 von 100" — schlicht
  falsch gezählt. App Store Connect hätte beim Einfügen stillschweigend am Ende
  abgeschnitten, und niemand hätte gemerkt, welches Wort fehlt. `nachtstrom`
  ist heraus (über den Anzeigenamen des Kaufs ohnehin abgedeckt), `wallbox` ist
  drin, das Feld liegt bei 98 Zeichen. Beide Dokumente sind angeglichen, und in
  `10-sichtbarkeit.md` steht jetzt die Regel, jede künftige Fassung
  nachzuzählen.

_Nur Dokumente. 230 Website-Prüfungen, 84 Prüfungen des Klick-Dummys, 196 Tests
in PulseCore unverändert grün. Alle fünf Textfelder nachgezählt: Name 25,
Untertitel 28, Werbetext 167, Schlagworte 98, Beschreibung 3581._

---

## 0.43.1 — 2026-08-15

**Die Website klang wie eine Maschine. Jetzt klingt sie wie jemand, der die
Sache kennt.**

Der Gründer hat die erste Fassung als „steril und wie von KI" bezeichnet, und
er hatte recht: Jeder Satz begründete sich selbst mit einem Gedankenstrich,
alle waren gleich lang und gleich gebaut, und keiner beschrieb eine Lage, in
der jemand tatsächlich steckt.

### Geändert

- Start- und Hilfeseite komplett neu getextet. Aus „Eine Zahl eintragen. Und
  wissen, ob alles im Rahmen ist." wurde „Einmal im Monat ablesen. Den Rest des
  Jahres Bescheid wissen." Aus „Ein großer Ziffernblock, bedienbar bei
  schlechtem Licht" wurde „Groß genug, dass man ihn im Keller einhändig
  trifft."
- Die Abschnitte heißen nicht mehr nach ihrer Funktion, sondern nach dem, was
  der Leser davon hat: „Die Nachzahlung siehst du im Oktober, nicht im März"
  statt „Aus Verbrauch wird ein Betrag". „Wir wissen nicht, wie viel Strom du
  verbrauchst" statt „Deine Zahlen bleiben deine".
- Konkretes statt Adjektive: Keller, Sicherungskasten, Februar, Wallbox in der
  Garage, Zustandszahl von der Rechnung.

### Hinzugefügt

- `CLAUDE.md` hat einen Abschnitt **Tonfall** bekommen, mit einer Tabelle
  „nicht so / sondern". Ohne ihn schreibt die nächste Sitzung wieder im alten
  Klang, und die Arbeit war umsonst. Er gilt für Website, App-Store-Texte,
  Oberfläche und Mitteilungen — nicht für `docs/` und nicht für die Kommentare
  im Code, die dürfen weiter erklären.
- Ausdrücklich festgehalten, was der lockerere Ton **nicht** erlaubt: Es wird
  nichts versprochen, was es nicht gibt, und geschätzte Zahlen bleiben
  gekennzeichnet.

### Behoben

- Die CI prüfte die Website gar nicht. Lokal hängt die Prüfung in
  `scripts/pruefen.sh`, aber `ci.yml` ruft die Skripte einzeln auf — und dort
  stand nur der Klick-Dummy. Der Lauf zu 0.43.0 war deshalb grün, ohne eine
  einzige Seite angesehen zu haben. Jetzt läuft `check-website.mjs` im selben
  Auftrag auf derselben Maschine, zwanzig Sekunden zusätzlich.

_230 Website-Prüfungen weiter grün, 84 Prüfungen des Klick-Dummys, 196 Tests in
PulseCore. Die Rechtstexte bleiben unangetastet — Datenschutz und Impressum
müssen genau sein, nicht schwungvoll._

---

## 0.43.0 — 2026-08-14

**Die Website steht: Startseite, Hilfe, Datenschutz, Impressum.**

Sie erledigt die zwei URLs, die Apple zur Einreichung verlangt und die bisher
offen waren — und sie ist zugleich die einzige Fläche, auf der klassische
Suchmaschinenoptimierung überhaupt greift (`10-sichtbarkeit.md`, Abschnitt 7).

### Hinzugefügt

- `docs/website/` — vier Seiten, ein Stilblatt, drei Bildschirmfotos. Kein
  Aufbauschritt, kein JavaScript, **keine einzige Anfrage an einen fremden
  Server**: keine Schriften von Google, kein Analysewerkzeug, kein
  eingebettetes Video. Das ist die Pointe und keine Sparsamkeit — ohne fremde
  Anfragen entstehen keine Cookies, und damit braucht die Seite **kein
  Zustimmungsfenster**. Eine App, die „Keine Daten erfasst" verspricht, darf
  ihre Website nicht mit einem Cookie-Banner eröffnen.
- Die Bildschirmfotos kommen aus dem Zweig `screenshots`, den die CI ohnehin
  füllt — in Hell und Dunkel, und die Seite zeigt automatisch die passende
  Fassung. Keine zweite Quelle, die auseinanderlaufen könnte.
- `scripts/check-website.mjs` mit **230 Prüfungen**: alle vier Seiten in Hell
  und Dunkel bei 320, 768 und 1280 Pixeln, kein horizontaler Überlauf, jeder
  interne Verweis führt irgendwohin, Datenschutz und Impressum von jeder Seite
  aus in einem Klick erreichbar, jedes Bild mit Beschreibung — und null
  Anfragen nach draußen. Das Letzte wird **gemessen**, nicht behauptet: Eine
  eingebundene Schriftart genügt, um das Versprechen zu brechen, und man sieht
  ihr das nicht an.
- Eingehängt in `scripts/pruefen.sh`, parallel zum Klick-Dummy am selben
  Chromium. Kostet keine zusätzliche Wartezeit und wird geprüft, ohne dass
  jemand daran denken muss.
- `docs/website/EINTRAGEN.md` — die vier Stellen, die vor dem Onlinegehen
  ausgefüllt werden müssen, alle im Quelltext als `PLATZHALTER n von 4`
  markiert. Solange eine offen ist, bleibt es ein **Hinweis** und kein
  Fehlschlag; mit `PULSE_WEBSITE_LIVE=1` wird daraus ein Fehler. Ein dauerhaft
  roter Lauf für etwas, das nur der Gründer eintragen kann, wird nach drei
  Tagen nicht mehr gelesen.
- Die Datenschutzerklärung hat einen Abschnitt „Diese Website" bekommen. Er
  fehlte: Auch ein Hoster, der nichts auswertet, verarbeitet beim Ausliefern
  IP-Adressen, und das ist anzugeben.

### Behoben

- Der Sprungverweis für die Tastatur stand auf `left: -9999px` — der übliche
  Trick, der das Dokument um 9999 Pixel verbreitert. Sichtbar war davon nichts;
  gefunden hat es die neue Überlaufmessung im ersten Lauf. Er liegt jetzt
  oberhalb des Bildes und kostet keine Breite.
- Die Kopfzeile lief bei 320 Pixeln aus dem Bild. Die Navigation rutscht dort
  jetzt in eine zweite Zeile, statt versteckt zu werden — auf den Rechtsseiten
  ist sie der einzige Weg zurück.
- Lange deutsche Wörter (`Datenschutz-Grundverordnung`) standen auf schmalen
  Telefonen über den Rand hinaus. `overflow-wrap` und `hyphens` stehen jetzt
  global.

_230 Website-Prüfungen, 84 Prüfungen des Klick-Dummys, 196 Tests in PulseCore
— alle grün. An App und Prototyp ist nichts geändert. Die drei ersten Fehler
oben hat die Prüfung selbst gefunden, keiner davon war mit bloßem Auge zu
sehen._

---

## 0.42.0 — 2026-08-13

**Wie jemand von dieser App erfährt, der uns nicht kennt.**

### Hinzugefügt

- `docs/10-sichtbarkeit.md`. Der Kern: **Der App Store durchsucht die
  Beschreibung nicht.** Gefunden wird über Name, Untertitel, das unsichtbare
  Schlagwortfeld und — fast immer übersehen — die **Anzeigenamen der
  In-App-Käufe**. Wir haben fünf davon, also fünf zusätzliche Suchfelder, für
  die das Dokument Namen vorschlägt. Die Kennungen bleiben dabei unangetastet;
  nur was im Store darübersteht, ändert sich.
- Ein neuer Vorschlag fürs Schlagwortfeld, 99 von 100 Zeichen, ohne ein
  einziges Wort aus Name und Untertitel — die stehen dort doppelt und kosten
  die meisten Apps ein Viertel ihres Feldes.
- Die Wette, auf der das Dokument steht, ausdrücklich als Wette gekennzeichnet:
  Wer „zählerstand" tippt, sucht einen Notizblock; wer „nebenkostenabrechnung
  prüfen" tippt, hat einen Brief in der Hand und sucht ein Mittel. Der zweite
  ist unsere Beschreibung Wort für Wort, und dort steht kaum jemand. Nachprüfbar
  ist das erst vier Wochen nach der Veröffentlichung.
- Der Zeitpunkt: Diese App hat eine Saison. Gesucht wird von Januar bis März,
  wenn die Jahresabrechnungen kommen. Wer im Februar erscheint, verpasst sie —
  der Store braucht Wochen, um eine neue App einzuordnen. Also im Herbst
  veröffentlichen.

### Behoben

- Die Hinweise für die Prüfung in `docs/09-appstore.md` beschrieben noch den
  Stand vor 0.40.0: einen einzelnen Kauf namens „PulseMeter Pro". Seit 0.40.0
  sind es fünf. Unbemerkt geblieben wäre das der erste Text gewesen, den ein
  Prüfer liest — und er hätte etwas anderes vorgefunden, als dort steht. Das
  ist der kürzeste Weg zu einer Rückfrage, die eine Woche kostet.

_Nur Dokumente; an Code und Prototyp ist nichts geändert. 196 Tests in
PulseCore und 84 Prüfungen des Klick-Dummys unverändert grün. Die Zahlen zur
Sichtbarkeit selbst sind **nicht** gemessen und im Dokument als Schätzung
gekennzeichnet — Suchvolumen lässt sich aus einem Container nicht ermitteln._

---

## 0.41.1 — 2026-08-11

**Die App kommt jetzt per Doppelklick aufs Telefon.**

### Hinzugefügt

- `Aufs-iPhone.command` — im Finder doppelklicken, fertig. Es holt vorher den
  aktuellen Stand, aber nur vorspulend: Liegt im Arbeitsverzeichnis eigene,
  noch nicht gesicherte Arbeit, bleibt sie unangetastet und es wird gebaut, was
  da ist. Ein Doppelklick darf nichts wegwerfen. Dasselbe Muster wie
  `Am-Mac-starten.command` und aus demselben Grund: `.command` ist die einzige
  Endung, die der Finder von sich aus im Terminal öffnet.

### Geändert

- Die README nennt für Claude Code jetzt zuerst den Installer ohne Node
  (`curl -fsSL https://claude.ai/install.sh | bash`). `npm install -g` stand
  dort als einziger Weg — auf einem Mac ohne Node eine Sackgasse, und dieses
  Projekt braucht Node nur für die Prüfung des Klick-Dummys, weder für den
  App-Build noch für die Installation aufs Telefon.

_Wie 0.41.0 auf einem Linux-Container nicht ausführbar; geprüft ist die Syntax
(`bash -n`). Sonst unverändert: 196 Tests in PulseCore, 84 Prüfungen des
Klick-Dummys._

---

## 0.41.0 — 2026-08-11

**Ein Aufruf, und die App liegt auf dem eigenen iPhone — ohne Apple Developer
Program.**

Bisher lief PulseMeter nur im Simulator. Auf ein echtes Telefon kam sie nicht,
und der Grund stand in `project.yml`: `CODE_SIGNING_ALLOWED: NO`. Für den
Simulator und die CI ist das genau richtig — dort wird nichts signiert, und die
Einstellung spart auf einem gemieteten Läufer jedes Mal den Umweg über den
Schlüsselbund. Auf einem Gerät ist es ein Riegel.

### Hinzugefügt

- `scripts/aufs-handy.sh` baut, signiert und installiert auf ein angestecktes
  iPhone. Es sucht das Team im Schlüsselbund und das Gerät über `xctrace`,
  erzeugt das Xcode-Projekt bei Bedarf neu und lässt Xcode mit
  `-allowProvisioningUpdates` das Profil selbst anlegen. Eine gewöhnliche
  Apple-ID genügt; das Programm für 99 € im Jahr ist dafür **nicht** nötig.
- Die Einschränkungen ohne Programm stehen in der Ausgabe des Skripts und in
  der README, statt später als Überraschung aufzutreten: sieben Tage Laufzeit,
  ein leeres Widget (es liest über eine App-Gruppe, und die hängt am Programm),
  kein iCloud-Abgleich, keine Käufe.

### Geändert

- Signiert wird über Bauvariablen auf der Kommandozeile, nicht durch eine
  Änderung an `project.yml`. In der Xcode-Oberfläche ließe sich der Riegel
  ebenfalls umlegen — aber `PulseMeter.xcodeproj` wird erzeugt, und beim
  nächsten `xcodegen generate` wäre die Einstellung spurlos weg. Die CI baut
  unverändert unsigniert.

_Auf einem Linux-Container **nicht** ausführbar: Das Skript braucht Xcode, ein
angestecktes iPhone und einen Signierschlüssel. Geprüft ist hier die Syntax
(`bash -n`) und die Wahl der Kennung — `xcodebuild -destination` und `devicectl`
verlangen verschiedene, was ohne die Zeile aus `xctrace` zu „Unable to find a
device matching the provided destination" führt. Der erste echte Lauf ist der
auf dem Mac. Sonst unverändert: 196 Tests in PulseCore, 84 Prüfungen des
Klick-Dummys._

---

## 0.40.1 — 2026-08-11

**Zwei Oberflächenprüfungen aus 0.40.0 suchten am falschen Ort und meldeten
„fehlt", wo nichts fehlte.**

Der Lauf zu 0.40.0 war rot: 26 von 28 Prüfungen grün, App-Build und alle 22
Bildschirmfotos in Ordnung, aber `testThePurchasePagePromisesOnlyWhatExists`
und `testTheReportIsWatermarkedAndTheExportNeverCosts` fielen. Beide Male lag
es an der Prüfung, nicht an der App — und beide Male ist die Ursache dieselbe:
Die Prüfung verlangte einen Text so, wie er im Quelltext steht, statt so, wie
er beim Nutzer ankommt.

### Behoben

- Die Kaufseite suchte den Absatz `Dauerhaft kostenlos` wortgetreu. Abschnitts-
  titel tragen `pulseSectionLabel()` und damit `textCase(.uppercase)`; auf dem
  Schirm heißt der Absatz `DAUERHAFT KOSTENLOS`. Die Prüfung vergleicht jetzt
  ohne Rücksicht auf Groß- und Kleinschreibung. Unbemerkt geblieben hätte der
  Fehler nichts kaputt gemacht, aber die Prüfung, die verhindert, dass die
  Kaufseite Foto-Belege oder Siri-Kurzbefehle verspricht, lief wegen des
  Abbruchs davor **nie** — sie hätte ein falsches Verkaufsversprechen bis in
  die Einreichung durchgelassen.
- Die Prüfung des Wasserzeichens hielt sich für den Beleg, dass sich der
  Bericht ohne Kauf öffnen lässt, an `Verbrauchsbericht` — das ist aber schon
  der Titel der Navigationsleiste und steht da, bevor irgendetwas aufgebaut
  ist. Die Zusicherung war damit erfüllt, ohne etwas zu prüfen; anschließend
  fehlte der Hinweis zu Recht, weil ohne Vorschau keiner existiert. Sie tippt
  jetzt „Bericht erstellen" an und prüft die Zusammenfassung des fertigen
  Dokuments.
- Denselben Hinweis suchte sie unter den Texten. Er fasst sich für VoiceOver zu
  einem Element zusammen (`accessibilityElement(children: .ignore)`) und führt
  angetippt zur Freischaltung, ist also ein **Knopf**. Über `staticTexts` war
  er nicht zu finden, obwohl er sichtbar dastand.

### Hinzugefügt

- `beschriftungen(in:)` in den Oberflächenprüfungen: Findet eine Prüfung ein
  Element nicht, steht in der Begründung, was stattdessen auf dem Schirm steht —
  Texte und Knöpfe getrennt gekennzeichnet. Beide Fehlschläge oben hätten damit
  einen Lauf statt zwei gekostet. Die Lehre steht seit 0.33.4 in
  `docs/08-baukasten.md` und galt bisher nur für Zahlen, nicht für
  Beschriftungen.

_196 Tests in PulseCore, alle grün. 84 Prüfungen des Klick-Dummys in Hell und
Dunkel. Die Oberflächenprüfungen brauchen einen Mac und laufen in der CI — am
Prototyp und am Rechenkern hat sich nichts geändert._

---

## 0.40.0 — 2026-08-11

**Aus einem Kauf über 14,99 € werden vier über zwei bis vier Euro. Und der
Bericht wird nicht mehr gesperrt, sondern gestempelt.**

Ein einzelner Kauf über fünfzehn Euro ist eine Entscheidung, die man vertagt —
und vertagte Entscheidungen werden nie getroffen. Drei Euro für die eine Sache,
die gerade fehlt, sind keine Entscheidung, sondern ein Tipp.

### Neu: fünf Produkte statt eines

| Was | Preis |
|---|---|
| Unbegrenzt viele Zähler | 2,99 € |
| Tag- und Nachtstrom, Einspeisung | 2,99 € |
| Kosten und Preise (mit Abschlagsvergleich und Jahresvorschau) | 3,99 € |
| Bericht ohne Wasserzeichen | 2,99 € |
| **Alles freischalten** | **9,99 €** — rund 23 % günstiger |

Abschlagsvergleich und Jahresvorschau sind **kein** eigenes Produkt: Ohne
Preise können sie nicht rechnen, und etwas zu verkaufen, das ohne einen zweiten
Kauf nichts tut, wäre eine Falle.

`Entitlement` ist deshalb eine **Menge** und kein Schalter — „gekauft oder
nicht" ließe sich nicht mehr beantworten, ohne zu fragen *was*. Käufe werden
zusammengelegt und nie ersetzt: Käme vom Vermittler nur das eben Gekaufte
zurück, verlöre der Nutzer bei jedem weiteren Kauf still alle vorherigen.

### Neu: ein Kaufblatt je Funktion, kein Laden

Gekauft wird dort, wo etwas fehlt. Wer am dritten Zähler steht, bekommt den
dritten Zähler angeboten — mit einem Preis und einem Knopf. Das Bündel steht
als eine Zeile darunter, mit der ausgerechneten Ersparnis; ein eigener Schirm
mit allen Produkten wäre ein Ort, den niemand aufsucht.

An den Sperren steht jetzt der **Preis** statt des Wortes „Pro". Ein Wort, das
nichts kostet, weckt die Erwartung eines großen Kaufs.

### Neu: Der Bericht ist nie gesperrt

Ansehen, blättern und drucken kann ihn jeder. Ungekauft liegt quer über jeder
Seite „PulseMeter · Vorschau" — blass genug, dass die Zahlen darunter lesbar
bleiben, deutlich genug, dass ein Empfänger es sieht. Eine Prüfung im
Klick-Dummy misst genau das: Wasserzeichen vorhanden **und** 3261 Zeichen
Inhalt weiter lesbar. Ein Wasserzeichen, das den Bericht unbrauchbar macht,
wäre eine Sperre mit Umweg — dann wäre eine Sperre ehrlicher.

Wer nur prüfen will, ob die Jahresabrechnung stimmt, zahlt nichts. Bezahlt wird
für das, was man weitergibt. Nach dem Kauf wird das PDF neu geschrieben — sonst
trüge die Datei auf der Platte weiter den Schriftzug, für den gerade bezahlt
wurde.

### Der CSV-Export bleibt kostenlos

Er stand ausdrücklich zur Entscheidung — drei Euro — und wurde verneint. Der
freie Export ist Produktprinzip 5 und das stärkste Argument gegen die Sorge
„was, wenn die App eingestellt wird": genau die Sorge, die Menschen bei Excel
hält. Zwei Prüfungen halten fest, dass in **keinem** Produkt das Wort Export,
CSV oder Tabelle vorkommt.

### Geändert

- `docs/04-monetarisierung.md` und `docs/09-appstore.md` tragen das neue
  Modell, samt der fünf Produktkennungen für App Store Connect. Sie dürfen sich
  nie ändern: Ein umbenanntes Produkt ist für jeden Käufer ein verlorener Kauf.
- Ein Abo bleibt für Vermieter reserviert und wird in keinem Text angedeutet.

_Geprüft: 196 Prüfungen in `PulseCore` (7 neu), 84 im Klick-Dummy (10 neu),
Syntax aller iOS-Quellen. Die Oberflächenprüfungen zum Kauf sind auf das neue
Modell umgeschrieben._

---

## 0.39.0 — 2026-08-11

**Am Preisfeld stand nicht, dass es Bruttopreise will. Der Fehler daraus wäre
niemandem aufgefallen — bis zur Jahresabrechnung.**

`Tariff.pricePerUnit` ist im Modell seit jeher als **brutto** dokumentiert. Auf
dem Schirm hieß das Feld nur „Arbeitspreis · €/kWh". Auf einer deutschen
Rechnung steht der **Netto**-Arbeitspreis oft größer und weiter oben als der
Bruttopreis; wer ihn abschreibt, bekommt dauerhaft rund ein Fünftel zu niedrige
Kosten.

Nachgerechnet: 3000 kWh zu 0,34 € brutto sind 1020 €. Dieselbe Zahl netto
(0,2857 €) ergibt 857 € — **163 € zu wenig**, ein Jahr lang. Und die App kann
es nicht bemerken: Aus einer Zahl allein lässt sich nicht erkennen, ob Steuer
darin steckt.

### Behoben

- **Arbeitspreis und Grundpreis heißen jetzt „(brutto)"** — in der sichtbaren
  Beschriftung und damit auch in der, die VoiceOver beim Betreten des Feldes
  vorliest. Am Feld und nicht nur in der Fußzeile: Wer den Preis eintippt, hat
  die Fußzeile schon hinter sich.
- Die Fußzeile sagt zusätzlich, woran man den falschen Wert erkennt — der
  Nettopreis steht auf der Rechnung meist daneben und ist rund ein Fünftel
  kleiner.
- Die **Einspeisevergütung** bekommt den Zusatz bewusst **nicht**: Sie ist für
  private Anlagen in aller Regel ein Nettobetrag ohne Umsatzsteuer, und
  „brutto" wäre dort die falsche Ansage.
- **Der Kostenbetrag trägt jetzt sein „≈".** Der Rechenkern reicht die
  Verlässlichkeit vom Verbrauch bis in den Betrag durch — die Übersicht ließ
  sie beim Anzeigen fallen. Die Menge war als geschätzt gekennzeichnet, der
  Euro-Betrag daneben nicht, obwohl er dieselbe Unsicherheit erbt
  (Produktprinzip 7).

### Was dabei sonst am Kostenkonzept auffiel

Nicht behoben, weil es erst eine echte Rechnung zu klären gilt:

- **Der Grundpreis wird nach Tagen verteilt, nicht nach Monaten.**
  `monthlyBasePrice × 12 ÷ Tage des Jahres × Tage des Abschnitts`. Übers Jahr
  exakt; im Februar 11,88 € statt 12,90 € (**−8 %**), im Januar 13,15 €
  (+1,9 %). Ob das falsch ist, hängt am Versorger — viele rechnen den
  Grundpreis bei Teilzeiträumen ebenfalls tagesanteilig ab. Steht auf der
  Rechnung des Gründers und gehört in die zwei Wochen Eigennutzung.
- `dailyBasePrice` nimmt die Jahreslänge aus `range.start.year`. Ein
  Abrechnungsjahr, das ins Schaltjahr läuft, rechnet durchgehend mit 365 Tagen
  — rund 0,3 %.
- Zwei Tarife mit demselben Starttag: Der ältere fällt still weg. Ein
  plausibler Eingabefehler ohne Warnung.

_Geprüft: 189 Prüfungen in `PulseCore`, 74 im Klick-Dummy, Syntax aller
iOS-Quellen. Eine neue Oberflächenprüfung hält fest, dass der Hinweis am Feld
steht — im Klick-Dummy steht er wortgleich._

---

## 0.38.0 — 2026-08-10

**Die Hochrechnung sagte einem Gaskunden im ersten Jahr am 1. Februar das
Doppelte voraus. Gemessen, nicht vermutet — und behoben.**

Die Vorschau aufs Jahresende ist die Zahl, für die dieses Produkt existiert.
Sie beruhte bisher auf zwei Verfahren: dem eigenen Vorjahr, wenn eines
vollständig vorlag, und sonst einer gleichmäßigen Fortschreibung des
Tagesschnitts. Der zweite Fall trifft **jeden neuen Nutzer** — und bei allem,
was mit der Jahreszeit schwankt, ist er grob falsch.

### Was die Messung ergab

Ein Gaszähler, erstes Jahr, gleichmäßig fortgeschrieben:

| Stand | Fehler gegenüber dem wahren Jahreswert |
|---|---|
| 1. Februar | **+100 %** |
| 1. April | +80 % |
| 1. Juni | +34 % |
| 1. Oktober | −15 % |

Bei Haushaltsstrom sind es +22 % im Februar. Aus „+100 % Verbrauch" wird im
Abschlagsvergleich eine erfundene Nachzahlung von mehreren hundert Euro — in
der Jahreszeit, in der jemand die App installiert.

### Neu: Referenzprofile aus veröffentlichten Quellen

`SeasonalProfile` in `PulseCore` weiß, wie sich ein Jahresverbrauch typisch auf
die Monate verteilt. Die Zahlen sind **nicht ausgedacht** — das ist der Punkt:

- **Heizen** (Gas, Fernwärme, Heizöl): Gradtagszahlen nach **VDI 2067**, der
  Maßstab, nach dem in Deutschland Heizkosten auf Monate verteilt werden, aus
  zwanzig Jahren Temperaturmessungen. Darunter 18 % Warmwasser gleichmäßig
  verteilt, denn wer mit Gas auch das Wasser wärmt, verbraucht im Juli nicht
  nichts. Januar zu Juli steht damit bei 5,9 zu 1.
- **Haushaltsstrom**: aus dem **Standardlastprofil H0** (VDEW/BDEW) —
  Winter 43,75 %, Sommer 28,77 %, Übergangszeit 27,48 %, umgerechnet auf
  Monate. Januar zu Juli: 1,34 zu 1.
- **Photovoltaik**: aus dem veröffentlichten Jahresverlauf des spezifischen
  Ertrags in Deutschland. Juni zu Dezember: 8,9 zu 1 — **gegenläufig** zum
  Verbrauch, weshalb eine Einspeisung nie mit einem Bezugsprofil gerechnet
  werden darf.
- **Wasser, Warmwasser, Regenwasser, Betriebsstunden**: **kein** Profil. Es
  gibt keine belastbare Quelle, der Verbrauch schwankt kaum, und ein
  erfundenes Profil wäre schlimmer als gar keines. Hier bleibt es bei der
  gleichmäßigen Fortschreibung — und die App sagt das.

### Neu: eine Rangfolge statt zweier Fälle

1. **Mehrere eigene Jahre** — die Form wird über bis zu drei Vorjahre
   gemittelt. Ein Ausreißer (Umbau, Sommer im Ausland) zieht die Form dann
   nicht mehr allein.
2. **Das eigene Vorjahr** — wie bisher.
3. **Das Referenzprofil** — neu, und der Fall, der die 100 % beseitigt.
4. **Gleichmäßig** — nur noch dort, wo es richtig ist.

Gemittelt werden die **Anteile**, nicht die Mengen: Die Vorjahre steuern die
Form bei, das Niveau kommt ausschließlich aus dem laufenden Jahr.

### Neu: Die App sagt endlich, worauf die Zahl beruht

Auf der Karte stand „≈ 71,63 € Guthaben" und sonst nichts. Ob dahinter das
eigene Vorjahr steckte oder eine Fortschreibung, die um 100 % danebenliegt,
war der Zahl nicht anzusehen — bei der folgenreichsten Zahl der App und
entgegen Produktprinzip 7.

`PrepaymentOutlook` führt die Methode jetzt mit, und darunter steht ein Satz:
„Hochgerechnet nach dem Verlauf deines Vorjahres" oder „…nach einem typischen
Jahresverlauf, weil noch kein eigenes Jahr vorliegt". Bei mehreren Zählwerken
wird die **schwächste** Grundlage genannt, nicht die schmeichelhafteste.

**Der Klick-Dummy konnte das längst** — er zeigte die Grundlage im
Erklärungsblatt, die App gar nicht. Das war ein Regel-2-Verstoß, und er ist
jetzt in beide Richtungen aufgelöst: Der Entwurf hat die Rangfolge und die
Profile ebenfalls bekommen.

### Was sich an bestehenden Zahlen ändert

Die Prüfungen zum Abschlagsvergleich tragen neue Erwartungswerte, alle von
Hand nachgerechnet. Zwei Beispiele:

- Strom, 900 kWh bis zum 1. April: vorher 1095 € erwartete Kosten, jetzt
  **976,46 €**. Januar bis März sind 27,65 % des Jahres, nicht 24,7 %.
- Ein Zweirichtungszähler: vorher 422,81 €, jetzt **342,09 €**. Der
  Unterschied kommt fast vollständig aus der Einspeisung — gleichmäßig
  fortgeschrieben hätte die Anlage im Sommer so weitergeliefert wie im Winter.

### Zur Ehrlichkeit dieser Messung

Die erste Fassung dieser Untersuchung hat gegen ein Verbrauchsprofil gemessen,
das ich mir selbst ausgedacht hatte — das beweist nur, dass der Rechenkern
seine eigene Kurve wiederfindet. Der Einwand kam vom Gründer und war richtig.
Die Profile stammen deshalb aus veröffentlichten Quellen, und die Prüfungen
messen die Vorhersagegüte gegen ein Jahr, das den Profilen ausdrücklich
**nicht** folgt.

Was damit **nicht** belegt ist: wie gut die Profile zu einem konkreten
Haushalt passen. Das zeigt erst ein Jahr eigener Ablesungen — und genau
deshalb schlägt die eigene Historie das Profil, sobald sie vorliegt.

_Geprüft: 189 Prüfungen in `PulseCore` (17 neu), 74 im Klick-Dummy (14 neu),
Syntax aller iOS-Quellen. Die Zahlen der Beispiele oben sind von Hand
nachgerechnet und stehen als Erwartungswerte in den Prüfungen._

---

## 0.37.1 — 2026-08-10

**Meine Erklärung aus 0.34.1 war falsch. Der Tipp ging verloren, nicht die
Zeit.**

`testAddingAMeterFromTheMetersTab` ist zum zweiten Mal gefallen — in 0.34.0
und jetzt in 0.36.0. Beide Male mit derselben Meldung („Die Schaltfläche zum
Anlegen fehlt"), beide Male als **erste** Prüfung des Laufs, beide Male nach
knapp einer Minute, und beide Male war derselbe Commit im nächsten Anlauf
grün.

In 0.34.1 hatte ich daraus geschlossen, es sei zu kurz gewartet, und alle 39
Wartezeiten von fünf auf zehn Sekunden gesetzt. Das hat den Fehler nicht
behoben, weil er nicht dort saß.

### Was das Protokoll wirklich sagt

Lauf 31418692022, Zeitstempel im Klartext: Der Start brauchte **14 Sekunden**
— `Setting up automation session` allein 7,85 s, `Wait for app to idle`
weitere 3 s. Der Tipp auf den Tab „Zähler" fiel in genau dieses Fenster und
**ging verloren**. Die App blieb auf der Übersicht stehen.

Danach hätte auch eine Wartezeit von einer Minute nichts gefunden: Der Knopf
war nicht langsam, er war auf einem anderen Schirm. Eine längere Wartezeit
kann einen verlorenen Tipp nicht nachholen.

### Behoben

Alle Tabwechsel laufen jetzt über einen Helfer, der **nachprüft, dass der
Wechsel stattgefunden hat**, und den Tipp einmal wiederholt, wenn nicht. Die
Gegenprobe fragt die **Navigationsleiste** ab, nicht einen Text: Der Tab trägt
denselben Namen wie der Schirm, und über `staticTexts` hätte die Prüfung sich
selbst bestätigen können, ohne dass etwas gewechselt wäre.

Kommt der Schirm auch beim zweiten Versuch nicht, ist es ein echter Fehler —
und die Meldung sagt es als solchen.

### Was daraus zu lernen ist

Das steht so schon in `docs/08-baukasten.md` und ist hier zum dritten Mal
bestätigt: **Nach dem zweiten Fehlversuch nicht weiterraten, sondern messen.**
Die Zeitstempel standen im Protokoll jedes gefallenen Laufs — ich hatte sie
beim ersten Mal nur nicht gelesen, sondern eine plausible Erklärung gebaut.
Plausibel und richtig sind nicht dasselbe.

_Geprüft: 172 Prüfungen in `PulseCore`, 60 im Klick-Dummy, Syntax aller
iOS-Quellen. Ob der Helfer trägt, zeigt erst die CI — und richtig belegt ist
er erst, wenn mehrere Läufe hintereinander grün bleiben._

---

## 0.37.0 — 2026-08-10

**Material für den App Store: Icon, Texte, Bilder, Datenschutzerklärung — und
eine Einstellung, die eine Ablehnung gekostet hätte.**

`docs/07-v1-plan.md` nennt das App-Store-Material seit jeher „das, was am
meisten unterschätzt wird" und führte es als **nicht angefangen**. Es ist
jetzt fertig, so weit es ohne Apple-Konto geht.

### Neu

- **Ein App-Icon.** Bis heute gab es im ganzen Repository keinen
  Asset-Katalog — ohne Icon nimmt Apple nichts entgegen. Die Zeichnung ist der
  Name: ein Bogen als Skala eines Messwerks, ein Puls als Linie darin.
  Bernstein auf warmem Dunkel, weil die Kategorie blau und grün ist.

  Erzeugt wird es aus `scripts/icon.mjs` in den drei Fassungen, die iOS 18
  verlangt — hell, dunkel, getönt. Ein Skript und keine Bilddateien von Hand:
  Drei Fassungen laufen auseinander, sobald sich eine Farbe ändert, und dann
  steht im Store ein anderes Zeichen als auf dem Gerät.

- **`docs/09-appstore.md`** — jedes Textfeld fertig zum Einfügen, mit
  Zeichenzahl und Begründung: Name, Untertitel, Werbetext, Schlagworte,
  Beschreibung, Versionshinweise, Kategorien, Altersfreigabe, die Antworten
  des Datenschutz-Fragebogens und die Notizen für die Prüfung.

- **`docs/datenschutz.md`** — die Datenschutzerklärung, die als erreichbare
  URL Pflicht ist. Sie kann kurz sein, weil die Architektur es hergibt: kein
  Konto, kein Tracking, keine Server. Nur Name und Anschrift des
  Verantwortlichen fehlen; die kann niemand außer dem Gründer eintragen.

- **`scripts/store-shots.mjs`** — setzt die Simulator-Bilder mit Überschrift
  und Gerätrahmen auf 1320 × 2868, das Maß für 6,9 Zoll. Ein Skript, weil sich
  die Bilder bei jeder Oberflächenänderung ändern: Von Hand gesetzte müsste
  man jedes Mal neu setzen, also setzt man sie irgendwann nicht mehr neu — und
  im Store steht dann eine App, die es so nicht mehr gibt.

- Der Klick-Dummy trägt das Zeichen jetzt im Kopf.

### Behoben

- **Die App war als Universal-App eingestellt.** `TARGETED_DEVICE_FAMILY`
  stand auf `"1,2"`, also iPhone **und** iPad. Damit hätte Apple zur
  Einreichung iPad-Bilder verlangt und die App auf einem iPad geprüft, für das
  sie nicht gebaut ist: Die Ansichten sind für eine Hand gemacht, ein iPad
  bekäme eine auf 13 Zoll gezogene Telefonoberfläche und eine schlechte
  Bewertung dafür. iPad steht in `docs/07-v1-plan.md` für 1.1 — dann richtig.
  Jetzt `"1"`, und der iPad-Block aus `Info.plist` ist mit weg.

### Zur Vorsicht vermerkt

Das sechste Store-Bild zeigt die Kaufseite, und dort steht heute „Der Kauf
steht bereit, sobald PulseMeter im App Store ist". Im Store selbst wäre dieser
Satz absurd — und er stünde ausgerechnet auf dem Bild, das verkaufen soll.
Nach dem Einbau von StoreKit sind die Bilder neu zu erzeugen; der Hinweis
steht in `09-appstore.md` an der Stelle, an der jemand danach sucht.

_Geprüft: 172 Prüfungen in `PulseCore`, 60 im Klick-Dummy, Syntax aller
iOS-Quellen. Icon und Store-Bilder erzeugt und angesehen. Der Xcode-Build
läuft in der CI — dort zeigt sich auch, ob der Asset-Katalog richtig
eingebunden ist._

---

## 0.36.0 — 2026-08-10

**Beim Nachsehen für die Barrierefreiheit fiel eine Taste auf, die nichts tat
— mitten auf dem wichtigsten Schirm der App.**

### Behoben

- **Der Ziffernblock hatte eine tote Taste.** Ein Kamerasymbol als Platzhalter
  für Belegfotos, für VoiceOver angekündigt als „Belegfoto"; angetippt
  passierte nichts (`case .photo: break`). Wer sie sieht, probiert es einmal
  und lässt es. Wer sie nur hört, hat einen Knopf gefunden, der eine Funktion
  verspricht, die es nicht gibt — eine Sackgasse im Erfassungsschirm, und
  Produktprinzip 4 schließt genau die aus.

  Belegfotos sind für 1.0 gestrichen (`docs/07-v1-plan.md`). Die Taste kommt
  mit ihnen zurück; bis dahin hält eine leere Fläche den Platz, damit später
  nichts wandert. Entfernt in App **und** Entwurf, mit je einer Prüfung
  dagegen.

- **Das Widget hatte keine einzige Zugriffsangabe.** Es ist der eine Teil der
  App, den ein Nutzer sieht, **ohne** die App zu öffnen — für jemanden mit
  VoiceOver war es damit der eine Teil, den es nicht gab. Name, Zeile, Zahl und
  Einheit standen als vier Fundstücke nebeneinander, und „kWh" ohne die Zahl
  davor sagt nichts.

  Jetzt ein Satz je Zähler: „Gas. Seit 96 Tagen fällig. ungefähr 1181
  Kubikmeter." Gebaut wird er in `PulseCore` und ist dort ohne Simulator
  geprüft — samt der Regel, dass Fälligkeit vor dem Zeitraum kommt. Die
  sichtbare Zeile stammt seither aus derselben Quelle; zwei Fassungen hätten
  früher oder später verschiedene Zeilen gewählt, und die gesprochene sieht
  niemand nach.

- **„≈" wird zu „ungefähr".** Das Zeichen liest je nach Stimme „Ungefähr
  gleich" oder gar nichts. Es ist aber keine Zierde, sondern Produktprinzip 7:
  Die Zahl beruht auf einer Schätzung, und das muss mitgesprochen werden.

- **Eine volle Anzeige meldet sich.** Wer sie sieht, merkt am Ausbleiben der
  Ziffer, dass nichts mehr geht. Wer sie nicht sieht, hörte beim Tippen nur den
  Namen der Taste — „7" — und hielt den Wert für angekommen. Eine stille Grenze
  ist für ihn eine falsche Zahl.

- **Der Ziffernblock wächst jetzt mit der Schrift.** Feste 52 und 26 Punkt
  ließen ihn auf der größten Stufe als einzigen Teil des Schirms unverändert
  klein — ausgerechnet den Teil, der getroffen werden muss. Gedeckelt, weil
  drei ungebremste Ziffern nebeneinander breiter wären als der Schirm.

- Kleineres: Das Zählwerk sagt, wie viele Stellen es hat; der gesperrte
  Sicherungsknopf sagt, was ihm fehlt, statt nur „abgeblendet" zu sein.

_Geprüft: 172 Prüfungen in `PulseCore` (6 neu), 60 im Klick-Dummy (4 neu),
Syntax aller iOS-Quellen. Zwei neue Oberflächenprüfungen — die tote Taste und
die Ansage des Zählwerks — laufen in der CI._

---

## 0.35.0 — 2026-08-10

**Die Grenze zwischen Kostenlos und Pro stand bisher nur im Dokument. Jetzt
steht sie im Code — und sie nimmt niemandem etwas weg.**

Bis heute war in PulseMeter alles kostenlos. `docs/04-monetarisierung.md`
beschreibt seit dem 4. August zwei Zähler frei und den Rest hinter einem
Einmalkauf; in der App gab es dazu **keine einzige Zeile** — kein `isPro`,
keine Grenze, keine Sperre. Der Weg zu 1.0 führte das als „Paywall, StoreKit 2,
Kaufwiederherstellung", also als den Verkaufsteil. Der Sperrteil fehlte
vollständig und ist der größere von beiden.

### Neu

- **`AccessPolicy` in `PulseCore`** — die Grenze an einer Stelle, ohne
  Simulator prüfbar. `ProFeature` zählt die sechs Leistungen auf und trägt
  ihre Beschriftungen selbst; vorher standen dieselben Wörter in drei
  Fassungen (Dokument, App, Entwurf), und drei Fassungen laufen auseinander.
- **Vier Sperren in der App:** der dritte Zähler, das zweite Zählwerk (Tag- und
  Nachtstrom, Einspeisung), der Abschnitt Preise, der PDF-Bericht.
- **Eine Kaufseite**, die erklärt statt zu drängen: kein Countdown, keine
  durchgestrichenen Preise. Die Leistung, an der es gerade hakte, steht zuerst
  — wer am dritten Zähler hängt, will nicht über PDF-Berichte lesen. Daneben
  ein Absatz darüber, was **dauerhaft kostenlos** bleibt.
- **`PurchaseGateway`** als Protokoll mit einer ehrlichen Fassung ohne Kauf.
  Solange die App nicht im Store ist, zeigt die Kaufseite **keinen** Knopf, der
  ins Leere greift, sondern den Grund. StoreKit ist damit eine Datei und kein
  Umbau — es braucht nur noch das Apple Developer Program.
- **Zwei neue Bildschirmfotos** in Hell und Dunkel: die Grenze am
  Zähler-Schirm und die Kaufseite. Beide gehen später in den App Store, und
  beide sind die einzige Stelle, an der sich sehen lässt, ob eine Sperre
  einladend wirkt oder nach Erpressung aussieht.

### Die Regel, auf die es ankommt

**Gesperrt ist das Anlegen, nie das Benutzen.** Was schon da ist, bleibt
vollständig zugänglich: Ein Zähler mit Nachtstrom behält seinen Schalter, ein
Zähler mit Preisen behält seinen Preisabschnitt, alle Ablesungen bleiben
erfassbar, der Export bleibt offen.

Ein Bestand über der Grenze ist real — über iCloud, über die Beispieldaten,
über einen Kauf auf einem anderen Gerät, der noch nicht angekommen ist. Nähme
die App dem Nutzer dann seine eigenen Zahlen weg, wäre das ein Vertrauensbruch
und kein Verkaufsargument (Produktprinzip 5). Dass Pro ein **Einmalkauf** ist
und nicht abläuft, macht die Regel obendrein billig: Aus Pro kann niemand
herausfallen.

Der Export bleibt kostenlos, und zwei Prüfungen halten das fest — eine im
Rechenkern gegen die Aufzählung selbst, eine an der fertigen Oberfläche. Sie
sind die Bremse gegen den Tag, an dem jemand ihn „auch noch" hinter die
Schranke zieht.

### Geändert

- Die Bildschirmfotos und alle Oberflächenprüfungen starten mit `-pulse-pro`.
  Die Beispieldaten liegen vollständig über der Grenze — vier Zähler, Preise,
  Abschlag, Einspeisung, zwei Arbeitspreise —, und ohne den Schalter zeigten
  sämtliche Bilder eine App voller Schlösser.
- Der Klick-Dummy hat die Grenze mitbekommen, samt einem Schalter, der beide
  Seiten nebeneinanderstellt. Er ist im Entwurf sichtbar als solcher
  gekennzeichnet — in der App gibt es ihn nicht.
- `docs/07-v1-plan.md` nennt jetzt sechs offene Punkte, die dort fehlten: die
  Sperrlogik (mit dieser Version erledigt), das abgeschaltete CloudKit, den
  fehlenden Asset-Katalog, das fehlende Privacy-Manifest, die fehlende
  Berechtigungsdatei und die Barrierefreiheit von Widget und Erfassung.

### Berichtigt

- Die Behauptung, Dynamic Type sei „nie angesehen worden", war falsch. Seit
  0.27.0 fotografiert `scripts/run.sh` jeden Lauf zusätzlich in der größten
  Schriftstufe, hell und dunkel. Nachgesehen statt weitergeschrieben.

_Geprüft: 166 Prüfungen in `PulseCore` (11 neu), 56 im Klick-Dummy (12 neu),
Syntax aller iOS-Quellen. Vier neue Oberflächenprüfungen für den Zustand vor
dem Kauf — App-Build und Simulator laufen in der CI, nicht in diesem
Container._

---

## 0.34.1 — 2026-08-10

**Eine Prüfung, die zufällig fällt, ist schlimmer als keine.**

### Behoben
- Der Lauf zu 0.34.0 meldete `testAddingAMeterFromTheMetersTab` als gefallen —
  „Die Schaltfläche zum Anlegen fehlt", nach 55 Sekunden statt der üblichen
  zwanzig. Der Knopf war von 0.34.0 gar nicht berührt worden. Statt eine achte
  Vermutung zu bauen, ist **derselbe Commit ein zweites Mal gelaufen**: grün.
  Es lag nicht am Code, sondern an der Uhr.
- Die Oberflächenprüfungen laufen auf **drei geklonten Simulatoren
  gleichzeitig**. Unter dieser Last braucht ein Tabwechsel gelegentlich länger
  als die fest verdrahteten fünf Sekunden. Alle 39 dieser Wartezeiten laufen
  jetzt über eine benannte Konstante mit **zehn** Sekunden und der Begründung
  daneben.

  Der Preis ist gering: Länger gewartet wird nur dort, wo etwas **wirklich**
  fehlt — und dann stehen fünf Sekunden mehr gegen eine verlorene
  Viertelstunde. Der Nutzen ist groß: Ein roter Lauf bedeutet wieder, dass
  etwas kaputt ist. Eine Prüfung, der man nicht glaubt, prüft nichts.

### Bestätigt
- `testCreatingADualTariffMeterAsksForBothNumbers` läuft durch. Die Prüfung,
  an der sieben Vermutungen und ein halber Tag hingen, ist grün — und damit ist
  der Doppeltarif-Anlegefluss von Ende zu Ende belegt: Schalter umlegen, beide
  Preise eintragen, sichern, Karte finden, beide Zählwerke erfassen.
- **21 von 21** Oberflächenprüfungen im Wiederholungslauf, 155 in `PulseCore`.
  0.34.0 ist damit auf `main`.

_155 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `AppUITests` parsen sauber. Ob die längere Wartezeit das Flattern
tatsächlich beseitigt, lässt sich nur über mehrere Läufe belegen — dieser eine
zeigt nur, dass nichts anderes kaputtgegangen ist._

---

## 0.34.0 — 2026-08-10

**Der letzte Schirm ohne Barrierefreiheit ist durch — und elf Symbole hören
auf, ihren Dateinamen vorzulesen.**

### Hinzugefügt
- `MeasurementUnit.spokenName` in `PulseCore`: „Kilowattstunden" statt „kWh",
  „Kubikmeter" statt „m³". VoiceOver liest `m³` als „m hoch drei" und `kWh`
  buchstabenweise — beides ist keine Einheit, sondern ein Rätsel. Die Schirme
  hatten begonnen, sich eigene gesprochene Formen zu basteln; jetzt steht sie
  einmal an der Einheit selbst, ohne Xcode prüfbar.
- `testEveryUnitCanBeSpoken` geht über `allCases` und fällt, sobald eine neue
  Einheit ohne gesprochenen Namen dazukommt — oder wenn der „gesprochene" Name
  nur das Kürzel wiederholt. **155 Prüfungen** in `PulseCore`.

### Behoben
- **Der Zählerwechsel hatte als einziger Schirm überhaupt keine
  Barrierefreiheits-Arbeit gesehen.** Für VoiceOver waren „Endstand alter
  Zähler", das Eingabefeld und die Einheit **drei getrennte Stationen** — wer
  das Feld erreicht, hat die Beschriftung hinter sich und weiß nicht mehr,
  welche der beiden Zahlen er eintippt. Bei einem Zählerwechsel sind das die
  zwei Zahlen, an denen der gesamte weitere Verbrauch hängt. Beschriftung und
  Einheit hängen jetzt am Feld, wie in `MetersView` seit 0.32.0.
- Das Feld für die Gerätenummer hieß für VoiceOver **„optional"** — der
  Platzhalter wurde zum Namen, und wofür das Feld da ist, stand nur daneben.
- Die Fehlermeldung im Zählerwechsel war **roter Text und sonst nichts**. Farbe
  allein ist keine Aussage: nicht für VoiceOver, und nicht für die rund acht
  Prozent Männer mit einer Rotschwäche. Sie läuft jetzt über `StatusBanner`,
  wie überall sonst in der App.
- **Elf Symbolbilder** in Übersicht, Verlauf, Zählerverwaltung und Bericht
  waren für VoiceOver sichtbar und wurden als Symbolname vorgelesen —
  „chevron.right", „gauge.medium". Alle sind Zierrat: Die Pfeile stehen an
  Zeilen, die ohnehin als Taste angesagt werden, das Häkchen im Bericht wird
  bereits über „ausgewählt" mitgeteilt. Sie sind jetzt ausgeblendet.
- Weil der Pfeil an der Archiv-Klappe damit verschwindet, sagt der Knopf selbst,
  ob sie offen ist („ausgeklappt" / „eingeklappt") und was ein Doppeltipp
  bewirkt. Vorher war der Pfeil die einzige Auskunft darüber.

_155 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber. Die Wirkung auf
VoiceOver selbst lässt sich hier nicht messen — dafür braucht es ein Gerät oder
den Simulator mit eingeschaltetem VoiceOver; die Änderungen sind jede für sich
begründet und im Code vermerkt._

---

## 0.33.7 — 2026-08-10

**Eine Gesamtübersicht ganz oben in der Roadmap — und eine Falle fürs
Store-Material entschärft.**

### Hinzugefügt
- `docs/05-roadmap.md` beginnt jetzt mit einer **Gesamtübersicht auf einen
  Blick**: was gebaut und grün geprüft ist, was für 1.0 offen ist und bei wem
  es liegt, und was in 1.1, 1.2, 2.0 oder nie kommt. Der Inhalt stand vorher
  verteilt über vier Dokumente — wer sich orientieren wollte, musste alle vier
  lesen und selbst zusammensetzen.

### Behoben
- **Foto-Belege und Siri-Kurzbefehle standen weiter in der Pro-Liste**, obwohl
  sie mit 0.32.10 aus 1.0 gestrichen wurden. `04-monetarisierung.md` ist die
  Vorlage fürs Store-Material — von dort wäre beides ungeprüft in die
  Produktbeschreibung gewandert. Ein verkauftes Merkmal, das es nicht gibt, ist
  eine Rückerstattung, eine schlechte Bewertung und im Zweifel eine Ablehnung
  durch die Prüfung. Beide sind jetzt als „erst ab 1.1" gekennzeichnet, mit
  einem ausdrücklichen Hinweis, sie zum Start nicht zu bewerben.

  Dass Pro auch ohne sie trägt, steht daneben: unbegrenzte Zähler und
  Zählwerke, Kosten und Tarife, Abschlagsvergleich, Jahresprognose und der
  PDF-Bericht sind fünf fertige Gründe.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Diese Version ändert nur Dokumente und Versionsnummern._

---

## 0.33.6 — 2026-08-10

**Grün, zusammengeführt, aufgeräumt.**

### Bestätigt
- Der Lauf zu `28a52cf` ist **vollständig grün**: 154 Prüfungen in `PulseCore`,
  **21 von 21** Oberflächenprüfungen, 44 im Klick-Dummy, 18 Screenshots. Damit
  sind 21 Commits von 0.31.0 bis 0.33.5 nach `main` zusammengeführt — Doppeltarif
  in der App, PDF-Bericht, das ganze Werkzeug und drei neue Dokumente.
- Die Messzeile aus 0.33.4 las `breite=400 maßstab=0.673 rahmen=400×566` ab,
  also genau die erwarteten Werte. Damit war belegt: Die Breitenmessung stimmt,
  und der Fehler lag allein im Zuschnitt.

### Entfernt
- Die rote Messzeile in der Berichtsvorschau. Sie hat ihren Zweck erfüllt. Was
  bleibt, ist die Begründung im Code und die Regel in `docs/08-baukasten.md`:
  Nach dem zweiten Fehlversuch nicht weiterraten, sondern die Ansicht ihre
  eigenen Zahlen berichten lassen. Sieben Vermutungen an zwei Fehlern kosteten
  je einen Lauf und klärten nichts; zwei Messungen klärten beides.

### Geändert
- `docs/06-uebergabe.md` neu geschrieben — sie ist eine Momentaufnahme, keine
  Historie. Sie nennt jetzt den grünen Stand auf `main`, die nächsten Schritte
  aus `07-v1-plan.md` und die beiden Zweige, die sich aus der Cloud-Sitzung
  nicht löschen ließen.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber. Die Entfernung der
Messzeile berührt keine Prüfung; der macOS-Lauf auf `main` ist die Gegenprobe._

---

## 0.33.5 — 2026-08-10

**Der Zuschnitt war es: Der Bericht zeigt Inhalt. Und die Erfassung ging nie
auf, weil auf die Karte statt auf ihren Knopf getippt wurde.**

### Bestätigt
- **Der PDF-Bericht trägt Inhalt.** Das Bild aus dem Lauf zu `5f3b9af` zeigt
  sechs Seiten mit Überschriften, Tabellen und Zahlen — zum ersten Mal seit
  0.32.0 überhaupt sichtbar. `alignment: .topLeading` aus 0.33.3 war die
  Ursache: Der Inhalt wurde nicht weggelassen, sondern weggeschnitten.
- Offen bleibt allein der **Maßstab** — die Seiten sind noch etwa ein Sechstel
  zu klein. Die Messzeile aus 0.33.4 liest ihn im nächsten Lauf ab.

### Behoben
- **Die Erfassung öffnete sich nie.** `testCreatingADualTariffMeterAsksForBothNumbers`
  tippte auf die **Karte** des neuen Zählers — die öffnet aber nichts, die
  Erfassung hängt am Knopf „Stand eintragen". Alles Weitere suchte danach
  Zählwerke auf einem Schirm, der noch die Übersicht war. Belegt durch die
  Aufstellung aus 0.33.2: lauter Texte der Übersicht, kein einziger aus der
  Erfassung.

### Geändert
- **Der Knopf „Stand eintragen" sagt jetzt, für welchen Zähler er gilt.**
  Sichtbar bleibt es bei „Stand eintragen" — in der Karte ist das eindeutig,
  der Name steht zwei Zeilen darüber. Für VoiceOver war es das **nicht**: Wer
  vier Zähler hat, fand vier Knöpfe mit demselben Namen und musste sich merken,
  in welcher Karte er gerade steht. Genau die Sackgasse, die Produktprinzip 4
  ausschließt. Aufgefallen ist es einer Prüfung, die den richtigen Knopf nicht
  ansprechen konnte — ein Testproblem, das ein echtes Bedienproblem aufgedeckt
  hat.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber, Zeichenketten in
Ordnung. Die Änderung an der Beschriftung berührt zwei weitere Prüfungen, die
mitgezogen wurden; ob alle greifen, entscheidet der nächste macOS-Lauf._

---

## 0.33.4 — 2026-08-10

**Vier Vermutungen, vier Fehlschläge. Jetzt schreibt die Vorschau ihre eigenen
Zahlen aufs Bild.**

### Angemerkt
- Das Bild aus dem Lauf zu `79a71b2` widerlegt auch die Erklärung aus 0.33.2:
  Die Seiten sind nicht größer geworden, sondern **kleiner** — von rund 95 auf
  rund 60 Punkte Breite. Die Messung an der Bildlaufansicht liefert ebenfalls
  einen falschen Wert, und niemand weiß warum: Der Fühler hängt am Hintergrund
  der `ScrollView`, deren Breite von außen kommt und von nichts abhängt, was
  die Vorschau bestimmt.

| Vermutung | Version | Widerlegt durch |
|---|---|---|
| Vorschau noch nicht fertig | 0.33.1 | 15 statt 4 Sekunden, Bild unverändert |
| Inhalt fehlt | — | Der Text steht nachweislich im Baum |
| Kreisschluss bei der Breitenmessung | 0.33.2 | Seiten wurden **kleiner** |
| Ausrichtung unter `scaleEffect` | 0.33.3 | allein zu wenig |

### Hinzugefügt
- Beim Start mit `-pulse-bericht` steht über den Seiten eine rote Zeile:
  `breite=… maßstab=… rahmen=…×… seiten=…`. Sie erscheint ausschließlich beim
  Bildschirmfoto-Start und nie für einen Nutzer. Damit sagt das nächste Bild
  selbst, welche Zahl falsch ist, statt dass jemand sie errät.

  Der Grund für diesen Schritt steht in `docs/08-baukasten.md` und hat heute
  bereits einmal funktioniert: Beim Doppeltarif-Schalter klärte ein einziger
  Lauf mit Aufstellung mehr als drei Vermutungen davor. Jede weitere Vermutung
  kostet eine Viertelstunde Läuferzeit und bringt nichts.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber. Die Messzeile selbst
ist hier nicht darstellbar — sie braucht den Simulator, und genau dafür ist
sie da._

---

## 0.33.3 — 2026-08-09

**Die Vorschau schnitt ihren eigenen Inhalt weg. Gefunden, weil jemand das Bild
angesehen und die richtige Frage gestellt hat.**

### Behoben
- **Der Verbrauchsbericht zeigte leere Seiten, weil der Inhalt außerhalb des
  Zuschnitts gezeichnet wurde.** `scaleEffect` ändert die **Layoutgröße
  nicht**: Die Seite bleibt 595 × 842 Punkte groß und wird nur kleiner
  gezeichnet. Der Rahmen darunter zentrierte diese unveränderte Box, während ab
  oben links gemalt wird — der sichtbare Inhalt saß dadurch oberhalb und links
  des Zuschnitts und fiel vollständig weg. Übrig blieb der leere Seitenrahmen
  mit Haarlinie. `alignment: .topLeading` am äußeren Rahmen behebt es.

  Zusammen mit dem Kreisschluss aus 0.33.2 verstärkten sich beide Fehler: Je
  kleiner der Maßstab, desto vollständiger der Verlust. Das erklärt, warum die
  Seiten nicht bloß winzig, sondern **restlos leer** aussahen — die Frage, die
  der Gründer beim Ansehen des Bildes stellte und die den Ausschlag gab.

### Hinzugefügt
- `testTheReportCarriesBothTariffsOfADualTariffMeter` prüft jetzt `isHittable`
  statt nur `exists`. Genau diese Prüfung lief grün, während der Bericht leer
  auf dem Schirm stand: Der Text war im Zugänglichkeitsbaum vorhanden und wurde
  trotzdem weggeschnitten. Ein Bericht, den man nicht sehen kann, ist keiner —
  und `exists` allein merkt das nie. Das ist der Test, der den Fehler vorher
  gefangen hätte.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber, Zeichenketten in
Ordnung. Die Behebung selbst braucht einen Simulator und ist hier ungeprüft;
das Bild aus dem nächsten Lauf entscheidet, und es kommt auch bei Rot._

---

## 0.33.2 — 2026-08-09

**Der leere Bericht war ein Kreisschluss in der Vorschau — und der Schalter
sitzt.**

### Behoben
- **Die Vorschau des Verbrauchsberichts zeichnete die Seiten unlesbar klein.**
  `ReportView` maß die verfügbare Breite mit einem `GeometryReader` am
  Hintergrund genau des Stapels, **dessen Breite von den Seiten kommt** — und
  deren Breite kommt aus dieser Messung. Der Maßstab blieb bei einem winzigen
  Wert stehen: sechs schmale, praktisch leere Rahmen in der Mitte des Schirms.
  Gemessen wird jetzt die Bildlaufansicht, deren Breite von außen kommt, und
  `onChange` zieht bei Drehung nach statt nur beim ersten Erscheinen.

  Der Weg dorthin ist die eigentliche Geschichte: Das Bild sah aus wie ein
  leerer Bericht, war aber ein falsch skalierter. Ausgeschlossen wurde es durch
  zwei Messungen — die längere Wartezeit aus 0.33.1 änderte nichts, und
  `testTheReportCarriesBothTariffsOfADualTariffMeter` findet „Arbeitspreis
  Hochtarif" die ganze Zeit im Baum. Das **PDF in der Datei** entsteht über
  einen eigenen Weg und war nie betroffen.

### Bestätigt
- Der Tipper bei 90 % der Breite legt den Schalter um. Belegt, nicht vermutet:
  Der Fehlschlag ist von Zeile 640 auf 727 gewandert, und die Prüfung läuft
  39 statt 21 Sekunden — sie legt den Schalter um, trägt beide Preise ein,
  sichert den Zähler und findet ihn auf der Übersicht.

### Geändert
- Die verbleibende Stelle („Die Erfassung nennt das erste Zählwerk nicht")
  gibt bei einem Fehlschlag alle Texte des Schirms aus, statt eine vierte
  Vermutung zu erzeugen. Ein selbst angelegter Doppeltarifzähler benennt sein
  erstes Zählwerk vermutlich anders als der aus den Beispieldaten — der nächste
  Lauf sagt, wie.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Alle iOS-Quellen und `AppUITests` parsen sauber, Zeichenketten in
Ordnung. Beide Änderungen brauchen einen Simulator und sind hier ungeprüft; das
Bild aus dem nächsten Lauf entscheidet, und es kommt auch bei Rot._

---

## 0.33.1 — 2026-08-09

**Der Schalter wird nie umgelegt — jetzt gemessen statt vermutet. Und der
PDF-Bericht bekommt Zeit, sich zu zeigen.**

### Behoben
- `testCreatingADualTariffMeterAsksForBothNumbers`: Die Aufstellung aus 0.32.9
  hat es benannt — `("Optional("0")") ≠ ("Optional("1")")`. Der Schalter steht
  nach zwei Tippern immer noch auf „aus". Ein `tap()` landet in der **Mitte**
  des Schalters, und die liegt bei einer Formularzeile auf der Beschriftung,
  nicht auf dem Knopf. Die Prüfung tippt jetzt zusätzlich bei 90 % der Breite
  an — dort, wo der Schalter tatsächlich sitzt — und gibt bei einem Fehlschlag
  `isEnabled`, `isHittable`, Rahmen und Wert aus.
- `scripts/run.sh` kennt `PULSE_WARTEN`. Der PDF-Bericht bekommt 15 statt 4
  Sekunden. Vier genügen für jeden Bildschirm, den SwiftUI selbst zeichnet —
  nicht aber für ein Blatt, das erst gesetzt werden muss. Damit wird die Frage
  entscheidbar, die das erste Bild des Berichts aufgeworfen hat: Bleiben die
  sechs Seiten auch nach 15 Sekunden leer, rendert der Bericht leer, und das
  ist ein Produktfehler.

### Angemerkt
- Drei Diagnosen zu derselben Prüfung sind inzwischen widerlegt — 0.32.2,
  0.32.5 und 0.32.9 —, jede durch eine Messung, keine durch ein Argument. Die
  Lehre steht in `docs/06-uebergabe.md` und in `docs/08-baukasten.md`: Nach dem
  zweiten Fehlversuch nicht weiterraten, sondern die Prüfung dazu bringen, den
  Zustand zu berichten. Der eine Lauf mit Aufstellung hat mehr geklärt als drei
  Vermutungen davor.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `AppUITests` parsen sauber, Zeichenketten in Ordnung. Beide Korrekturen
brauchen einen Simulator und sind hier deshalb ungeprüft — der nächste
macOS-Lauf entscheidet, und er liefert dank 0.32.8 in jedem Fall die Bilder._

---

## 0.33.0 — 2026-08-09

**Die selbsttätige Prüfung ist zurück — und das Aufbauschema ist jetzt
übertragbar.**

### Behoben
- **Rückschritt aus 0.32.5 zurückgenommen.** Der macOS-Auftrag war auf `main`,
  Pull-Requests und Zuruf beschränkt worden, weil ein Mac dasselbe in zwei
  statt fünfzehn Minuten prüft. Das stimmt — aber nur, **wenn jemand am Mac
  sitzt.** Sonst wurde ein Arbeitszweig gar nicht mehr geprüft, und wer gerade
  nicht am Rechner ist, stand ohne jede Aussage über die App da. Genau dafür
  gibt es diesen Auftrag. Er läuft wieder bei jedem Push.
- Damit er das auch zu Ende tut, liegt die Nebenläufigkeit jetzt **je Auftrag**
  statt über dem ganzen Ablauf: Die schnelle Prüfung darf weiter abgebrochen
  werden — eine Minute, und ein überholter Stand interessiert niemanden. Der
  App-Build darf es nicht. Ein abgebrochener Build ist keine Aussage, sondern
  eine verlorene Viertelstunde; drei Läufe an einem Tag endeten so, jeder kurz
  vor dem Ziel.

### Hinzugefügt
- `docs/08-baukasten.md`: das Aufbauschema dieses Projekts, aufgeschrieben zum
  Übertragen auf ein anderes. Was allgemein ist und was ausgetauscht werden
  muss, in zehn Schritten — und die sechs Fehler, die es gekostet hat, mit
  Begründung. Sie wiederholen sich in jedem Projekt: das veraltete
  Arbeitsverzeichnis, das vollständig aussieht; der rote Lauf ohne Bilder; der
  Fehlschlag, der nur „fehlt" sagt; der Filter, der nur die erste Zeile zeigt;
  `cancel-in-progress` über dem ganzen Ablauf; der Prüfschritt, der die
  Testquellen auslässt.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `ci.yml` als YAML geprüft: kein Auslöser eingeschränkt, beide Aufträge
mit eigener Nebenläufigkeitsgruppe, `cancel-in-progress` nur beim schnellen._

---

## 0.32.10 — 2026-08-09

**Der Weg zum ersten Go-Live, mit Streichliste.**

### Hinzugefügt
- `docs/07-v1-plan.md`: Was für 1.0 wirklich hinein muss, was gestrichen wird
  und in welcher Reihenfolge. Kernaussage: Der Engpass ist kein Feature,
  sondern das Apple Developer Program — ohne das gibt es kein TestFlight,
  keinen App Store, keine Paywall und keine App-Gruppe fürs Widget.
- Zwei Posten sind für 1.0 gestrichen und stehen jetzt in 1.1: **Foto-Belege**
  (größtes Restrisiko im Umfang — Bilder in CloudKit, Speicherplatz, Export,
  Löschen, Zählerwechsel; und niemand vermisst sie, der die App noch nicht hat)
  und der **Siri-Kurzbefehl**. Dazu der Vermerk, dass beide dann auch nicht in
  der Pro-Beschreibung im Store auftauchen dürfen: Ein verkauftes Merkmal, das
  es nicht gibt, ist eine Rückerstattung und eine schlechte Bewertung.
- Benannt, was bisher nirgends stand und am meisten unterschätzt wird: das
  App-Store-Material — Icon, Bilder je Gerätegröße, Texte, Datenschutzerklärung
  mit erreichbarer URL, Support-Adresse. Es ist nicht angefangen und blockiert
  am Ende die Einreichung.

### Geändert
- `docs/05-roadmap.md` verweist für den 1.0-Umfang auf das neue Dokument und
  führt die beiden Streichungen mit Begründung.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Diese Version ändert nur Dokumente und Versionsnummern._

---

## 0.32.9 — 2026-08-09

**Der Schalter war nie umgelegt. Gemessen, nicht geraten.**

### Behoben
- `testCreatingADualTariffMeterAsksForBothNumbers` tippte auf den Schalter
  „Zwei Preise: Tag und Nacht" und lief weiter, ohne nachzusehen, ob er
  wirklich umgelegt ist. Er war es nicht: Ein `tap()` auf eine Formularzeile
  geht still ins Leere, wenn die Zeile noch in Bewegung ist — hier, weil kurz
  zuvor die Tastatur ausgeblendet wurde und das Formular zurückspringt.
  Die Prüfung suchte danach ein Feld, das die App zu Recht nicht zeigte, und
  meldete „Das Feld für den Nachtpreis fehlt". Sie prüft jetzt den Zustand des
  Schalters, versucht es bei Bedarf ein zweites Mal und sagt andernfalls genau
  das, statt einen Produktfehler zu behaupten.
- **Das Produkt war nie betroffen.** Die Aufstellung aus 0.32.7 hat es belegt:
  drei Textfelder statt vier, und das erste hieß „Arbeitspreis in Euro je kWh"
  statt „Arbeitspreis tagsüber". Beides sagt dasselbe — `hasDualTariff` stand
  auf `false`.
- Nebenbei zwei Diagnosen widerlegt, die 0.32.2 und 0.32.5 zugrunde lagen:
  Der Baum enthält genau **eine** Sammlung, also lag es nicht am Schieben auf
  der falschen Liste; und die Beschriftung hängt tatsächlich am Feld, also war
  auch `matching` statt `containing` nicht die Ursache. Beide Änderungen
  bleiben — sie sind für sich richtig —, aber sie waren nicht die Korrektur.
- Der Fehlerfilter in `scripts/test.sh` und `scripts/pruefen.sh` zeigte nur die
  **erste** Zeile einer Begründung. Ausgerechnet die Prüfung, die bei einem
  Fehlschlag den halben Zugänglichkeitsbaum ausgibt, war damit dort stumm, wo
  sie helfen sollte — die Aufstellung ließ sich nur noch aus dem Artefakt der
  CI holen. Beide zeigen jetzt zwölf Folgezeilen mit.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `AppUITests` parsen sauber. Die Korrektur selbst beruht diesmal auf
einer Messung aus einem macOS-Lauf, nicht auf einer Vermutung — belegt bleibt
sie erst mit dem nächsten Lauf._

---

## 0.32.8 — 2026-08-09

**Ein roter Lauf lieferte bisher keine einzige Aufnahme. Genau verkehrt
herum.**

### Behoben
- Die Screenshots hingen in der CI an `if: success()` und lokal an `APP_OK`.
  Eine einzige rote Prüfung unterdrückte damit **alle sechzehn Bilder** — und
  damit die produktivste Prüfung, die dieses Projekt hat: Sieben der bisher
  gefundenen Darstellungsfehler hat kein Test gefunden, sondern der Blick auf
  ein Bild. Wenn etwas nicht stimmt, braucht man die Bilder mehr als sonst,
  nicht weniger. Ein ganzer Nachmittag ist so blind vergangen: drei Läufe rot,
  kein einziges Bild, und der PDF-Bericht bis heute ungesehen — obwohl die App
  in jedem dieser Läufe gebaut und gestartet wurde.
- Sie entstehen jetzt auch bei einem gefallenen Lauf, in der CI mit
  `continue-on-error`, damit ein gescheiterter Bilderlauf das eigentliche
  Ergebnis nicht überschreibt: Rot bleibt rot, aus dem Grund, aus dem es rot
  war. Voraussetzung bleibt ein fertig gebautes Programm — ist schon die
  Übersetzung gescheitert, gibt es nichts zu fotografieren.
- Der Zweig `screenshots` sagt jetzt, aus welchem Zustand die Bilder stammen.
  Bei einem gefallenen Lauf steht ein Warnhinweis in der Kopfzeile. Ohne ihn
  läse sich der Zweig als Beleg für einen Stand, der durchgelaufen wäre.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `ci.yml` als YAML geprüft, beide Schritte auf `always()` samt
`continue-on-error` ausgelesen. Der Vermerk im Zweig ist gegen ein
Wegwerf-Repository in beiden Fällen durchgespielt — mit Warnhinweis bei „rot",
ohne bei „grün". Ungeprüft bleibt, was Xcode braucht._

---

## 0.32.7 — 2026-08-09

**Zwei Korrekturversuche an derselben Prüfung sind gescheitert. Statt eines
dritten Versuchs sagt der Fehlschlag jetzt, was tatsächlich da ist.**

### Geändert
- `testCreatingADualTariffMeterAsksForBothNumbers` gibt bei einem Fehlschlag
  jedes Textfeld im Zugänglichkeitsbaum aus — Kennung, Beschriftung,
  Platzhalter, Sichtbarkeit — und dazu die Zahl der Sammlungen. Bisher sagte
  er nur „Das Feld für den Nachtpreis fehlt", und damit blieb nur das Raten:
  Zwei plausible Diagnosen (erst die Beschriftung statt des sichtbaren Textes,
  dann `matching` statt `containing` samt oberster Sammlung beim Schieben)
  haben je einen CI-Lauf von dreizehn Minuten gekostet und beide nicht
  gestimmt. Ein Fehlschlag, der nur „fehlt" sagt, ist die eigentliche Ursache
  dieser Schleife.

### Was weiterhin offen ist
- Die Prüfung ist **rot**, und das Produkt ist nach allem, was von hier aus zu
  sehen ist, in Ordnung: `priceSection` zeigt „Arbeitspreis nachts", sobald der
  Schalter steht, und genau diesen Schalter findet und bedient dieselbe Prüfung
  zwei Zeilen vorher. 20 der 21 Oberflächenprüfungen laufen durch, darunter
  beide zum PDF-Bericht.
- **Nach `main` wird deshalb nichts zusammengeführt.** Ein roter Stand wird
  nicht zum Hauptstand gemacht, auch wenn nur eine Prüfung fällt.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `AppUITests` parsen sauber. Der nächste macOS-Lauf ist bewusst kein
Korrekturversuch, sondern eine Messung: Er liefert die Aufstellung, aus der die
Korrektur dann abzulesen ist. Am schnellsten geht das auf einem Mac —
`scripts/pruefen.sh --nur dual` prüft genau diesen einen Fall in etwa zwanzig
Sekunden statt in dreizehn Minuten._

---

## 0.32.6 — 2026-08-09

**Regel 4: Angefangenes wird zu Ende gebracht, ohne Nachfrage.**

### Hinzugefügt
- `CLAUDE.md` bekommt eine vierte Regel. Bisher endete eine Aufgabe für eine
  Sitzung faktisch mit dem Push — was danach kam, hing daran, dass der Nutzer
  nachfragte. Jetzt steht dort: Eine Aufgabe ist erst erledigt, wenn das
  Ergebnis zusammengeführt, aufgeräumt und gemeldet ist. Wer einen Lauf
  anstößt, plant die Nachschau selbst; ein grüner Lauf wird zusammengeführt,
  ein roter eingeordnet und gemeldet, ein noch offener stillschweigend erneut
  nachgesehen. Eine Zwischenmeldung ohne Ergebnis ist eine Störung.
- Dazu die Regel, die heute drei Läufe gekostet hat: **nie pushen, solange auf
  demselben Zweig ein Prüflauf läuft.** `cancel-in-progress` bewertet „neu"
  nach Startzeit und bricht den laufenden Auftrag ab — jedes Mal kurz vor dem
  App-Build, also nach der teuersten Minute und ohne je ein Ergebnis geliefert
  zu haben.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Diese Version ändert nur Dokumente und Versionsnummern; der macOS-Lauf
zu `13fc143` deckt den Code ab, den sie nicht anfasst._

---

## 0.32.5 — 2026-08-09

**Die letzte rote Prüfung berichtigt, und die CI dorthin gestellt, wo sie
Gegenprobe ist statt Warteschlange.**

### Behoben
- `testCreatingADualTariffMeterAsksForBothNumbers` blieb auch nach 0.32.2 rot
  („Das Feld für den Nachtpreis fehlt"). Das Produkt war nie betroffen: Der
  Nachtpreis steht in `priceSection`, sobald der Schalter umgelegt ist, und
  genau dieser Schalter wurde im selben Test gefunden und bedient. Falsch waren
  zwei Dinge in der Prüfung selbst:
  - `app.textFields.containing(…)` sucht die Beschriftung unter den
    **Nachfahren** des Feldes. Ein Eingabefeld hat keine — seit dem
    Barrierefreiheits-Durchgang trägt es sie selbst. Richtig ist `matching`.
    Bei den Textelementen weiter oben fällt der Unterschied nicht auf, weshalb
    dieselbe Schreibweise dort seit Langem unauffällig funktioniert.
  - Der Scroll-Helfer wischte auf `collectionViews.firstMatch`. Bei einem
    vorgeblendeten Formular ist das die Liste **dahinter**: Das Formular bewegt
    sich nicht, das Feld bleibt außerhalb des Bildes, und die Prüfung meldet
    „fehlt", obwohl es da ist. Er nimmt jetzt die oberste Sammlung — was auch
    jede künftige Prüfung an einem vorgeblendeten Formular betrifft.

- Die Syntaxprüfung ließ `AppUITests/` aus — ausgerechnet die Hälfte, deren
  Fehler am teuersten auffallen: Ein Tippfehler dort zeigte sich erst nach dem
  vollständigen App-Build. Jetzt wird auch sie geparst, in `scripts/pruefen.sh`
  und in der CI.

### Geändert
- Der macOS-Auftrag der CI läuft nicht mehr bei jedem Push auf einen
  Arbeitszweig, sondern auf `main`, bei jeder Pull-Request und auf Zuruf
  (`workflow_dispatch`). Seit 0.32.4 prüft ein Mac dasselbe in zwei statt in
  fünfzehn Minuten und liefert die Bilder mit; auf einem Arbeitszweig war der
  Auftrag damit keine Gegenprobe mehr, sondern die Warteschlange davor. Dazu
  kam, dass `cancel-in-progress` ihn bei zügiger Arbeit ohnehin abbrach —
  drei der letzten fünf Läufe endeten ohne Ergebnis und verbrauchten dabei
  eine Dreiviertelstunde macOS-Läufer.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Die Änderung an `ci.yml` ist als YAML geprüft und die Bedingung
ausgelesen. **Die beiden Korrekturen an der Oberflächenprüfung sind
Schlussfolgerung, nicht Messung** — hier gibt es keinen Simulator. Sie werden
mit dem nächsten macOS-Lauf belegt oder widerlegt; bis dahin gilt der Stand als
ungeprüft._

---

## 0.32.4 — 2026-08-09

**Der lokale Lauf liefert jetzt alles, was auch die CI liefert — die Bilder
eingeschlossen. Damit ist die CI die Gegenprobe und nicht mehr das Nadelöhr.**

### Hinzugefügt
- `scripts/pruefen.sh --melden` legt die Screenshots in den Zweig `screenshots`,
  nicht mehr nur die Ergebniszeile nach `pruefungen`. `scripts/mac-start.sh`
  ruft `--melden` von sich aus auf. Vorher war die CI der einzige Weg, wie eine
  Sitzung ohne Zugriff auf den Mac die Bilder je zu sehen bekam — fünfzehn
  Minuten für etwas, das lokal nach zwei Minuten fertig in `build/` liegt.
- `scripts/publish-shots.sh` läuft auch ohne `GITHUB_TOKEN`: Auf einem Mac
  schiebt es über `origin` mit den ohnehin eingerichteten Zugangsdaten. Die
  Kopfzeile im Zweig nennt Herkunft (CI oder Mac) und vermerkt, wenn der Lauf
  auf einem Arbeitsverzeichnis mit nicht eingecheckten Änderungen stattfand —
  sonst läse sich der Zweig später als Aussage über einen Stand, den es nie gab.

### Behoben
- **Ein liegengebliebenes Xcode-Projekt kannte Änderungen an `project.yml`
  nicht.** `scripts/pruefen.sh` und `scripts/run.sh` erzeugten es nur, wenn es
  ganz fehlte. Die CI baut immer von null und hätte den Unterschied nie
  gezeigt: Ein neues Ziel, eine neue Datei oder eine geänderte Versionsnummer
  wäre lokal stillschweigend nicht im Build gewesen — der Lauf grün, die CI
  danach rot, ohne erkennbaren Grund. Beide erzeugen jetzt auch dann neu, wenn
  `project.yml` jünger ist als das Projekt. Diese Version selbst war der erste
  Fall: Sie ändert `MARKETING_VERSION`.

### Geändert
- `README.md`, `CLAUDE.md` und `docs/06-uebergabe.md` sagen jetzt ausdrücklich,
  dass der erste Durchgang auf den Mac gehört und die CI die Gegenprobe ist.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. Der lokale Veröffentlichungsweg ist gegen ein Wegwerf-Repository
durchgespielt: Bilder landen im Zweig, die Kopfzeile nennt Stand und Herkunft,
der Vermerk „mit Änderungen" greift, und ohne `origin` oder ohne Bilder bricht
nichts ab. Die Erkennung des veralteten Projekts ist in allen drei Fällen
geprüft (Projekt fehlt, `project.yml` jünger, Projekt jünger). Ungeprüft bleibt
alles, was Xcode braucht — `sips`, `xcodegen` und der Simulator gibt es hier
nicht; das entscheidet der erste Lauf auf dem Mac._

---

## 0.32.3 — 2026-08-09

**Ein Aufruf, und ein Mac kann alles — inklusive des Schritts, der bisher
fehlte: den aktuellen Stand zu holen.**

### Hinzugefügt
- `scripts/mac-start.sh` führt in einem Durchgang zusammen, was bisher an vier
  Stellen beschrieben war: aktuellen Stand holen, Xcode-Projekt erzeugen,
  Push-Haken einrichten, alles prüfen, Screenshots ablegen und den Ordner
  öffnen. Fehlt Xcode, sagt es das in drei Zeilen statt in einer Fehlermeldung.
- `Am-Mac-starten.command` im Wurzelverzeichnis macht denselben Ablauf per
  Doppelklick im Finder erreichbar — `.command` ist die einzige Endung, die
  macOS von sich aus im Terminal öffnet. Das Fenster bleibt am Ende offen,
  sonst ist das Ergebnis weg, bevor es jemand liest.

### Geändert
- `START-HIER.md` und `README.md` beginnen jetzt mit diesem einen Schritt statt
  mit einer Reihenfolge aus vier Befehlen.
- Der Arbeitszweig ist nach `main` zusammengeführt. Der lange Zweigname in der
  Anleitung entfällt; `git clone` liefert wieder den aktuellen Stand.

### Behoben
- Eine Arbeitskopie auf einem veralteten Zweig sah vollständig aus und war zwei
  Versionen alt. Eine Sitzung hat auf diesem Weg 0.30.1 vollständig geprüft,
  grün gemeldet und für den aktuellen Stand gehalten — der Doppeltarif in der
  App und der PDF-Bericht fehlten in dieser Prüfung ersatzlos, ohne dass etwas
  rot wurde. `scripts/mac-start.sh` holt deshalb **zuerst** und prüft **danach**,
  und nennt Zweig und Version, bevor es loslegt.
- Der Wächter gegen ungesicherte Arbeit sieht nur eingecheckte Dateien an. Eine
  unbeteiligte Notiz im Projektordner hätte sonst den ganzen Ablauf blockiert,
  obwohl ein Zweigwechsel sie nicht anfasst.

_154 Prüfungen in `PulseCore`, alle grün. Klick-Dummy 44 von 44, hell und
dunkel. `PulseData`, App-Build und Oberflächentests konnten hier nicht laufen —
dieser Stand entstand in einem Linux-Container ohne Xcode; die CI deckt sie ab.
`scripts/mac-start.sh` selbst ist unter Linux bis zur Xcode-Prüfung
durchgespielt: Stand holen, Zweigwechsel mit elf neuen Commits, Wächter gegen
ungesicherte Änderungen, Versionsanzeige. Der Teil **ab** Xcode ist ungeprüft
und wird es erst mit dem ersten Lauf auf dem Mac._

---

## 0.32.2 — 2026-08-09

**Zwei Oberflächenprüfungen berichtigt — und eine Übergabe geschrieben.**

### Behoben
- `testCreatingADualTariffMeterAsksForBothNumbers` suchte nach dem sichtbaren
  Text „Arbeitspreis nachts". Den gibt es für VoiceOver seit dem
  Barrierefreiheits-Durchgang in 0.32.0 nicht mehr: Das **Eingabefeld** trägt
  die Beschriftung, der Text daneben ist versteckt. Die Prüfung hat damit eine
  echte Änderung gemeldet und die falsche Schlussfolgerung nahegelegt — sie
  sucht jetzt das Feld.
- `testTheReportCarriesBothTariffsOfADualTariffMeter` fand „Wärmepumpe"
  zweimal: einmal als Auswahl im Bericht, einmal in der Zählerauswahl des
  Verlaufs darunter. Beide sind gültig; gemeint ist die obere.
- Beim Einfügen der Scroll-Hilfe war deren Kommentar in den von `launchEmpty`
  gerutscht. Zwei Funktionen, ein Kommentar, und der stand über der falschen.

### Neu
- **`docs/06-uebergabe.md`** — der laufende Zustand für eine Sitzung, die
  diesen Verlauf nicht kennt: was gebaut, was ungeprüft, was zuletzt rot war
  und warum, worauf zu achten ist. Der **dauerhafte** Teil steht ohnehin in
  Strategie, Architektur, Datenmodell, `CHANGELOG.md` und den Kommentaren im
  Code; diese Datei trägt nur, was sich nicht dorthin schreiben lässt, und
  wird bei jeder Übergabe überschrieben statt fortgeschrieben.

**Weiter offen und ehrlich benannt:** Der PDF-Bericht ist durchgerechnet und
auf den Cent belegt, aber **noch nie als PDF gesehen worden** — das geht nur
auf einem Mac. Dasselbe gilt für die beiden hier berichtigten Prüfungen.

---

## 0.32.1 — 2026-08-09

**Ein Befehl statt fünfzehn Minuten Warten.** Vom Gründer angestoßen, kaum
dass er am Mac saß: Warum auf die CI warten, wenn der Rechner hier steht?

### Neu
- **`scripts/pruefen.sh`** — alles, was die CI prüft, in einem Befehl:
  Zeichenketten, Syntax der iOS-Quellen, `PulseCore`, `PulseData`, App-Bau,
  Oberflächentests, Screenshots und der Klick-Dummy. Auf einem Mac ein bis zwei
  Minuten statt zwölf bis fünfzehn, weil das Ableseverzeichnis liegen bleibt
  und Xcode nur das Geänderte übersetzt.
  - `schnell` lässt den App-Bau weg und braucht Sekunden.
  - `--nur zurueck` läuft eine einzelne Oberflächenprüfung statt einundzwanzig.
  - Der Klick-Dummy läuft **nebenher**, während Xcode baut — er kostet dadurch
    keine Zeit.
  - Oberflächentests laufen auf drei geklonten Simulatoren parallel. Erlaubt
    ist das, weil jede Prüfung ihren Ausgangszustand selbst setzt; `--seriell`
    schaltet es ab.
  - Ein gefallener Schritt bricht nicht ab. Wer drei Dinge kaputt gemacht hat,
    will alle drei sehen und nicht dreimal starten.
- **Dasselbe Skript läuft unter Linux**, macht dort was ohne Xcode geht und
  **benennt**, was es überspringt. Zwei getrennte Abläufe würden auseinander-
  laufen, und dann prüft der eine etwas anderes als der andere.
- **Haken vor dem Push**: `scripts/setup-mac.sh` richtet ihn ein, die schnellen
  Prüfungen laufen vor jedem `git push`. Einmalig überspringen mit
  `--no-verify`.
- **`swiftc -parse` auf den iOS-Quellen**, in der CI und lokal. Ohne SDK, ohne
  Typprüfung, in drei Sekunden — und trotzdem eine ganze Fehlerklasse: ein
  Block, der in der falschen Struktur gelandet ist.

- **Der Zweig `pruefungen`** — eine Zeile je lokalem Lauf: Zeitpunkt, Stand,
  Ergebnis, Umfang, Dauer, Rechner, und ob das Arbeitsverzeichnis sauber war.
  Geschrieben vom Haken vor dem Push. Damit sieht eine Sitzung, die den Mac
  nicht erreicht, ob ein Stand dort schon geprüft wurde — statt auf eine CI zu
  warten, deren Ergebnis längst vorliegt. **Auch Fehlschläge werden gemeldet:**
  Ein Zweig, in dem nur die grünen Läufe stehen, sähe aus wie eine lückenlose
  Erfolgsreihe und sagte damit das Falsche.

- **`.claude/settings.json`** — die Befehle dieses Projekts laufen in einer
  lokalen Sitzung ohne Rückfrage: `scripts/*`, `swift`, `xcodebuild`,
  `xcodegen`, `xcrun`, `git`, Lesen und Schreiben im Projekt. `sudo` bleibt
  gesperrt; es wird hier nirgends gebraucht, und `setup-mac.sh` sagt selbst
  Bescheid, wenn der Nutzer es einmal von Hand braucht. Persönliche
  Abweichungen gehören in `.claude/settings.local.json` und sind nicht
  eingecheckt.
- **`CLAUDE.md` benennt, wo eine Sitzung läuft.** Am Mac mit vollem Zugriff, in
  der Cloud in einem Linux-Container ohne Xcode und ohne Verbindung zu diesem
  Rechner. Die beiden sehen einander nicht — und eine Cloud-Sitzung darf nicht
  behaupten, sie könne dort etwas ausführen.

### Behoben
- **0.32.0 ist auf der CI nicht übersetzt.** Beim Barrierefreiheits-Durchgang
  landete `spokenValue(for:)` in `YearBars` statt in `PeriodBars` — die
  Textersetzung traf das zweite `upperBound` im selben File. Genau der Fall,
  den die neue Syntaxprüfung in drei Sekunden meldet statt nach fünfzehn
  Minuten.

---

## 0.32.0 — 2026-08-09

**Der PDF-Bericht — und ein Durchgang durch Verlauf und Zählerverwaltung.**
Damit ist die Tabelle „Was der Rechenkern kann und die App nicht" leer, bis
auf die Foto-Belege.

### Neu — Verbrauchsbericht
- **Zeitraum und Umfang zur Wahl**, bevor das Dokument entsteht. Oben steht
  das **Abrechnungsjahr des Versorgers**, nicht das Kalenderjahr: Es beginnt
  bei Strom oft im April und bei Gas im Oktober, und wer seine Rechnung prüfen
  will, braucht *ihren* Zeitraum. Für einen gemeinsamen Bericht über mehrere
  Zähler gibt es keinen gemeinsamen Rhythmus — das steht auch so da.
- **Echte A4-Seiten.** Zusammenfassung mit Kosten, Abschlägen und Saldo; je
  Zähler Menge, Zählernummer, Anfangs- und Endstand je Zählwerk, Monatstabelle
  mit Vorjahresvergleich und die Kosten aufgeschlüsselt; zum Schluss eine Seite
  darüber, wie die Zahlen entstehen.
- **Vorschau und Teilen** in der App, Einstieg im Verlauf unter dem Export.
- `ReportBuilder` in `PulseCore`: Der rechnende Teil ist ohne Xcode prüfbar.
  Ein Bericht wird gedruckt und weitergereicht — eine falsche Zahl darin wiegt
  schwerer als eine auf dem Bildschirm.

### Geändert — Barrierefreiheit, dritter Durchgang
- **Diagrammbalken sagen, was im Bild steckt:** Wert *mit Einheit*, Vorjahr und
  „unvollständiger Abschnitt". Vorher las VoiceOver eine nackte Zahl vor — in
  einer App, in der kWh und m³ nebeneinanderstehen, ist das keine Auskunft.
- **Tabellenzeilen als ein Satz.** Der Hinweis „nur 1. bis 15. Januar" stand
  neben der Zahl, ohne erkennbar dazuzugehören — und genau er ist der Grund,
  warum die Zahl kleiner ist.
- **Preisfelder tragen ihre Beschriftung selbst.** Vorher waren es drei
  Stationen: „Arbeitspreis", „0,00, Textfeld", „Euro je Kilowattstunde". Wer
  das Feld erreicht, hatte die Beschriftung schon hinter sich.
- Zählerauswahl meldet, welcher Zähler gewählt ist; Legendenfarben, Kopf- und
  Summenzeile, Vergleichskarte entsprechend zusammengefasst.

### Geändert — Entwurf
- **Der Bericht rechnete noch mit `registers[0]` und dem Zählerpreis.** Beim
  Doppeltarifzähler stand dort der Hochtarif zum falschen Preis, und der
  Niedertarif kam gar nicht vor. Jetzt über den ganzen Zähler, mit einem
  Arbeitspreis je Zählwerk und Ständen je Zählwerk.

### Behoben
- Drei Oberflächenprüfungen fielen in 0.31.0 — alle drei zu Recht:
  - Der neue Abschnitt „Tag und Nacht" schob das Preisfeld unter den
    Bildschirmrand. Ein `Form` baut nur, was sichtbar ist; was darunter liegt,
    existiert für die Prüfung nicht. Die Prüfungen scrollen jetzt.
  - Die Abschlagsprüfung zählte zwei Zähler und fand drei — die neue
    Wärmepumpe hat einen Abschlag. Die Erwartung ist nachgezogen.

### Geprüft
- `PulseCore`: **154 Prüfungen**, elf davon neu für den Bericht. Darunter: Der
  Grundpreis fällt einmal an, die Monatstabelle nimmt nur vollständige Monate,
  in den Saldo fließen nur Zähler mit Abschlag, und über einen Rücksprung
  hinweg wird kein Zählerstand eingesetzt.
- Zwei neue Oberflächenprüfungen: Der Bericht bietet Zeiträume an und erzeugt
  ein Dokument; bei einem Doppeltarifzähler stehen **beide** Arbeitspreise
  darin.
- Zwei neue Bilder (`screenshot-bericht-*`) über den Schalter `-pulse-bericht`.
- Klick-Dummy: 44 Prüfungen in Hell und Dunkel.

---

## 0.31.0 — 2026-08-09

**Doppeltarif (HT/NT) in der App.** Ein Gerät, zwei Arbeitspreise — der
klassische Nachtspeicher- und Wärmepumpentarif. Der Rechenkern konnte das seit
dem ersten Tag, der Entwurf seit 0.30.0; was fehlte, war die Möglichkeit, so
einen Zähler überhaupt **anzulegen** — und alles, was danach kommt.

### Neu
- **Schalter „Zwei Preise: Tag und Nacht"** im Zähler-Editor, neben dem für die
  Einspeisung. Weder „Doppeltarif" noch „HT/NT": Beides sind Wörter von der
  Rechnung. Der Nutzer weiß, dass sein Strom nachts weniger kostet.
- **Zwei Arbeitspreise**, „tagsüber" und „nachts". Der erste heißt erst dann
  „Arbeitspreis tagsüber", wenn es einen zweiten gibt.
- Beide Zahlen werden **in einem Vorgang** erfasst — derselbe Ablauf wie beim
  Zweirichtungszähler, mit dem Weg zurück aus 0.30.1.
- Ein Doppeltarifzähler in den Beispieldaten: **Wärmepumpe**, mit denselben
  Preisen wie im Entwurf.

### Geändert — und das ist der eigentliche Teil
- **`ConsumptionEngine.consumption(meteringPoint:…)`**: Der Verbrauch eines
  Zählers ist die Summe seiner Bezugs-Zählwerke, **zugeschnitten auf den
  Zeitausschnitt, den alle abdecken**. Wer den Hochtarif bis August abgelesen
  hat und den Niedertarif bis Mai, hat für den Zähler eine Aussage bis Mai. Die
  Summe über zwei verschieden lange Zeiträume wäre keine — das ist die
  wiederkehrende Fehlerklasse aus `CLAUDE.md`, und sie steht jetzt als Prüfung
  im Rechenkern.
- Karte, Vorjahresvergleich, Zwölf-Monats-Linie, Verlauf, Vergleichskarte und
  **Widget** rechnen über den Zähler statt über sein erstes Zählwerk. Bei einem
  gewöhnlichen Zähler und beim Zweirichtungszähler ändert sich dadurch nichts:
  Die Einspeisung ist kein Bezug und zählt nicht mit.
- **Der Export verliert nichts mehr.** Bisher ging nur das erste Zählwerk in
  die CSV-Datei — bei einem Doppeltarifzähler die Hälfte der Daten, und die
  Datei sah vollständig aus. Neue Spalte „Bezeichnung", aber nur bei Zählern
  mit mehr als einer Zahl. Gilt in App **und** Entwurf; dort war derselbe
  Fehler.
- **Ein Tarif je Zählwerk**, und der Grundpreis steht nur am ersten: Er gehört
  zum Anschluss, und der Anschluss ist einer.

### Behoben
- Beim Zweirichtungszähler blieb die neue Spalte im Entwurf für den Bezug
  **leer** — daneben stand „Einspeisung", und niemand konnte das Leerfeld
  deuten. Ohne eigenen Namen ergibt er sich jetzt aus der Richtung.

### Geprüft
- `PulseCore`: **143 Prüfungen**, acht davon neu. Darunter die Fehlerklasse als
  Prüfung: Hochtarif bis August, Niedertarif bis Mai — 2.541 kWh bis zum
  1. Juni, nicht 2.916 kWh über zwei verschiedene Zeiträume.
- **Kosten auf den Cent gegen die Handrechnung**: 1.232,0 × 0,31 € +
  1.309,0 × 0,21 € = 656,81 €, Grundpreis 8,90 €/Monat × 12 ÷ 365 × 151 Tage
  = 44,18 €, zusammen **700,99 €** — derselbe Betrag, den der Entwurf zeigt.
- Klick-Dummy: **44 Prüfungen** in Hell und Dunkel, vier davon neu für den
  Export.
- Neue Oberflächenprüfung: Zähler mit zwei Preisen anlegen, beide Felder
  vorhanden, Erfassung fragt Hochtarif und Niedertarif nacheinander.

---

## 0.30.1 — 2026-08-09

**Aus der Erfassung führt wieder ein Weg zurück.** Vom Gründer beim
Ausprobieren gefunden: Wer bei einem Zähler mit zwei Zählwerken den ersten
Stand eingetippt, „Weiter" gedrückt und dann den Tippfehler bemerkt hat, kam
nicht mehr zurück. Der einzige Ausweg war Abbrechen — also alles noch einmal.
Das verstößt gegen Prinzip 4, „keine Sackgasse".

### Behoben
- **„Zurück" ab dem zweiten Zählwerk**, links in der Kopfzeile, „Abbrechen"
  daneben. Im ersten Schritt bleibt es bei „Abbrechen" allein: Dort wäre
  „Zurück" dasselbe und damit eine Wahl ohne Unterschied.
- **Der bereits eingetippte Wert steht beim Zurückspringen wieder da.** Ihn zu
  leeren hieße, die Korrektur mit einer zweiten Eingabe zu bezahlen.
- Gilt in beiden Fassungen — `App/CaptureView.swift` und der Entwurf.

### Geprüft
- Vier neue Prüfungen in `scripts/check-prototype.mjs`: der Weg zurück
  erscheint, „Abbrechen" bleibt daneben erreichbar, der Rücksprung landet beim
  ersten Zählwerk, und der Wert ist wieder da. 36 Prüfungen in Hell und
  Dunkel, alle grün.
- **Oberflächenprüfung** in `testCapturingBothDirectionsInOneGo`: „Zurück" ist
  da, „Abbrechen" bleibt daneben erreichbar, der Rücksprung landet beim ersten
  Zählwerk, und „Weiter" ist wieder freigeschaltet — was nur geht, wenn der
  Wert noch im Zählwerk steht.
- **Zwei neue Bilder** (`screenshot-zurueck-*`) über den Schalter
  `-pulse-capture-step2`. Ohne ihn kam der zweite Schritt auf kein einziges
  Bildschirmfoto: `simctl` kann nicht tippen, und alle Bilder zeigten Schritt 1
  von 2. Ein Knopf, den niemand ansieht, ist ein Knopf, in dem sich ein Fehler
  beliebig lange hält.
- **Eigene Zahlenprobe zum Doppeltarif.** Gemeinsamer Ausschnitt 1.1.–1.6.2026,
  151 Tage: Hochtarif 1.232,0 kWh, Niedertarif 1.309,0 kWh, zusammen
  2.541,0 kWh. Arbeitspreis 1.232,0 × 0,31 € + 1.309,0 × 0,21 € = 656,81 €,
  Grundpreis 8,90 €/Monat × 12 ÷ 365 × 151 = 44,18 €, zusammen **700,99 €** —
  auf den Cent das, was der Entwurf zeigt. Der Grundpreis wird **einmal**
  berechnet, nicht je Zählwerk.
- Danach durch die Erfassung getippt, mit absichtlichem Tippfehler und
  Korrektur über „Zurück": Der falsche Wert wird nicht gesichert. Der
  gemeinsame Ausschnitt reicht dann bis heute (215 Tage), Menge 3.116,0 kWh,
  Kosten 889,97 € — Abweichung zur Handrechnung 0,0000 €.

**Und ein Fehler in meiner eigenen Rechnung, der Regel „Wiederkehrende
Fehlerklasse" bestätigt:** Beim ersten Anlauf habe ich den Hochtarif bis zu
seiner letzten Ablesung am 1.8. gegen den Niedertarif bis 1.6. gerechnet und
kam auf 2.916 kWh statt 2.541. Der Entwurf schneidet richtig auf den
Ausschnitt zu, den **beide** Zählwerke abdecken. Zum elften Mal derselbe
Fehlertyp — diesmal in der Prüfung, nicht im Code.

---

## 0.30.0 — 2026-08-07

**Doppeltarif (HT/NT) im Entwurf.** Ein Gerät, zwei Arbeitspreise — der
klassische Nachtspeicher- und Wärmepumpentarif. Der Rechenkern kann es seit
dem ersten Tag; hier kommt der Entwurf zuerst, weil ein Fehler darin in einer
Minute auffällt statt in zwanzig.

### Geändert
- **Der Arbeitspreis hängt jetzt am Zählwerk, nicht am Zähler.** Bisher gab es
  einen Preis je Zähler plus einen Sonderfall für die Einspeisung. Ein zweiter
  Sonderfall hätte die Stelle unlesbar gemacht; ein Preis je Zählwerk deckt
  beides ab — wie `CostEngine.price(for:tariff:)`.
- **Der Verbrauch eines Zählers ist die Summe seiner Bezugs-Zählwerke.** Bei
  HT/NT ist beides Bezug, und die Karte zeigt, was verbraucht wurde.

### Die Fehlerklasse, zum zehnten Mal
- **Beide Zählwerke müssen denselben Ausschnitt beschreiben.** Im
  Ausgangszustand reicht der Hochtarif bis August, der Niedertarif bis Juni.
  Sie einfach zu addieren ergäbe 2.916 kWh — eine Zahl, in der ein Teil drei
  Monate weiter reicht als der andere. Beschnitten auf den gemeinsamen
  Ausschnitt sind es 2.541 kWh für Januar bis Juni.

  Bemerkenswert: **Meine eigene Nachrechnung war die falsche Seite.** Ich hatte
  2.916 erwartet und musste feststellen, dass ich damit genau den Fehler
  reproduziert hatte, gegen den der Code gebaut ist.
- **Und dabei fiel ein echter Fehler auf, den ich selbst eingebaut hatte:** Die
  Kosten nahmen weiter den Ausschnitt des ersten Zählwerks. Auf einer Karte
  stand damit eine Menge für Januar bis Juni neben einem Betrag für Januar bis
  August. Aufgefallen beim Nachrechnen, nicht in einer Prüfung — 560,20 € statt
  700,99 €.

### Geprüft
- 28 Prüfungen des Entwurfs grün, hell und dunkel.
- Kosten von Hand nachgerechnet, auf dem gemeinsamen Ausschnitt: 700,99 €
  berechnet, 700,99 € erwartet.

### Offen
- In der **App** fehlt der Doppeltarif noch. Der Entwurf zeigt jetzt, wie es
  aussieht und wo die Fallen liegen — genau dafür gibt es ihn.

## 0.29.0 — 2026-08-07

**Barrierefreiheit, dritter Durchgang: der Erfassungsschirm.** Damit ist der
Bildschirm versorgt, an dem das Produkt gewinnt oder verliert.

### Behoben
- **Das Zeichen im Prüf-Banner wuchs nicht mit der Schrift** — feste 13 Punkt
  neben einer Zeile, die auf die dreifache Höhe wachsen kann. Derselbe Fehler
  wie beim Punkt der Statuszeile in 0.28.0, gefunden beim gezielten Suchen
  danach. Das ist der Wert einer benannten Fehlerklasse: Der zweite Fund
  kostet Minuten statt einer Runde.

### Geändert
- Das Zeichen wird nicht mehr vorgelesen. Der Text sagt bereits, ob der Wert
  plausibel ist; vorgelesen wäre es eine Unterbrechung mitten im Satz.
- **Zählwerkname und Fortschritt lesen sich als ein Satz** — „Einspeisung,
  Zählwerk 2 von 2". Getrennt käme der Fortschritt als eigener Brocken nach
  dem Namen, und wer nicht sieht, wie die beiden zusammenhängen, hört zwei
  Angaben statt einer Ortsbestimmung.

### Vorher bemerkt
- Die zwei Prüfungen des zweistufigen Erfassungsflusses suchten „Bezug" und
  „Zählwerk 1 von 2" als getrennte Elemente. Sie prüfen jetzt, dass **beides
  gesagt wird**, nicht in wie vielen Elementen. Vierte Wiederholung dieser
  Lehre, zweite Mal vorher gezogen.

## 0.28.1 — 2026-08-07

### Behoben
- **Die Startzeit-Prüfung flatterte, und der Fehler war meiner.** Sie fiel mit
  15,57 s gegen eine Grenze von 15 s. Im Kommentar derselben Prüfung stand,
  die Zahl schwanke auf einem geteilten Läufer um ein Vielfaches — und dann
  habe ich die Schranke mitten ins Rauschband gelegt.

  Die Korrektur ist nicht, die Zahl zu erhöhen. Der Denkfehler war die zweite
  Schranke: Ein hängender Start heißt, dass die Übersicht **nie** kommt, und
  das prüft `waitForExistence` bereits mit verständlicher Meldung. Eine zweite
  Prüfung derselben Bedingung fügt nichts hinzu außer Flattern.

  Was bleibt, ist die Zahl im Protokoll. Sie ergibt einen Verlauf, und ein
  Verlauf zeigt Verschlechterungen, die keine einzelne Schranke je zuverlässig
  gefunden hätte.

### Stand
- 17 von 18 Oberflächenprüfungen liefen; die eine war diese. Die
  Barrierefreiheits-Änderungen aus 0.28.0 sind damit alle durchgelaufen,
  einschließlich der beiden Tests, die ich vorher angepasst hatte.

## 0.28.0 — 2026-08-06

**Barrierefreiheit, zweiter Durchgang** — und der erste Befund, den die
Großschrift-Bilder aus 0.27.2 geliefert haben.

### Behoben
- **Der Punkt vor der Statuszeile wuchs nicht mit der Schrift.** Neun Punkt
  Größe und sechs Punkt Abstand standen fest im Code. Bei der größten Stufe
  blieb er winzig und schwebte oben neben einem Absatz, dessen erste Zeile
  dreimal so hoch war — er gehört an diese Zeile, nicht an den oberen Rand.
  Beides skaliert jetzt mit `@ScaledMetric`.

  Bemerkenswert daran ist nicht der Fehler, sondern wie lange er unsichtbar
  war: Die Zusage „Dynamic Type bis zur größten Stufe" stand seit dem ersten
  Entwurf im Dokument, und niemand hat je hingesehen. Ein Bild hat gereicht.

### Geändert
- **Der Punkt wird nicht mehr vorgelesen.** Er wiederholt farblich, was der
  Text sagt; vorgelesen wäre er eine Unterbrechung.
- **Eine Zeile im Zähler-Schirm liest sich als ein Satz** — „Gas, 8.285,100 m³
  am 1. Mai 2026" — mit dem Hinweis, was ein Tippen bewirkt. Die beiden
  Symbole tragen nichts bei, was der Text nicht schon sagt.

### Vorher bemerkt statt vom Lauf gemeldet
- Zwei Oberflächenprüfungen suchten den Zählernamen als eigenes Element und
  wären an der zusammengefassten Zeile zerbrochen. Sie prüfen jetzt über den
  Anfang der Beschriftung — dass der Zähler in der Liste steht, nicht wie die
  Liste innen gebaut ist. Das dritte Mal dieselbe Lehre in dieser Sitzung, und
  das erste Mal, dass sie vor dem Lauf gezogen wurde.

### Weiterhin offen
- Erfassungsschirm und Verlauf sind noch nicht durchgegangen. Der Ziffernblock
  und die Diagrammspalten waren bereits versorgt — geprüft, nicht vermutet.
- Die 800 ms auf einem **Gerät**.

## 0.27.2 — 2026-08-06

### Behoben
- **Der Abschlagstest zählt jetzt über den Jahresbetrag.** Das Protokoll aus
  0.27.1 hat die offene Frage beantwortet: Je Zeile stehen zwei Einträge — der
  reine Text und das zusammengefasste Element, das ihn enthält. Das
  Zusammenfassen wirkt also wie gewollt; XCUITest zeigt zusätzlich die
  darunterliegende Ansicht, VoiceOver benutzt den Zugänglichkeitsbaum. Es war
  die harmlose der beiden Deutungen — aber jetzt belegt statt vermutet.
- Meine Kürzung auf 30 Zeichen aus 0.27.1 schnitt genau dort, wo sich die
  beiden Erscheinungsformen unterscheiden. Der Jahresbetrag ist das, was eine
  Abschlagszeile ausmacht; über ihn gezählt fallen sie zusammen.

## 0.27.1 — 2026-08-06

### Behoben
- **Ein Test zählte Elemente statt Aussagen.** Seit dem Zusammenfassen der
  Fußzeile für VoiceOver sieht XCUITest zwei Einträge je Zeile — das
  zusammengefasste Element und seinen Text — und kam auf vier statt zwei.
  Geprüft wird jetzt über die Menge der **verschiedenen** Beschriftungen: Die
  Aussage lautet „genau zwei Zähler zeigen eine Vorschau", nicht „vier
  Elemente". So bleibt sie richtig, unabhängig davon, wie die Oberfläche innen
  aufgebaut ist.
- Der Test schreibt die gefundenen Beschriftungen ins Protokoll. Beim
  Fehlschlag stand nur „4 ist nicht 2" da, und ob VoiceOver die Zeile nun
  doppelt vorliest oder bloß der Test zu genau hinsieht, ließ sich ohne
  Simulator nicht entscheiden. Beim nächsten Mal steht die Antwort da.

### Stand
- 17 der 18 Oberflächenprüfungen liefen bereits; dieser eine war der
  Unterschied. Die Startzeit-Messung ist dabei zum ersten Mal gelaufen.

## 0.27.0 — 2026-08-06

**Barrierefreiheit und Startzeit** — der erste Schritt an einer Zusage, die in
`00-produktstrategie.md` als „nicht verhandelbar" steht und bis heute nie
geprüft wurde.

### Geändert
- **Die Übersichtskarte liest sich als ein Satz.** Zeitraum, Zahl, Einheit und
  Erläuterung waren vier eigene Elemente; VoiceOver las vier Fetzen vor —
  „1. Januar bis 1. Mai", „ungefähr", „1.181", „m³" —, und der Zusammenhang,
  auf den es hier ankommt, ging genau dabei verloren.
- **Jede Fußzeile ebenfalls.** „Kosten bis 1. Mai" und „1.399,41 €" gehören
  zusammen. Getrennt gelesen stünde der Betrag ohne seinen Zeitraum da — das
  ist die wiederkehrende Fehlerklasse dieses Projekts, nur mit den Ohren statt
  mit den Augen.

### Hinzugefügt
- **Zwei Bilder bei der größten Schriftgröße**, die iOS anbietet. „Dynamic Type
  bis zur größten Stufe" stand als Zusage da, ohne dass je jemand hingesehen
  hätte. Ein Bild kostet zwei Sekunden und zeigt sofort, was abgeschnitten
  wird. Der Simulator wird danach zurückgestellt, damit nicht alle künftigen
  Bilder verfälscht sind.
- **Eine Messung der Startzeit** bis zur ersten lesbaren Zahl, die ins
  Protokoll geht.

### Ehrlich gesagt
- **Die Startzeit-Messung prüft die 800-ms-Zusage nicht.** Die gilt für ein
  Gerät; hier läuft ein Simulator auf einem geteilten Läufer, und die Zahl
  schwankt um ein Vielfaches. Wer sie dafür hielte, hätte eine grüne Prüfung
  und keine Gewissheit. Sie taugt für einen Verlauf und dafür, einen
  *hängenden* Start zu fangen — die Grenze ist deshalb bewusst weit gesetzt.
  Die eigentliche Messung gehört auf ein Gerät und bleibt offen.
- Ein Oberflächentest prüfte den Kartentext über den **genauen** Wortlaut und
  wäre am Zusammenfassen zerbrochen. Er prüft jetzt über `CONTAINS` — die
  Aussage statt der Bauform. Vorher bemerkt statt vom Lauf gemeldet; dieselbe
  Lehre wie bei „Kosten seit Jahresbeginn" in 0.21.5.

## 0.26.2 — 2026-08-06

### Behoben
- **Der Wechselschirm ließ sich nicht übersetzen.** `guard let register`
  packte den Wert oben aus, drei Zeilen später band ich ihn noch einmal:
  „initializer for conditional binding must have Optional type, not
  'Register'". Ein Fehler, den ein Compiler in einer Sekunde findet — und der
  hier vier Fassungen lang unentdeckt blieb, weil kein Lauf durchkam.

### Bemerkenswert
- **Die Protokollkorrektur aus 0.22.4 hat sich sofort ausgezahlt.** Der Lauf
  nannte Datei, Zeile, Spalte und Grund. Vorher hätte dort „TEST FAILED"
  gestanden und sonst nichts.
- **Der neue Linux-Auftrag für den Entwurf war in 59 Sekunden grün** — beim
  allerersten Lauf, und während der macOS-Auftrag noch baute.
- Vier Fassungen ohne Bestätigung übereinander, und der Rückstau bestand aus
  **genau einer** falschen Zeile. Das ist ein besserer Ausgang als erwartet,
  ändert aber nichts am Befund: So lange ohne Übersetzer weiterzubauen war
  riskant, und dass es gutging, war zum Teil Glück.

## 0.26.1 — 2026-08-06

**Ein frisch angelegter Zähler ließ sich nicht ablesen.** Gemeldet vom
Gründer beim Ausprobieren — nicht von mir beim Testen. Der erste Schritt, den
ein neuer Nutzer überhaupt macht, und er führte ins Leere.

Es waren zwei Fehler übereinander:

### Behoben
- **`judge()` griff auf `last.value` zu, ohne zu prüfen, ob es eine vorherige
  Ablesung gibt.** Bei einem neuen Zähler stürzte die Plausibilitätsprüfung
  still ab, und „Sichern" blieb gesperrt. Der ältere der beiden Fehler, und
  der, den der Gründer gesehen hat.
- **Der Editor legte ein halbes Zählwerk an** — `{ label: "", readings: [] }`,
  ohne Einheit, ohne Stellen, ohne Kennung. Solange der Ziffernblock diese
  Werte beim *Zähler* holte, fiel das nicht auf; seit 0.26.0 holt er sie beim
  *Zählwerk*, und dann nahm die Eingabe keine Ziffer mehr an. Dieser Fehler
  ist meiner, aus der Runde davor.

  Die Lehre steckt nicht im Tippfehler, sondern im halb gefüllten Gebilde: Ein
  Zählwerk, dem Felder fehlen, die jedes andere hat, ist eine Falle, die auf
  ihre Gelegenheit wartet. Beim Ändern der Zählerart ziehen die Felder jetzt
  ebenfalls mit.

### Hinzugefügt
- **`scripts/check-prototype.mjs` und ein eigener CI-Auftrag auf Linux.** Der
  Entwurf ist der produktivste Fehlerfinder dieses Projekts und wurde bisher
  nur geprüft, wenn ich daran dachte. Vierzehn Prüfungen je Erscheinungsbild,
  darunter genau dieser Weg: Zähler anlegen, ersten Stand eintippen, sichern.
- Der Auftrag läuft auf `ubuntu-latest` und braucht keinen macOS-Läufer. Er
  ist in einer Minute durch, auch wenn der App-Build stundenlang in der
  Warteschlange hängt — was heute mehrfach der Fall war.

### Warum es niemandem auffiel
Jeder Zähler im Entwurf hatte zwei Jahre Historie. Den Fall „noch nie
abgelesen" gab es in der Erfassung schlicht nicht — dieselbe Ursache wie bei
dem Absturz in `lastReading`, der vor ein paar Fassungen an derselben Stelle
saß. Ein Ausgangszustand, der nur den eingeschwungenen Fall zeigt, versteckt
den Anfang.

## 0.26.0 — 2026-08-06

**Der Entwurf erfasst beide Zählwerke.** Die zweistufige Erfassung gibt es in
der App seit 0.22.0 — im Klick-Dummy nicht. Er schrieb ausschließlich nach
`registers[0]`, und die Einspeisung des PV-Zählers ließ sich dort gar nicht
eintragen. Eine Abweichung, die niemandem auffiel, weil man sie nur beim
Durchklicken bemerkt.

### Geändert
- Erfassung läuft über alle Zählwerke nacheinander: Zählwerkname, „Zählwerk 1
  von 2", Knopf „Weiter" statt „Sichern". Gesichert wird erst am Ende und dann
  alles zusammen — ein Abbruch nach dem ersten darf keine halbe Ablesung
  hinterlassen.
- **Stellen und Einheit kommen jetzt vom Zählwerk, nicht vom Zähler.** Vorher
  nahm der Ziffernblock `capMeter.int`/`capMeter.frac`; bei einem Zähler,
  dessen Zählwerke sich darin unterscheiden, hätte er die falsche Maske
  gezeigt. Aufgefallen beim Umbau, nicht im Betrieb.

### Geprüft
- Beide Zählwerke einmal wirklich durchgeklickt: „Bezug / Zählwerk 1 von 2 /
  Weiter", dann „Einspeisung / Zählwerk 2 von 2 / Sichern". Beide Reihen
  wachsen um genau eine Ablesung, kein Überlauf, keine JS-Fehler.

## 0.25.0 — 2026-08-06

**Widget für Sperr- und Startbildschirm.** Der zweite Hebel für Wiederkehr:
Erinnerungen holen jemanden zurück, der die App vergessen hat — ein Widget
sorgt dafür, dass er sie gar nicht erst vergisst.

### Hinzugefügt
- `WidgetSummary` in `PulseCore` mit sechs Prüfungen: eine kleine, für sich
  lesbare Zusammenfassung mit Menge, Zeitraum, Fälligkeit und Symbol.
- `WidgetBridge` schreibt sie nach jeder Änderung als Datei in die App-Gruppe;
  das Widget liest sie und rechnet nichts.
- Zwei Größen. Die kleine zeigt den dringendsten Zähler, die mittlere bis zu
  drei.

### Entschieden
- **Das Widget bekommt keinen Zugriff auf den Speicher.** Eine Erweiterung ist
  ein eigener Prozess mit knappem Speicher und wenigen Millisekunden Zeit.
  Zöge sie SwiftData samt CloudKit auf, um drei Zahlen anzuzeigen, wäre sie
  das langsamste und fehleranfälligste Stück der App — und der häufigste Grund
  für ein leeres Widget ist genau das.
- **Die Zusammenfassung entsteht in `PulseCore`, nicht in der App.** Würde sie
  in der Erweiterung noch einmal formuliert, liefen die beiden auseinander,
  und das Widget zeigte eine andere Zahl als der Bildschirm daneben. Aus
  demselben Grund ist `periodCaption` aus der Übersicht herausgelöst und wird
  nun von beiden benutzt.
- **Fälligkeit hat Vorrang vor dem Zeitraum.** Wer im Vorbeigehen liest, liest
  eine Zeile. Stünde dort der Zeitraum, während ein Zähler seit drei Monaten
  überfällig ist, hätte das Widget die falsche Zeile gewählt.
- **Ohne Daten sagt es, was zu tun ist**, statt leer zu bleiben. Ein leeres
  Widget wird entfernt.
- **Ein Schreibfehler bleibt folgenlos.** Ohne App-Gruppe — etwa in der CI,
  wo ohne Signatur gebaut wird — landet die Datei im eigenen Ordner der App.
  Das Widget sieht sie dann nicht, aber die App läuft. Ein Absturz an dieser
  Stelle wäre absurd: Niemand verliert etwas, wenn ein Widget leer bleibt.
- **Die Datei trägt eine Fassungsnummer**, und eine neuere wird nicht geraten.
  Ein Widget läuft weiter, während die App schon aktualisiert ist — dann
  lieber der leere Zustand als eine Zahl, deren Bedeutung sich verschoben hat.
- Geschrieben wird **atomar**: Läse das Widget genau während des Schreibens,
  bekäme es sonst eine halbe Datei.

### Vorsichtsmaßnahmen ohne Compiler
Das Widget ist das erste Ziel, das ohne lokalen Übersetzer entsteht. Zwei
Stellen habe ich deshalb entschärft, bevor der Lauf sie findet:
- Ein Helfer mit `@ViewBuilder` an einem `some View`-Parameter ist gültiges
  Swift, aber die ausgefallenste Konstruktion der Datei. Ein `if let` kostet
  drei Zeilen mehr und kann nicht überraschen.
- `periodCaption(for:)` gab es nach dem Herauslösen zweimal — mit `MeterRow`
  und mit `ConsumptionResult?`. In einem Abschluss wäre das eine Einladung an
  den Typprüfer, die falsche zu wählen. Die zweite heißt jetzt `periodText`.

### Offen
- Die App-Gruppe braucht ein Entwicklerkonto, um auf einem Gerät zu greifen.
  Im Simulator und in der CI läuft der Ersatzpfad. Das Widget ist damit
  gebaut und übersetzt, aber erst mit dem Apple Developer Program wirklich
  gefüllt.

`PulseCore` steht bei 135 Prüfungen.

## 0.24.0 — 2026-08-06

**Der Entwurf rechnet wie der Rechenkern.** Die offene Abweichung aus 0.23.0
ist geschlossen — und zwar an der Wurzel, nicht durch Nachbauen der Oberfläche.

### Geändert
- **Der Klick-Dummy bildet jetzt eine aufsummierte Reihe**, wie
  `ConsumptionSeries` in `PulseCore`. Vorher rechnete er Verbrauch als
  Differenz zweier **roher** Zählerstände. Das trägt genau so lange, wie der
  Zähler nur steigt; ein Gerätewechsel oder ein Überlauf machte jeden
  Verbrauch negativ. Und weil der Entwurf beides nicht kannte, konnte er
  Fehler darin auch nicht finden — genau dafür gibt es ihn aber.
- `step` spiegelt die Regeln eins zu eins: erklärter Rücksprung bei
  Gerätewechsel, Überlauf ab 90 % der Kapazität, sonst null statt Raten.
  Schwelle und Kapazität sind gegen `PulseCore` abgeglichen.
- Getrennt in `cumulativeAt` (aufgelaufener Verbrauch) und `readingAt`
  (roher Stand). Der Bericht braucht den Stand, alles andere den Verbrauch.
  Die beiden zu verwechseln hieße, nach einem Wechsel den Stand des neuen
  Geräts als Verbrauch auszuweisen.

### Hinzugefügt
- **Der Zählerwechsel ist im Entwurf anklickbar.** Dieselbe Sackgasse wie in
  der App bis 0.23.0: Die Frage „Wurde der Zähler gewechselt?" stand da und
  ließ sich nur mit „Ziffer verirrt" beantworten. Jetzt steht ein Ausweg
  darunter.
- Neue Ablesungen übernehmen die Gerätekennung der vorherigen — sonst risse
  die Kette beim nächsten Rücksprung wieder.

### Geprüft
- Alle Zahlen der Übersicht sind vor und nach dem Umbau **identisch**. Das war
  die Anforderung: Ohne Wechsel und ohne Überlauf muss die Reihe genau
  dasselbe liefern.
- Vier Fälle einzeln durchgerechnet — ohne Wechsel 600, mit Wechsel 800,
  unerklärter Rücksprung 800, Überlauf 550. Bei zweien wich das Ergebnis von
  meiner Erwartung ab, und **beide Male lag die Erwartung falsch**, nicht der
  Code: Nach einem unerklärten Rücksprung zählt `PulseCore` weiter, statt zu
  verwerfen, und beim Überlauf hatte ich schlicht falsch addiert.
- Der Wechsel einmal wirklich durchgeklickt, hell und dunkel: Verbrauch bleibt
  bei 1.607 kWh, der Stand springt von 49.157,4 auf 42. Zwischen Endstand und
  Anfangsstand vergeht kein Verbrauch — richtig so.

## 0.23.0 — 2026-08-06

**Zählerwechsel.** Der Erfassungsschirm fragte seit jeher „Wurde der Zähler
gewechselt, oder hat sich eine Ziffer verirrt?" — und nahm die Antwort nicht
entgegen. Eine Frage ohne Antwortmöglichkeit ist eine Sackgasse, und die sind
in diesem Produkt ausgeschlossen (Produktprinzip 4). `MeterDevice`,
`Reading.deviceID` und `MeteringPoint.device(on:)` lagen im Rechenkern seit
dem ersten Tag bereit; die App benutzte davon nichts.

Ein Wechsel ist kein Randfall: Netzbetreiber tauschen turnusmäßig, und beim
Einbau eines digitalen Zählers fängt der Stand wieder bei null an.

### Hinzugefügt
- **Ein Wechselschirm mit zwei Zahlen** — Endstand des alten Geräts,
  Anfangsstand des neuen, dazu die Gerätenummer. Zwei und nicht eine: Ein
  Wechsel ist kein Nullsetzen. Beide Stände beschreiben denselben Moment, und
  nur mit beiden bleibt der Verbrauch bis zum Wechseltag erhalten.
- **Zwei Einstiege.** Im Erfassungsschirm erscheint „Der Zähler wurde
  gewechselt", sobald der neue Stand unter dem alten liegt — genau dort, wo
  die Frage steht. Und im Zählereditor, für den, der es einträgt, während der
  Monteur noch da ist.
- Jede neue Ablesung trägt jetzt die Kennung des verbauten Geräts. Ohne sie
  risse die Kette nach dem Wechsel wieder: Der Rechenkern erkennt den
  erklärten Rücksprung nur, wenn **beide** benachbarten Ablesungen wissen, auf
  welchem Gerät sie entstanden sind.

### Entschieden
- **Die Zeitstempel der beiden Stände werden von Hand gesetzt.** Beide liegen
  am selben Tag, und dann entscheidet `createdAt` über die Reihenfolge.
  Zweimal `Date()` kann denselben Augenblick liefern, und Swifts `sorted` ist
  **nicht stabil** — die Reihenfolge wäre undefiniert gewesen. Stünde der
  Anfangsstand vor dem Endstand, sähe der Rechenkern einen Absturz von 50.600
  auf 0. Eine Prüfung hält fest, dass die umgekehrte Reihenfolge tatsächlich
  ein anderes Ergebnis liefert — sonst prüfte der Zeitstempel nichts.
- **Vor dem ersten Wechsel wird das ausgebaute Gerät nachgetragen**, mit der
  ersten Ablesung als Einbaudatum. Alte Ablesungen behalten ihre leere
  Kennung; der Übergang von leer auf gesetzt ist ein normaler Zuwachs. Eine
  Prüfung deckt genau diese Kette ab — die bestehende setzte eine Historie
  voraus, in der jede Ablesung schon ein Gerät kennt, und so sieht kein
  gewachsener Bestand aus.

### Offen und benannt
- **Der Entwurf bildet den Wechsel noch nicht ab.** Er interpoliert direkt auf
  den Zählerständen, während `PulseCore` über eine aufsummierte Reihe rechnet.
  Ein Rücksprung machte dort jeden Verbrauch negativ. Nachzuziehen heißt, im
  Entwurf zuerst dieselbe kumulative Reihe einzuführen — ein Umbau seines
  Kerns, kein Zusatz, und deshalb nicht nebenbei am Ende einer Runde. Es ist
  der nächste Schritt am Entwurf, bevor eine weitere Fähigkeit dazukommt.

`PulseCore` steht bei 129 Prüfungen.

## 0.22.4 — 2026-08-06

### Behoben
- **Ein abgebrochener Lauf hinterließ keine Spur.** Die Korrektur aus 0.21.5
  leitete die gesamte Ausgabe in eine Datei und gab die Begründungen nur im
  **Fehlerzweig** aus. Ein Lauf, der abgebrochen wird statt fehlzuschlagen,
  erreicht diesen Zweig nie — auf der Konsole stand dann nichts, und ohne
  Zugriff auf die Artefakte war nicht einmal zu sehen, wie weit er gekommen
  war. Eine Blindstelle gegen eine andere getauscht.

  Jetzt über `tee`: Die Datei bleibt vollständig, und auf der Konsole läuft
  mit, welche Prüfung gerade lief. Der Exitcode kommt über `PIPESTATUS`
  durch — gegengeprüft mit einem Versuchsaufbau, der 65 zurückgibt.

### Bemerkenswert
- Drei Läufe hintereinander sind an GitHubs Infrastruktur gescheitert, nicht
  am Code: „Failed to resolve action download info. Service Unavailable",
  zweimal noch vor `actions/checkout`, einmal als Abbruch mitten in den
  Oberflächentests. Der letzte inhaltlich vollständige Lauf ist 39 auf
  0.22.1 — grün.

## 0.22.3 — 2026-08-06

### Behoben
- **Die Abschlagsvorschau rechnete beim PV-Zähler, als gäbe es die Anlage
  nicht.** Sie bekam nur die Ablesungen des Bezugs; die Einspeisung fiel
  stillschweigend weg. Aufgefallen ist es daran, dass auf der Karte **auf den
  Cent** derselbe Wert stand wie vor der Einrichtung — 90,30 € Guthaben —
  während der Entwurf an derselben Stelle 283 € zeigte. Ohne den Abgleich mit
  dem Klick-Dummy wäre die Zahl plausibel durchgegangen.

### Entschieden
- **Die beiden Ablesungslisten heißen jetzt `primary` und `everything`.**
  Beide hießen `readings`, und beim Umstellen auf den Zweirichtungszähler habe
  ich an einer von vier Stellen die falsche stehenlassen. Ein Name, der die
  Verwechslung nicht bemerkbar macht, ist ein Fehler, der auf seine
  Gelegenheit wartet. Menge, Stand und Vorjahresvergleich gehören zum Bezug —
  sonst stünde bei einem PV-Zähler der Einspeisestand auf der Karte. Kosten,
  Vorschau und Einspeisezeile gehören zur Messstelle.

### Bemerkenswert
- Der Grundpreis läuft über den Zeitraum **bis heute**, der Arbeitspreis nur
  über den abgelesenen. Beim Stromzähler sind das fünf Tage und 2,12 € — die
  Kostenzeile heißt „bis 1. August" und enthält Grundpreis bis zum 6. Der
  Unterschied ist gewollt: Der Grundpreis läuft auch weiter, wenn niemand
  abliest. Hier festgehalten, damit ihn niemand später als Fehler „korrigiert".

## 0.22.2 — 2026-08-06

Der zweistufige Erfassungsschirm aus 0.22.0 war weder fotografiert noch
geprüft. `-pulse-capture` öffnet den ersten Zähler, und das ist Gas mit einem
einzigen Zählwerk — der neue Ablauf kam auf keinem der zehn Bilder vor.

Das ist dieselbe Lücke wie beim Zähler-Schirm in 0.21.4, nur eine Ebene
tiefer: Ein Ablauf, den niemand ansieht, ist einer, in dem sich ein Fehler
beliebig lange hält. Heute haben Bildschirmfotos vier Fehler gefunden, drei
davon in derselben Stunde.

### Hinzugefügt
- `-pulse-capture-pv` öffnet die Erfassung beim Zweirichtungszähler. Zwei
  weitere Bilder je Lauf, hell und dunkel — damit sind es zwölf.
- Zwei Oberflächenprüfungen: der Weg über beide Zählwerke („Bezug", „Weiter",
  „Einspeisung", „Sichern") und die Einspeisezeile auf der Karte.

### Behoben
- Über `testCostIsLabelledWithThePeriodItCovers` standen seit 0.21.5 zwei
  Dokumentationskommentare übereinander — beim Ersetzen der Funktion war der
  alte stehengeblieben.

## 0.22.1 — 2026-08-06

Zwei Fehler aus 0.22.0, beide vom ersten Bildschirmfoto gefunden, das den
neuen Zähler zeigte. Auf der Stromkarte stand „Einspeisung 2.086 kWh ≈ 79,02 €
vergütet" — bei 8,2 ct hätten es 171 € sein müssen. Die Differenz war beide
Male derselbe Betrag: ein Grundpreisanteil von 89,90 €.

### Behoben
- **Ein Zweirichtungszähler zahlte den Grundpreis zweimal.** Die Rechnung über
  eine ganze Messstelle summierte die Grundpreise ihrer Zählwerke. Der
  Grundpreis gehört aber zum Anschluss, nicht zum Zählwerk — ein Gerät bekommt
  eine Rechnung. Gezählt wird jetzt je Tarifabschnitt: dieselbe Tarifkennung
  im selben Zeitraum ist derselbe Grundpreis. Zwei Zählwerke mit **eigenen**
  Tarifen behalten dagegen jeder seinen; eine zweite Prüfung hält das fest,
  damit die Korrektur nicht ins Gegenteil überschießt.
- **Die Einspeisevergütung auf der Karte nahm den Gesamtbetrag statt des
  Arbeitspreisanteils.** In `total` steckt auch der Grundpreis, und der wurde
  dadurch von der Gutschrift abgezogen.

### Bemerkenswert
- **Der Entwurf hatte hier recht und der Rechenkern unrecht.** Der Klick-Dummy
  rechnet den Grundpreis seit jeher einmal je Zähler. Bisher lief die Prüfung
  meist andersherum — das ist das erste Mal, dass die kürzere Fassung die
  gründlichere geschlagen hat.
- Beide neuen Prüfungen schlagen auf der alten Fassung fehl: 240 € statt 120 €
  Grundpreis, 500 € statt 380 € gesamt. Ein Test, der auch vorher grün gewesen
  wäre, hätte nichts bewiesen.

## 0.22.0 — 2026-08-06

**Photovoltaik.** Der Rechenkern konnte Zweirichtungszähler seit dem ersten
Tag, der Entwurf zeigte sie — nur die App kannte sie nicht. Wer eine PV-Anlage
hat, konnte seinen Zähler damit gar nicht abbilden, und in Deutschland ist das
längst keine Randgruppe mehr.

### Hinzugefügt
- **Ein Schalter „Einspeisung ins Netz"** im Zählereditor, sichtbar nur bei
  Strom. Dazu ein Feld für die Einspeisevergütung.
- **Der Erfassungsschirm fragt nacheinander nach beiden Zahlen** — erst Bezug,
  dann Einspeisung, mit „Weiter" statt „Sichern" dazwischen. Keine Auswahl
  davor: Wer vor dem Zähler steht, liest beide Zahlen in einem Zug ab; eine
  Auswahl hieße erst entscheiden, dann tippen, dann noch einmal öffnen.
- **Die Übersichtskarte zeigt die Einspeisung** mit Menge und Vergütung, und
  zwar **über** den Kosten: Der Betrag darunter ist bereits netto.
- Der Ausgangszustand enthält jetzt einen Stromzähler mit PV — sonst sähe
  weder ein Bildschirmfoto noch ein Test den Fall je.

### Behoben
- **Die Abschlagsvorschau rechnete bei PV systematisch falsch.** Sie nahm die
  Nettokosten der ganzen Messstelle — Bezug minus Vergütung — und skalierte
  sie mit dem Hochrechnungsfaktor des **Bezugs**. Das stimmt nur, wenn beide
  Zählwerke denselben Ausschnitt abdecken; Bezug und Einspeisung laufen aber
  gegenläufig durchs Jahr. Im August ist der Bezug fast durch, die Einspeisung
  noch lange nicht. Es ist die wiederkehrende Fehlerklasse aus CLAUDE.md, zum
  neunten Mal: eine Aussage über einen Zeitraum, den die Zahl nicht abdeckt.
  Jedes Zählwerk bekommt jetzt seine eigene Hochrechnung.

  Zwei Prüfungen halten das fest; die eine schlägt auf der alten Fassung mit
  483,98 € gegen erwartete 422,81 € fehl. Nachgerechnet von Hand — und die
  erste Handrechnung war falsch, nicht der Rechenkern.
- **Der Entwurf rechnete die Abschlagsvorschau brutto**, während die
  Kostenzeile derselben Karte netto war. Zwei Zahlen nebeneinander, die sich
  widersprachen. Beim Stromzähler springt das Guthaben dadurch von 90 € auf
  283 € — 193 € hochgerechnete Jahresvergütung, von denen bis zum 1. August
  134 € aufgelaufen sind. 69 % des Jahresertrags bis Ende Juli, für eine
  PV-Anlage die richtige Größenordnung.
- **Zwei Ablesungen desselben Geräts werden zusammen festgeschrieben.** Bisher
  sicherte der Speicher jeden Wert einzeln; ein Fehler beim zweiten Zählwerk
  hätte den ersten allein stehen lassen. Er sähe aus wie eine vollständige
  Ablesung, und der Rechenkern bildete daraus einen Verbrauch für einen
  Zeitraum, in dem die Gegenrichtung fehlt.

### Entschieden
- **Die Einspeisung lässt sich nicht mehr abschalten, sobald Werte dafür
  vorliegen.** Der Schalter ist dann gesperrt, mit Begründung. Ein Zählwerk zu
  entfernen, an dem Ablesungen hängen, hieße Daten zu verlieren, die der
  Nutzer selbst eingetragen hat.
- **Kein Wort über Zählwerke in der Oberfläche.** Der Nutzer sieht ein Gerät
  mit zwei Zahlen darauf, und genau so steht es da: „Für Zähler, die in beide
  Richtungen zählen." Beim Zweirichtungszähler heißt das erste Zählwerk
  „Bezug" — allein wäre das Wort nichtssagend, neben „Einspeisung" sagt es
  alles.

## 0.21.5 — 2026-08-06

### Behoben
- **Ein Oberflächentest hielt die falsche Formulierung fest.** Er prüfte auf
  den Wortlaut „Kosten seit Jahresbeginn" und ist deshalb an der Korrektur aus
  0.21.4 zerbrochen — zu Recht. Er prüft jetzt die Eigenschaft statt des
  Satzes: dass eine Kostenzeile da ist, dass ein Betrag dabeisteht, und dass
  beim überfälligen Zähler ein Enddatum genannt wird. Bewusst als vorhandene
  Aussage und nicht als fehlende: Am Ersten eines Monats wäre „seit
  Jahresbeginn" beim Stromzähler richtig, und eine Verneinung hinge am
  Kalender.
- **Die CI verschwieg, warum eine Prüfung gefallen ist.** `-quiet` nennt die
  Namen der gefallenen Tests, aber keine Begründung. Ein Lauf, der „testX ist
  gefallen" sagt und den Grund für sich behält, kostet zwanzig Minuten fürs
  Raten — genau das ist heute einmal passiert. Das Protokoll geht jetzt
  vollständig in eine Datei, und bei einem Fehlschlag stehen die Begründungen
  auf der Konsole. Die Datei liegt zusätzlich im Artefakt.

### Geändert
- Die Roadmap stand auf 0.9.0 und behauptete, `PulseUI` und der
  Erfassungsschirm seien offen. Sie führt jetzt den tatsächlichen Stand — und
  eine Tabelle, die nebeneinanderstellt, was der Rechenkern kann und was die
  App davon anbietet. Dieser Abstand ist der gefährlichste Zustand im Projekt:
  Er sieht in den Tests grün aus und ist trotzdem nicht da. Am größten ist er
  beim Zweirichtungszähler — `PulseCore` rechnet die Einspeisung seit dem
  ersten Tag, der Entwurf zeigt sie, die App kennt sie nicht.

## 0.21.4 — 2026-08-06

Die erste Runde, in der die zurückgeholten Screenshots wieder Fehler gefunden
haben — beide in derselben Stunde, in der sie wieder sichtbar wurden.

### Behoben
- **„Kosten seit Jahresbeginn" stimmte nicht.** Auf der Karte des Gaszählers
  stand am 6. August der Zeitraum „1. Januar bis 1. Mai" — richtig, denn seit
  dem 1. Mai gab es keine Ablesung. Zwei Zeilen tiefer standen 1.399,41 €
  „seit Jahresbeginn". Drei Monate, die der Betrag nicht enthält. Die Zahl war
  richtig, der Satz darüber nicht; es ist die wiederkehrende Fehlerklasse aus
  CLAUDE.md, diesmal in der Beschriftung statt in der Rechnung. Die Zeile
  nennt jetzt denselben Ausschnitt wie die Kopfzeile der Karte.
- **Die Bildschirmfotos hingen voneinander ab.** `-pulse-reset` wurde in
  `OverviewView` ausgewertet, und SwiftUI baut einen Tab erst, wenn er
  sichtbar wird. Ein Lauf, der direkt im Zähler-Schirm begann, erreichte diese
  Stelle nie und zeigte, was der vorherige Start hinterlassen hatte — nach
  `-pulse-empty` also „Noch kein Zähler", während die Übersicht drei Zähler
  führte. Der Verlauf-Schirm war nur durch die Reihenfolge zufällig richtig.
  Der Ausgangszustand entsteht jetzt in `LaunchFixture` beim Start der App.

### Entschieden
- **Ein fehlgeschlagener Ausgangszustand bricht ab, statt weiterzulaufen.**
  Stillschweigend leer weiterzumachen sähe auf dem Bild aus wie der Kaltstart
  — also wie ein gültiger Zustand. Genau daran wäre der Fehler wieder
  unsichtbar. Erreichbar ist die Stelle nur über einen Startschalter, den kein
  Nutzer setzt.

### Geändert
- Der Klick-Dummy zeigt jetzt ebenfalls Stand und Kosten auf der Karte. Beide
  Zeilen gab es bisher nur in der App — und es waren ausgerechnet die zwei,
  an denen der Beschriftungsfehler saß. Im Entwurf hätte ihn niemand sehen
  können, weil es sie dort nicht gab.
- Die Einspeisung steht im Entwurf **über** den Kosten, nicht darunter: Der
  Betrag ist bereits netto. Darunter zöge jeder Leser die Vergütung ein
  zweites Mal ab.
- Der Hinweis über der Übersicht sagt im Entwurf „Vorschau" statt „Prognose",
  wie in der App.

## 0.21.3 — 2026-08-06

Keine Produktänderung — eine Prüfung, die verlorengegangen war, ist wieder da.

### Hinzugefügt
- **Die Screenshots jedes Laufs liegen jetzt im Zweig `screenshots`.** Bisher
  gab es sie nur als Artefakt, und an ein Artefakt komme ich aus der
  Entwicklungsumgebung heraus nicht heran: Der Weg zur GitHub-API ist dort
  gesperrt, git dagegen läuft. Damit war die produktivste Prüfung dieses
  Projekts stillschweigend ausgefallen — sieben der bisher gefundenen
  Darstellungsfehler hat kein Test gefunden, sondern der Blick auf ein Bild.
- `scripts/publish-shots.sh` verkleinert die zehn Bilder auf 1000 Pixel Höhe
  und legt sie als JPEG ab. Aus über drei Megabyte werden rund dreihundert
  Kilobyte; für Anordnung, Kontrast und Zahlen reicht das bei weitem.

### Entschieden
- **Der Zweig trägt immer nur einen Stand.** Ein frisch angelegtes Repository
  wird mit `--force` geschoben, damit weder Historie noch Objektlager wachsen.
  Wer einen älteren Stand braucht, findet ihn im Artefakt des jeweiligen Laufs.

### Behoben
- Die README behauptete, Verlauf und Zähler seien Platzhalter. Das stimmt seit
  0.18.0 nicht mehr — beide sind vollwertige Bildschirme.

## 0.21.2 — 2026-08-06

### Behoben
- **Die Erinnerungen ließen sich immer noch nicht übersetzen — und meine
  Diagnose in 0.21.1 war falsch.** Nicht die Rückgabewerte waren das Problem,
  sondern das `@MainActor` am Typ `Reminders`. Es ordnet `center` dem
  Hauptakteur zu, und weil die Methoden von `UNUserNotificationCenter` nicht
  isoliert sind, wird **jeder** Aufruf zum Grenzübertritt — auch der, bei dem
  nur der Empfänger hinübergereicht wird (`sending 'self.center' risks causing
  data races`). Die Rückrufe aus 0.21.1 haben ein Symptom kuriert.

### Entschieden
- **Ein Typ, der nur eine threadsichere Systemschnittstelle umhüllt, bekommt
  keine Isolation.** `UNUserNotificationCenter` ist selbst threadsicher;
  `@MainActor` darüberzulegen macht die Sache nicht sicherer, sondern nur
  unübersetzbar. `Reminders` reicht jetzt ausschließlich `Sendable`-Werte
  heraus — Status als Aufzählung, Anzahl als Zahl —, und die Oberfläche wartet
  vom Hauptakteur aus darauf. Die Begründung steht im Kopf der Datei, damit
  der dritte Anlauf nicht nötig wird.

## 0.21.1 — 2026-08-06

### Behoben
- **Die Erinnerungen aus 0.21.0 ließen sich nicht übersetzen.**
  `UNNotificationSettings` und `[UNNotificationRequest]` sind nicht
  `Sendable`; unter Swift 6 dürfen sie die Isolationsgrenze nicht überqueren,
  und ein `await` vom Hauptakteur aus scheitert daran. Jetzt läuft beides über
  den Rückruf, und herüber kommt nur, was unbedenklich ist: der Status als
  Aufzählung und die Anzahl als Zahl.

Diese Fehlerklasse kann ich unter Linux nicht finden — `UserNotifications`
gibt es dort nicht, und `PulseCore` allein zu übersetzen sagt darüber nichts.
Sie fällt erst auf dem macOS-Läufer auf.

## 0.21.0 — 2026-08-06

**Erinnerungen.** Der Retention-Motor: Ohne sie kommt niemand nach drei
Monaten zurück, und dann laufen alle anderen Funktionen leer — der Verlauf
bleibt kurz, der Vorjahresvergleich entsteht nie, die Abschlagsvorschau rechnet
ins Blaue.

### Hinzugefügt
- `ReminderEngine` in `PulseCore` mit neun Prüfungen. Rechnet aus, wann ein
  Zähler wieder abgelesen werden sollte.
- Lokale Mitteilungen, abends um 18 Uhr im Rhythmus jedes Zählers. Ohne Konto,
  ohne Server, ohne Netz.
- Ein Schalter auf dem Zähler-Schirm statt in Einstellungen: Dort denkt der
  Nutzer ohnehin über Ableserhythmen nach, und die Systemfrage nach Erlaubnis
  wird nur **einmal** gestellt — sie soll in einem Moment kommen, in dem klar
  ist, wofür.
- Nach jeder Ablesung werden die Termine neu geplant. Eine stehengebliebene
  alte Mitteilung käme sonst, wenn längst nichts mehr fällig ist.

### Entschieden
- **Fälligkeit auf dem Schirm und Erinnerung rechnen jetzt über dieselbe
  Funktion.** Vorher waren es zwei getrennte Rechnungen für dieselbe Frage;
  die laufen früher oder später auseinander, und dann kommt eine Mitteilung,
  während auf dem Schirm nichts fällig ist. Ein Test prüft an sieben Tagen um
  die Grenze herum, dass beide dieselbe Antwort geben.
- **Ein überfälliger Zähler wird heute erinnert, nicht rückwirkend.** Eine
  Mitteilung für einen vergangenen Tag lässt sich nicht zustellen — der Zähler
  bliebe für immer stumm, und zwar genau der, der die Erinnerung am nötigsten
  hat.
- **Höchstens 32 Termine gleichzeitig.** iOS nimmt 64 lokale Mitteilungen an;
  wer sehr viele Zähler führt, bekäme sonst irgendwann keine mehr, und welche
  wegfallen, entschiede das System statt der App.
- **18 Uhr, nicht morgens.** Ein Zählerstand wird abgelesen, wenn jemand zu
  Hause ist und in den Keller gehen kann.

### Behoben
- `ReminderEngine.schedule` war als verkettete Ausdrucksfolge geschrieben, an
  der der Typprüfer über zwei Minuten rechnete und dann aufgab. Mit benannten
  Zwischenschritten übersetzt dasselbe in Sekunden.

## 0.20.0 — 2026-08-06

### Hinzugefügt
- **Menge / Kosten** in der Verlaufstabelle. Der Umschalter erscheint nur,
  wenn für den Zähler ein Tarif hinterlegt ist — ohne Preise gäbe es nichts
  umzuschalten.
- Nur in der Tabelle, nicht im Diagramm: Ein Balken, der mal kWh und mal Euro
  bedeutet, sieht in beiden Fällen gleich aus. In einer Tabelle steht die
  Einheit in der Kopfzeile, und der Oberflächentest prüft genau das —
  Euro-Beträge dürfen nicht unter „Verbrauch" stehen.
- Abschnitte ohne verwertbaren Tarif bleiben in der Kostenspalte leer statt
  null, und die Summe darunter sagt „unvollständig". Eine Null wäre die
  Aussage „hat nichts gekostet", die niemand gemacht hat.

### Behoben
- **Jeder Push löste zwei CI-Läufe aus**, solange eine Pull-Request offen war:
  einmal `push`, einmal `pull_request`. Beide lagen in verschiedenen
  Nebenläufigkeitsgruppen und bauten dieselbe App zweimal. Die Gruppe ist
  jetzt auf den Zweignamen normalisiert.

### Geändert
- Der Arbeitszweig ist nach dem Zusammenführen frisch von `main` aufgesetzt.

_Am Klick-Dummy ändert sich nichts: Menge und Kosten gibt es dort seit 0.9.
Diesmal hat die App aufgeholt, nicht der Entwurf._

## 0.19.1 — 2026-08-06

### Behoben
- **Der Abschlag auf der Karte war zu klein.** Bei 160 € im Monat stand dort
  „Abschlag 1.146,74 € im Jahr" — sieben Zwölftel. Ich hatte
  `runningBillingPeriod` verwendet, das den Zeitraum **am heutigen Tag
  abschneidet**, wo der ganze Abrechnungszeitraum gemeint war. Die Folge war
  nicht nur eine falsche Beschriftung: Hochgerechnete Jahreskosten wurden
  gegen sieben Monate Abschlag gestellt, und aus einem Guthaben wurde eine
  Nachzahlung. Es ist die wiederkehrende Fehlerklasse aus CLAUDE.md in neuem
  Gewand — eine Aussage über einen Zeitraum, den die Zahl nicht abdeckt.
  `MeteringPoint.currentBillingPeriod(on:)` liefert jetzt den ganzen Zeitraum,
  und der Unterschied zu `runningBillingPeriod` ist in beiden Dokumentationen
  benannt.
- **Ein volles Jahr ergab 12,03 Monate.** `lengthInMonths` zählte über
  `dayCount` und damit beide Grenztage. Ein Abrechnungszeitraum ist aber
  halboffen — der nächste Stichtag gehört zum Folgejahr, so wie
  `BillingCycle.period(containing:)` ihn auch liefert. Aus zwölf Abschlägen zu
  160 € wurden dadurch 1.925,26 € statt 1.920 €. Auf einer Karte, die Geld
  anzeigt, ist das der Unterschied zwischen „stimmt" und „stimmt fast".

### Geändert
- Die Testvorrichtung für Abrechnungsjahre lief bisher vom 1. Januar bis zum
  **31. Dezember** und damit über 364 Tage. Jetzt bis zum 1. Januar, wie jede
  Verbrauchsrechnung im Projekt einen Zeitraum versteht. Neun Erwartungswerte
  haben sich dadurch um einen Tag verschoben; alle neun sind nachgerechnet:
  365 Tage × 10 kWh = 3.650, davon 30 % = 1.095 €, gegen 1.200 € Abschlag
  ergibt 105 € Guthaben.
- Der Gas-Abschlag in den Beispieldaten steht auf 230 € statt 160 € — bei
  diesem Verbrauch war der alte Wert unrealistisch niedrig und erzeugte eine
  Nachzahlung, die nur aus der Vorrichtung stammte.

Zwei neue Prüfungen halten die Unterscheidung fest, damit sie nicht wiederkommt.

## 0.19.0 — 2026-08-06

Der Abschlag — und damit die Frage, für die Verbrauchszahlen überhaupt
interessieren: Kommt am Jahresende Geld zurück oder muss ich nachzahlen?

### Hinzugefügt
- **Abschlag und Abrechnungsjahr im Zähler-Editor.** Der Monat, in dem das
  Abrechnungsjahr des Versorgers beginnt, ist wählbar — bei vielen ist es
  nicht der Januar.
- **„≈ 168 € Nachzahlung" auf der Karte**, sobald ein Abschlag hinterlegt ist.
  Das „≈" steht dort, weil die Zahl den restlichen Zeitraum hochrechnet und
  nicht misst (Produktprinzip 7).
- Ein Oberflächentest, der die längste Kette der App abgeht: Ablesungen →
  Hochrechnung → Kosten je Tarifabschnitt → gegen die Abschläge. Er prüft
  zusätzlich, dass der Wasserzähler **ohne** Abschlag auch keine Vorschau
  zeigt — eine Null wäre dort eine Aussage, die niemand gemacht hat.
- Der Abschlag lässt sich auch im Klick-Dummy eintragen. Gegengerechnet: 60 €
  mehr im Monat ergeben 720 € mehr im Jahr, und aus 90 € Guthaben werden 810 €.

### Entschieden
- **Ohne Abschlag bekommt ein Zähler keinen Abrechnungsrhythmus.** Sonst
  entstünden Zeiträume, gegen die es nichts zu rechnen gibt. Bei den
  Beispieldaten läuft Wasser deshalb bewusst ohne — so stehen beide Fälle auf
  demselben Bildschirmfoto nebeneinander.

## 0.18.0 — 2026-08-05

Preise und Kosten. Der Rechenkern (`CostEngine`) stand seit 0.4 und war
getestet — es fehlte der Weg, ihm überhaupt einen Preis mitzuteilen.

### Hinzugefügt
- **Arbeitspreis und Grundpreis im Zähler-Editor.** Zwei Zahlen von der
  Jahresrechnung, freiwillig: Ohne sie funktioniert die App vollständig, nur
  ohne Beträge. Deshalb steht der Abschnitt unten und blockiert nichts.
- **Zustandszahl und Brennwert bei Gas.** Gas wird in m³ gemessen und in kWh
  abgerechnet; ohne diese beiden Zahlen lässt sich aus einem Zählerstand kein
  Betrag bilden. Der Rechenkern verweigert die Auskunft — die Oberfläche sagt
  jetzt, was fehlt, statt ein leeres Feld zu zeigen.
- **Kosten seit Jahresbeginn** auf jeder Übersichtskarte, sobald ein Preis
  hinterlegt ist.
- Die Beispieldaten haben Preise in der Größenordnung einer deutschen
  Jahresrechnung, damit die Kosten auf den Bildschirmfotos auch zu sehen sind.
- Zwei Oberflächentests: Steht mit hinterlegtem Tarif ein Betrag auf der
  Karte, und lässt sich beim neuen Zähler ein Preis eintragen?

### Behoben
- **Der Klick-Dummy konnte die Art eines Zählers nicht erkennen.** Sie stand
  nur implizit in der Kennung, nicht als Feld. Der neue Editor fiel deshalb
  bei jedem Zähler auf „Strom" zurück und zeigte beim Gaszähler weder
  Zustandszahl noch Brennwert. Jeder Beispielzähler trägt seine Art jetzt
  ausdrücklich.

## 0.17.0 — 2026-08-05

Der kalte Start — die App einmal so durchgegangen, wie ein neuer Nutzer sie
antrifft: ohne einen einzigen Zähler, ohne eine einzige Ablesung. Bis hierher
hat diesen Zustand weder ein Test noch ein Bildschirmfoto je gesehen, weil
jeder Lauf mit zwei Jahren Beispielhistorie begann.

Vier Fehler, alle im ersten Bildschirm, den jemand zu Gesicht bekommt.

### Behoben
- **Die Statuszeile meldete „Alles im Rahmen. Alle Zähler sind aktuell." für
  einen Zähler, der noch nie abgelesen wurde.** Die Bedingung fragte nach den
  Tagen seit der letzten Ablesung; ohne Ablesung gibt es die nicht, und der
  Fall fiel stillschweigend durch. Jetzt steht dort „… wurde noch nie
  abgelesen. Trag den ersten Stand ein, dann fängt der Verlauf an."
- **Auf der Karte stand aus demselben Grund „Noch kein Vergleichswert"**,
  obwohl „Noch nie abgelesen" gemeint war.
- **Der Verlauf zeigte „0" für einen Zähler ohne Historie** — eine Zahl, die
  aussieht wie eine Messung und keine ist. Jetzt steht dort, was fehlt: die
  erste Ablesung, oder die zweite.
- **Der leere Zustand bot „Beispieldaten anlegen" als einzige Möglichkeit an.**
  Entwicklersprache an genau der Stelle, an der ein neuer Nutzer zum ersten
  Mal etwas tut. Die Hauptsache heißt jetzt „Ersten Zähler anlegen" und führt
  direkt dorthin; die Beispieldaten bleiben als kleine Nebenzeile.

### Hinzugefügt
- Mit genau einer Ablesung sagt die Karte, was fehlt: „Der Verbrauch ergibt
  sich aus zwei Ablesungen." Für den Rechenkern sind null und eine Ablesung
  derselbe Fall — für den Nutzer nicht.
- Zwei Oberflächentests, die den ganzen Weg abgehen: leerer Start, Zähler
  anlegen, erste Ablesung eintippen, und die Karte muss den zweiten Schritt
  nennen. Das ist Produktprinzip 1 als ausführbare Prüfung.
- Bildschirmfotos vom leeren Zustand (`-pulse-empty`).
- Derselbe leere Zustand im Klick-Dummy, erreichbar durch Löschen aller
  Zähler. Vorher blieb die Übersicht dann einfach leer.

### Geändert
- Das Zeitlimit der CI steht auf 45 Minuten. Zehn Bildschirmfotos brauchen auf
  dem Läufer gut 16 Minuten, und mit dem Build wurden die 30 zu knapp.

## 0.16.1 — 2026-08-05

### Behoben
- **Ein deutsches Anführungszeichen zerriss eine Swift-Zeichenkette.** In
  `„Strom"` schließt das gerade Anführungszeichen das Literal — richtig ist
  das typografische `„Strom“`. Die App ließ sich nicht übersetzen; gefunden
  hat es der CI-Lauf nach zwei Minuten auf einem gemieteten macOS-Läufer.

### Hinzugefügt
- `scripts/check-strings.py`, als erster Schritt in der CI. Prüft in einer
  Sekunde, was sonst einen ganzen Lauf kostet. Die erste Fassung zählte nur
  Anführungszeichen je Zeile und fand den eigenen Anlassfall nicht — die
  Zeichen ergänzten sich zufällig zu einer geraden Zahl. Jetzt wird geprüft,
  was tatsächlich schiefgeht: ein `„` innerhalb einer Zeichenkette, das von
  einem geraden Anführungszeichen geschlossen wird.

Ohne Compiler für iOS-Code unter Linux ist die CI der einzige Ort, an dem
solche Fehler auffallen — und der teuerste. Diese Klasse fällt jetzt vorher.

## 0.16.0 — 2026-08-05

Der **Zähler**-Tab ist kein Platzhalter mehr. Damit ist die App zum ersten Mal
ohne Beispieldaten benutzbar — vorher kam man überhaupt nur über
„Beispieldaten anlegen" zu einem Zähler, und Produktprinzip 1 (60 Sekunden bis
zur ersten Ablesung) hing an einer Ansicht, die es nicht gab.

### Hinzugefügt
- Zähler anlegen, umbenennen und einordnen. Name und Art genügen; Einheit,
  Stellenzahl und Ableserhythmus sind aus der Art vorbelegt.
- Archivieren und Löschen als getrennte Wege. Archivieren nimmt den Zähler aus
  der Übersicht und behält alles; Löschen entfernt auch die Ablesungen und
  fragt vorher nach.
- Ein Oberflächentest, der einen Zähler anlegt und in der Liste wiederfindet.
- Bildschirmfotos vom Zähler-Tab (`-pulse-zaehler`).

### Behoben
- **Der Klick-Dummy stürzte ab, sobald ein Zähler ohne Ablesung existierte.**
  `lastReading` lief über eine leere Liste und gab `undefined` zurück, woran
  die nächste Zeile zerbrach. Aufgefallen ist das erst jetzt: Bis eben hatte
  jeder Zähler im Entwurf zwei Jahre Historie, und den Fall „noch nie
  abgelesen" gab es schlicht nicht — obwohl er für jeden neuen Nutzer der
  erste ist.

### Entschieden
- **Die Art eines Zählers lässt sich nicht mehr ändern, sobald Ablesungen
  vorliegen.** Sie bestimmt die Einheit, und ein nachträglicher Wechsel würde
  bestehende Werte stillschweigend umdeuten — aus 8.285 m³ Gas würden 8.285
  kWh Strom. Die Oberfläche sagt, warum es gesperrt ist, statt es nur zu
  verbieten.

## 0.15.1 — 2026-08-05

### Behoben
- **Das Verlaufsdiagramm zeigte zwölf Balken, wo es vier gibt.** Hinter jedem
  Monat stand eine hohe helle Spur. Auf dem ersten Bildschirmfoto des Verlaufs
  las sich das Jahr dadurch als zwölf Balken, von denen vier farbig waren —
  tatsächlich hat der Gaszähler seit Mai keine Ablesung. Statt der Spuren gibt
  es jetzt eine durchgehende Grundlinie; ein Abschnitt ohne Ablesung zeigt
  nichts. Der ausgewählte Abschnitt bekommt eine blasse Fläche, damit ein Tipp
  auf einen leeren Monat sichtbar bleibt.
- Die Legende erklärte „unvollständig" auch dann, wenn kein Abschnitt
  angebrochen war, und nannte in der Jahresansicht ein Vorjahr, das dort als
  eigener Balken steht.

Wieder ein Fund aus dem Bild, nicht aus einem Test: Die Zahlen waren richtig,
die Form log.

## 0.15.0 — 2026-08-05

Alle Zahlen und der Export — die Ansicht, nach der du früh gefragt hattest
(„gesamtzahl pro jahr, monat, quartal und exports").

### Hinzugefügt
- Umschalter **Diagramm / Alle Zahlen** im Verlauf. Die Tabelle listet jeden
  Abschnitt mit Verbrauch und Gesamtsumme; unvollständige Abschnitte tragen
  darunter den Ausschnitt, den sie wirklich abdecken.
- **Export als CSV**, Ablesungen und Auswertung getrennt, über das Teilen-Blatt
  des Systems. Semikolon und Dezimalkomma, damit Excel die Datei im
  deutschsprachigen Raum ohne Importdialog öffnet.
- `TableExport` in `PulseCore` mit sieben Prüfungen. Nachgestellte Nullen
  bleiben stehen (`8000,250`), weil ein exportierter Zählerstand ein Beleg ist
  und die Genauigkeit des Geräts zeigen soll.
- Bildschirmfotos vom Verlauf, in Hell und Dunkel (`-pulse-verlauf`).

### Behoben
- **Die Jahresansicht hätte einen einzelnen Balken gezeigt.** Ein Jahr hat
  genau einen Abschnitt — als Diagramm ist das keine Aussage. „Jahr" stellt
  jetzt drei Jahre nebeneinander.
- **Der Export des Klick-Dummys wich von dem der App ab**: andere Spalten,
  abgekürzte Monatsnamen und eine Kreuztabelle statt einer Zeile je Abschnitt.
  Jetzt liefern beide dieselbe Datei. Die Kreuztabelle liest sich schöner,
  kann aber je Zelle nicht sagen, ob ein Abschnitt vollständig ist — und genau
  daran hing in diesem Projekt bisher jeder Fehler.
- **„Zählwerk" stand in der Kopfzeile des Exports.** Eine exportierte Datei
  ist ein Dokument, und für Dokumente gilt dieselbe Wortliste wie für die
  Oberfläche (CLAUDE.md, Abschnitt „Sprache").

## 0.14.1 — 2026-08-05

### Behoben
- **Im Erfassungsschirm stand eine handbreite Leere zwischen Zählwerk und
  Ziffernblock.** Die Korrektur aus 0.13.1 hatte den Block nach unten
  geschoben, das Zählwerk aber oben kleben lassen — ein Fehler gegen einen
  anderen getauscht. Das Zählwerk schwebt jetzt zwischen zwei Abstandhaltern
  über dem Block, wie die Anzeige über den Tasten eines Rechners.

Nur die App. Der Klick-Dummy hatte den Fehler nie: Sein Bogen ist so hoch wie
sein Inhalt, während die App den Schirm ganz füllt und den Platz verteilen
muss.

## 0.14.0 — 2026-08-05

Der **Verlauf** ist kein Platzhalter mehr.

### Hinzugefügt
- Verlauf-Tab in der App: Zählerwahl, Balken je Monat / Quartal / Jahr mit dem
  Vorjahr als Marke im Balken, und die Liste aller Ablesungen hinter einer
  Zeile. Ein Tipp auf einen Abschnitt öffnet den Vergleich über drei Jahre.
- `PeriodEngine` in `PulseCore`: zerlegt eine Zeitreihe in Monate, Quartale
  und Jahre und vergleicht denselben Abschnitt über mehrere Jahre. 14 neue
  Prüfungen.
- Zwei Oberflächentests für den Verlauf.

### Behoben
- **Ein laufender Monat wurde gar nicht verglichen.** Der Klick-Dummy schrieb
  „wird nachgetragen, sobald der Monat abgeschlossen ist" — richtig gerechnet,
  aber genau der Monat, der den Nutzer am meisten interessiert, blieb leer.
  Jetzt wird das Vorjahr auf denselben Ausschnitt beschnitten: halber Februar
  gegen halben Februar, und darunter steht, welcher Ausschnitt gemeint ist.
- **Eine Zahl konnte aus einer Geraden über ein ganzes Jahr stammen und sah
  aus wie eine Messung.** Wer am 1. Februar 2025 und dann erst am 1. Februar
  2026 abliest, bekam für den Februar 2025 einen anteilig ausgeschnittenen
  Jahresschnitt — formal gedeckt, inhaltlich nichts. Ergebnisse führen jetzt
  den größten benutzten Ableseabstand mit, und ein Abschnitt gilt nur als
  vergleichbar, wenn er auf Ablesungen aus seiner Nähe beruht. Die Grenze
  liegt beim Doppelten der Zeitraumlänge — großzügig genug für jeden üblichen
  Ableserhythmus.

Beides fand derselbe Test, der eigentlich nur prüfen sollte, dass ein Jahr mit
halben Daten nicht wie ein sparsames Jahr aussieht.

## 0.13.1 — 2026-08-05

Drei Fehler, alle drei erst auf dem ersten Bildschirmfoto des
Erfassungsschirms zu sehen — er wurde in 0.13.0 überhaupt zum ersten Mal
automatisch fotografiert.

### Behoben
- **„Sichern" war im dunklen Erscheinungsbild kaum zu lesen.** Die gesperrte
  Schaltfläche legte die Akzentfarbe mit 32 % Deckkraft unter helle Schrift —
  im Dunkeln ergab das dunkelbraun auf braun. Gesperrt heißt jetzt gedämpfte
  Fläche mit gedämpfter Schrift, in beiden Erscheinungsbildern lesbar. Im
  Klick-Dummy steckte derselbe Fehler.
- **Ziffernblock und „Sichern" standen im oberen Drittel**, darunter ein
  Drittel leere Fläche. Genau verkehrt herum für einen Schirm, den man
  einhändig im Keller bedient: Was angetippt wird, gehört in Daumenreichweite.
  Beides sitzt jetzt am unteren Rand, auf kleinen Geräten greift weiter der
  Bildlauf.
- **Derselbe Zählerstand stand in zwei Schreibweisen in der App**: auf der
  Übersicht „8.285,1 m³", im Erfassungsschirm „8.285,100 m³". Die Übersicht
  schreibt ihn jetzt mit den Nachkommastellen des Zählwerks — so, wie er am
  Gerät abzulesen ist. Der Klick-Dummy machte das schon richtig.

## 0.13.0 — 2026-08-05

### Behoben
- **Die große Zahl auf der Übersicht sagte nicht, welchen Zeitraum sie
  abdeckt.** Beim Gaszähler stand „1.181 m³" — dieselbe Form wie „1.607 kWh"
  beim Strom, obwohl die eine Zahl bis Anfang Mai reicht und die andere bis
  August. Wer beide Karten untereinander sieht, vergleicht zwangsläufig, und
  der Vergleich war falsch. Gefunden wurde das nicht von einem Test, sondern
  beim Ansehen des Bildschirmfotos: Beide Zahlen waren für sich korrekt
  gerechnet. Es ist der siebte Fall derselben Fehlerklasse und der erste, der
  nicht im Rechenkern lag, sondern in der Anzeige.
- Ohne Daten für das laufende Jahr stand eine „0" da. Jetzt steht ein Strich —
  unbekannt ist nicht dasselbe wie nichts verbraucht.

### Hinzugefügt
- Über jeder großen Zahl steht der Zeitraum, den sie tatsächlich abdeckt:
  „Seit Jahresbeginn", sonst als Spanne wie „1. Januar bis 1. Mai".
  Ausgeschrieben statt als Vorbehalt, weil vier Tage Rückstand normal sind und
  drei Monate nicht — als Spanne ist der Unterschied ohne ein Wort zu sehen.
- Ein „≈" vor Werten, die nicht ausschließlich auf gemessenen Ständen beruhen
  (Produktprinzip 7). Kleiner und blasser als die Zahl gesetzt: Bei einem
  länger geführten Zähler ist es fast immer da, weil der Wert zum 1. Januar
  zwischen zwei Ablesungen liegt.
- `ConsumptionResult.coverage` in `PulseCore` — als Aufzählung, damit ein
  vollständiger `switch` die Oberfläche zwingt, den unvollständigen Fall zu
  beschriften. Ein `if isComplete` ließ sich vergessen, ein fehlender Fall
  übersetzt nicht. Sechs neue Prüfungen, darunter der Gasfall von oben.
- Bildschirmfotos zeigen jetzt auch den Erfassungsschirm, in Hell und Dunkel
  (`-pulse-capture`). Er ist der wichtigste Schirm der App und war auf keinem
  automatisch erzeugten Bild zu sehen.

### Geändert
- Die Bildschirmfotos starten die App mit frischen Beispieldaten. Vorher zeigten
  sie, was die Oberflächentests im Simulator hinterlassen hatten.

## 0.12.0 — 2026-08-05

### Hinzugefügt
- Der Erfassungsscreen. Zählwerk in Geräteoptik — weiße Vorkomma-, rote
  Nachkommastellen auf dunklem Grund —, eigener großer Ziffernblock statt
  Systemtastatur, Datum auf heute vorbelegt.
- Live-Plausibilisierung während der Eingabe: „Entspricht 312 kWh in 31 Tagen
  — normal für dich" oder bei einer Stelle zu viel „rund 11× dein üblicher
  Verbrauch. Stimmt die Zahl?". Ein Hinweis, keine Blockade — ein auffälliger
  Wert kann richtig sein, und die App weiß es nicht besser als der Mensch vor
  dem Zähler.
- „Vom letzten Stand übernehmen", damit sich die unveränderten führenden
  Ziffern nicht abtippen lassen müssen.

### Geändert
- Die Beispieldaten umfassen drei Zähler statt einem, davon einer bewusst
  überfällig. Nur so lassen sich Fällig-Zustand, Hinweiszeile und der
  Erfassungsfluss überhaupt prüfen.
- Zwei zusätzliche Oberflächentests: Wird ein überfälliger Zähler gemeldet, und
  räumt eine Ablesung den Hinweis wieder weg?
- Die Oberflächentests setzen den Bestand beim Start zurück. Ohne das hing
  jeder Test davon ab, was der vorherige hinterlassen hat — der Erfassungstest
  trug beim obersten Zähler einen Stand ein und räumte damit genau die
  Fälligkeit weg, die der nächste erwartete. Ein grüner Lauf hätte dann nichts
  über den einzelnen Fall ausgesagt.
- `deleteEverything` im Repository. Wird für den Rücksetzer gebraucht und
  gehört später ohnehin in die Einstellungen.

Warum dieser Screen vor allen anderen kommt: Der Nutzer steht im Keller, bei
schlechtem Licht, vielleicht mit einer Lampe in der Hand. Entsteht hier
Reibung, hört er nach drei Monaten auf — und alle anderen Funktionen werden
wertlos.

---

## 0.11.1 — 2026-08-05

### Behoben
- Die Simulator-Auswahl verglich Gerätenamen als Text. Dabei steht
  „iPhone SE" hinter „iPhone 16 Pro", weil S hinter 1 kommt — acht Läufe lang
  wurde die App auf dem kleinsten verfügbaren Bildschirm gebaut, getestet und
  fotografiert. Jetzt wird die Zahl im Namen ausgewertet.

Gefunden hat das kein Test, sondern der Blick auf den Screenshot: 750 × 1334
Pixel sind kein aktuelles Gerät. Genau dafür steht der Schritt in der
Prüfliste.

_Keine Änderung am Produkt. Tests unverändert._

---

## 0.11.0 — 2026-08-04

### Hinzugefügt
- `PulseUI`, das Design-System: Farben, Textstile und die Kernkomponenten aus
  `03-ux-konzept.md`. Die Palette steht als Code statt in einem Asset-Katalog —
  sie bleibt damit lesbar, versionierbar und in einer Zeile vergleichbar mit
  dem Klick-Dummy.
- Die Übersicht zeigt jetzt Zähler-Karten mit Verlaufslinie, Vorjahresvergleich
  und Statuszeile in ganzen Sätzen, statt einer Liste aus Textzeilen.

### Geändert
- Die Neutralen sind warm gebrochen statt kalt-grau. Die Zählerfarben sind die
  eigentliche Palette und machen die App ohne Text lesbar; ein kaltes Grau
  konkurriert mit ihnen.
- Sämtliche Textstile leiten sich von Systemstilen ab und wachsen deshalb mit
  Dynamic Type. Feste Punktgrößen wären bequemer und zerbrächen bei der
  größten Stufe — also genau dort, wo Barrierefreiheit anfängt.
- Die Beispieldaten umfassen gut zwei Jahre statt zweier Ablesungen. Mit zwei
  Werten sähe die Karte fertig aus und wäre doch leer: keine Verlaufslinie,
  kein Vorjahresvergleich.
- Der Oberflächentest prüft jetzt den Vorjahresvergleich statt nur den
  Jahresverbrauch. Er entsteht nur, wenn Speicher und Rechenkern über zwei
  Jahre Historie zusammenspielen.

_82 Tests in PulseCore, 10 in PulseData, beide Oberflächentests. Screenshots in
Hell und Dunkel liegen dem Lauf bei._

---

## 0.10.2 — 2026-08-04

Die erste Fassung, die auf einer Apple-Plattform tatsächlich gebaut, getestet
und gestartet wurde. Die CI auf einem macOS-Läufer fand innerhalb einer Stunde
fünf Fehler, die unter Linux allesamt unsichtbar waren.

### Behoben
- `Schema` lag als statische Konstante vor. `Schema` ist nicht `Sendable`,
  also unter Swift 6 global geteilter Zustand — `PulseData` ließ sich nicht
  übersetzen. Jetzt berechnet.
- Der Wiederherstellungstest legte einen zweiten Speicher im selben Prozess an
  und brachte ihn zu Fall. SwiftData verträgt das nicht, auch nicht mit
  unterschiedlichen Namen. Der leere Zustand entsteht jetzt durch Löschen —
  und belegt nebenbei, dass die Löschregel die Ablesungen mitnimmt.
- Die Oberflächentests waren nicht an den Hauptakteur gebunden. Die
  XCUITest-Schnittstellen sind es unter Swift 6, das Testziel ließ sich nicht
  bauen.
- Das Datum stand als `2026-08-04` auf dem Schirm — die Rohform des
  Kalendertags und damit technisches Vokabular. Jetzt „4. August 2026".

### Geändert
- Der Screenshot-Schritt übersetzte die App ein zweites Mal vollständig, für
  dasselbe Programm. Test- und Screenshot-Schritt teilen sich jetzt das
  Ableseverzeichnis; Hell und Dunkel entstehen durch Neustarten statt
  Neubauen. Spart auf einem gemieteten macOS-Läufer mehrere Minuten je Lauf.

_82 Tests in PulseCore, 10 in PulseData, beide Oberflächentests — alle grün auf
macOS. Die App startet im Simulator und zeigt einen vom Rechenkern ermittelten
Verbrauch._

---

## 0.10.1 — 2026-08-04

### Hinzugefügt
- CI auf einem macOS-Läufer. Sie übersetzt und testet, was auf einem
  Linux-Rechner nicht übersetzt werden kann: `PulseData`, das App-Target und
  die Skripte. Screenshots beider Erscheinungsbilder werden abgelegt.

### Behoben
- `PulseCore` gab keine Mindestversion der Plattform an. SwiftPM nahm auf
  Apple-Plattformen daraufhin eine sehr alte an, unter der `Identifiable` als
  nicht verfügbar gilt — das Paket ließ sich auf einem Mac gar nicht
  übersetzen. Unter Linux gibt es keine Verfügbarkeitsprüfung, deshalb fiel es
  dort nie auf. Der erste Fund der neuen CI, und ein gutes Argument für sie.

_82 Tests grün._

---

## 0.10.0 — 2026-08-04

### Hinzugefügt
- App-Gerüst: iOS-Target mit Tab-Navigation, das die Übersicht aus dem
  gespeicherten Bestand lädt und den Verbrauch über den Rechenkern ermittelt.
  Es belegt, dass App, Persistenz und Domäne zusammenspielen — gestaltet wird
  später mit `PulseUI`.
- Das Xcode-Projekt wird aus `project.yml` erzeugt statt eingecheckt. Eine
  `.xcodeproj` sortiert bei jeder Änderung Zeilen um und macht das
  Zusammenführen unnötig schwer; die Beschreibung ist lesbar und wiederholbar.
- Automatisierung in `scripts/`: `setup-mac.sh` richtet die Umgebung ein,
  `test.sh` prüft Pakete und App im Simulator, `run.sh` startet die App und
  legt einen Screenshot ab. Damit lässt sich ein Ergebnis auch ohne Blick auf
  den Bildschirm beurteilen.
- Zwei Oberflächentests: Startet die App, und erzeugt das Anlegen von
  Beispieldaten einen berechneten Wert? Ein Übersetzungsfehler fällt beim Bauen
  auf, ein Absturz beim Start nicht.
- Skill `xcode-workflow` mit dem Ablauf, den erwartbaren Fehlerbildern und dem
  Weg, CloudKit später einzuschalten.

### Geändert
- Die Prüfliste beginnt jetzt mit `git status`. Ein auf einen älteren Stand
  zurückgefallenes Arbeitsverzeichnis sah schon einmal wie verlorene Arbeit
  aus, obwohl auf dem Remote alles vollständig war.

_82 Tests in PulseCore, alle grün. App-Gerüst, `PulseData` und die Skripte sind
unter Linux nicht ausführbar und warten auf den ersten Lauf am Mac._

---

## 0.9.1 — 2026-08-04

### Geändert
- Die Roadmap nennt den erreichten Stand je Schritt, die nächsten drei
  Schritte und wo welche Arbeit geprüft werden kann. Damit findet sich eine
  Sitzung auf einem anderen Rechner ohne Gesprächsverlauf zurecht.

_Nur Dokumentation, keine Codeänderung. 82 Tests unverändert grün._

---

## 0.9.0 — 2026-08-04

### Hinzugefügt
- Release Notes und Versionierung als verbindlicher Teil jeder Änderung, samt
  Skill, die den Ablauf festhält. Ohne Änderungshistorie weiß in sechs Monaten
  niemand mehr, warum eine Zahl anders berechnet wird als vorher.
- Die Version steht jetzt in der Kopfzeile des Klick-Dummys. Damit lässt sich
  ein weitergegebener Entwurf einem Eintrag in dieser Datei zuordnen.

_82 Tests in PulseCore, alle grün._

---

## 0.8.0 — 2026-08-04

### Hinzugefügt
- `PulseData`: Persistenzschicht auf SwiftData mit CloudKit als Synchronisation.
  Datensätze spiegeln die Domänentypen, Beziehungen und Vorgabewerte halten
  sich an die Einschränkungen, die CloudKit dem Schema auferlegt.
- `ScaledDecimal`: Zählerstände und Preise werden als Ganzzahl mit
  mitgeführtem Dezimalfaktor gespeichert. CloudKit überträgt `Int64`
  verlustfrei, macht aus `Decimal` aber `Double` — aus 49.157,4 kWh wäre
  49157.399999999994 geworden, sichtbar in jedem Kostenbericht.
- `PulseSnapshot`: Sicherungs-, Export- und Wiederherstellungsformat mit einer
  Zusammenführung, die über die Kennungen idempotent ist. Dieselbe Sicherung
  zweimal einzuspielen erzeugt keine Dubletten — ohne diese Eigenschaft traut
  sich niemand, eine Sicherung einzuspielen.
- `ResourceKind` erhält eine stabile Speicher-Kennung. Eine unbekannte
  Zählerart aus einer neueren App-Version wird zu einem frei definierten
  Zähler statt zu einem Fehler: Der Nutzer verliert eine Vorbelegung, nie
  seine Ablesungen.

### Geändert
- Das Speichern eines geänderten Zählers gleicht die Zählwerke über ihre
  Kennung ab, statt sie zu ersetzen. Ein Ersetzen hätte über die Löschregel
  `.cascade` die gesamte Ablesehistorie mitgenommen — ein Umbenennen hätte
  die Historie gelöscht.
- Zähler werden archiviert statt gelöscht; endgültiges Löschen ist ein
  getrennter Weg.

_82 Tests in PulseCore, alle grün. `PulseData` ist unter Linux nicht baubar und
wartet auf eine Prüfung in Xcode._

---

## 0.7.0 — 2026-08-04

### Hinzugefügt
- `BillingCycle`: Abrechnungsrhythmus des Versorgers als eigener Typ. Er
  beginnt fast nie am 1. Januar — bei Strom oft im April, bei Gas im Oktober.
  Ein Bericht über das Kalenderjahr taugt deshalb nicht zum Prüfen der
  Jahresabrechnung.

### Behoben
- Ein Stichtag am 31. hätte im Februar kein Datum ergeben und damit Jahre ohne
  Zeitraumbeginn erzeugt. Er wird jetzt auf die Monatslänge begrenzt.
- Aufeinanderfolgende Abrechnungszeiträume teilen sich ihren Grenztag. Ohne das
  wäre der Verbrauch eines Tages zwischen die Zeiträume gefallen — derselbe
  Fehler, der zuvor schon an den Tarifgrenzen behoben wurde.

_62 Tests, alle grün._

---

## 0.6.0 — 2026-08-04

### Hinzugefügt
- Verbrauchsbericht als gestaltetes Dokument: Zusammenfassung, je Zähler
  Zählernummer, Anfangs- und Endstand, Monatstabelle gegen das Vorjahr und
  Kostenaufschlüsselung. Mit Druckformatierung.
- Auswahl von Umfang und Zeitraum vor dem Bericht — einzelner Zähler oder
  alle, laufendes oder abgeschlossenes Abrechnungsjahr, Kalenderjahr oder
  letzte zwölf Monate.

### Behoben
- Die Zusammenfassung stellte die Kosten aller vier Zähler den Abschlägen von
  zweien gegenüber und meldete 636,43 € Nachzahlung, wo 257,75 € Guthaben
  stehen. Nicht nur die Höhe war falsch, sondern das Vorzeichen. In den Saldo
  fließen jetzt nur Zähler mit hinterlegtem Abschlag, und der Bericht nennt sie.
- Bögen legten sich übereinander, statt einander zu ersetzen — der Export
  schob sich vor den Bericht, den er gerade geöffnet hatte.

_53 Tests, alle grün. Prototyp in Hell und Dunkel geprüft._

---

## 0.5.0 — 2026-08-04

### Hinzugefügt
- Monatsvergleich über drei Jahre: Ein Monat im Diagramm ist antippbar und
  öffnet darunter denselben Monat aller Jahre auf gemeinsamem Maßstab, mit
  Veränderung, Tagesmittel und Kosten.
- Umschalter „Summe / Ø je Tag" in der Datenansicht. Januar 290 kWh gegen
  Februar 266 kWh liest sich wie ein Rückgang; pro Tag sind es 9,35 gegen
  9,50 — also ein Anstieg. Die Rohzahlen sagten das Gegenteil der Wahrheit.

### Geändert
- Die Ablesungsliste im Verlauf liegt hinter einer Zeile statt im Hauptfluss.
  Sie zeigt dafür alle Einträge statt der letzten acht, und Diagramm samt
  Jahresvergleich passen ohne Scrollen auf einen Schirm.

_53 Tests, alle grün. Prototyp in Hell und Dunkel geprüft._

---

## 0.4.0 — 2026-08-04

### Hinzugefügt
- Datenansicht im Verlauf: Monat, Quartal oder Jahr gegen 2026, 2025 und 2024,
  wahlweise als Menge oder als Kosten.
- CSV-Export von Ablesungen und Auswertung, tatsächlich erzeugt und
  herunterladbar, dauerhaft kostenlos.
- Drittes Jahr Historie (2024), damit Vergleiche Tiefe haben.

### Geändert
- Bei „Alle Zähler" ist nur die Kostenansicht wählbar, die Mengenansicht ist
  gesperrt: kWh und m³ lassen sich nicht addieren, Euro schon. Die
  Einschränkung wird gezeigt statt still eine Variante zu wählen.
- Zwei Summenzeilen statt einer. Die rohen Spaltensummen tragen keine
  Veränderung mehr, weil 1.607 (Jan–Jul 2026) neben 3.020 (volles Jahr 2025)
  zum Fehlschluss einlädt. Nebeneinander lesbar ist nur die Zeile, die in
  allen Jahren denselben Ausschnitt beschreibt.

_53 Tests, alle grün. Prototyp in Hell und Dunkel geprüft._

---

## 0.3.0 — 2026-08-04

### Hinzugefügt
- Klick-Dummy: Übersicht, Erfassung mit Zählwerk-Optik und
  Live-Plausibilisierung, Verlauf und Zählerverwaltung. Rechnet mit echten
  Zeitreihen statt mit Platzhalterzahlen.

### Behoben
Drei Fehler, die der Prototyp aufdeckte — alle derselben Klasse: ein Zeitraum,
den die Daten abdecken, verglichen mit einem, den sie nicht abdecken.

- **Hochrechnung.** Die Tage zwischen letzter Ablesung und heute galten als
  gemessen und verbrauchsfrei. Wer länger nicht ablas, bekam eine zu niedrige
  Prognose — die App hätte Nachlässigkeit mit falscher Beruhigung belohnt.
- **Vorjahresvergleich.** Ein Gaszähler mit letzter Ablesung im Mai meldete
  +33 %, tatsächlich sind es −3 %. Verglichen wurde eine halbe Heizperiode
  gegen ein Vorjahr einschließlich Sommer.
- **Plausibilitätsprüfung.** Referenz war der Jahresdurchschnitt. Bei einem
  Gaszähler heißt das: jede korrekte Julimessung wird beanstandet, ein
  zehnfach zu hoher Wert geht durch. Genau verkehrt herum — das Feature, das
  Vertrauen schaffen soll, hätte es zerstört. Referenz ist jetzt derselbe
  Zeitraum des Vorjahres.

_53 Tests, alle grün._

---

## 0.2.0 — 2026-08-04

### Hinzugefügt
- `PulseCore`: Domänenmodell und Rechenkern, ausschließlich auf Foundation und
  damit ohne Xcode prüfbar.
- Trennung von Messstelle, Zählwerk und Gerät. Nur so lassen sich
  Zweirichtungszähler, Doppeltarifzähler und der Zählerwechsel abbilden, ohne
  die Historie zu zerreißen.
- Wertetypen `CalendarDay`, `Quantity` und `Money`: zeitzonenfreie
  Kalendertage, Einheit als Teil des Wertes, Geld als `Decimal`.
- Rechenkern mit Verlässlichkeitsangabe an jedem Ergebnis. Die Oberfläche kann
  eine interpolierte Zahl dadurch nicht wie eine gemessene darstellen.
- Kostenrechnung mit abschnittsweiser Tarifzerlegung, Gas-Umrechnung über
  Zustandszahl und Brennwert, Einspeisung als Gutschrift.

_50 Tests, alle grün._

---

## 0.1.0 — 2026-08-04

### Hinzugefügt
- Produktstrategie, Architektur als ADR, Datenmodell, UX-Konzept,
  Monetarisierung und Roadmap.
- Drei dokumentierte Einwände gegen das ursprüngliche Briefing: tägliche
  Nutzung als Erfolgskriterium, die Sogwirkung Richtung Smart Home, und die
  rechtliche Formulierung der Vermieter-Funktionen.

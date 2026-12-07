# 05 – Roadmap und v1-Scope

Status: laufend gepflegt
Letzte Änderung: 2026-11-29

---

## Leitsatz

**Spätestens alle zwei Wochen eine Fassung im App Store.** Der Zug fährt, auch
wenn ein Wagen fehlt: Was am Einreichungstag nicht grün in TestFlight steht,
fährt mit dem nächsten.

**Die zwei Wochen sind eine Untergrenze, kein fester Termin.** Vom Gründer am
14. Oktober: „wir müssen uns nicht hart an unseren 2 wochen rhythmus halten.
vor allem wenn auch kleine anpassungen gemacht werden müssen." Eine Korrektur
oder eine fertige Funktion darf also früher gehen, sobald sie grün in
TestFlight steht. 1.3, 1.4, 1.4.1 und 1.5 sind alle vor ihrem Termin
gegangen. Was bleibt: Das Einreichen gibt der Gründer frei, eine Zeile vorher
reicht.

Der Leitsatz davor lautete, der Umfang von 1.0 sei „bewusst schmerzhaft
klein". Er hat seinen Zweck erfüllt: 1.0 stand am 4. September im Laden. Jetzt
ist die Gefahr eine andere. In der ersten Woche kamen drei Fassungen, danach
dreizehn Tage keine. Wer von außen hinsieht, kann eine App, an der gearbeitet
wird, nicht von einer unterscheiden, die liegengeblieben ist, außer am Takt.

---

## Entschieden am 23. September

Im Sparring mit dem Gründer, jede Frage mit Begründung vorgelegt:

| Frage | Entscheidung | Warum |
|---|---|---|
| Takt | **alle zwei Wochen**, eingereicht mittwochs. Seit 14. Oktober **spätestens** alle zwei Wochen, früher, wenn etwas fertig ist | Der Takt zeigt Weiterentwicklung, nicht die Größe einer Fassung |
| Schwerpunkt | **schneller ablesen** | hält die, die schon da sind; das Monatsritual ist das Produkt |
| Vermieter | **geparkt, bis Zahlen da sind** | widerspricht sonst „Ein Abo gibt es nicht" auf der Website |
| Ablage dieser Datei | **im Repository** | jede Sitzung liest sie mit; die Offenheit ist in `CLAUDE.md` in Kauf genommen |

---

## Entschieden am 3. Oktober

Zweites Sparring mit dem Gründer, für den Winter 2026/27:

| Frage | Entscheidung | Warum |
|---|---|---|
| Ziel bis Januar | **mehr neue Nutzer** | ohne Nutzer hilft jede Funktion wenig; wer da ist, bekommt mit dem Rundgang gerade das Ritual verbessert |
| Große Funktion | **die Kamera liest den Zähler** | der größte Effekt am Zähler und das Bild, das im Laden auffällt. Abrechnung prüfen, Heizperiode und gemeinsamer Haushalt bleiben unter „Später" |
| Preis der Kamera | **eigener Kauf für 1,99 €, Teil von „Alles freischalten"** | am 3. Oktober „soll auch 1 € kosten und dann im Gesamtpaket integriert werden" (0,99 €), **am 24. Oktober geändert:** „kamera soll auch 2€ kosten". Apple kennt in Deutschland 1,99 und 2,99, also 1,99 € wie die vier großen Käufe. In App Store Connect seit dem 24. Oktober angelegt (`de.karjoth.pulsemeter.camera`, Entwurf), in der App gebaut seit 0.139.0. Das Bündel bleibt 4,99 €; wer es hat, bekommt die Kamera ohne weiteren Kauf |
| Reihenfolge | **Import vor Kamera** | der Import ist kleiner und sicher, und die Kamera bekommt dadurch zwei Wochen mehr für eine Erkennung, die hält |
| Testbilder | **Fotos der eigenen Zähler vom Gründer**, Zählernummer geschwärzt | das Repository ist öffentlich |
| Jahreswechsel | **gestrichen am 7. Oktober** | vom Gründer: Der Jahreswechsel interessiert kaum noch jemanden, weil man den Anbieter jederzeit wechseln kann |
| Suchbegriffe im Laden | **`Zählerstand` in den Namen**: „Zählora – Zählerstand ablesen", Untertitel „Verbrauch: Strom, Gas, Wasser" | vom Gründer am 7. Oktober. Im Schlagwortfeld allein brachte das Wort keinen Platz unter den ersten 50 (`09-appstore.md`). Wirksam mit der nächsten Fassung |
| Takt | **bleibt bei zwei Wochen** | hat sich bewährt; große Funktionen werden in Stücke geteilt |

## Der Plan

Eingereicht wird spätestens alle zwei Wochen. Die Daten sind **Ziele für uns**
und stehen nirgends öffentlich (siehe „Öffentlich und intern" unten).

**Die Daten sind späteste Termine, keine festen** (Gründer, 12. November):
„wir müssen uns nicht strikt an Datum halten. wenn wir schneller sind ist das
auch kein Problem und können schon alles angehen." Ist eine Fassung grün in
TestFlight und die vorige bei Apple durch, wird sie eingereicht, ohne auf ihr
Datum zu warten. Die nächste Fassung wird dann schon angefangen.

| Fassung | Einreichen | Inhalt | Stand |
|---|---|---|---|
| **1.2** | 23.09. | Zwei Spalten auf dem iPad im Querformat · Diagramm wächst mit der Breite | **im Laden** seit 24.09., Bau 36 |
| **1.3** | 03.10. | **Direkt zum Ziffernblock:** Erinnerung, Feld am Sperrbildschirm und Siri öffnen den Ziffernblock des richtigen Zählers · Umschalter im iPad-Hochformat kappen · Bewertungsfrage nach der dritten Ablesung · neues Schlagwortfeld und neue Bilder (`10-sichtbarkeit.md`) | **im Laden** seit 03.10., Bau 38 |
| **1.4** | 21.10. | **Rundgang:** nach dem Sichern „Weiter mit Wasser", bis alle fälligen Zähler durch sind | **im Laden** seit 05.10., Bau 39 |
| **1.4.1** | 07.10. | **Neue Suchbegriffe:** Name, Untertitel und Schlagworte aus `09-appstore.md`. Sonst nichts, damit eine Wirkung im Rang den neuen Wörtern zuzuordnen ist | **im Laden** seit 07.10., Bau 40 |
| **1.5** | 14.10. | **Import aus einer Tabelle**, für Umsteiger mit Excel-Listen oder anderen Apps · **Ausblick immer** (0.130.0, 0.131.0): „Erwartet für <Jahr>" auf jeder Karte und im Verlauf in jeder Ansicht, Monatsausblick auch ohne Ablesung im Monat | **im Laden** seit 14.10., Bau 44, vom Gründer vorgezogen (geplant war der 04.11.) |
| **1.5.1** | 19.10. | **Neue Bilder im Laden:** gesetzt mit Überschrift, ein voller Haushalt (Strom mit Solar, Gas, Wasser, Warmwasser, Wallbox) · „Schritt 1 von 2" statt „Zählwerk" | **im Laden** seit 19.10., 22:04 UTC, Bau 45 |
| **1.6** | 18.11. | **Kamera:** Sucher mit Rahmen, die App schlägt den Stand vor, du bestätigst. Eigener Kauf 1,99 €, im Bündel enthalten | **Gebaut in 0.138.0** (statt Foto-Auswahl gleich der Sucher mit Rahmen, Taschenlampe und Hinweisen), mit eigenem **Ziffernnetz** für LCD. **Gemessen:** zwei Netze, die sich einig sein müssen; auf bekannten Fotos 0 Fehler, auf einer zweiten, nie trainierten Sammlung 5 Fehler in 600 Versuchen (ein Foto) und nur jeder dritte Versuch liest richtig (`docs/kamera/README.md`). Vor dem Einreichen geprüft mit acht Arten schlechter Bilder und Rahmen neben der Anzeige (0.140.1). **Eingereicht am 3. November** mit Bau 48, Käufe Kamera und Erinnerung gingen mit. **Im Laden seit 3. November.** Offen: Fotos von Testern für Meterus und Kamstrup |
| **1.7** | 02.12. | **Aus der Mail eines Käufers:** neuer Preis ab einem Tag, die Kosten davor bleiben wie sie waren · Gas auch in kWh, damit Gas und Wärmepumpe vergleichbar sind (siehe „Aus Rückmeldungen von Käufern") | **Eingereicht am 12. November** mit Bau 50 (0.145.0 bis 0.147.2, PR #17), **im Laden seit 12. November** |
| **1.8** | **im Laden seit 16./17. November** (mit 1.9 und Export, Bau 54) | **Einfacher:** Statuszeile ein Satz, Karte ohne Schild und Erklärzeilen, Kostenabschnitte ohne Betrag fallen weg · Verlauf oben nur Zähler und Zeitraum · Kaufblatt ohne Dopplung · Zeile im Zähler-Tab, ob der iCloud-Abgleich klappt | am 11. November vom Gründer statt Puffer entschieden. **Gebaut in 0.150.0** (PR #21, Konzept `docs/konzepte/1.8-einfacher.md`). Gemessen: Statuszeile 89 → 48 Punkte, Karten 36 bis 71 Punkte kürzer; zwei ganze Karten je iPhone-Schirm sind damit nicht erreicht |
| **1.9** | mit 1.8, sobald 1.7 im Laden ist | **Heizungswechsel:** „Heizung gewechselt am …“ verbindet alten und neuen Zähler, Vorher-Nachher-Karte in kWh und Euro, als Bild teilbar. Wärmepumpenzähler rechnet mit dem Heizprofil (kostenlos). Neuer Kauf „Wärmepumpe“ für 4,99 €, Bündel ab dann 7,99 € | am 11. November vom Gründer entschieden, am 12. November vorgezogen („wenn wir schneller sind, … können schon alles angehen“). **Gebaut in 0.160.0 bis 0.163.0** (PR #24, Konzept `docs/konzepte/1.9-heizungswechsel.md`). **1.8 und 1.9 fahren seit 12. November in einem Bau und einer Fassung:** PR #24 enthielt #21, beides liegt in `main`. Welche Nummer die Fassung trägt, steht in der Zeile zum Einreichen |
| **1.8 + Export** | mit 1.8, sobald 1.7 durch ist | **Aus einer Rezension im Laden:** „Alle Zähler als Tabelle“ im Tab „Zähler“, eine CSV-Datei mit allen Ablesungen · die Tabelle kommt als Datei an, nicht mehr im Text der Mail, und der Knopf heißt „Tabelle sichern oder teilen“ statt einen Download zu versprechen (auch der Export je Zähler). Frei, Produktprinzip 5 | vom Gründer am 12. November vorgezogen („ok mach das und schiebe es vor“, auch die Korrektur Datei statt Mail). **Gebaut in 0.173.0**, Konzept `docs/konzepte/export-alle-zaehler.md`. Fährt im nächsten Bau mit 1.8 und 1.9 |
| **Kamera, Stufe 2** | **im Laden seit 29. November** als Fassung 1.9 (Bau 55, mit „Neu in Zählora“) | **Kamera, Stufe 2:** zwei Zählwerke auf einem Bild (Tag/Nacht, Bezug/Einspeisung), Kennzahl `1.8.0` zuordnen | groß. Der Sucher mit Rahmen ist seit 0.138.0 schon da; am 11. November hinter 1.9 geschoben. Erster Schritt (0.144.0: keine Zahl, die auch zum anderen Zählwerk passt) ist mit PR #14 in `main`, Konzept `docs/kamera/stufe-2.md`. Offen: Kennzahl lesen, vorher messen |
| **1.10 Heizung im Blick** | Januar 2027 | **Wetter zu den Heizmonaten:** Gradtagzahlen des Deutschen Wetterdienstes für den Ort des Hauses (Postleitzahl, bleibt auf dem Gerät), gespeichert in der App. Je Monat „x % kälter als im Vorjahr“, Verbrauch mit dem Wetter herausgerechnet (gekennzeichnet), Vorher-Nachher aus 1.9 auch bei gleichem Wetter. Grundlage für die Heizlast im Wechsel-Paket | vom Gründer am 29. November als nächstes Feature gesetzt. Konzept `docs/konzepte/1.10-wetter-heizmonate.md` (Geschäft und Technik), Lesefassung https://claude.ai/artifact/WxNxsjnaA8Eped8ozDGPFN. Am 29. November entschieden: Wetterzeile frei, alles Weitere als Kauf „Heizung im Blick“ für 1,99 €, im Bündel enthalten; die App lädt die Tabelle von zaehlora.de, nur wenn ein Ort eingetragen ist |
| **Wechsel-Paket** | **gebaut in 0.186.0 (7. Dezember)**, statt Feb. bis Apr. 2027; kommt mit der nächsten Fassung in den Laden | **Für alle vor dem Wechsel:** Heizlast aus dem Verbrauch, Gegenprobe für Angebote, Mappe für den Fachbetrieb. Eigener Kauf 4,99 € (seit 6.12., vorher 14,99 €) | am 11. November vom Gründer entschieden. Konzept `docs/konzepte/wechsel-paket.md` (6. Dezember): Heizsignatur gegen Heizgradtage, Spanne statt Zahl, Gegenprobe mit fünf Prüfungen, Hinweistexte und Haftung; Lesefassung https://claude.ai/artifact/3maXtkUpWwVesunZQgVRfW, Bildschirm-Entwurf https://claude.ai/artifact/5LFsSTqdkNrybaKYSTKaLG |
| **2.0** | Sommer 2027 | **Läuft sie gut?** Jahresarbeitszahl aus eigenen Zählern, Heizstab-Hinweis, Jahresbericht | am 11. November in den Sommer verschoben |

**Neben jeder Fassung, für neue Nutzer:**

| Was | Wann |
|---|---|
| Neue Bilder im Laden: Rundgang, später Kamera. Dazu Apples A/B-Test der Produktseite mit zwei Bildsätzen | mit 1.4 und mit 1.6 |
| Eine Ratgeberseite je Woche, nach Saison: Heizkosten im Herbst, „Zählerstand ablesen" als nächste (die Suche, auf die auch der neue Name zielt), „Nachzahlung prüfen" im Januar | laufend |
| Messen: Berichtsschlüssel für App Store Connect und Kampagnenlink (`13-zugaenge.md`, Punkte 5 und 6) | **vor 1.5**, sonst bleibt offen, ob irgendetwas davon wirkt |

### Aus Rückmeldungen von Käufern

Erste ausführliche Mail eines Käufers, 14. Oktober (lag bis 10. November im
Spam). Er hat alles freigeschaltet und kommt von einer Excel-Liste.

| Was | Stand |
|---|---|
| **iCloud-Abgleich ging im Laden nicht.** Das CloudKit-Schema stand nie in der Produktion (`12-auslieferung.md`, 3.8) | **Behoben am 10. November**, ohne neuen Bau: Schema per `cloudkit-schema.yml` nach Development, in der Konsole übertragen, alle acht Typen in der Produktion nachgelesen. Vom Gründer am 11. November auf zwei Geräten bestätigt, dem Käufer geantwortet. Offen: eine sichtbare Zeile in der App, ob der Abgleich klappt |
| **Tarifwechsel mit Datum:** neuer Preis ab einem Tag, alte Kosten bleiben | Lücke. Der Rechenkern kennt Tarife mit `validFrom` schon, die Oberfläche legt aber keinen zweiten an, sie ändert den bestehenden. **In 1.7**, vor der Abrechnungszeit im Januar |
| **Gas auch in kWh:** Verbrauch mit Zustandszahl und Brennwert umgerechnet, damit Gas und Wärmepumpe vergleichbar sind | Wunsch. Die Werte stehen schon am Zähler, nur die Anzeige fehlt. **In 1.7** |

Rezension im Laden, weitergegeben vom Gründer am 12. November („Eine fast
perfekte App ohne Abo“, 4 Sterne, sieben Zähler). Gelobt: Verbrauchsbericht
mit Vorjahresvergleich, Einmalkauf, Datenschutz.

| Was | Stand |
|---|---|
| **Ablesungen aller Zähler auf einmal verschicken** statt sieben Mal einzeln | Lücke. Alle Zähler gab es nur als PDF-Bericht, die Tabelle nur je Zähler. **Gebaut in 0.173.0:** „Alle Zähler als Tabelle“, vorgezogen |
| **„Echte CSV, die Excel einliest“** statt einer Tabelle im Text der Mail | Fehler im Teilen-Weg, nicht im Format: Die Datei ist für Excel richtig gebaut (Semikolon, Dezimalkomma, BOM), wird aber als Text weitergegeben, und Mail setzt Text in die Mail. Aus dem Code geschlossen, am Gerät mit dem Testbau zu bestätigen. **Behoben in 0.173.0:** als Datei weitergeben |
| **Eine CSV über alle Zähler** | wie oben, dieselbe Datei. Lässt sich mit „Aus einer Tabelle einlesen“ wieder einlesen |

### Die Website als Wachstumskanal: Rechner

Vom Gründer am 4. Oktober beauftragt: Menschen erreichen, die bei Google ein
konkretes Problem suchen („Stromkosten berechnen", „Gas m³ in kWh",
„Zählerstand beim Umzug"), mit echten kleinen Rechnern, und von dort zur App.
Grundsatz: lieber ein guter Rechner als fünf halbe, kein Massentext, nichts
versprechen, was die App nicht kann.

| Phase | Inhalt | Stand |
|---|---|---|
| 1 | Startseite erklärt in einer Zeile, was Zählora ist · Stromkostenkarte im vorhandenen Rechner-Abschnitt · **Stromkosten- und Abschlagsrechner** (der frühere Abschlagsrechner ist darin aufgegangen) · Hinweis zur App unter jedem Rechner · Rechnerseiten als Spalte in der Mitte | **online seit 4. Oktober** (0.120.0, bereinigt in 0.120.3) |
| 2 | **„Ist mein Stromverbrauch normal?"** mit den Klassen des Stromspiegels 2025 (co2online), danach eine Seite je Woche: **„Zählerstand ablesen"** für Strom, Gas und Wasser (seit 7. Oktober vorgezogen, dieselbe Suche wie der neue Name im Laden), PV-Rechner aus gemessenen Werten, Wärmepumpe, „Nachzahlung prüfen" (Januar). „Zählerstand zum Jahreswechsel" ist gestrichen | Stromverbrauch: gebaut am 4. Oktober. **Photovoltaik-Eigenverbrauch: gebaut am 8. Oktober** (`photovoltaik-eigenverbrauch.html`, nur Rechnung, keine fremden Werte). **Zählerstand ablesen: gebaut am 8. Oktober** (`zaehlerstand-ablesen.html`, mit Ablesehilfe für vier Zähler). **Wärmepumpe: gebaut am 8. Oktober** (`jahresarbeitszahl-berechnen.html`, Werte von Fraunhofer ISE). **Nachzahlung prüfen: gebaut am 8. November** (`nachzahlung-pruefen.html`, Rechner für Strom und Gas mit Zählerständen, Zeitraum, Preisen und Abschlägen der Jahresabrechnung, vor der Abrechnungszeit im Januar online). Der Vergleich je Quadratmeter aus dem Heizspiegel wartet auf eine Genehmigung von co2online, siehe `06-uebergabe.md` |
| 2a | **Schwerpunkt Wechsel zur Wärmepumpe** (Konzept vom 11. November): Themenseite **„Von Öl oder Gas zur Wärmepumpe“** und Rechner **„Wie viel Wärme braucht mein Haus?“** (Wärme im Jahr, Heizlast grob mit Spanne, Strom bei JAZ 3,4; Werte aus dem Leitfaden des BürgerNetzwerkSolar Worms nach VDI 4645/4650). Danach Rechner „Hat sich der Wechsel gelohnt?“. Gekennzeichnete Vermittlung an Fachbetriebe erst ab 5.000 Besuchen im Monat auf diesen Seiten | **Paket 1 gebaut am 11. November (0.145.0)** (`heizung-auf-waermepumpe-umstellen.html`, `waermebedarf-berechnen.html`) |
| 3 | Wasser (Verbrauch und Kosten), Vorjahresvergleich, nach dem, was die Search Console an Suchbegriffen zeigt | später |

**Entschieden am 4. Oktober, für die Reichweite:** nur Inhalte und Google.
Keine Anschreiben an App-Blogs oder Presse, keine Beiträge in Foren, keine
eigene Seite „Über Zählora". Damit hängt alles an den Seiten selbst: Jede
muss eine Frage besser beantworten als das, was sonst bei Google steht, und
jede Zahl braucht eine Quelle. Gemessen wird über die Search Console, die
Zählung der Website (`?von=`) und, sobald der Gründer sie liefert, die
Kampagnenkennung `pt` und den Berichtsschlüssel.

Die Adressen bleiben flach (`/stromkosten-berechnen.html`) statt
`/rechner/…`: Die vier bestehenden Seiten stehen so im Verzeichnis von
Google, und ein Umzug kostete Weiterleitungen ohne Gewinn.

### Die Kamera: wie sie gebaut wird

**Nichts verlässt das Telefon.** Erkannt wird auf dem Gerät: Rollen und große
Ziffern mit Apples Texterkennung (Vision), **Siebensegment-Anzeigen mit einem
eigenen Ziffernnetz** (seit 0.138.0, `docs/kamera/README.md`). Kein Bild wird gesendet oder ohne Zutun gespeichert; das
gehört zum Versprechen der App und steht so in der Datenschutzerklärung,
bevor die Funktion erscheint.

**Ein Vorschlag, keine Ablesung.** Die erkannten Ziffern landen im
Ziffernblock, gekennzeichnet als „aus dem Foto“. Die Plausibilitätsprüfung
bleibt, gesichert wird erst mit „Sichern“. Ist die Erkennung unsicher, schlägt
sie **nichts** vor: Eine falsch gelesene Ziffer ist schlimmer als keine
(Produktprinzip 7).

**Woran sie scheitern kann, und wie es geprüft wird.**

| Fall | Was dagegen hilft |
|---|---|
| Rollenzählwerk mit halb gedrehter Ziffer | Ziffer zwischen zwei Werten: nicht vorschlagen, Stelle leer lassen |
| Rote Nachkommastellen | Zahl der Vor- und Nachkommastellen kommt aus dem Zählwerk, nicht aus dem Bild |
| Zählernummer, Eichjahr, Typenschild im Bild | nur Zahlen mit der Stellenzahl des Zählwerks, nahe am letzten Stand |
| Digitale Anzeige wechselt zwischen 1.8.0 und 2.8.0 | Stufe 2: Kennzahl neben dem Wert lesen und dem richtigen Zählwerk zuordnen |
| Schlechtes Licht, Spiegelung | Taschenlampe im Sucher; der Sucher sagt „zu dunkel“, „kaum Kontrast“, „unscharf“ (seit 0.138.0) |
| Datum oder Uhrzeit im Display | Das Netz liest die Doppelpunkte; ohne Bereich zählt zusätzlich nur eine Zahl mit führender Null, Komma oder Einheit |
| Punkt nicht erkannt (4,67 → 467) | Zahl ohne Komma, breiter als der Vorkommateil: kein Vorschlag |
| Eine Zahl in einem Bild falsch gelesen | Dieselbe Zahl in vier von sechs Bildern (bis 0.139.1 drei), und keine andere mehr als einmal |

Geprüft wird mit einer Sammlung echter Fotos (vom Gründer, Zählernummer
geschwärzt) und der erwarteten Zahl je Bild. Die CI rechnet die Trefferquote
aus, und die steht in jedem Lauf. Ziel für Stufe 1: auf keinem Bild ein
falscher Vorschlag; lieber keiner.

**Der Kauf.** Eine neue Kauf-Kennung neben den fünf vorhandenen, angelegt über
die Schnittstelle (`asc-kaeufe.py`), 0,99 €. `Entitlement` bekommt einen
sechsten Fall; „Alles freischalten" schließt ihn ein, auch für alle, die das
Bündel schon gekauft haben. Die Summe der Einzelkäufe steigt auf 9,94 €, das
Bündel bleibt bei 4,99 €. Die Kaufseite, `04-monetarisierung.md`, die Website
und `check-versprechen.py` ziehen im selben Zug nach.


**Am Abend des 23. September umgeschnitten.** Mittags stand 1.3 mit Siri und
den Umschaltern im Plan und 1.4 mit „ablesen direkt aus der Erinnerung, ohne
die App zu öffnen". Beim Nachsehen im Code fiel zweierlei auf:

1. **Kein Eingang führt zu einem bestimmten Zähler.** Die Erinnerung „Strom —
   Zeit für eine Ablesung" öffnet die App dort, wo sie zuletzt stand. Das Feld
   am Sperrbildschirm ebenso. Siri gibt es nicht. Alle drei brauchen denselben
   Weg „Ziffernblock für Zähler X", und der ist einmal zu bauen, nicht dreimal.
   Das Muster steht schon in der App: Eine Karte auf der Übersicht öffnet den
   Verlauf ihres Zählers über einen Wunsch in `RootView`, der nach dem Erfüllen
   verfällt.
2. **Eine Eingabe in der Mitteilung umginge die Rückfrage.** Die App sieht sich
   einen Wert an, bevor sie ihn sichert, und fragt nach, wenn er unter dem
   letzten Stand oder weit über dem Üblichen liegt. So steht es auf der Website.
   Eine Mitteilung kann nicht zurückfragen; ein Tippfehler landete ungeprüft im
   Verlauf. **Deshalb gestrichen**, zugunsten eines Tipps, der im Ziffernblock
   ankommt.

Siri ist das größte Stück in 1.3. Braucht es länger, fährt es mit 1.4, und die
beiden Tipp-Eingänge gehen trotzdem am 7. Oktober hinaus. Der Rundgang rückt
dadurch zwei Wochen vor und baut auf demselben Weg auf.

**Warum 1.3 vor dem 1. November liegt.** Viele lesen zum Monatsanfang ab,
und ab November läuft die Heizung. Wer dann auf die Erinnerung tippt, soll im
Ziffernblock landen und nicht auf der Übersicht.

**Warum der Import zuletzt kommt.** Er gewinnt neue Nutzer, der Schwerpunkt
ist aber, die zu halten, die schon da sind. Er bleibt im Plan, weil er die
Hürde für jeden senkt, der nicht bei null anfangen will.

**Warum ein Puffer.** Ein Zug, der einmal nicht rechtzeitig fertig ist, soll
den Takt nicht reißen. Bleibt der Puffer frei, füllt ihn, was bis dahin an
kleinen Dingen zusammenkommt.

### Voraussetzung: Zahlen

**Offen beim Gründer.** Der Schlüssel für App Store Connect hat zu wenige Rechte
für Nutzungsberichte. Damit wissen wir nicht, wie viele die App laden, was sie
kaufen und wer nach vier Wochen noch abliest. Jede Entscheidung unter „Später"
und „Geparkt" wartet genau darauf. Zu ändern in App Store Connect unter
*Benutzer und Zugriff › Integrationen*: eine Rolle, die Berichte lesen darf.

### Später

| Was | Warum nicht jetzt |
|---|---|
| Jahresabrechnung prüfen: die Abrechnung eintragen, eigene Zahlen daneben | stark zur Abrechnungszeit (Januar bis März); Kandidat für 2.0 |
| ~~Heizperiode im Blick: dieser Winter gegen den letzten~~ | **vorgezogen am 29. November** als 1.10 „Heizung im Blick“, mit Wetterdaten (siehe „Der Plan“) |
| Gemeinsamer Haushalt über iCloud-Freigabe | eigener Aufwand beim Abgleich; erst, wenn jemand danach fragt |
| Mehrere Wohnungen getrennt halten | wird zusammen mit „Vermieter" entschieden, sobald Zahlen da sind |

### Geparkt

Kein Signal, dass jemand danach fragt. Wieder angesehen, wenn Zahlen oder
Zuschriften etwas anderes sagen.

- **Vermieter als eigene Zielgruppe** — braucht ein eigenes Preismodell, und
  die Website sagt „Ein Abo gibt es nicht".
- Mac-App · CO₂ mit belastbarer Quelle · Foto-Belege ·
  Steuerung im Kontrollzentrum

### Nie

Watch-App · Vergleich mit anderen Haushalten · Prognose über maschinelles
Lernen. Die Begründungen stehen unter „v1.0 – Nicht enthalten".

### Wie eine Zeile nach außen wandert

| Wenn | Dann |
|---|---|
| eine Fassung in TestFlight steht | Zeile „Im Test" auf `entwicklung.html` |
| sie im App Store steht | Zeile „Fassung x.y" mit Datum auf `entwicklung.html` **und** Eintrag unter „Was zuletzt dazugekommen ist" auf der Startseite. **Beides trägt `website-fassung.yml` bei der Freigabe von selbst ein**, aus `docs/fassungen/<fassung>.json`, die vor dem Einreichen im Repository liegen muss. Die Versionshinweise stehen in `09-appstore.md` |
| sie nur geplant ist | **grob**, ohne Termin und ohne Preis, als „Als Nächstes", „Danach" oder „Später, vielleicht" im Weg auf `entwicklung.html`. Seit 7. Oktober, auf Ansage des Gründers; davor stand nur „Demnächst" |

> **Geld und Freischaltungen stehen nicht hier.** Die eine Quelle dafür ist
> `Entitlement.swift`, und `check-versprechen.py` hält die Website daran fest.
> Die Liste, die hier früher stand, führte die Erinnerungen als kostenlos. Sie
> kosten seit August 0,99 €.

---

## v1.0 – „Eine Zahl, eine Antwort"

**Produktversprechen:** Zählerstand eintragen, sofort wissen, ob alles im Rahmen ist.

### Enthalten

**Fundament**
- SPM-Modulstruktur (`PulseCore`, `PulseData`, `PulseUI`, `PulseFeatures`)
- Datenmodell nach `02` inklusive Register- und Geräte-Konzept
- Rechenkern mit vollständiger Testabdeckung aller Randfälle aus `02`, Abschnitt 3
- SwiftData + CloudKit-Sync hinter Repository-Abstraktion
- Design-System, Light und Dark, Dynamic Type bis zur größten Stufe

**Funktionen**
- Onboarding mit erster Ablesung in unter 60 Sekunden
- Übersicht mit Statuszeile und Zähler-Karten
- Erfassung mit Zählwerk-Optik und Live-Plausibilisierung
- Verlauf mit Monats-/Jahresansicht und Vorjahresvergleich
- Zählerverwaltung inkl. Zählerwechsel und Mehrfach-Zählwerken (PV, HT/NT)
- Tarife, Kosten, Abschlagsvergleich, Jahresprognose *(Pro)*
- Erinnerungen
- CSV-Export *(frei)* und PDF-Bericht *(Pro)*
- Foto-Belege *(Pro)*
- Home-Screen- und Lock-Screen-Widget, Siri-Kurzbefehl *(Pro)*
- Paywall, StoreKit 2, Wiederherstellung von Käufen

**Qualitätsanforderungen (nicht verhandelbar)**
- VoiceOver vollständig in allen Hauptflüssen
- Cold Start bis interaktiv unter 800 ms
- Vollständiger Datenexport jederzeit möglich
- Keine Netzwerkanfrage außer CloudKit und StoreKit

### Nicht enthalten – mit Begründung

| Ausgeschlossen | Warum |
|---|---|
| Kamera-Erkennung (OCR) | Erwartungsmanagement-Risiko (R4). Erst wenn der Kernfluss steht und wir die Fehlerquote real messen können. |
| Vermieter-/Einheiten-UI | Datenmodell ist vorbereitet, Oberfläche folgt in v1.1 nach Rückmeldung aus dem Markt |
| Import aus anderen Apps | Wichtig für den Wechsel, aber sinnlos ohne Nutzer, deren Formate wir kennen |
| iPad-optimiertes Layout | Läuft kompatibel, wird in v1.1 richtig gemacht |
| Watch-App | Erfassung am Zähler ohne Tastatur ist unrealistisch |
| CO₂, Vergleich mit anderen Haushalten, ML-Prognose | Siehe `02`, Abschnitt 4 |

---

### Nachträglich für 1.0 gestrichen

Der Umfang oben war die Planung vor der Umsetzung. Für den ersten Go-Live ist
er bewusst weiter beschnitten worden — die Begründung je Posten steht in
[`07-v1-plan.md`](07-v1-plan.md), der ab hier den Vorrang hat:

| Gestrichen | Nach | Kurz |
|---|---|---|
| Foto-Belege *(Pro)* | 1.1 | Größtes Restrisiko, und niemand vermisst es, der die App noch nicht hat |
| Siri-Kurzbefehl *(Pro)* | 1.1 | Wer die App nicht kennt, richtet keinen Kurzbefehl ein |

Alles andere aus der Liste steht bereits. Der Engpass ist kein Feature, sondern
das Apple Developer Program.

---

## Die Pläne für 1.1, 1.2 und 2.0 von vor dem Start

Am 23. September durch „Der Plan" oben ersetzt. Die alte Fassung stand bis
dahin hier und ist in der Versionsgeschichte zu finden. Übernommen wurde, was
weiter trägt: iPad-Layout (in 1.1 und 1.2 umgesetzt), Sammelerfassung,
Import, Erfassung aus der Benachrichtigung, Kamera. Verschoben wurde, was an
Vermietern hängt: Objekte und Einheiten, Mieterzuordnung, das Vermieter-Abo.

---

## Reihenfolge der Umsetzung

Die Reihenfolge ist bewusst nicht „Screens von oben nach unten", sondern nach Risiko sortiert — das Unsicherste zuerst:

1. **`PulseCore` + Tests** — Der Rechenkern ist plattformunabhängig, ohne Xcode verifizierbar und der Ort, an dem Korrektheit entsteht. Wenn hier etwas falsch modelliert ist, merken wir es hier am billigsten.
2. **`PulseData` + Repositories + Migrations-/Backup-Pfad** — das größte technische Risiko (R3) früh unter Kontrolle.
3. **`PulseUI` Design-System** — bevor Features entstehen, damit sie nicht nachträglich vereinheitlicht werden müssen.
4. **Erfassungsfluss** — der Screen, an dem das Produkt gewinnt oder verliert.
5. **Übersicht.**
6. **Verlauf, Zählerverwaltung, Einstellungen.**
7. **Tarife, Kosten, Prognose.**
8. **Widgets, Shortcuts, Erinnerungen.**
9. **Paywall und StoreKit.**
10. **Politur:** Animationen, Haptik, Barrierefreiheits-Durchgang, Performance-Messung, App-Store-Material.

**Warum der Rechenkern zuerst und nicht die Oberfläche?** Weil das Datenmodell die einzige Entscheidung ist, die sich später nicht ohne Schmerzen korrigieren lässt (R2). Ein Screen wird umgebaut, ein Datenmodell wird migriert — und Migrationen bei zahlenden Nutzern sind das, was Utility-Apps ruiniert.

---

## Stand vom 23. September — Version 0.115.4 (überholt)

> **Der laufende Stand steht in `06-uebergabe.md`**, die Fassungen oben in
> „Der Plan". Dieser Abschnitt bleibt als Momentaufnahme stehen.

> **Hier stand achtzig Versionen lang „Aktueller Stand — Version 0.34.1".**
> Darin: „Paywall und StoreKit — offen, braucht das Apple Developer Program."
> Zu dem Zeitpunkt verkaufte die App seit Wochen sechs Freischaltungen im
> App Store. Ein Dokument, das niemand liest, wird nicht gepflegt, und dann
> lügt es. Aufgefallen ist es, als der Gründer nach einer Roadmap fragte.

| | Stand am 23. September 2026 |
|---|---|
| **Im App Store** | **1.1** seit dem 10. September. Davor 1.0.1 am 7., 1.0 am 4. September |
| **In TestFlight** | Bau 36 aus 0.114.1: zwei Spalten auf dem iPad, Querformat zum ersten Mal geprüft |
| Käufe | 6 von 6 eingereicht und im Laden |
| Länder | 175, Deutschland dabei |
| `PulseCore` | grün |
| Oberflächentests | 42 Prüfungen, grün auf iPhone **und** iPad |
| Klick-Dummy | 292 Prüfungen, hell und dunkel |
| Website | 415 Prüfungen, live auf `zaehlora.pages.dev` |

Die zehn Schritte aus „Reihenfolge der Umsetzung" sind abgearbeitet, Paywall
und StoreKit eingeschlossen. Offen sind aus den alten Listen noch zwei Dinge,
und beide sind Komfort und keine Lücke:

- **Siri-Kurzbefehl** — der letzte offene Punkt aus Schritt 8.
- **Foto-Belege** — die einzige Zeile, die auch der Entwurf nie kannte.

### Öffentlich und intern

Seit dem 23. September getrennt, auf Ansage des Gründers:

| | Öffentlich (`docs/website/entwicklung.html`) | Intern (diese Datei) |
|---|---|---|
| Was schon im App Store ist | ja, je Fassung mit Datum | ja |
| Was gerade im Test ist | ja, eine Zeile „Im Test" | ja, mit Bau-Nummer |
| Was geplant ist | **grob**: ein Satz je Schritt, ohne Termin, ohne Preis, ohne Fassungsnummer (seit 7. Oktober, vom Gründer verlangt) | ja, mit Begründung und Reihenfolge |
| Termine | nie | nur, wo sie feststehen |

> **Eine Fassung mit Nummer und Datum wandert erst auf die Website, wenn sie im
> Laden ist.** Geplantes steht seit dem 7. Oktober grob darüber, aber nie mit
> Termin, und es heißt „Danach" oder „vielleicht", nicht „kommt am". Was im Test ist, kommt mit
> hoher Wahrscheinlichkeit; was geplant ist, kann sich ändern, und dann stünde
> öffentlich etwas, das nie kam.

**„Intern" heißt hier: nicht auf der Website. Es heißt nicht: geheim.** Das
Repository ist öffentlich (am 31. August nachgemessen). Wer sucht, liest diese
Datei. Soll die Planung wirklich niemand sehen, gehört sie nicht hierher,
sondern an einen privaten Ort.

### Wo gearbeitet wird

`PulseCore` und der Klick-Dummy lassen sich unter Linux prüfen, sofern eine
Swift-Toolchain da ist; `scripts/pruefen.sh` **benennt**, was es überspringt,
statt still darüber hinwegzugehen. Alles mit SwiftUI, SwiftData oder CloudKit
braucht Xcode auf einem Mac oder den macOS-Läufer der CI.

Wer hier weiterarbeitet, findet die Arbeitsweise in `CLAUDE.md`, den laufenden
Zustand in `docs/06-uebergabe.md` und den Ablauf für Versionen, Release Notes
und Tests in `.claude/skills/release-discipline/SKILL.md`.

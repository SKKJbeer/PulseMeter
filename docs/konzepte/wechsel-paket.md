# Wechsel-Paket: Konzept

> Stand 7. Dezember 2026. **Freigegeben am 6. Dezember, gebaut in 0.186.0**
> (Gründer am 7. Dezember: „machen wir jetzt schon alles“). Was gebaut ist,
> steht unter „Umsetzung 0.186.0“ am Ende.
> Lesefassung (Claude Doc): https://claude.ai/artifact/3maXtkUpWwVesunZQgVRfW
> Bildschirm-Entwurf, anklickbar: https://claude.ai/artifact/5LFsSTqdkNrybaKYSTKaLG
> (Quelle im Repository: `docs/konzepte/wechsel-paket-entwurf.html`)
>
> Entschieden am 11. November 2026: Kauf „Wechsel-Paket“, Februar
> bis April 2027 (`04-monetarisierung.md`, `05-roadmap.md`). Dieses Dokument
> beschreibt, was darin steckt und was es ausdrücklich nicht ist.

## Kurzfassung

Das Wechsel-Paket ist ein Einmalkauf für 4,99 € (Steffen, 6. Dezember 2026; vorher 14,99 €) für Leute, die von Öl oder Gas
auf eine Wärmepumpe umsteigen wollen. Es rechnet aus dem gemessenen Verbrauch
der alten Heizung eine Spanne für die Heizlast, prüft Angebote auf
Plausibilität und legt alles in eine Mappe für den Fachbetrieb.

**Was das Paket kann**

- Eine **Spanne** für die Heizlast nennen (zum Beispiel 9,5 bis 12,5 kW),
  hergeleitet aus echten Ablesungen und dem Wetter am Ort, mit offengelegtem
  Rechenweg.
- Ein Angebot **gegenprüfen**: Passt die angebotene Leistung zur Spanne? Ist
  der genannte Stromverbrauch mit der angegebenen Jahresarbeitszahl
  rechnerisch stimmig?
- Eine **Mappe als PDF** erzeugen, die der Fachbetrieb in fünf Minuten lesen
  kann: Verbräuche, Zeiträume, Wetter, Rechenweg, Annahmen, Fragen an den
  Betrieb.

**Was das Paket ausdrücklich nicht ist**

- **Keine Heizlastberechnung nach DIN EN 12831.** Die rechnet Raum für Raum und
  ist für Auslegung, hydraulischen Abgleich und Förderung die maßgebliche
  Grundlage. Das Paket ersetzt sie nicht und behauptet das an keiner Stelle.
- **Keine Energieberatung, keine Planung, keine verbindliche Prognose.** Alle
  Zahlen sind Schätzungen aus den eigenen Eingaben, ohne Gewähr. Haftung und
  Hinweistexte: Abschnitt „Hinweistexte und Haftung“.
- **Kein Urteil über einen Fachbetrieb.** Die Gegenprobe zeigt Abweichungen
  und formuliert Fragen, sie bewertet niemanden.

**Warum es trotzdem viel wert ist:** Der Verbrauch der alten Heizung ist die
beste Messung, die ein Haus von sich selbst hat. Wer ihn mit Wetterdaten
auswertet, kommt einer realistischen Heizlast oft näher als eine grobe
Schätzung nach Wohnfläche. Zählora hat diese Messung, weil die Leute dort
schon ablesen. Kein Fachbetrieb und keine Hersteller-App hat sie.

Alles bleibt auf dem Gerät. Das Paket schickt nichts weg, auch die Mappe
nicht: Weitergeben tut sie der Nutzer selbst.

## Bedienung für alle

Steffen am 6. Dezember 2026: Das Paket muss für jeden verständlich sein, vom
Technikkundigen bis zur Rentnerin ohne Vorwissen. Wer Begriffe wie kW,
Heizsignatur oder Gradtage nicht kennt, soll trotzdem verstehen, was
herauskommt und was er damit tun kann.

**Grundsätze**

1. **Ein Satz statt einer Kennzahl.** Vorne steht „Geschätzt braucht dein Haus an sehr
   kalten Tagen etwa 9 bis 12 kW Heizleistung.“ Das einzige Fachwort, das
   bleibt, ist „kW“, weil es in jedem Angebot steht. Direkt darunter steht,
   was man damit macht: im Angebot nachsehen, bei großer Abweichung nachfragen.
2. **Fragen statt Eingabefelder.** Niemand wird nach Nutzungsgrad oder
   Norm-Außentemperatur gefragt. Die App fragt: Wie alt ist die Heizung? Heizt
   ein Kaminofen mit? Gibt es Räume, die heute kalt bleiben? Jede Frage hat
   große Knöpfe und „Weiß nicht“, wo es passt.
3. **Was die App weiß, fragt sie nicht.** Den Ort kennt sie aus der
   Postleitzahl (seit 1.10), daraus kommen Wetter und die Temperatur für sehr
   kalte Tage.
4. **Verlässlichkeit als Farbe und Wort**, nicht als Prozent oder
   Bestimmtheitsmaß: „Ziemlich verlässlich“ (grün), „Noch unsicher“ (gelb),
   „Eher zu niedrig“ (gelb, wenn ein Ofen mitheizt oder Räume kalt bleiben),
   jeweils mit einem Satz Begründung.
5. **Was alle wissen wollen, steht in Euro:** „Strom für die Wärmepumpe kostet
   dich geschätzt 1.500 bis 1.700 € im Jahr“, gerechnet mit dem eigenen
   Strompreis aus Zählora und einer durchschnittlichen Wärmepumpe.
6. **Antworten als „Passt“ oder „Frag nach“**, bei „Frag nach“ gleich die
   Frage zum Vorlesen am Telefon. Kein rotes Kreuz, kein Urteil.
7. **Der Hinweis auf die Grenzen steht in einfachen Worten vorn**, farbig
   hinterlegt: „Alle Zahlen hier sind geschätzt. Sie sind eine Hilfe, keine
   Planung. Wie groß deine Wärmepumpe sein muss, berechnet und legt der
   Fachbetrieb fest. Für unsere Schätzungen übernehmen wir keine Gewähr.“ Der
   vollständige Text liegt unter „Mehr dazu“.
8. **Jede Zahl ist als Schätzung erkennbar** (Steffen, 6. Dezember 2026):
   Ergebnis, Stromkosten, Angebotsprüfung, Fragen an den Betrieb und jede
   Seite der Mappe sagen „geschätzt“ und dass der Fachbetrieb berechnet und
   festlegt. Das Paket ist eine Hilfe und ein Leitfaden für das Gespräch,
   keine Berechnung. Kein Satz sagt „dein Haus braucht“ ohne „geschätzt“.

**Drei Ebenen**

| Ebene | Für wen | Was dort steht |
| --- | --- | --- |
| Vorne | alle | Satz mit Spanne, was man damit macht, Verlässlichkeit, Stromkosten in Euro |
| „Wie kommt die Zahl zustande?“ | Neugierige | Fünf Sätze in Alltagssprache: Ablesungen, Wetter, Sommer gegen Winter, kältester Tag, warum eine Spanne |
| „Für Fachleute“ (darin) | Technikkundige, Fachbetrieb | Diagramm, Formeln, Nutzungsgrad, Norm-Außentemperatur (änderbar), Bestimmtheitsmaß, Tabellenmethode, Quellen |

**Übersetzungstabelle** (gilt für App, Mappe Seite 1 und die Website)

| Fachlich | Vorne in der App |
| --- | --- |
| Heizlast | Heizleistung, die dein Haus an sehr kalten Tagen braucht |
| Norm-Außentemperatur | sehr kalte Tage in deiner Gegend |
| Nutzungsgrad η | Frage „Wie alt ist deine Heizung?“ |
| Heizgradtage, Heizsignatur | „wie kalt es draußen war“, nur unter „Wie kommt die Zahl zustande?“ |
| Bestimmtheitsmaß, Güte | Ziemlich verlässlich / Noch unsicher / Eher zu niedrig |
| Jahresarbeitszahl (JAZ) | „wie sparsam die Wärmepumpe ist“; vorne nur als Stromkosten in Euro |
| Jahreswärmebedarf | nur unter „Weitere Zahlen aus dem Angebot“ |
| Teilbeheizung | „Räume, die du heute nicht heizt“ |

## Abgrenzung zu dem, was es schon gibt

| Angebot | Preis | Für wen | Was es rechnet | Grundlage |
| --- | --- | --- | --- | --- |
| Rechner „Wärmebedarf berechnen“ auf zaehlora.de | frei | jeder, auch ohne App | Heizlast grob aus einer Jahreszahl | Tabellenwerte (Volllaststunden, Nutzungsgrad) |
| „Heizung im Blick“ (1.10) | 1,99 €, im Bündel | wer heizt | Verbrauch bei gleichem Wetter, Winter gegen Winter | eigene Ablesungen + DWD-Gradtage |
| „Wärmepumpe“ (1.9) | 4,99 €, im Bündel | wer schon gewechselt hat | Vorher-Nachher, Heizstab-Hinweis, Jahresbericht | eigene Ablesungen vor und nach dem Wechsel |
| **Wechsel-Paket** | **4,99 €, einzeln** | **wer vor dem Wechsel steht** | **Heizlast als Spanne aus der eigenen Heizsignatur, Gegenprobe für Angebote, Mappe als PDF** | **eigene Ablesungen + DWD-Gradtage + Angaben zum Haus** |

**Warum einzeln und nicht im Bündel [VORSCHLAG]:** Das Bündel deckt das
laufende Ablesen. Das Paket ist ein einmaliger Anlass vor einer Investition
von 20.000 bis 60.000 €. Wer es kauft, bekommt „Heizung im Blick“ als Unterbau
mit, damit die Heizlast nicht an einem fehlenden 1,99-€-Kauf scheitert.

**Der Website-Rechner bleibt frei und wird nicht schlechter.** Er ist der
Einstieg und verweist auf das Paket mit einem Satz: „Genauer wird es mit
deinen eigenen Ablesungen.“ Das Paket nutzt die Tabellenmethode nur als
Gegenprobe der eigenen Rechnung.

## Methodik: Heizlast aus dem gemessenen Verbrauch

Die Heizlast wird aus der **Heizsignatur** des Hauses gerechnet: wie viel
Brennstoff es je Grad Kälte braucht, gemessen an den eigenen Ablesungen und am
Wetter der Station in der Nähe. Das Verfahren ist eine
Energiesignatur-Auswertung, kein Normverfahren.

### Einordnung in Normen und Regeln

| Regelwerk | Was es regelt | Wie das Paket damit umgeht |
| --- | --- | --- |
| DIN EN 12831-1:2017 mit DIN/TS 12831-1:2020-04 | Norm-Heizlast, Raum für Raum, bei 20 °C innen und der Norm-Außentemperatur des Orts | Wird nicht angewendet und nicht ersetzt. Das Paket übernimmt nur die Norm-Außentemperatur als Eingabe. |
| VDI 4645 | Planung von Wärmepumpenanlagen: Auslegung, Bivalenz, Warmwasser, Zuschläge | Wird nicht angewendet. Zuschläge legt der Fachbetrieb fest. |
| VDI 4650 Blatt 1 | Rechenverfahren für die Jahresarbeitszahl | Wird nicht nachgerechnet. Die Gegenprobe prüft nur, ob Strom, Wärme und JAZ zueinander passen. |
| VDI 3807 und DWD-Gradtage | Witterungsbereinigung (20 °C innen, Heizgrenze 15 °C) | Wird verwendet, wie in „Heizung im Blick“. |
| SIA 384/1 und Merkblatt EnergieSchweiz (BFE, 12.2015) | In der Schweiz anerkannt: Leistung des Ersatzwärmeerzeugers aus dem Brennstoffverbrauch, für übliche kleinere Wohnbauten „meistens mit genügender Genauigkeit“ | Methodisches Vorbild und zweite Rechnung. Gilt in Deutschland nicht als Regel der Technik. |

In keinem Text des Pakets steht „nach DIN“, „normgerecht“ oder „Auslegung“.
Die Formulierung ist „Schätzung aus deinem Verbrauch“.

### Rechenweg in fünf Schritten

1. **Messreihe.** Ablesungen des Gas- oder Ölzählers über mindestens zwölf
   Monate, mit Sommer und Winter. Gas in kWh nach Brennwert (seit 1.7), Heizöl
   in Litern mal Heizwert. Jeder Zeitraum zwischen zwei Ablesungen ist eine
   Probe.
2. **Kälte je Zeitraum.** Heizgradtage über 15 °C der nächsten DWD-Station,
   aus Werten, die der DWD ohnehin liefert:
   `HGT15 = G20/15 − 5 K × Heiztage`.
3. **Heizsignatur.** Ausgleichsgerade über alle Proben, beide Größen nicht
   negativ: `B_i = a × t_i + b × HGT15_i`. `a` ist der Sockel ohne Heizen
   (Warmwasser, Bereitschaft), `b` der Brennstoff je Kelvin-Tag.
4. **Wärmeverlust des Hauses.** `H = b × η / 24 h` in kW/K, mit dem
   Nutzungsgrad η der alten Heizung.
5. **Heizlast als Spanne.** `Φ_unten = H × (15 °C − θe)`: was das Haus nach
   den Messungen braucht, Gewinne decken wie bisher alles über der
   Heizgrenze. `Φ_oben = H × (20 °C − θe)`: wie die Norm ohne Gewinne. Dazu die
   Unsicherheit von η (± 0,05). θe ist die Norm-Außentemperatur des Orts nach
   DIN/TS 12831-1. Warmwasser steht getrennt daneben, als mittlere Leistung
   aus dem Sockel.

### Zweite Rechnung zur Kontrolle

Die Tabellenmethode des Website-Rechners: Wärme im Jahr geteilt durch
Volllaststunden (900 bis 2.200 h je nach Zustand des Hauses). Liegen beide
Rechnungen mehr als 30 % auseinander, zeigt die App das an und nennt die
wahrscheinlichen Gründe. Sie glättet nichts weg.

### Rechenbeispiel mit echten Wetterdaten

Einfamilienhaus in Berlin, Brennwertkessel, Gas. Wetter: DWD-Station
Berlin-Tempelhof, Mittel 2023 bis 2025 aus `daten/wetter/dwd/`:
G20/15 = 2.975 Kd, 227 Heiztage, HGT15 = 1.840 Kd. Verbrauch und θe sind
**Beispielwerte**.

| Größe | Wert | Herkunft |
| --- | --- | --- |
| Gas im Jahr | 20.000 kWh | Beispiel |
| Sockel a (Sommer) | 5,5 kWh/Tag → 2.000 kWh im Jahr | Signatur |
| Heizanteil | 18.000 kWh | 20.000 − 2.000 |
| b | 18.000 / 1.840 = 9,78 kWh je Kd | Signatur |
| η Brennwertkessel, auf den Brennwert bezogen | 0,90 (0,85 bis 0,95) | Annahme, änderbar |
| H | 9,78 × 0,90 / 24 = 0,367 kW/K | Schritt 4 |
| θe | −12 °C | Beispiel; im Paket aus der Postleitzahl, für Fachleute änderbar |
| Heizlast unten | 0,367 × 27 = 9,9 kW | Schritt 5 |
| Heizlast oben | 0,367 × 32 = 11,7 kW | Schritt 5 |
| **Spanne mit η-Unsicherheit** | **9,4 bis 12,4 kW**, angezeigt **9,5 bis 12,5 kW** | auf 0,5 kW gerundet |
| Warmwasser im Mittel | 2.000 × 0,90 / 8.760 h = 0,2 kW | Sockel |
| Kontrolle Tabellenmethode | 18.000 kWh Wärme / 1.500 bis 1.800 h = 10,0 bis 12,0 kW | teilsaniert |

### Befund im bestehenden Code

`HeatingSignature.heatLoadKilowatts` in PulseCore (aus 1.10, bisher nur in
Tests benutzt, nicht in der App) nimmt die Steigung gegen G20/15 und
multipliziert mit (20 °C − θe). Das unterschätzt die Heizlast: Im Beispiel
kämen 18.000 / 2.975 × 0,90 / 24 × 32 = **7,3 kW** heraus statt 9,4 bis
12,4 kW. G20/15 zählt an jedem Heiztag 5 K mit, die das Haus aus Gewinnen
deckt. Vor dem Paket wird die Rechnung auf HGT15 umgestellt; dazu bekommt die
Gradtag-Tabelle die Heiztage je Monat, die `scripts/wetter-holen.py` heute
schon liest und verwirft. Kein ausgelieferter Wert ist betroffen.

## Unsicherheiten und Grenzen

### Was die Spanne verschiebt

| Ursache | Wirkung auf die Heizlast | Was das Paket tut |
| --- | --- | --- |
| Nutzungsgrad η unbekannt | ± 5 bis 10 % | Frage nach dem Alter der Heizung: jünger als 15 Jahre 0,90, älter 0,78, „Weiß nicht“ 0,85, jeweils ± 0,05 (bei „Weiß nicht“ ± 0,08); unter „Für Fachleute“ änderbar |
| Bezug von η (Brennwert/Heizwert) vertauscht | bis 10 % | Gas immer auf den Brennwert, Heizöl auf den Heizwert; die Mappe nennt den Bezug |
| Norm-Außentemperatur falsch | etwa 3 % je Kelvin | Aus der Postleitzahl, als eigener Wert aus DWD-Tagesdaten (nicht die Normtabelle) und so beschriftet; unter „Für Fachleute“ durch den Wert des Fachbetriebs ersetzbar; die Mappe nennt Wert und Herkunft |
| Zusatzheizung (Kaminofen, Heizlüfter, Klimagerät) | zu klein, oft deutlich | Frage beim Start; bei Ja Spanne nach oben offen markiert |
| Teilbeheizung | zu klein | Frage beim Start, Hinweis in der Mappe |
| Heizverhalten anders als später | beides möglich | Hinweis, keine Korrektur |
| Sanierung während oder nach der Messung | zu groß | Datum eintragbar; Proben davor werden ausgeschlossen |
| Gasherd oder Warmwasser über denselben Zähler | Sockel steckt im Verbrauch | Sockel wird abgetrennt |
| Warmwasser elektrisch | Warmwasser fehlt | Frage beim Start, Hinweis in der Mappe |
| Heizgrenze nicht 15 °C (sehr gut gedämmt) | Signatur ungenauer | Streuung der Proben wird angezeigt |
| Station weit weg oder andere Höhe | Gradtage passen schlechter | Entfernung in der Mappe; Ersatzstation wie in 1.10 |

### Güte der Messreihe [VORSCHLAG, Schwellen vor dem Bau an echten Daten prüfen]

| Güte | Bedingung | Was gezeigt wird |
| --- | --- | --- |
| Gut („Ziemlich verlässlich“) | ≥ 12 Zeiträume, ≥ 3 im Sommer und ≥ 3 im Winter, Bestimmtheitsmaß ≥ 0,9 | Spanne aus der Signatur, Tabellenmethode als Kontrolle |
| Brauchbar („Noch unsicher“) | 6 bis 11 Zeiträume mit Sommer und Winter, oder Bestimmtheitsmaß 0,75 bis 0,9 | Spanne breiter, „Mit jedem Monat wird es genauer“ |
| Zu wenig („Noch zu wenig Ablesungen“) | keine Signatur möglich (nur Winter, Öl nur mit Tankfüllungen) | nur Tabellenmethode, ausdrücklich als grobe Schätzung |

Die Güte steht als Wort mit farbigem Punkt und einem Satz Begründung, nicht als Prozent. Heizt ein Kaminofen mit oder bleiben Räume kalt, steht dort „Eher zu niedrig“, unabhängig von der Güte.

### Was das Paket nie tut

- Eine einzelne Zahl ohne Spanne zeigen.
- Eine Gerätegröße, ein Modell oder einen Hersteller empfehlen.
- „Die Wärmepumpe reicht“ oder „das Angebot ist falsch“ sagen.
- Aussagen zur Förderung machen, außer dass dafür eine Heizlastberechnung des
  Fachbetriebs nötig sein kann und die Bedingungen bei BAFA und KfW stehen.

## Gegenprobe für Angebote

Bis zu drei Angebote neben der eigenen Spanne, fünf Prüfungen aus Zahlen, die
in einem üblichen Angebot stehen. Jedes Feld ist freiwillig. Der Preis wird
nicht abgefragt: Für eine Preisbewertung fehlt eine belastbare
Vergleichsgrundlage.

| Prüfung | Rechnung | Ergebnis | Frage für die Mappe |
| --- | --- | --- | --- |
| 1. Heizlast | Angebot gegen eigene Spanne | darin / X % darüber / X % darunter | „Mein Verbrauch ergibt … kW. Mit welcher Heizlast rechnen Sie, und woraus ergibt sie sich?“ |
| 2. Geräteleistung | Heizleistung am Auslegungspunkt (z. B. A−10/W35) gegen Heizlast im Angebot | deckt ab / deckt X kW nicht ab | „Wie wird der Rest gedeckt, und wie viele Stunden läuft der Heizstab voraussichtlich?“ |
| 3. Strom stimmig | Wärme / JAZ gegen Strom im Angebot | passt / weicht X % ab | „Wie passen X kWh Strom, JAZ Y und Z kWh Wärme zusammen?“ |
| 4. Wärme im Jahr | Angebot gegen gemessene Wärme (Verbrauch × η, wetterbereinigt) | passt / X % mehr / weniger | „Mein gemessener Wärmebedarf liegt bei etwa X kWh. Von welchem Wert gehen Sie aus?“ |
| 5. JAZ | gegen Fraunhofer ISE „WP-QS im Bestand“ (77 Anlagen; Luft 3,4, 2,6 bis 4,9; Erdreich 4,3, 3,6 bis 5,4) | im Feldüblichen / über dem Mittel / außerhalb | „Unter welchen Annahmen ist die JAZ gerechnet, insbesondere welche Vorlauftemperatur?“ |

Grenze „weicht ab“ [VORSCHLAG]: ab 15 % bei 1 und 4, ab 10 % bei 3.

**Stromkosten:** gemessene Wärme / JAZ × Strompreis aus Zählora, einmal mit der
JAZ des Angebots, einmal mit dem Feldtest-Mittel. Beispiel: 18.000 kWh / 3,4 =
5.300 kWh; bei 0,30 €/kWh rund 1.600 € im Jahr. Beschriftet als „Schätzung bei
heutigem Strompreis“, nie als Ersparnis gegenüber Gas.

Bewusst nicht: Herstellerdatenbank (bräuchte Netz), Schall und Aufstellung,
Heizkörper, „zu teuer“.

## Mappe für den Fachbetrieb (PDF)

| Seite | Inhalt |
| --- | --- |
| 1. Auf einen Blick | PLZ (Adresse nur, wenn eingetragen), Heizung bisher, Zeitraum, Wärme im Jahr (wetterbereinigt), Heizlast als Spanne, Warmwasser, Güte; Hinweistext 4 in voller Länge |
| 2. Messreihe | alle Ablesungen, Zeiträume mit Verbrauch und Heizgradtagen, Bild der Heizsignatur |
| 3. Rechenweg und Annahmen | fünf Schritte mit Zahlen, η und Bezug, θe und Quelle, Station mit Entfernung und Höhe, Tabellenmethode, zutreffende Unsicherheiten |
| 4. Fragen an Sie | Fragen aus der Gegenprobe, sonst Standardfragen (raumweise Heizlast? Vorlauftemperatur? Heizstab-Anteil? JAZ-Annahmen?) |

Nicht hinein: Name, E-Mail, Telefon, Gerätekennung, Kaufbeleg. Entsteht auf dem
Gerät, Weitergabe nur über das Teilen-Blatt. Fußzeile jeder Seite: „Schätzung
aus gemessenem Verbrauch, erstellt mit Zählora am [Datum]. Keine
Heizlastberechnung nach DIN EN 12831 und keine Planung. Nur eine Hilfe; die
Heizlast berechnet und legt der Fachbetrieb fest. Ohne Gewähr.“
Ein Beispiel-PDF mit erfundenen, sichtbar gekennzeichneten Werten kommt auf
zaehlora.de.

## Hinweistexte und Haftung (Entwurf, keine Rechtsberatung)

Der Schutz entsteht vor allem dadurch, dass das Paket nichts verspricht, was
es nicht hält. Ein Satz wie „Wir haften für nichts“ schützt nicht. Vor dem
Verkaufsstart sollen die Texte einmal anwaltlich (IT-Recht) geprüft werden.

### Was rechtlich gilt (Stand der Recherche, ohne Gewähr)

- Ein pauschaler Haftungsausschluss ist in Vertragsbedingungen gegenüber
  Verbrauchern unwirksam: § 309 Nr. 7 BGB (Leben, Körper, Gesundheit; grobe
  Fahrlässigkeit, Vorsatz). Wesentliche Vertragspflichten lassen sich nach
  § 307 BGB nicht ganz ausschließen.
- Zählora hat heute keine eigenen Nutzungsbedingungen; es gilt Apples
  Standard-Lizenzvertrag. Für ein Paket mit Zahlen vor einer Investition
  reicht das nicht als einzige Grundlage.
- Die stärkste Absicherung ist die Leistungsbeschreibung: geschuldet ist eine
  nachvollziehbare Schätzung aus den eigenen Eingaben, keine Auslegung.
- Keine Bezeichnung, die eine Fachleistung behauptet: nicht
  „Energieberatung“, „Heizlastberechnung“, „Auslegung“, „Gutachten“,
  „normgerecht“, „zertifiziert“.

### Die fünf Texte

1. **Kaufblatt:** „Das Wechsel-Paket schätzt aus deinem Gas- oder
   Ölverbrauch, wie viel Heizleistung dein Haus ungefähr braucht, und hilft
   dir, Angebote zu verstehen. Alle Zahlen sind Schätzwerte und nur eine
   Hilfe. Wie groß deine Wärmepumpe sein muss, berechnet und legt der
   Fachbetrieb fest.“
2. **Start, farbig hinterlegt (vorn, für alle):** „Alle Zahlen hier sind
   geschätzt. Sie sind eine Hilfe, keine Planung. Wie groß deine Wärmepumpe
   sein muss, berechnet und legt der Fachbetrieb fest. Für unsere
   Schätzungen übernehmen wir keine Gewähr.“
   Darunter „Mehr dazu“ mit dem vollständigen Text:
   - *Was du hier bekommst:* „Eine Schätzung aus deinen eigenen Ablesungen
     und dem Wetter an deinem Ort. Sie zeigt einen Bereich von bis, weil der
     Verbrauch der alten Heizung nicht alles über dein Haus verrät.“
   - *Was du hier nicht bekommst:* „Keine Heizlastberechnung, wie sie der
     Fachbetrieb macht, keine Planung, keine Beratung und keine Empfehlung
     für ein Gerät. Die Zahlen sind keine Zusage, wie groß deine Wärmepumpe
     sein muss oder was sie im Betrieb kostet. Für Auswahl, Einbau und
     Förderung zählt allein die Berechnung des Fachbetriebs.“
   - *Wie gut die Zahlen sind:* „So gut wie deine Ablesungen und Angaben.
     Fehlen Monate, heizt ein Kaminofen mit oder war das Haus zeitweise leer,
     liegt die Schätzung daneben. Die App sagt dir, wo sie unsicher ist.“
3. **Unter jedem Ergebnis:** Die Zahl beginnt mit „Geschätzt …“, darunter
   „Die genaue Größe berechnet und legt der Fachbetrieb fest.“ Unter den
   Stromkosten: „Was es wirklich kostet, hängt vom Gerät, vom Einbau und vom
   Winter ab.“ Unter der Angebotsprüfung: „Zählora vergleicht das Angebot nur
   mit seiner Schätzung. Ob ein Angebot gut ist, sagt es nicht. Berechnen und
   festlegen muss das der Fachbetrieb.“ Darunter „Wie kommt die Zahl
   zustande?“
4. **Mappe, Seite 1:** „Diese Mappe fasst gemessene Verbräuche und eine
   daraus abgeleitete Schätzung der Heizlast zusammen. Grundlage sind die
   Ablesungen und Angaben der Bewohner und Monatswerte des Deutschen
   Wetterdienstes (CC BY 4.0). Die Schätzung ist keine Heizlastberechnung nach
   DIN EN 12831 und keine Planung. Sie dient nur als Hilfe für das
   Gespräch. Heizlast und Größe der Wärmepumpe berechnet und legt der
   Fachbetrieb fest. Alle Angaben sind Schätzwerte, ohne Gewähr.“
5. **Klausel für eigene Nutzungsbedingungen (zur anwaltlichen Prüfung):**
   „**Haftung.** Die Auswertungen der App, insbesondere die Schätzung der
   Heizlast, die Gegenprobe von Angeboten und die Mappe, sind unverbindliche
   Schätzungen auf Grundlage der Eingaben des Nutzers und allgemein
   zugänglicher Wetterdaten. Sie ersetzen keine Fachplanung und keine
   Heizlastberechnung durch einen Fachbetrieb. Wir haften unbeschränkt für
   Vorsatz und grobe Fahrlässigkeit, für Schäden aus der Verletzung des
   Lebens, des Körpers oder der Gesundheit und nach dem
   Produkthaftungsgesetz. Bei leichter Fahrlässigkeit haften wir nur für die
   Verletzung wesentlicher Vertragspflichten und begrenzt auf den
   vorhersehbaren, vertragstypischen Schaden. Im Übrigen ist die Haftung
   ausgeschlossen.“ Braucht eigene Nutzungsbedingungen, in App Store Connect
   als eigener Lizenzvertrag hinterlegt und auf zaehlora.de veröffentlicht.

### Wortwahl

| Nicht so | Sondern |
| --- | --- |
| „berechnet die Heizlast“ | „schätzt die Heizlast aus deinem Verbrauch“ |
| „Deine Wärmepumpe braucht 11 kW“ | immer ein Bereich von bis, nie eine einzelne Zahl |
| „Das Angebot ist zu groß“ | „Das Angebot rechnet mit 16 kW. Das ist deutlich mehr, als dein Verbrauch nahelegt.“ + „Frag nach“ mit fertiger Frage |
| „Heizlast 9,5 bis 12,5 kW“ | „Geschätzt braucht dein Haus an sehr kalten Tagen etwa 9,5 bis 12,5 kW Heizleistung.“ |
| „Bestimmtheitsmaß 0,96“ | „Ziemlich verlässlich. Deine Ablesungen über 14 Monate passen gut zusammen.“ |
| „JAZ 3,4, 5.400 kWh Strom“ | „Strom kostet dich geschätzt 1.500 bis 1.700 € im Jahr“ |
| „Spare 1.000 €“ | keine Ersparnis-Aussage |
| „Förderfähig“, „BAFA-tauglich“ | keine Förder-Aussage |

`scripts/check-versprechen.py` bekommt die verbotenen Wörter als Prüfung.

## Bildschirme

Fünf Bildschirme im Entwurf (`wechsel-paket-entwurf.html`), Rechnung echt
(14 Monate Beispielverbrauch gegen echte DWD-Gradtage Berlin-Tempelhof):

1. **Start:** „Wie groß muss deine Wärmepumpe sein?“, zwei Sätze, was man
   bekommt, der farbige Hinweis, „Mehr dazu“, „Los geht’s“.
2. **Drei Fragen:** Alter der Heizung, Kaminofen, kalte Räume. Große Knöpfe,
   der Ort steht schon da.
3. **Ergebnis:** der Satz mit der Spanne, was man damit macht,
   Verlässlichkeit, Stromkosten in Euro, „Wie kommt die Zahl zustande?“ mit
   „Für Fachleute“ darin (Diagramm, Rechenweg, Normbezug).
4. **Angebot prüfen:** vorne nur kW und Strom pro Jahr, jeweils mit „wo steht
   das“; JAZ und Wärmebedarf unter „Weitere Zahlen aus dem Angebot“.
   Antworten als „Passt“ oder „Frag nach“ mit fertiger Frage.
5. **Mappe:** Vorschau, „Mappe teilen“. Seite 1 in Alltagssprache, der
   Rechenweg für den Fachbetrieb auf den Seiten danach.

Vorher waren es sechs Bildschirme mit Fachbegriffen vorn (Heizsignatur,
Nutzungsgrad, Norm-Außentemperatur als Eingabe); der Rechenweg ist jetzt Teil
des Ergebnisses zum Aufklappen.

## Technik

| Baustein | Änderung |
| --- | --- |
| `scripts/wetter-holen.py`, `gradtage-v1.json` | Heiztage je Monat mitschreiben; neues Feld, ältere App-Stände ignorieren es |
| PulseCore `DegreeDayTable` | Heizgradtage über 15 °C je Zeitraum |
| PulseCore `HeatingSignature` | Fit gegen HGT15, Bestimmtheitsmaß, Güte; `heatLoadKilowatts` ersetzt durch `HeatLoadEstimate` mit Spanne |
| PulseCore neu `OfferCheck` | die fünf Prüfungen, rein rechnend |
| App | Kauf `de.karjoth.pulsemeter.switchpackage` [VORSCHLAG], fünf Ansichten, PDF mit `UIGraphicsPDFRenderer` auf dem Gerät |
| Wetter | Kältester Wert je Station aus DWD-Tagesdaten (eigene Ableitung, beschriftet) in `gradtage-v1.json` |
| Daten | Angaben zum Haus und ggf. eigene Norm-Außentemperatur am Haus (CloudKit-Schema nach Production wie bei 1.10); Angebote nur auf dem Gerät |
| Klick-Dummy | Bildschirme in `docs/prototype/index.html`, sobald gebaut wird |

## Datenschutz

Keine neue Netzverbindung. Das Paket rechnet mit der Gradtag-Tabelle aus 1.10.
Die Mappe geht nur über das Teilen-Blatt hinaus, ausgelöst vom Nutzer.
Angebote bleiben auf dem Gerät. Apples Angabe „Keine Daten erfasst“ bleibt
richtig.

## Tests und Prüfung vor dem Verkauf

- Rechenkern: künstliche Häuser mit bekanntem H, Sockel und η → H auf 2 %
  wiederfinden; Güte-Grenzfälle; nur Winter → keine Signatur;
  Sanierungsdatum schneidet Proben ab.
- Regression: das Rechenbeispiel oben als fester Test.
- Wetterdaten: Heiztage gegen drei DWD-Dateien von Hand geprüft.
- Gegenprobe: jede Prüfung an ihrer Schwelle; fehlende Felder lassen sie
  entfallen.
- Texte: `check-versprechen.py` mit den verbotenen Wörtern.
- **Abgleich mit echten Häusern:** vor dem Einreichen mindestens fünf Häuser
  mit raumweiser Heizlastberechnung und Ablesungen über ein Jahr. Weicht die
  Methode systematisch ab, wird sie angepasst, bevor verkauft wird.

## Zeitplan [VORSCHLAG]

| Wann | Was |
| --- | --- |
| Dezember 2026 | Konzept freigeben; Heiztage in die Wetter-Tabelle |
| Januar 2027 | Rechenkern, Gegenprobe, Tests; Nutzungsbedingungen prüfen lassen |
| Februar 2027 | App-Ansichten, PDF, Klick-Dummy, Abgleich mit echten Häusern |
| März 2027 | Einreichen; Seite auf zaehlora.de mit Beispiel-Mappe |

## Offene Entscheidungen

| Frage | Empfehlung |
| --- | --- |
| Einzeln oder im Bündel? | **Entschieden 6. Dezember 2026:** einzeln für 4,99 €, als Extra, das nicht abschreckt; „Heizung im Blick“ inklusive, damit niemand für die Wetterdaten ein zweites Mal zahlt |
| Eigene Nutzungsbedingungen, anwaltlich geprüft? | Ja, vor dem Verkaufsstart |
| Temperatur für sehr kalte Tage: fragen oder aus der Postleitzahl? | Aus der Postleitzahl, eigener Wert aus DWD-Tagesdaten (die Normtabelle zu bündeln ist lizenzrechtlich ungeklärt), beschriftet und für Fachleute änderbar. Laien fragen wir nicht danach |
| Schwellen für Güte und „weicht ab“ | nach dem Abgleich mit echten Häusern festlegen |

## Befunde nebenbei

- **Toter Quellenlink auf zaehlora.de:** Der Praxisleitfaden des
  BürgerNetzwerkSolar Worms, auf den `waermebedarf-berechnen.html` als Quelle
  der Volllaststunden verweist, liefert am 6.12.2026 HTTP 404 (auch
  „Praxistipps zur Auslegung“). Ersatz prüfen; EnergieSchweiz rechnet mit
  anderen Volllastzeiten (2.300 h Heizung, 2.700 h mit Warmwasser).
- **Heizlast-Formel in PulseCore unterschätzt** (siehe Methodik). Nicht
  ausgeliefert, wird mit dem Paket korrigiert.

## Quellen

- EnergieSchweiz, BFE: Ermittlung der Wärmeerzeugerleistung, 12.2015,
  https://pubdb.bfe.admin.ch/de/publication/download/2781
- Fraunhofer ISE, Pressemitteilung 03.11.2025 zu „WP-QS im Bestand“,
  https://www.ise.fraunhofer.de/de/presse-und-medien/presseinformationen/2025/waermepumpen-heizen-auch-im-altbau-klimafreundlich-forschungsprojekt-des-fraunhofer-ise-abgeschlossen.html
- § 309 BGB, https://www.gesetze-im-internet.de/bgb/__309.html
- Deutscher Wetterdienst, Monatsgradtage nach VDI 3807 (CC BY 4.0),
  `daten/wetter/dwd/`
- Normen, nur dem Namen nach zitiert und nicht angewendet: DIN EN
  12831-1:2017-09, DIN/TS 12831-1:2020-04, VDI 4645:2023-04, VDI 4650
  Blatt 1, SIA 384/1

## Umsetzung 0.186.0

| Baustein | Datei | Abweichung vom Konzept |
| --- | --- | --- |
| Wert für sehr kalte Tage | `scripts/auslegung-holen.py` → `daten/wetter/auslegung.csv` → `gradtage-v1.json` (`auslegung`) | Kältestes Zweitagesmittel, 9. Ereignis 1995–2012 aus DWD-Tagesmitteln. 290 von 523 Stationen haben eine Reihe ab 1995; die übrigen nehmen die nächste Station mit Wert, die Entfernung steht dabei. Liegt rund 3 K über den alten Werten der DIN 4701, darum „kein amtlicher Normwert“ und unter „Für Fachleute“ änderbar |
| Heiztage je Monat | `scripts/wetter-holen.py` → `gradtage-v1.json` (`heiztage`) | wie geplant |
| Rechnung | `PulseCore/Engine/HeatLoadEstimate.swift`, `DegreeDays.swift` | Zeiträume **von Ablesung zu Ablesung** (20 bis 100 Tage, letzte drei Jahre) statt Kalendermonate: Wer vierteljährlich abliest, bekommt so auch eine Schätzung. `heatLoadKilowatts` (unterschätzte um ein Drittel) ist entfernt |
| Angebot prüfen | `OfferCheck` | vier Prüfungen statt fünf: Prüfung 2 (Geräteleistung am Auslegungspunkt) fehlt, weil kaum ein Laie den Wert findet. Folgt, wenn danach gefragt wird |
| Kauf | `ProductID.switchPackage`, `asc-kaeufe.py` | wie entschieden: 4,99 €, nicht im Bündel, „Heizung im Blick“ inklusive |
| Ansichten | `App/WechselPaket.swift`, Einstieg im Verlauf bei Gas und Heizöl | Antworten bleiben auf dem Gerät (`@AppStorage` je Zähler), kein neues CloudKit-Feld. Angebote werden nicht gespeichert |
| Mappe | `WechselMappeSeite`, drei A4-Seiten als PDF | Seite 2 trägt Ablesungen und Rechenweg zusammen; das Bild der Heizsignatur fehlt noch |
| Klick-Dummy | `docs/prototype/index.html`, Prüfungen in `check-prototype.mjs` | rechnet mit echten DWD-Werten (Berlin-Tempelhof: −10,8 °C) |

Offen vor dem Verkauf: Hinweistexte anwaltlich prüfen lassen, Kauf bei Apple
anlegen, Beispiel-PDF für zaehlora.de.

### Hinweise verschärft (0.186.2, 8. Dezember 2026)

Gründer: „formuliere es noch weiter und klarer, dass es nicht rechtsgültig ist
… dann reichen wir es ein“, ohne anwaltliche Prüfung. Geändert in App,
Klick-Dummy und Mappe:

- Start: „Alle Zahlen hier sind unverbindliche Schätzungen aus deinen
  Ablesungen. Sie sind keine Planung, keine Beratung und keine
  rechtsverbindliche Auskunft, und sie sichern nichts zu. Wie groß deine
  Wärmepumpe sein muss, berechnet und legt allein der Fachbetrieb fest. Für
  unsere Schätzungen übernehmen wir keine Gewähr.“ Der Knopf heißt
  „Verstanden, los geht’s“.
- „Mehr dazu“ hat einen Absatz mehr: „Wofür die Zahlen nicht taugen: Nicht als
  Grundlage für eine Bestellung, einen Vertrag oder einen Förderantrag.“
- Unter dem Ergebnis: „Eine unverbindliche Schätzung, keine Zusage.“
- Mappe Seite 1 und Fußzeile: „keine rechtsverbindliche Auskunft“, „sichert
  keine Eigenschaft zu“, „unverbindliche Schätzwerte, ohne Gewähr“.
- Kaufblatt: „schätzt es unverbindlich aus deinem Verbrauch“.

Was kein Text leisten kann, bleibt so: Für Vorsatz und grobe Fahrlässigkeit
lässt sich die Haftung gegenüber Verbrauchern nicht ausschließen (§ 309 Nr. 7
BGB). Die Texte machen aber unmissverständlich, dass nichts zugesichert wird.


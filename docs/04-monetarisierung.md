# 04 – Monetarisierung

Status: Entwurf zur Entscheidung
Letzte Änderung: 2026-08-04

---

## 1. Problemdefinition

Die Nutzungsfrequenz einer Zähler-App liegt bei 1–12 Öffnungen pro Jahr und Zähler. Das ist die wichtigste wirtschaftliche Randbedingung des Projekts, und sie widerspricht dem Standardmodell des App Stores.

**Kernfrage:** Wie finanzieren wir eine App, die selten geöffnet wird, aber über Jahre relevant bleibt — ohne den Nutzer zu bestrafen und ohne uns in laufende Kosten zu zwingen?

---

## 2. Analyse der Modelle

| Modell | Vorteile | Nachteile | Passung |
|---|---|---|---|
| **Reines Abo** | Planbarer Umsatz, finanziert Weiterentwicklung | Bei 6 Öffnungen/Jahr empfindet der Nutzer das Abo als Erpressung. Deutsche Utility-Käufer reagieren besonders ablehnend. Erzeugt 1-Sterne-Rezensionen — genau die Währung, die wir brauchen | ✗ schlecht |
| **Reiner Einmalkauf** | Fühlt sich fair an, hohe Zufriedenheit, passt zur Frequenz | Kein wiederkehrender Umsatz; Finanzierung von Wartung über Jahre unklar | ~ mittel |
| **Werbung** | Niedrige Einstiegshürde | Zerstört das Premium-Gefühl, widerspricht Datenschutz-Positionierung, im Utility-Segment kaum Umsatz | ✗ raus |
| **Hybrid: Einmalkauf für Private + Abo für Vermieter** | Fairness für die Masse, wiederkehrender Umsatz dort, wo laufender Nutzen entsteht | Zwei Produkte pflegen, Paywall-Logik komplexer | ✓ **Empfehlung** |

---

## 3. Empfehlung

### Struktur

> **Seit 0.40.0 wird einzeln freigeschaltet**, nicht mehr als ein großer Kauf.
> Die Struktur steht in `ProductID` und `AccessPolicy` (PulseCore) und ist
> geprüft. Was hier steht und was die App tut, darf nicht auseinanderlaufen —
> Änderungen an dieser Liste gehören in denselben Zug.
>
> Zwei Regeln gelten dabei über allem: **Gesperrt ist das Anlegen, nie das
> Benutzen** — ein Bestand über der Grenze bleibt vollständig zugänglich. Und
> **der Export ist unverkäuflich**; er stand am 11. August ausdrücklich zur
> Entscheidung und blieb frei.
>
> **Die erste Regel gilt für Zähler und Ablesungen, nicht für Beträge.** So
> stand sie bis 0.104.0 ohne diesen Zusatz da, und daraus wurde eine offene
> Tür: Weil das Anlegen gesperrt war und das Benutzen nie, hing die
> Kostenanzeige daran, *ob Tarife vorliegen*. Der Knopf „Beispieldaten
> anlegen" legt welche an — und schenkte damit „Kosten und Preise", „Weitere
> Zähler" und „Tag- und Nachtstrom" auf einen Tipp. Gefunden hat es ein Audit
> der Website gegen den Quelltext, kein Nutzer und keine Prüfung.
>
> Der Unterschied, auf den es ankommt: Eine Ablesung ist die Arbeit des
> Nutzers, und sie ihm wegzunehmen wäre unverzeihlich (Produktprinzip 5). Ein
> Euro-Betrag ist keine Eingabe, sondern das **Erzeugnis der gekauften
> Leistung**. Er hängt deshalb am Kauf und an nichts sonst. Die eingetragenen
> Preise bleiben gespeichert; nach dem Kauf ist alles unverändert wieder da.

### Warum kleine Stücke statt eines großen Kaufs

Ein einzelner Kauf über 14,99 € ist eine Entscheidung, die man vertagt — und
vertagte Entscheidungen werden nie getroffen. Drei Euro für die eine Sache, die
gerade fehlt, sind keine Entscheidung, sondern ein Tipp. Wer später mehr
braucht, kauft mehr; wer alles will, nimmt das Bündel.

Das Abo kommt später und nur dort, wo es hingehört: bei Vermietern, wo
wiederkehrender Nutzen entsteht.

**Kostenlos — dauerhaft, ohne Zeitlimit**
- Bis zu **2 Zähler**
- Unbegrenzt viele Ablesungen, unbegrenzte Historie
- Verlauf und Vorjahresvergleich
- **CSV-Export** — dauerhaft und uneingeschränkt
- **Der Verbrauchsbericht zum Ansehen und Drucken**, mit Wasserzeichen

**Einzeln freischalten — Einmalkäufe**

| Was | Preis | Wofür |
|---|---|---|
| Erinnerungen | **0,99 €** | die App meldet sich, wenn ein Zähler dran ist |
| Unbegrenzt viele Zähler | **1,99 €** | ab dem dritten Zähler |
| Tag- und Nachtstrom, Einspeisung | **1,99 €** | ein Gerät mit zwei Zahlen |
| Kosten und Preise | **1,99 €** | Preise, Tarifhistorie, Abschlagsvergleich, Jahresvorschau |
| Bericht ohne Wasserzeichen | **1,99 €** | das Dokument zum Weitergeben |
| **Alles freischalten** | **4,99 €** | alle fünf zusammen, 8,95 € einzeln — 44 % günstiger |

**Geplant für 1.6, entschieden am 3. Oktober:** die Kamera als sechster Kauf,
**1,99 €** (am 3. Oktober waren es 0,99 €; am 24. Oktober vom Gründer auf
„2 €" geändert, Apple kennt 1,99 und 2,99), im Bündel enthalten (auch für alle,
die es schon haben). Dann 10,94 € einzeln gegen 4,99 € im Bündel, 54 % gespart.
**Seit 0.139.0 kennt die App den Kauf** (`ProductID.camera`, Sperre am Knopf im
Ziffernblock, Eintrag im Bündel). Die Tabelle oben wird erst geändert,
wenn der Kauf im Laden steht; bis dahin verspricht sie nur, was es gibt.

**Geplant für 1.9, entschieden am 11. November:** ein eigener Kauf
**„Wärmepumpe“ für 4,99 €**, einmal, kein Abo. Er schaltet den Wechsel
(„Heizung gewechselt am …“, Vorher-Nachher-Karte) und später in 2.0 die
Jahresarbeitszahl, den Heizstab-Hinweis und den Jahresbericht frei. Zielgruppe sind Wechsler und
Besitzer einer Wärmepumpe. Gas und Heizöl in kWh und der neue Tarif ab einem
Tag (1.8) bleiben in „Kosten und Preise“, weil Käufer dafür schon bezahlt
haben. Der Kauf gehört ins Bündel. **Am 12. November entschieden:** Das Bündel
kostet ab 1.9 **7,99 €** statt 4,99 € (einzeln dann 15,93 €, die Hälfte
gespart), und wer es schon hat, bekommt „Wärmepumpe“ dazu, wie bei der Kamera. Konzept:
https://claude.ai/artifact/97TGsn8x5pJwi9NkMsaKq4

**„Heizung im Blick“ für 1,99 €** (1.10, am 29. November entschieden), einmal,
im Bündel. Frei bleibt die Zeile „28 % kälter als im Vorjahr“ im Verlauf; der
Kauf schaltet den Verbrauch bei gleichem Wetter frei. Das Bündel bleibt bei
7,99 €, einzeln sind es dann 17,92 €. Kennung
`de.karjoth.pulsemeter.heatinginsight`. Konzept:
`docs/konzepte/1.10-wetter-heizmonate.md`.

**Geplant für Februar bis April 2027, entschieden am 11. November:** ein
zweiter Kauf **„Wechsel-Paket“**, einmal, für alle, die den
Wechsel noch vor sich haben: Heizlast aus dem eigenen Verbrauch, Gegenprobe
für Angebote, Mappe für den Fachbetrieb. Die Mappe wandert dafür aus 1.9 in
dieses Paket. 2.0 mit der Jahresarbeitszahl rückt in den Sommer. Entwurf:
https://claude.ai/artifact/Qe8L7RyU5gnFHKvnRupK9b

**Preis geändert am 6. Dezember 2026 (Steffen): 4,99 € statt 14,99 €**, als
eigenständiger Kauf außerhalb des Bündels, „Heizung im Blick“ inklusive. Es
soll als Extra wirken und nicht abschrecken. Gleiche Preisstufe wie
„Wärmepumpe“. Konzept: `docs/konzepte/wechsel-paket.md`.

**Gebaut in 0.186.0 (7. Dezember 2026, Gründer: „machen wir jetzt schon
alles“).** Kennung `de.karjoth.pulsemeter.switchpackage`, 4,99 €. Steht nicht
in `ProductID.individually` und nicht in `.everything`: Das Bündel schaltet es
nicht frei, das Kaufblatt bietet beim Paket kein Bündel an, die Kaufübersicht
zeigt es unter „Extra, nicht im Bündel“. Wer es kauft, hat „Heizung im Blick“
mit (`Entitlement.owns`). Bei Apple angelegt über `asc-kaeufe.py` (Eintrag
`switchpackage`); der Bündeltext bleibt „acht“.

**Vermittlung, entschieden am 11. November:** gekennzeichnete Vermittlung an
Fachbetriebe mit Provision, nur auf der Website und nie in der App, und erst
ab 5.000 Besuchen im Monat auf den Wärmepumpen-Seiten.

**Warum die Erinnerung einen Euro unter den anderen liegt, seit 0.100.0.** Sie
war bis dahin kostenlos, und der Gründer wollte sie kostenpflichtig, damit das
Bündel deutlicher lohnt. Beides ist eingetreten: Die Summe der Einzelkäufe
steigt von 7,96 € auf 8,95 €, das Bündel bleibt bei 4,99 € und liegt damit
nicht mehr knapp, sondern klar darunter.

Der Preis ist trotzdem **nicht** 1,99 €. Die Erinnerung ist der einzige Kauf,
vor dem niemand steht, weil ihm etwas fehlt — er steht davor, weil er weiß,
dass er es sonst vergisst. Das ist ein schwächerer Antrieb als eine erreichte
Grenze, und er trägt keine zwei Euro. Ein Euro ist keine Entscheidung.

**Der Zeitpunkt war die Bedingung.** Eine kostenlose Funktion kostenpflichtig
zu machen, ist vor dem Verkaufsstart eine Preisentscheidung und danach ein
Wegnehmen. Zum Zeitpunkt der Änderung hatte niemand gekauft; die Zusage stand
allerdings schon in der Store-Beschreibung und auf der Website und ist im
selben Zug mitgezogen.

### Warum der Bericht ein Wasserzeichen statt einer Sperre bekommt

Ansehen, blättern und drucken kann ihn jeder. Wer nur prüfen will, ob die
Jahresabrechnung stimmt, zahlt nichts. Bezahlt wird für das, was man
weitergibt: Ein Dokument mit einem Schriftzug quer darüber legt niemand seinem
Vermieter vor.

Das ist ehrlicher als eine Sperre — man sieht vorher, was man bekommt — und es
verkauft besser: Ein Schloss weckt Widerstand, ein fertiges Dokument mit einem
Schriftzug weckt den Wunsch, ihn loszuwerden.

**Zählora Vermieter — Abo, ca. 29,99 €/Jahr**
- Mehrere Objekte und Einheiten
- Mieterzuordnung mit Ein-/Auszugsdaten
- Ableseprotokolle als PDF (Foto, Zeitstempel, Unterschrift)
- Verbrauchsnachweis je Einheit und Zeitraum
- Sammelerfassung: alle Zähler eines Objekts in einem Durchgang

### Begründung im Einzelnen

**Warum genau 2 Zähler kostenlos?**
Der typische Mieter hat Strom und Wasser — er wird nie zahlen und ist trotzdem ein zufriedener Nutzer, der die App weiterempfiehlt und gut bewertet. Der typische Eigenheimbesitzer hat vier bis sechs Zähler und stößt innerhalb der ersten Woche an die Grenze — im Moment des erkannten Nutzens, nicht davor. Die Grenze qualifiziert also, statt zu blockieren. Ein Limit auf Ablesungen oder Historie wäre demgegenüber ein Fehler: Es macht die App im entscheidenden Moment unbrauchbar und wirkt kleinlich.

**Warum ist der Export dauerhaft kostenlos?**
Weil ein Zahlungsmodell, das Nutzerdaten als Geisel nimmt, exakt das Vertrauen zerstört, das dieses Produkt tragen soll. Der Export ist außerdem unser stärkstes Argument gegen die Angst „was, wenn die App eingestellt wird?" — eine reale Sorge bei Utility-Apps kleiner Anbieter und ein Grund, warum Menschen bei Excel bleiben. (Der PDF-*Bericht* ist etwas anderes als der Daten-*Export*: Ersterer ist ein gestaltetes Dokument und legitim Pro.)

**Warum Einmalkauf im Kern?**
Die Frequenz rechtfertigt kein Abo, CloudKit erzeugt keine laufenden Serverkosten (siehe `01`, ADR-002), und Fairness ist bei dieser Zielgruppe ein Kaufargument. Die Architekturentscheidung *ermöglicht* das Geschäftsmodell — deshalb ist Monetarisierung Teil der Technikentscheidung, nicht ein nachgelagerter Schritt.

**Warum beim Vermieter ein Abo?**
Dort entsteht wiederkehrender Nutzen (jährliche Protokolle, Mieterwechsel, Nachweise) und ein wirtschaftlicher Nutzen, der den Preis um ein Vielfaches übersteigt. Ein Abo ist hier nicht nur akzeptiert, sondern erwartet — es ist eine Betriebsausgabe.

**Finanzierung der Weiterentwicklung ohne Abo-Basis.**
Über kostenpflichtige Hauptversionen (Pro 2.0 nach 2–3 Jahren mit substanziellem Mehrwert, Bestandskunden mit deutlichem Rabatt) — das etablierte, faire Muster hochwertiger Utility-Apps. Kein „Pro wird plötzlich Abo".

---

## 4. Preisstrategie

| | Preis | Begründung |
|---|---|---|
| Pro | **14,99 €** | Oberhalb der Impulskauf-Schwelle, unterhalb der Nachdenk-Schwelle. Signalisiert Qualität. 4,99 € würde Beliebigkeit signalisieren und den Umsatz nicht durch Menge kompensieren. |
| Vermieter | **29,99 €/Jahr** | Unter 3 €/Monat, gemessen an einer einzigen vermiedenen Streitigkeit über Zählerstände trivial. |
| Launch | −33 % für 4 Wochen | Bewertungen zum Start einsammeln, nicht Umsatz maximieren |
| Familienfreigabe | ja | Kostet nichts, wird in Rezensionen positiv erwähnt |

**Keine** Rabattschlacht, keine wiederkehrenden Popups, kein Countdown-Timer. Die Paywall erscheint an genau **zwei** Stellen: beim Anlegen des dritten Zählers und beim Antippen einer Pro-Funktion — jeweils mit klarer Erklärung, was sie leistet, und einem sichtbaren Weg zurück.

---

## 5. Was wir bewusst nicht tun

- Kein Feature künstlich verschlechtern, um Pro zu verkaufen
- Keine Werbung, in keiner Form
- Kein Verkauf oder Weitergabe von Verbrauchsdaten — auch nicht aggregiert oder anonymisiert
- Keine Bewertungs-Aufforderung vor der dritten erfolgreichen Ablesung
- Keine Pro-Hinweise im Erfassungsfluss — der Kernnutzen bleibt immer unangetastet

---

## 6. Risiko

Der Einmalkauf begrenzt den maximalen Umsatz pro Nutzer. Das ist eine bewusste Entscheidung zugunsten von Bewertung, Weiterempfehlung und Vertrauen — den drei Faktoren, über die eine Utility-App im App Store überhaupt erst gefunden wird. Der Hebel liegt bei diesem Produkt in der Reichweite, nicht in der Extraktion.

**Zu überwachen:** Wenn die Vermieter-Zielgruppe nach 12 Monaten deutlich stärker konvertiert als erwartet, verschiebt sich der Produktschwerpunkt — dann ist die Frage neu zu stellen, ob wir eine Privatnutzer-App mit Vermieter-Zusatz sind oder umgekehrt.

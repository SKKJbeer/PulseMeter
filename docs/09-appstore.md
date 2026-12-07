# 09 – Material für den App Store

Stand: 2026-10-08, Version 0.127.0

Alles, was App Store Connect zur Einreichung verlangt, fertig zum Einfügen.
Was hier steht, ist geprüft gegen das, was die App **heute** kann — nicht
gegen die Roadmap.

> ⚠️ **Die eine Regel, an der Einreichungen scheitern:** Nichts bewerben, was
> es nicht gibt. **Foto-Belege** und **Siri-Kurzbefehle** sind aus 1.0
> gestrichen (`07-v1-plan.md`) und stehen deshalb in keinem Text hier. Wer sie
> später doch einträgt, kassiert eine Rückerstattung, eine schlechte Bewertung
> und im Zweifel eine Ablehnung.

---

## 1. Die Textfelder

### Name (max. 30 Zeichen)

```
Zählora – Zählerstand ablesen
```

29 Zeichen von 30. **Seit 0.122.0, vom Gründer am 7. Oktober beauftragt:**
„baue die Suchbegriffe besser um mit Zählerstand". Wirksam mit der nächsten
Fassung, denn Name, Untertitel und Schlagworte lassen sich nur mit einer neuen
Version ändern. Bis dahin steht im Laden „Zählora – Zähler & Verbrauch".

**Warum `Zählerstand` in den Namen muss, gemessen am 7. Oktober** über die Suche
des App Store (Deutschland). Das Wort stand seit 1.3 im Schlagwortfeld, und
Zählora kam unter „zählerstand" trotzdem nicht unter die ersten 50. Wer es im
**Namen** trägt, steht vorn, auch ohne Bewertungen:

| Suche „zählerstand" | Rang | Bewertungen |
|---|---|---|
| Zählerstand: Strom Gas Wasser | 3 | 3 |
| iMeter Reader: Zählerstand | 4 | 2 |
| Zählerstände: Ablesen & Kosten | 10 | 47 |
| Zählora (Wort nur im Schlagwortfeld) | über 50 | 1 |

Der Name wiegt bei Apple also deutlich mehr als das Schlagwortfeld. `ablesen`
bleibt im Namen, weil Zählora damit schon heute vorn steht: Rang 3 bei
„stromzähler ablesen", 6 bei „gas ablesen", 8 bei „strom ablesen" und „zähler
ablesen". „Zählora" allein sucht niemand, aber auf dem Homescreen bleibt es
das einzige Wort.

Vorher stand hier vom 28. August an „Zählora – Zähler & Verbrauch". `Zähler`
wandert ins Schlagwortfeld, `Verbrauch` in den Untertitel.

### Untertitel (max. 30 Zeichen)

```
Verbrauch: Strom, Gas, Wasser
```

29 Zeichen. Trägt `Verbrauch`, das aus dem Namen herausgefallen ist, und die
drei Energiearten. Apple setzt Wörter aus Name, Untertitel und Schlagworten zu
Suchen aus mehreren Wörtern zusammen. „strom ablesen" trifft also weiter, weil
`strom` hier steht und `ablesen` im Namen. Das `und` aus der alten Fassung
„Strom, Gas und Wasser ablesen" war ein verschenktes Wort.

### Werbetext (max. 170 Zeichen, jederzeit ohne neue Version änderbar)

```
Zählerstand eintippen, fertig. Zählora zeigt, was du an Strom, Gas und Wasser verbrauchst, jeden Monat neben dem Vorjahr. Deine Zählerstände bleiben auf deinem Gerät.
```

166 Zeichen. **Seit 8. Oktober**, vom Gründer freigegeben („mache deine
Empfehlungen und setze um"). Er nimmt den neuen Namen auf: Wer nach
„Zählerstand ablesen" sucht und die Seite öffnet, liest zuerst, dass genau das
in Sekunden geht. **Nur kostenlose Funktionen:** Verbrauch, Verlauf und
Vorjahresvergleich (`Entitlement.alwaysFree`). Der Abschlagsvergleich stand im
ersten Entwurf und ist ein Kauf, deshalb ist er draußen.

Vorher, seit 26. September: „Du siehst jeden Monat, was du an Strom, Gas und
Wasser verbrauchst. Deine Zählerstände bleiben auf deinem Gerät, wir sehen sie
nie." Vom Gründer damals verlangt: Verbrauch statt Abschlag, Datenschutz nach
vorn. Beides steht weiter drin. Davor sprach die Fassung vom 25. September
vom Abschlag, und seit dem Start stand hier „Neu: Du kaufst nur, was dir
fehlt". Eingetragen wird er mit `einreichung.yml`, Schalter `werbetext`, auch
an der Fassung, die im Laden steht.

Dieses Feld ist der einzige Text, der sich **ohne** neue Version ändern lässt.
Es gehört deshalb dem jeweils Neuesten, nicht der Dauerbeschreibung.

### Schlagworte (max. 100 Zeichen, komma-getrennt, ohne Leerzeichen)

```
zählerstände,zähler,stromzähler,gaszähler,wasserzähler,stromverbrauch,gasverbrauch,nebenkosten
```

94 Zeichen, 100 Byte. Beides höchstens 100. **Neu geschrieben in 0.122.0**,
gegen den neuen Namen und Untertitel:

| Wort | Warum |
|---|---|
| `zählerstände` | **Apple behandelt Einzahl und Mehrzahl hier als zwei Wörter.** Gemessen: Unter „zählerstände" steht „Zählwerk: Zählerstände" mit einer Bewertung auf Rang 3, unter „zählerstand" taucht es gar nicht auf. Der Umlaut macht aus der Mehrzahl ein anderes Wort |
| `zähler` | stand bisher im Namen und trägt heute Rang 8 bei „zähler ablesen" |
| `stromzähler`, `gaszähler`, `wasserzähler` | zusammengesetzt, also eigene Wörter; „stromzähler" Rang 38, „stromzähler ablesen" Rang 3 |
| `stromverbrauch`, `gasverbrauch` | neu. `Verbrauch` im Untertitel trifft „stromverbrauch" nicht, Apple zerlegt nicht |
| `nebenkosten` | wer die Abrechnung in der Hand hat |

**Gestrichen**, mit Grund:

| Wort | Warum heraus |
|---|---|
| `zählerstand` | steht jetzt im Namen |
| `abschlag` | Die ersten Plätze gehören E.ON, Vattenfall und Yello mit Hunderttausenden Bewertungen. Dazu wollte der Gründer am 26. September weg vom Abschlag als Hauptthema |
| `abrechnung` | zu allgemein, trifft Banking und Spesen |
| `photovoltaik` | Wer das sucht, will eine Anlage überwachen (Wechselrichter, Speicher). Zählora erfasst Bezug und Einspeisung am Zähler, und `einspeisung` steht schon im Anzeigenamen eines Kaufs |

Noch nicht gemessen, weil Apple nach etwa zehn Suchen hintereinander kurz
sperrt: „gaszähler", „wasser ablesen", „zählerstand erfassen". Nachgemessen
wird eine Woche nach dem Erscheinen der Fassung mit `scripts/store-rang.py`.

**Vorgeschichte: Seit 0.116.4 stand `zählerstand` im Schlagwortfeld, und das war ein echtes Loch.**
Mit der Umbenennung am 28. August wurde aus „Zählora – Zählerstände" der Name
„Zählora – Zähler & Verbrauch". Damit stand das Wort, das in dieser Kategorie
am häufigsten getippt wird, **in keinem durchsuchten Feld mehr**: nicht im
Namen, nicht im Untertitel, nicht hier. Apple zerlegt deutsche
Zusammensetzungen nicht; aus `zähler` wird kein `zählerstand`. Die
Schlagwortliste war vor der Umbenennung geschrieben und danach nicht
nachgezogen worden. Dasselbe galt für `stromzähler`. Die größte Konkurrenz
heißt übrigens wörtlich „Zählerstände | Ablesen, sparen".

Dafür gestrichen: `heizkosten` (Heizkostenverteiler kann Zählora nicht
ablesen, das Wort verspricht zu viel), `einspeisung` (steht im Anzeigenamen des
Kaufs „Nachtstrom & Einspeisung erfassen" und wird dort durchsucht) und
`wallbox`.

**Die Regel dazu:** Ändert sich Name oder Untertitel, wird diese Liste im
selben Zug neu geprüft, denn sie ist gegen beide geschrieben. Regeln, gegen die das geprüft ist: keine Wörter aus Name und
Untertitel wiederholen (Apple wertet sie ohnehin), keine Wortpaare — die bildet Apple selbst —, keine
fremden Markennamen. Der letzte Punkt ist ein Ablehnungsgrund und kein
Kavaliersdelikt.

**Hier stand auch „keine Mehrzahl und Einzahl desselben Worts". Für deutsche
Wörter mit Umlaut in der Mehrzahl ist das am 7. Oktober widerlegt** (siehe
`zählerstände` oben). Für Wörter, deren Mehrzahl nur ein `-n` oder `-s`
anhängt, ist es nicht gemessen.

**Bis 0.43.1 stand hier eine andere Liste**, die mit `zählerstand`,
`stromzähler`, `ablesen` und `verbrauch` begann. Alle vier standen damals
bereits in Name und Untertitel („Zählora – Zählerstände", „Zähler ablesen,
Kosten sehen") und waren damit doppelt — ein Viertel des Feldes für
nichts. An ihrer Stelle steht jetzt, worauf `10-sichtbarkeit.md` setzt: die
Wörter, die jemand tippt, der gerade eine Abrechnung in der Hand hält, und die
Fälle, die andere Apps nicht abdecken. Nachprüfbar wird die Wette vier Wochen
nach der Veröffentlichung.

`nachtstrom` stand in der ersten Fassung dieser Liste und ist wieder heraus:
Die Liste kam damit auf **101** Zeichen, also eine zu viel — App Store Connect
hätte sie beim Einfügen abgeschnitten, und zwar stillschweigend am Ende. Das
Wort ist ohnehin abgedeckt, weil der Anzeigename des Kaufs
„Nachtstrom & Einspeisung erfassen" ebenfalls durchsucht wird
(`10-sichtbarkeit.md`, Abschnitt 4). An seiner Stelle stand bis 0.116.3
`wallbox`.

### Beschreibung (max. 4000 Zeichen)

```
Trag deine Zählerstände für Strom, Gas und Wasser ein und sieh jeden Monat,
was du verbrauchst, nicht erst mit der Jahresabrechnung.

Zählerstände landen auf einem Zettel am Sicherungskasten, in einer Tabelle, die
niemand pflegt, oder nirgends. Und einmal im Jahr kommt die Abrechnung, und man
glaubt ihr einfach. Zählora macht aus zehn Sekunden am Zähler eine Zahl, mit
der sich etwas anfangen lässt.


WIR WISSEN NICHT, WIE VIEL STROM DU VERBRAUCHST

Und das soll so bleiben. Kein Konto, keine Anmeldung, keine Werbung, kein
Tracking, keine Absturzberichte. Deine Ablesungen liegen auf deinem Telefon
und, wenn du magst, in deiner eigenen iCloud. Auf unseren Servern liegen sie
nicht — wir haben keine. Deshalb steht über dieser App im Store „Keine Daten
erfasst", und nicht die lange Liste, die du sonst kennst.

Du entfernst die App, und die Daten auf dem Gerät sind weg. Nutzt du iCloud,
löschst du die Kopie dort in den Einstellungen mit. Bei uns gibt es keine.

Und du kommst jederzeit wieder heraus. Der Export als Tabelle ist kostenlos und
bleibt es, auch wenn du nie einen Cent ausgibst.


FÜNF SEKUNDEN, UND DU WEISST, WO DU STEHST

Ganz oben steht, was zählt: Verbrauch seit Jahresbeginn, daneben das Vorjahr,
darunter die Kosten. Kein Scrollen, kein Menü.

Jede Zahl sagt dazu, welchen Zeitraum sie meint. Ein Jahreswert, der im Mai
endet, gibt sich nicht als Jahreswert aus. Was geschätzt ist, steht als
geschätzt da. Diese App rechnet nie still.


VERLAUF, DER ETWAS ZEIGT

Monat, Quartal oder Jahr, als Diagramm oder als Tabelle, immer neben demselben
Zeitraum des Vorjahres. Mai gegen Mai, und läuft der Mai noch, gegen
denselben Ausschnitt.

Trag den Stichtag deines Versorgers ein, und Bericht und Vorschau rechnen nach
deinem Abrechnungsjahr. Bei Gas fängt das oft im Oktober an.

Tipp einen Monat an, und du siehst, woher der Unterschied kommt.


ZEHN SEKUNDEN AM ZÄHLER

App öffnen, Zahl eintippen, sichern. Der Ziffernblock ist groß genug, dass man
ihn einhändig trifft, auch mit klammen Fingern. Oder du hältst die Kamera an die
Anzeige, und Zählora schlägt die Zahl vor.

Und bevor der Wert in deinen Daten landet, sieht die App ihn sich an. Eine Zahl
unter dem letzten Stand, eine Zahl weit über dem, was bei dir üblich ist: dann
fragt sie nach. Am Zähler kannst du noch einmal hinsehen, im Februar vor dem
Diagramm nicht mehr.


DIE NACHZAHLUNG SIEHST DU VORHER

Zwei Zahlen von deiner Rechnung genügen: Arbeitspreis und Grundpreis. Ab da
rechnet Zählora mit. Kommt dein Abschlag hin, oder legst du mit der
Abrechnung nach? Die Antwort steht auf der Übersicht, das ganze Jahr über.

Bei Gas mit Zustandszahl und Brennwert. Wer Kubikmeter einfach mal zehn nimmt,
liegt daneben.


AUCH DIE FÄLLE, DIE ANDERE APPS NICHT KENNEN

• Photovoltaik: ein Zähler, zwei Richtungen, Bezug und Einspeisung, mit
  Vergütung
• Tag- und Nachtstrom: zwei Preise an einem Gerät, für Nachtspeicher,
  Wärmepumpe oder die Wallbox in der Garage
• Zählerwechsel: alter Endstand rein, neuer Anfangsstand rein, und der
  Verlauf reißt nicht ab
• Gas, Wasser, Warmwasser, Fernwärme, Heizöl, Regenwasser, Betriebsstunden


DAMIT DU NICHT DARAN DENKEN MUSST

Wöchentlich, monatlich, vierteljährlich oder jährlich, je Zähler: Die App
meldet sich abends, wenn eine Ablesung fällig ist. Und ein Feld auf dem
Sperrbildschirm zeigt es auch ohne Mitteilung.


EIN PAAR EURO, EINMAL. KEIN ABO.

Kostenlos bleiben: zwei Zähler, so viele Ablesungen du willst, der ganze
Verlauf, der Vorjahresvergleich und der Export.

Wenn dir später etwas fehlt, kaufst du genau das frei. Je 1,99 € kosten
unbegrenzt viele Zähler, Zähler mit zwei Zahlen, Kosten und Preise, der Bericht
ohne Schriftzug und das Ablesen mit der Kamera. Die Erinnerung kostet 0,99 €.
Alle sechs zusammen 4,99 €. Einmal bezahlt, auf allen deinen Geräten.

Den Bericht kannst du dir immer ansehen und ausdrucken. Freischalten musst du
ihn erst, wenn du ihn jemandem geben willst.
```

Aufbau mit Absicht: Die ersten zwei Zeilen stehen in der Vorschau, bevor jemand
„mehr" tippt — sie müssen allein tragen. Der Preis steht ganz unten, weil bis
dorthin nur liest, wer die App ohnehin will.

**Die Zeichenzahl steht hier nicht mehr.** Sie stand als „3844 Zeichen" da, von
Hand gepflegt, und war beim nächsten Satz falsch. Beim Nachschärfen am
29. August lag die Beschreibung bei **4152** — Apple hätte sie abgelehnt, und
zwar erst am Ende einer Einreichung. Seit 0.104.2 zählt `check-strings.py` mit:
Es liest die Grenze aus der Überschrift („max. 4000 Zeichen") und misst den
Block darunter. Jedes Feld hier trägt seine Grenze im Namen; keins muss von
Hand nachgezählt werden.

**Zum Ton dieser Texte.** Seit 0.44.0 stehen sie im selben Register wie die
Website: konkrete Lage statt Merkmalsliste, kurze Sätze neben langen, ein
Standpunkt. Die Regel steht in `CLAUDE.md`, Abschnitt „Tonfall". Sie gilt für
alles, was ein Käufer liest — **nicht** für die Hinweise an die Prüfung weiter
unten. Ein Prüfer will wissen, wo er tippen muss, und sonst nichts.

Name, Untertitel und Schlagwortfeld sind davon ausgenommen: Sie werden
durchsucht, nicht gelesen (`10-sichtbarkeit.md`). Ein hübscherer Untertitel,
der `Zähler` und `Kosten` verliert, kostet mehr, als er einbringt.

### Neue Funktionen (Versionshinweise)

Für 1.0:

```
Die erste Fassung. Zählerstände eintragen, Verbrauch und Kosten sehen, den
Verlauf vergleichen, alles als Tabelle mitnehmen.

Wenn etwas fehlt oder stört, schreib mir. Hinter dem Support-Link sitzt kein
Ticketsystem, sondern der Entwickler.
```

Für 1.0.1:

```
Der Abgleich über iCloud läuft jetzt wirklich. Trägst du auf dem iPhone eine
Ablesung ein, steht sie kurz darauf auch auf deinem zweiten Gerät. Ohne Konto,
ohne Schalter, ohne dass du etwas einrichtest.

Das Feld auf dem Sperrbildschirm zeigt jetzt an, was es zeigen soll: ob eine
Ablesung fällig ist und wie viel seit Jahresbeginn zusammengekommen ist.

Neu auf der Übersicht: was ein Zähler diesen Monat, dieses Quartal und dieses
Jahr gekostet hat. Tippst du auf den Betrag, rechnet Zählora dir vor, wie er
zustande kommt.
```

**Warum die ersten beiden Absätze so vorsichtig klingen.** Beides war in 1.0
schon eingebaut und beworben, kam aber nicht beim Nutzer an: Zwei Kennungen im
Entwicklerportal waren nicht zugeordnet, und ohne sie signiert der Bau ohne
Berechtigungen (`12-auslieferung.md`, 3.4). Deshalb „läuft jetzt wirklich" und
nicht „neu" — neu ist es für niemanden, es hat nur nie funktioniert.

Ab 1.1 gilt: Der Text kommt aus `CHANGELOG.md`, in der Sprache des Nutzers und
ohne Versionsnummern von Bibliotheken. „Fehlerbehebungen und Verbesserungen"
ist keine Versionsinformation, sondern deren Verweigerung.

Für 1.1:

```
Zählora läuft jetzt auch auf dem iPad. Statt der Leiste unten steht die
Auswahl links am Rand, und deine Zähler liegen nebeneinander statt
untereinander — auf einem großen Schirm siehst du damit alle vier auf einmal.

Sonst ändert sich nichts. Dieselbe App, dieselben Zahlen, dieselben Ablesungen
auf beiden Geräten.
```

**Warum der zweite Absatz dasteht.** Wer eine App auf einem neuen Gerät
öffnet, rechnet mit einer anderen App. Hier ist es dieselbe, und das ist die
Zusage — nicht ein Merkmal, das man aufzählen müsste.

**Und was hier absichtlich nicht steht:** dass die Prüfungen jetzt auf beiden
Geräten laufen. Das war die Arbeit von acht CI-Läufen und interessiert im Store
niemanden. Ein Nutzer erfährt, was er sieht.

Für 1.2:

```
Auf dem iPad im Querformat stehen Verlauf und Zähler jetzt nebeneinander.
Links das Diagramm oder die Liste deiner Zähler, rechts, was dazugehört:
Ablesungen, Tabellen, Bericht und Erinnerungen.

Das Diagramm nimmt sich die Höhe, die der Schirm hergibt, im Querformat wie
im Hochformat.

Auf dem iPhone ändert sich nichts.
```

**Warum keine Zahl zur Höhe dasteht.** Auf dem 13-Zoll-iPad im Hochformat ist
das Diagramm mehr als doppelt so hoch wie vorher, auf dem 11-Zoll-Gerät etwa
anderthalbmal. Eine Zahl, die nur auf einem Gerät stimmt, ist auf dem anderen
falsch.


Für 1.3:

```
Tippst du auf die Erinnerung für Strom, geht der Ziffernblock für Strom auf.
Kein Suchen mehr, während du mit einer Hand am Zähler stehst. Das Feld auf dem
Sperrbildschirm macht dasselbe, für den Zähler, der am längsten wartet.

Siri kann das auch. „Strom in Zählora ablesen“ öffnet den Ziffernblock, ohne
dass du vorher einen Kurzbefehl anlegst.

Die Tabelle im Verlauf sagt jetzt, in welcher Einheit sie rechnet. Und wer die
Schrift ganz groß gestellt hat, sieht wieder jede Zahl vollständig, auf dem
iPhone SE genauso wie auf dem iPad.
```

**Was absichtlich fehlt:** die Frage nach einer Bewertung. Sie ist für den
Nutzer keine Neuerung, und wer sie angekündigt bekommt, liest sie als Bitte.
Ebenso der schmalere Umschalter im iPad-Hochformat; man sieht ihn, aber man
sucht ihn nicht.


Für 1.4:

```
Einmal rum, alles abgelesen. Hast du Strom gesichert und ist auch Wasser
fällig, bleibt der Ziffernblock offen und zeigt gleich Wasser. Der Knopf sagt
es vorher: „Sichern, weiter mit Wasser“.

Kommst du an einen Zähler gerade nicht ran, überspringst du ihn. Mit „Fertig“
hörst du auf, alles Gesicherte bleibt. Ist sonst nichts fällig, ändert sich
nichts: eintippen, sichern, fertig.
```


Für 1.4.1:

```
An der App ändert sich diesmal nichts. Im App Store heißt sie jetzt
„Zählora – Zählerstand ablesen“, damit sie auch findet, wer nach
„Zählerstand“ sucht.
```

**Warum eine Fassung ohne Änderung an der App:** Name, Untertitel und
Schlagworte lassen sich nur mit einer neuen Fassung ändern. Vom Gründer am
7. Oktober freigegeben („du kannst jetzt schon ja“), zwei Wochen vor dem
geplanten Termin. Nichts anderes fährt mit, damit sich eine Bewegung im Rang
den neuen Wörtern zuordnen lässt.


Für 1.5:

```
Führst du deine Zählerstände bisher in Excel oder Numbers? Markier die Zellen,
kopier sie und füg sie in Zählora ein. Datum, Zähler und Einheit erkennt
Zählora selbst und zeigt dir vorher, was es einliest. Eine CSV-Datei geht
auch. Hat etwas nicht gepasst, machst du es mit einem Tipp rückgängig.

Jede Karte sagt jetzt, wo du am Jahresende ungefähr landest, sobald zwei
Ablesungen da sind. Im Verlauf steht das bei Monat, Quartal und Jahr, und der
laufende Monat zeigt eine Erwartung, auch wenn du diesen Monat noch nicht
abgelesen hast.

Liest du nicht genau am Ersten ab, rechnet Zählora den Rand des Monats
anteilig aus der nächsten Ablesung. Unter der Zahl steht jetzt, woher sie
kommt, etwa „erst ab 10. September abgelesen“.
```

**Vom Gründer am 14. Oktober freigegeben** („freigegeben“), drei Wochen vor dem
geplanten 4. November, mit Bau 44. Der Import steht vorn, weil er die Lage
eines Umsteigers beschreibt; der Ausblick ist für jeden neu, der ihn bisher
nicht hatte.


Für 1.5.1:

```
Beim Ablesen eines Zählers mit zwei Zahlen, etwa Strom mit Solar, steht jetzt
„Schritt 1 von 2“, und die Rückmeldung zum Stand sagt „in einem Tag“ statt
„in 1 Tagen“. Neu sind auch die Bilder hier im App Store: ein ganzer Haushalt
mit Strom, Solar, Gas, Wasser und Wallbox.
```

**Warum eine eigene Fassung:** Die Bilder im Laden lassen sich nur mit einer
neuen Fassung ändern. Mit ihr gehen zwei kleine Korrekturen, die beim Sichten
der Bilder aufgefallen sind (0.134.0).


Für 1.6:

```
Zählora liest jetzt mit der Kamera ab. Halt dein Telefon an die Anzeige
deines Zählers und leg die Ziffern in den Rahmen. Hat Zählora dieselbe Zahl
mehrmals gelesen, schlägt es sie vor, und du übernimmst sie oder tippst
selbst. Im Dunkeln hilft die Taschenlampe im Sucher.

Das Bild bleibt auf deinem Telefon und wird nicht gespeichert. Am besten
klappt es bei Anzeigen mit großen Ziffern. Wo die Kamera unsicher ist,
schlägt sie nichts vor.

Ablesen mit der Kamera kostet einmal 1,99 € und steckt in „Alles
freischalten“, auch für alle, die das schon gekauft haben.
```

**Was der Text nicht verspricht:** dass jede Anzeige gelesen wird. Gemessen
liest die Kamera auf fremden Fotos nur einen Teil der Versuche richtig, manche
Anzeigen nie (`docs/kamera/README.md`); „wo sie unsicher ist, schlägt sie
nichts vor“ ist die Zusage, die hält, und auch die nicht vollkommen (Elster).


Für 1.7:

```
Wird dein Strom oder Gas teurer, trägst du den neuen Preis jetzt mit dem
Tag ein, ab dem er gilt. Was davor war, kostet weiter, was es gekostet hat.
Bisher hat Zählora die ganze Vergangenheit mit dem neuen Preis gerechnet.
Im Zähler steht dazu der Preisverlauf, und der jüngste Preis lässt sich
wieder löschen.

Gas und Heizöl stehen auf der Karte jetzt auch in kWh, gerechnet mit dem
Brennwert von deiner Rechnung. So kannst du sie neben eine Wärmepumpe legen.
Bei Heizöl ist der Heizwert geschätzt, darum steht dort ein „≈“.
```

**Aus der Mail eines Käufers** (11. November): Er hatte nach einer
Preiserhöhung den Preis geändert und sah das ganze Jahr neu berechnet.

Für 1.8:

```
Seit einer Wärmepumpe heizt du anders, aber spart sie auch? Trag am
Gaszähler ein, an welchem Tag die Wärmepumpe kam. Zählora legt dann
dieselben Monate vorher und nachher nebeneinander, in kWh und in Euro,
und du kannst das Ergebnis als Bild teilen. Das gehört zum neuen Kauf
„Wärmepumpe“.

Ein Zähler, der nur die Wärmepumpe misst, rechnet das Jahr jetzt nach dem
Heizen hoch: viel im Winter, wenig im Sommer. Bisher lag die Zahl im
Januar deutlich zu hoch. Das ist kostenlos.

Die Übersicht ist kürzer: oben ein Satz, ob etwas fällig ist, und auf den
Karten nur noch, was du brauchst. Im Zähler-Tab steht, ob der Abgleich
über iCloud klappt.

Alle Zähler gehen jetzt in eine Tabelle, als CSV-Datei, die du in Dateien
sicherst oder per Mail verschickst. Bisher landete sie im Text der Mail.
```

1.8 trägt auch, was als 1.9 geplant war (Gründer am 12. November: „wenn wir
schneller sind … können schon alles angehen“). Ab dieser Fassung kostet
„Alles freischalten“ 7,99 € und enthält „Wärmepumpe“; wer das Bündel schon
hat, bekommt sie mit (Gründer, 12. November). Den Preis setzt
`scripts/asc-kaeufe.py` erst bei der Freigabe, weil ein Preis bei Apple
sofort gilt.


Für 1.10.1:

```
Zählora hat ein neues App-Symbol. Auf dem Home-Bildschirm erkennst du
die App jetzt am bernsteinfarbenen Verbrauchsblitz.
```


Für 1.10:

```
Hast du weniger geheizt, oder war es nur milder? Trag im Verlauf deine
Postleitzahl ein. Dann steht unter jedem Heizmonat, ob er kälter oder
milder war als im Jahr davor. Die Zahlen sind die Gradtage des Deutschen
Wetterdienstes von der nächsten Wetterstation.

Mit „Heizung im Blick“ rechnet Zählora das Wetter heraus und zeigt, wie
viel du bei gleichem Wetter verbraucht hättest. Nach einem Wechsel zur
Wärmepumpe steht das auch auf der Vorher-Nachher-Karte.

Die Postleitzahl bleibt auf deinem Telefon. Zählora lädt nur eine Tabelle
mit dem Wetter aller Stationen und sucht sich die passende selbst heraus.
```

**Was der Text nicht verspricht:** Wetter für Strom- und Wasserzähler. Die
Wetterzeile gibt es nur bei Zählern, die heizen (Gas, Heizöl, Fernwärme,
Wärmepumpe). „Heizung im Blick“ ist im Bündel „Alles freischalten“ enthalten.


Für 1.9:

```
Viele Stromzähler zeigen abwechselnd zwei Zahlen: Bezug und Einspeisung
bei Solar, Hoch- und Niedertarif bei Nachtstrom. Die Kamera liest jetzt
beide in einem Durchgang. Sie schlägt die gefragte Zahl vor und merkt sich
die andere, die im nächsten Schritt schon im Ziffernblock steht. Das klappt
ab der zweiten Ablesung an so einem Zähler.

Behoben: Bei Zählern mit zwei Zahlen hat die Kamera im ersten Schritt
bisher nie etwas vorgeschlagen.

Nach einem Update zeigt Zählora einmal kurz, was neu ist. Ein Tipp, und es
ist weg.
```

**Was der Text nicht verspricht:** die kleine Kennzahl (1.8.0, 2.8.0) neben
der Zahl. Die liest die App nicht, gemessen zu unsicher
(`docs/kamera/stufe-2.md`); welche Zahl wohin gehört, entscheiden die
Bereiche der bisherigen Ablesungen, darum „ab der zweiten Ablesung“.

**Eine Quelle für drei Orte (0.180.0).** Die Kurzform in der App, der Eintrag
auf der Website und dieser Text gehören zusammen: App und Website lesen
`docs/fassungen/1.9.json`, der Laden diesen Block. `scripts/check-neuigkeiten.py`
bricht ab, wenn es zu einer Fassung das eine gibt und das andere nicht.

---

## 2. Einordnung

| Feld | Wert | Warum |
|---|---|---|
| Primäre Kategorie | **Dienstprogramme** | Dort sucht, wer ein Werkzeug will |
| Sekundäre Kategorie | **Finanzen** | Kosten und Abschlagsvergleich; bringt eine zweite Bestenliste |
| Altersfreigabe | **4+** | Keine Inhalte, die etwas anderes rechtfertigten |
| Preis | **Kostenlos** mit In-App-Käufen | Der Einstieg darf nichts kosten, sonst gibt es keinen |
| In-App-Käufe | Sechs nicht verbrauchbare Produkte: vier zu 1,99 €, Erinnerungen 0,99 €, Bündel 4,99 € | Begründung in `04-monetarisierung.md` |
| Länder | Zunächst **Deutschland, Österreich, Schweiz** | Die App ist deutsch, die Rechnungslogik auch |

---

## 3. Datenschutz — die Angaben im Fragebogen

App Store Connect fragt Punkt für Punkt. Die Antwort ist überall dieselbe, und
das ist keine Bequemlichkeit, sondern die Architektur (ADR-002).

| Frage | Antwort |
|---|---|
| Werden Daten erfasst? | **Nein** |
| Tracking über Apps und Websites hinweg? | **Nein** |
| Analyse- oder Werbe-SDKs? | **Keine** |
| Konto erforderlich? | **Nein** |
| Daten an Dritte? | **Nein** |

Das ergibt im Store die Kennzeichnung **„Keine Daten erfasst"** — das
stärkste Merkmal, das eine App dieser Kategorie haben kann, und ein Grund, es
in der Beschreibung zu nennen.

**Wichtig zur iCloud-Synchronisation:** Sie zählt nicht als Erfassung. Die
Daten liegen in der **privaten** iCloud-Datenbank des Nutzers, auf die der
Entwickler keinen Zugriff hat. Genau das ist der Grund für CloudKit statt
eines eigenen Servers. Wer hier „Ja" ankreuzt, weil irgendwo „Cloud" steht,
verschenkt die Kennzeichnung.

### Datenschutzerklärung

Pflichtfeld, muss eine **erreichbare URL** sein. Der Text steht fertig in
[`datenschutz.md`](datenschutz.md).

Wo er liegen kann, wenn es keine eigene Domäne gibt:
- ein GitHub-Gist oder ein öffentliches Repository mit GitHub Pages (dieses
  hier ist privat, Pages bräuchte dafür GitHub Pro),
- eine kostenlose Seite bei Netlify oder Cloudflare Pages,
- eine Unterseite einer bestehenden Website.

Was **nicht** geht: eine PDF-Datei in einer Cloud-Freigabe. Apple prüft die
URL, und ein Anmeldedialog davor ist ein Ablehnungsgrund.

### Support-URL

Ebenfalls Pflicht. Eine Seite mit einer erreichbaren Kontaktmöglichkeit
genügt; eine reine `mailto:`-Adresse akzeptiert Apple nicht als URL.

---

## 4. Bilder

### App-Icon

Erzeugt aus `scripts/icon.mjs`, liegt in `Assets.xcassets/AppIcon.appiconset`.
Drei Fassungen, wie iOS 18 sie verlangt: hell, dunkel, getönt.

Das Symbol zeigt den Verbrauchsblitz: Drei bernsteinfarbene Balken lassen in
ihrer Mitte einen Blitz frei. Das gleiche Zeichen steht auf der Website
und im Klick-Dummy.

Ändern heißt: `scripts/icon.mjs` bearbeiten und neu laufen lassen. Nie eine
der PNG-Dateien von Hand austauschen — die drei Fassungen liefen sonst
auseinander.

### Bildschirmfotos

```bash
scripts/run.sh                    # Simulator-Bilder nach build/, mit dem Schaufenster
node scripts/store-shots.mjs      # setzt sie mit Überschrift nach build/store-gesetzt/
```

**Seit 0.134.0 gesetzt, nicht roh.** Bis 1.5 gingen die Simulator-Bilder ohne
ein Wort in den Store. Das erste war ein leerer Ziffernblock („00.000,000",
grauer Knopf), das zweite meldete „Gas ist seit 105 Tagen nicht abgelesen" und
bei der Wärmepumpe eine Nachzahlung. Beides war als Prüffall gewollt und hat
im Laden gegen die App gearbeitet. Vom Gründer am 19. Oktober: Das erste Bild
muss Interesse wecken und einen vollen Haushalt zeigen.

**Woher die Bilder kommen:** `run.sh` macht fünf eigene Aufnahmen mit
`-pulse-schaufenster` (`LaunchFixture`): ein Haus mit Strom und Solar, Gas,
Kalt- und Warmwasser und einer Wallbox, alles abgelesen, die Abschläge
reichen. Auf dem Ablesebild steht ein eingetippter Stand mit der Rückmeldung,
ob er passt. Die Zahlen rechnet die App selbst; gesetzt werden nur
Überschrift, Unterzeile und auf dem ersten Bild die Namen der Zähler.

**Wo sie gesetzt werden:** in `einreichung.yml`, vor dem Hochladen, aus den
Bildern in voller Größe im Zweig `screenshots`. Dieselbe Schrift wie überall
dort (Figtree, über Google Fonts). Lädt sie nicht, bricht der Setzer ab,
statt still eine Ersatzschrift zu nehmen.

**Die Reihenfolge ist die der Zeilen unten.** In der Suchliste sieht man die
ersten drei. Das erste fragt nach dem, was alle umtreibt, und zeigt die
Antwort auf der Karte („≈ 342,51 € Guthaben"); das zweite den Moment am
Zähler; das dritte, seit 30. November, den Datenschutz. Danach der Vergleich
mit dem Vorjahr, der ganze Haushalt, der Import und der Bericht.

**Warum der Datenschutz auf Platz drei steht.** Vom Gründer am 30. November:
Rückmeldungen nennen ihn immer wieder, und er ist das, was Zählora von den
anderen Zähler-Apps unterscheidet. In der Suchliste stehen die ersten drei
Bilder nebeneinander, also gehört er dorthin. Jede Zeile auf dem Bild ist am
Code nachgeprüft: kein Konto, kein Analyse- oder Werbebaustein, kein eigener
Server, iCloud nur in der privaten Datenbank. „Keine Daten erfasst" ist Apples
eigene Kennzeichnung der App, nicht unsere Behauptung. Die Wetterdaten ab 1.10
ändern daran nichts: Die App lädt dieselbe Datei für alle, die Postleitzahl
bleibt auf dem Gerät.

**Das fünfte Feld `tafel: <Titel>`** legt die Leiste nicht als Knöpfe unter
die Überschrift, sondern als Tafel über die untere Hälfte des Geräts. Das
Bildschirmfoto darüber bleibt echt.

### Überschriften der Bildschirmfotos

Eine Zeile je Bild: Quelle, Überschrift, Unterzeile, Leiste. Ein Wort zwischen
Sternchen steht in Bernstein. `store-shots.mjs` liest genau diesen Block.

```
store-uebersicht | Weißt du schon, ob du *nachzahlen* musst? | Zählora rechnet für jeden Zähler mit und sagt dir, ob dein Abschlag reicht. | Strom mit Solar · Gas · Wasser · Warmwasser · Wallbox
store-ablesen | Am Zähler eintippen, *fertig* | Zählora rechnet sofort nach, ob der Stand zu deinem Verbrauch passt.
store-zaehler | Deine Zählerstände sehen *nur du* | Alles bleibt auf deinem Gerät. Nicht einmal wir können es sehen. | Ohne Konto und ohne Anmeldung · Keine Werbung, kein Tracking · Kein Server, der deine Zahlen sammelt · Abgleich nur über deine eigene iCloud | tafel: Im App Store: Keine Daten erfasst
store-verlauf | Jeder Monat neben dem *Vorjahr* | Und du siehst, wo du am Jahresende ungefähr landest.
store-zaehler | Jeder Zähler im Haus, *auch die Wallbox* | Strom mit Solar oder Nachtstrom, Gas, Wasser und Wärme. Zwei Zähler sind kostenlos.
screenshot-import-light | Deine *Excel-Liste* kommt mit | Zellen kopieren und einfügen. Der Verlauf reicht dann so weit zurück wie deine Liste.
store-bericht | Ein Bericht für die *Abrechnung* | Verbrauch und Kosten je Zähler als PDF, für dich oder den Vermieter.
```

An einer Fassung im Laden lassen sich die Bilder nicht ändern; sie gehen mit
der nächsten Fassung hinaus.

**iPad-Bilder sind seit 1.1 Pflicht**, weil die App seitdem auch auf dem iPad
läuft. Hier stand bis 8. Oktober noch „iPad-Bilder sind nicht nötig" aus der
Zeit vor 1.1. Der iPad-Satz hat dieselbe Reihenfolge wie der fürs iPhone.

### App-Vorschau (Video)

Optional und für 1.0 **gestrichen**. Ein schlechtes Video schadet mehr als
kein Video, und gute Bilder tragen diese App.

---

## Wärmepumpe im Laden: Ereignis und eigene Produktseite

Seit 22. November vorbereitet, Hebel 4 aus dem Reichweiten-Konzept vom
11. November. Beides geht über `scripts/asc-schaufenster.py` (Ablauf
`schaufenster.yml`) zu Apple. **Die Texte hier sind die einzige Quelle**: Das
Skript liest genau diese Blöcke, und `check-store-texte.py` prüft sie wie jeden
anderen Store-Text.

**Das Ereignis** läuft vom 1. bis 31. Dezember. Länger als 31 Tage nimmt Apple
nicht; für Januar braucht es ein zweites. Kennzeichnung „Großes Update“, weil
der Vergleich mit 1.8 neu kam, und „Kauf nötig“, weil er am Kauf „Wärmepumpe“
hängt. Name höchstens 30 Zeichen, Kurzbeschreibung 50, Beschreibung 120. Auf
das Bild legt Apple Name und Kurzbeschreibung selbst, deshalb steht darauf
kein Text.

### Ereignis: Name

```
Winter-Check: Heizung
```

### Ereignis: Kurzbeschreibung

```
Gas oder Wärmepumpe, was war billiger?
```

### Ereignis: Beschreibung

```
Trag ein, wann die Wärmepumpe kam. Zählora stellt dieselben Monate vorher und nachher gegenüber, in kWh und Euro.
```

**Das Ereignis im Januar** schließt nahtlos an den Winter-Check an, vom 1. bis
31. Januar 2027, angekündigt ab 27. Dezember. Es zeigt das Wetter aus 1.10:
Wie kalt der Monat war, steht frei im Verlauf; das Wetter herausrechnen kann
erst „Heizung im Blick“, deshalb auch hier „Kauf nötig“. Angelegt und
eingereicht wird es mit `--ereignis=januar` (Ablauf `schaufenster.yml`,
Eingabe `ereignis`). Das Bild kommt aus `store-wetter-vergleich` (`run.sh`).

### Januar-Ereignis: Name

```
Wie kalt war dein Winter?
```

### Januar-Ereignis: Kurzbeschreibung

```
War es kälter, oder heizt du mehr?
```

### Januar-Ereignis: Beschreibung

```
Mit deiner Postleitzahl holt Zählora das Wetter vom Wetterdienst und zeigt, was am Winter lag und was an der Heizung.
```

**Die eigene Produktseite** heißt bei Apple „Wärmepumpe“ und hat eine eigene
Adresse mit `?ppid=…`. Auf sie zeigen die Wärmepumpen-Seiten der Website,
sobald Apple sie freigegeben hat. Werbetext höchstens 170 Zeichen.

### Produktseite Wärmepumpe: Werbetext

```
Lohnt sich die Wärmepumpe? Zählora legt dieselben Monate mit Gas oder Öl und mit Wärmepumpe nebeneinander, in kWh und Euro. Ohne Konto, die Zählerstände bleiben bei dir.
```

### Überschriften der Produktseite Wärmepumpe

Dasselbe Format wie die Überschriften der Store-Seite. Die ersten drei Bilder
kommen aus dem Haus nach dem Wechsel (`-pulse-waermepumpe`), das vierte ist
dasselbe wie auf der Store-Seite.

```
store-wp-vergleich | Was hat die *Wärmepumpe* gebracht? | Dieselben Monate vorher und nachher, in kWh und Euro.
store-wp-uebersicht | Gas und Wärmepumpe *nebeneinander* | Der alte Zähler bleibt im Verlauf und wird nicht mehr gemahnt.
store-wp-wechsel | Ein Datum *genügt* | Am Gaszähler eintragen, wann die Wärmepumpe kam. Den Rest rechnet Zählora.
store-ablesen | Am Zähler eintippen, *fertig* | Zählora rechnet sofort nach, ob der Stand zu deinem Verbrauch passt.
```

## 4a. Aufnahme-Anfrage bei Apple (Featuring Nomination)

**Entwurf für 1.5, Stand 8. Oktober. Gilt nur, wenn 1.5 den Import aus einer
Tabelle wirklich so bringt.** Eingereicht wird in App Store Connect unter
*App › Aufnahme-Anfragen* (englisch *Featuring Nominations*), nur über die
Oberfläche und nur vom Gründer oder einer Rolle mit Marketing-Rechten. Apple
empfiehlt, mindestens drei Wochen vor dem Erscheinen zu nominieren; für 1.5
(Einreichen 4. November) also **bis 14. Oktober**. Ob Apple die App
vorstellt, entscheidet Apple; eine Antwort gibt es nur, wenn ja.

Art: *App Enhancements*. Länder: Deutschland, Österreich, Schweiz.

Name der Anfrage:

```
Zählora 1.5: bring your meter history along
```

Beschreibung (englisch, weil die Redaktion international sitzt):

```
Zählora is a German meter-reading app for electricity, gas and water: you type the number from the meter, Zählora shows what you used, month by month next to last year. Version 1.5 lets people who kept their readings in a spreadsheet or another app import them, so their history starts years back on day one. Everything stays on the device; there is no account and no subscription. Made by one developer in Stuttgart.
```

Was ein Nein vermeidet: keine Funktion nennen, die 1.5 nicht hat, und keine
Zahlen über Nutzer, die wir nicht haben.

> **Die Frist ist eine Wette und als solche markiert.** „Drei Wochen vorher"
> steht so in Apples Hinweisen zu Aufnahme-Anfragen, wie wir sie kennen; vor dem
> Absenden in App Store Connect nachsehen, was dort aktuell verlangt wird.

## 5. Hinweise für die Prüfung

Ins Feld „Notes" bei der Einreichung.

**Auf Englisch, und das ist eine Entscheidung.** Bis 0.105.8 stand hier ein
deutscher Text. Am 3. September kam die Ablehnung nach Richtlinie 2.1 —
„Information Needed" —, und darin fragt Apple sieben Punkte auf Englisch ab.
Wer eine Rückfrage in der Sprache beantwortet, in der sie gestellt wurde, wird
sicher verstanden. Die Oberfläche der App bleibt deutsch; **die Wörter, die ein
Prüfer auf dem Bildschirm sucht, stehen deshalb mit Umlaut darin** und nicht in
Umschrift. Genau daran wäre der Text sonst wertlos geworden.

**Der Text beantwortet alle sieben Punkte der Rückfrage.** Er gehört nicht nur
in dieses Feld, sondern zusätzlich als Antwort ins Lösungscenter — Apple
verlangt beides ausdrücklich.

```
NO ACCOUNT, NO LOGIN, NO CREDENTIALS. The app has no sign-in and no user
accounts, and therefore no account deletion flow. It has no user-generated
content, no messaging and no social features.

SEEING EVERYTHING TAKES TEN SECONDS. The app starts empty. On the start screen,
tap "Stattdessen Beispieldaten anlegen" ("Create sample data instead"). That
creates four meters with more than two years of history, one of them with
photovoltaic feed-in and one with day/night electricity registers.

1. PURPOSE AND AUDIENCE
Zählora is a German-language app for private households who read their own
electricity, gas and water meters. People write readings on paper or not at
all, and only learn at the annual bill whether their consumption and their
monthly instalment were realistic. Zählora records a reading in seconds on a
large keypad, shows consumption per day, month and year, compares only periods
that cover the same span of time, and projects the year end. Every estimated,
interpolated or projected number is labelled as an estimate.

2. MAIN FEATURES AND WHERE THEY ARE
Three tabs at the bottom.
- "Übersicht" (Overview): current status, projection for the year, and the
  printable consumption report.
- "Verlauf" (History): all readings, consumption per period, charts.
- "Zähler" (Meters): the list of meters. Tap a meter to enter a reading on a
  large numeric keypad. This tab also holds settings, CSV export, reminders and
  the purchase screen.

3. EXTERNAL SERVICES, TOOLS AND PLATFORMS
None. The app contains no networking code at all - there is not a single
URLSession call in the source. The one external system is Apple's own CloudKit
private database, used solely to sync the user's own data between the user's
own devices. No servers of ours, no analytics, no advertising, no tracking, no
AI service, no data provider, no authentication service, and no payment
processor other than Apple's In-App Purchase.

4. REGIONAL DIFFERENCES
None. Features and content are identical in every region. The interface is
German only, and monetary amounts are always formatted as Euro in German
notation, everywhere.

5. REGULATED INDUSTRY OR PROTECTED MATERIAL
Neither. The app provides no regulated service. It bundles no licensed media:
the interface uses Apple's SF Symbols and contains no image assets of its own.

6. IN-APP PURCHASES AND HOW TO REACH THEM
Six non-consumable one-time purchases, no subscriptions:
- Unbegrenzt viele Zähler (unlimited meters), EUR 1.99
- Tag- und Nachtstrom, Einspeisung (several registers per meter), EUR 1.99
- Kosten und Preise (enter tariffs, see costs), EUR 1.99
- Bericht ohne Wasserzeichen (report without watermark), EUR 1.99
- Erinnerung, wenn ein Zähler dran ist (reminders), EUR 0.99
- Alles freischalten (bundle of all five), EUR 4.99
To reach them: tab "Zähler", then the card with the shopping-cart icon
("Alles freischalten"). A single purchase also opens from the place where the
feature is used, for example when adding a third meter or entering a price.
Without any purchase the app stays fully usable: two meters, unlimited
readings, the complete history and CSV export are free forever. The consumption
report can be opened, browsed and printed without buying; it then carries a
watermark.
```

Der Hinweis auf die Beispieldaten ist kein Beiwerk: Ein Prüfer, der eine leere
App startet und nicht weiß, wo etwas herkommt, bewertet eine leere App.

**Jede Zahl darin ist aus dem Quelltext geholt, nicht erinnert.** Der alte Text
sprach von „fünf Einmalkäufe — vier einzelne Funktionen und ein Bündel". Es
sind **sechs**: fünf einzelne und ein Bündel darüber. `Entitlement.swift` führt
`additionalMeters`, `multipleRegisters`, `costsAndTariffs`, `pdfReport`,
`reminders` und `everything`, und die Summe der Einzelnen ergibt 8,95 € — was
mit 4 × 1,99 € nicht aufgeht. In App Store Connect standen die ganze Zeit sechs
Käufe auf `READY_TO_SUBMIT`; die Zahl im Text hat ihnen nur nie jemand
gegenübergestellt.

**Was der Text nicht behauptet:** dass der Bau auf einem echten Gerät geprüft
wurde. Das kann nur der Gründer sagen, und ungefragt steht es hier nicht
(Regel: keine Annahmen in Texten, die jemand anderes liest).

### Was nur der Gründer liefern kann

Punkt 1 der Rückfrage ist eine **Bildschirmaufnahme auf einem echten Gerät**,
und kein Skript erzeugt sie. Sie muss mit dem Start der App beginnen und den
üblichen Weg zeigen; für Zählora reicht eine Minute:

1. App starten (leerer Zustand), „Stattdessen Beispieldaten anlegen" antippen.
2. Einen Zähler öffnen, einen Stand über den Ziffernblock eintragen, sichern.
3. Auf „Verlauf" wechseln, durch den Verlauf und ein Diagramm blättern.
4. Auf „Zähler" die Karte mit dem Einkaufswagen antippen — die sechs Käufe
   erscheinen. Einen Kauf antippen, bis Apples Kaufblatt kommt.
5. Zurück auf „Übersicht", den Verbrauchsbericht öffnen und blättern.

Schritt 4 ist der wichtige: Apple fragt ausdrücklich nach dem Weg zu den
Käufen.

**Und genau deshalb steht der Text nicht mehr nur hier.** Bis 0.98.2 hat ihn
niemand eingetragen: Der Lauf schrieb ihn nicht und fragte auch nicht danach,
15 Punkte standen grün, und dieser fehlte, ohne dass er jemandem abging.
`--fuellen` überträgt jetzt diesen Block, und der Leser zählt seine Zeichen.

---

## 6. Was vor dem Einreichen noch fehlt

**Diese Liste stand hier von Hand — und war beim Nachsehen falsch.** StoreKit
war als offen eingetragen, obwohl die fünf Käufe seit Tagen bereit sind und
sich in TestFlight kaufen lassen. Eine Liste, die nachgeführt werden muss, ist
am Tag nach dem Nachführen wieder veraltet.

Gefragt wird jetzt Apple:

```
Actions › Einreichung nachsehen › Run workflow
```

Sekunden, schreibt nichts, sagt in drei Blöcken, was steht, was ich mache und
was nur der Gründer liefern kann. `scripts/asc-einreichung.py` ist dasselbe
Skript und läuft überall, wo der Schlüssel liegt.

### Was kein Skript beantworten kann

- [x] **Datenschutzerklärung und Support-Seite stehen im Netz.** Beide URLs
      zeigen auf `zaehlora.pages.dev`, der Platzhalter in `datenschutz.html`
      ist raus, und beide Felder sind bei Apple eingetragen.
- [ ] **Telefonnummer für die Prüfung.** Name und E-Mail stehen im Impressum
      und werden von dort gelesen; eine Nummer steht dort nicht, und § 5 DDG
      verlangt sie dort auch nicht. **Apple nimmt den Kontakt nur vollständig** —
      ein Versuch ohne Nummer kam zurück mit „You must provide a value for the
      attribute 'contactPhone'". Solange sie fehlt, steht bei Apple gar kein
      Kontakt.

      Ein Handgriff, einmal, unter
      `Settings → Secrets and variables → Actions → New repository secret`:

      | Geheimnis | Wert |
      |---|---|
      | `ASC_KONTAKT_TELEFON` | die Nummer, etwa `+49 151 12345678` |
      | `ASC_KONTAKT_MAIL` | nur nötig, wenn die Prüfung eine **andere** Adresse erreichen soll als das Impressum |

      Danach „Einreichung nachsehen" mit Häkchen starten — der Rest läuft. Ohne
      `ASC_KONTAKT_MAIL` nimmt der Lauf die Adresse aus dem Impressum.

      Beides liegt bewusst **nicht** im Repository: private Kontaktdaten gehören
      in keine Datei, die später einmal öffentlich stehen könnte.
- [ ] **Händlerstatus nach dem Digitale-Dienste-Gesetz der EU.** Der Punkt, der
      leicht mit dem Kontakt oben verwechselt wird und in die andere Richtung
      geht: Die Angaben zur Prüfung sieht **nur Apple**, die Angaben zum
      Händlerstatus stehen **öffentlich** auf der Produktseite in der EU.

      Apple verlangt bei einer Einzelperson Anschrift oder Postfach,
      Telefonnummer und E-Mail und schreibt dazu: „Apple will publish this
      information on your App Store product page when your app is distributed
      in any of the 27 territories of the EU." Anschrift und E-Mail stehen
      ohnehin schon im Impressum; **die Telefonnummer wäre neu öffentlich.**

      **Und so kam es.** Am 14. Oktober wollte der Gründer seine Handynummer
      aus den Angaben im App Store haben. Sie steht auf der Produktseite unter
      den Händlerangaben, nachgesehen auf `apps.apple.com/de/app/id6802262743`.
      Streichen lässt sie sich nicht: Ein Händler muss nach Artikel 30 des
      Gesetzes über digitale Dienste eine Telefonnummer angeben, und Apple
      zeigt sie an. Austauschen geht, gegen eine Nummer, die nicht privat ist.
      Das ist eine Änderung im Portal, kein Skript kommt daran, und sie geht
      wieder durch Apples Prüfung. **Deshalb erst einreichen, dann tauschen:**
      Steht der Händlerstatus „In Prüfung“, scheitert jede Einreichung (siehe
      unten).

      Ob der Gründer Händler ist, entscheidet er, nicht dieses Dokument. Apple
      nennt als Merkmal, ob mit der App Einnahmen erzielt werden — Käufe in der
      App zählen ausdrücklich dazu. Wer nichts angibt, wird beim Einreichen
      danach gefragt; ohne Angabe nimmt Apple Apps in EU-Ländern aus dem
      Verkauf.

      Einzustellen unter `Business → Agreements → Compliance → Digital Services
      Act`, je App zusätzlich unter `App Information → Digital Services Act`.

      **Auch hier kommt kein Schlüssel daran**, am 29. August geprüft:
      `appTraderDeclaration`, `traderDeclaration` und `appTraderDeclarations`
      antworten alle mit „does not exist".

      **Kein Skript kann das nachsehen.** Die Schnittstelle von Apple bietet
      dafür nichts an; „Einreichung nachsehen" wird diesen Punkt also nie
      melden, weder grün noch rot. Deshalb steht er hier und nicht dort.

      **Eintragen ist nicht gelten — und das hat den Starttermin gekostet.**
      Der Gründer hat die Angaben am 27. August gemacht. Am 30. August stand
      unter `Agreements → Compliance` bei „Gesetz über digitale Dienste"
      immer noch **In Prüfung**, während in derselben Tabelle Verträge,
      Bankkonto, beide Steuerformulare und die DAC7-Richtlinie auf „Aktiv"
      standen. Apple prüft den Händlerstatus, und wie lange, bestimmt Apple.

      Solange dort „In Prüfung" steht, scheitert jede Einreichung an

          appStoreVersions with id '…' is not in valid state.

      — einer Meldung, die den Händlerstatus mit keinem Wort erwähnt. Die
      Compliance-Zeile ist die **einzige** Stelle, an der die Sperre sichtbar
      wird.

      > Beim nächsten Vorhaben gehört dieser Punkt an den Anfang, Wochen vor
      > dem geplanten Start. Er ist der einzige der ganzen Auslieferung, den
      > man nicht durch Arbeit beschleunigen kann.
- [ ] **Der Datenschutz-Fragebogen in App Store Connect.** Etwas anderes als
      die Datenschutz-URL, die längst gesetzt ist: Apple fragt in einem
      eigenen Formular ab, welche Daten die App erfasst. Für Zählora ist die
      Antwort durchgehend **„Keine Daten erfasst"** — kein Konto, keine
      Werbung, kein Tracking, keine Absturzberichte.

      **Ohne ihn lässt sich nicht einreichen, und kein Schlüssel kommt daran.**
      Am 29. August gemessen, nicht vermutet — acht Pfade, acht Absagen:

      | Gefragt | Apple |
      |---|---|
      | `apps/{id}/appDataUsagesPublishState` | does not exist |
      | `apps/{id}/appDataUsagePublishState` | does not exist |
      | `apps/{id}/appDataUsages` | does not exist |
      | `apps/{id}/dataUsages` | does not exist |
      | `v1/appDataUsages` | does not exist |
      | `v1/appDataUsageCategories` | does not exist |
      | `v1/appDataUsagePurposes` | does not exist |
      | `v1/appDataUsageDataProtections` | does not exist |

      `App Store → App-Datenschutz → Bearbeiten`, dann veröffentlichen.

- [ ] **Zwei Wochen echte Eigennutzung** — der Punkt, der bisher am meisten
      gefunden hat, und eine Entscheidung, kein Arbeitsschritt.
- [ ] **800 ms Kaltstart** auf einem Gerät messen. Im Simulator sagt die Zahl
      nichts.

### Was am Mac einmal nachzusehen ist

- [x] **`PrivacyInfo.xcprivacy` im gebauten Bündel.** Seit 0.101.3 sieht die
      CI nach jedem App-Bau nach und bricht ab, wenn keine im Paket liegt. Der
      Punkt stand hier über sechs Wochen als „angenommen und nicht geprüft" —
      vor dem Verkaufsstart ist das die falsche Sorte Zuversicht, und der Build
      steht ohnehin schon da.

**Gefunden werden** ist ein eigenes Thema und steht in
[`10-sichtbarkeit.md`](10-sichtbarkeit.md): welche Felder der App Store
überhaupt durchsucht (die Beschreibung gehört **nicht** dazu), welche Wörter
ins Schlagwortfeld gehören, warum die Anzeigenamen der fünf Käufe fünf
zusätzliche Suchfelder sind, und warum die Website vor dem Store kommt: Wer
eine Zählerfrage hat, fragt zuerst Google, nicht den App Store.

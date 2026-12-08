---
name: projekt-baukasten
description: Das gesammelte Vorgehen für ein Softwarevorhaben — wie ein Projekt aufgebaut, dokumentiert, konzipiert, geprüft und ohne Mac bis in TestFlight ausgeliefert wird, und welche Fallen bei Apple, App Store Connect, macOS-Läufern, Berechtigungen und In-App-Käufen dabei zuschlagen. **Zuerst verwenden, wenn eine Sitzung in einem leeren oder frisch angelegten Repository startet** — also überall dort, wo es noch keine CLAUDE.md und kein scripts/pruefen.sh gibt: dann wird das Gerüst aufgesetzt, bevor die erste Zeile Code entsteht. Außerdem verwenden, wenn ein neues Projekt beginnt oder eingerichtet wird, wenn eine Sitzung kalt startet und wissen muss, wie hier gearbeitet wird, wenn etwas über die Schnittstelle von Apple angelegt oder freigeschaltet werden soll, wenn ein Bau, ein Profil, eine Signatur oder ein Kauf nicht durchgeht, wenn ein Konzept oder eine Produktentscheidung entsteht, und wenn jemand fragt „wie machen wir das hier eigentlich" oder etwas aus einem anderen Projekt übernehmen will. Und es gilt: Jede neue, teuer bezahlte Erkenntnis wird hier nachgetragen.
---

# Der Baukasten

Alles, was dieses Projekt an Vorgehen gelernt hat, in einer Datei — damit es
in einer anderen Sitzung und in einem anderen Projekt nicht noch einmal
herausgefunden werden muss.

**Was hier steht, ist bezahlt.** Fast jede Zeile ist ein roter Lauf, ein
verbrannter gemieteter Mac oder ein halber Tag. Zahlen sind gemessen; wo
etwas nur vermutet ist, steht das dabei.

**Diese Datei wird fortgeführt.** Sobald eine Runde etwas kostet, das beim
nächsten Mal Zeit spart, kommt es hier hinein — im selben Commit, ohne dass
jemand danach fragt. Der Abschnitt ganz unten sagt, wie.

> **Langfassungen im PulseMeter-Repo:** `docs/08-baukasten.md` (wie geprüft
> wird) und `docs/12-auslieferung.md` (wie ausgeliefert wird). In einem
> anderen Projekt gibt es die nicht — was hier steht, genügt allein.

---

## 0. Wie diese Datei in ein neues Projekt kommt

### Der Fall, der am häufigsten vorkommt: ein leeres Repository, vom Telefon

Wird diese Skill in einer Sitzung geladen, deren Repository **kein**
`scripts/pruefen.sh` und **keine** `CLAUDE.md` hat, dann ist das Aufsetzen die
erste Aufgabe — vor der ersten Zeile Code, ohne dass jemand danach fragt. Es
gibt hier kein `scripts/neues-projekt.sh`; die folgenden Dateien werden direkt
angelegt, ihr Inhalt steht in den Abschnitten 1 bis 8.

| Datei | Was hineingehört |
|---|---|
| `CLAUDE.md` | die vier Regeln aus Abschnitt 1 und 8, die Sprachregeln, und **leer gelassen** die Produktprinzipien — die kann nur der Betreiber sagen |
| `scripts/pruefen.sh` | ein Befehl für alles, Umfänge `alles`/`schnell`, Schalter `--nur` und `--melden`, Schritte nach **Kosten** sortiert, Übersprungenes wird **benannt** |
| `.github/workflows/ci.yml` | zwei Aufträge, Nebenläufigkeit **je Auftrag** — der schnelle abbrechbar, der lange nicht —, Belege auch bei rotem Lauf |
| `.githooks/pre-push` | `scripts/pruefen.sh schnell` vor jedem Push, dazu `git config core.hooksPath .githooks` |
| `CHANGELOG.md` | neueste Version oben, Aufbau nach `release-discipline` |
| `docs/06-uebergabe.md` | der laufende Zustand, wird **überschrieben**, nicht fortgeschrieben |
| `.claude/skills/projekt-baukasten/SKILL.md` | **diese Datei, wörtlich** — nur so hat auch die nächste Sitzung in diesem Repository sie |

Die letzte Zeile ist die wichtigste und wird am leichtesten vergessen. Eine
Skill aus dem claude.ai-Konto gilt in einer Cloud-Sitzung; sie gilt **nicht**
für jemanden, der das Repository klont, und nicht für einen Prüflauf. Committet
gehört sie trotzdem.

Danach die drei Dinge nennen, die niemand raten kann: die Schritte in
`pruefen.sh`, die Produktprinzipien, und bei einem iOS-Vorhaben die Kennung
**vor** dem ersten Bau (Abschnitt 4).

### Wo eine Sitzung diese Datei überhaupt findet

| Ort | Pfad | Gilt in |
|---|---|---|
| claude.ai-Konto | in den Skill-Einstellungen hochgeladen | **jeder Cloud-Sitzung**, auch in einem frisch angelegten Repo |
| Persönlich | `~/.claude/skills/<name>/SKILL.md` | allen Projekten auf **einem Rechner** |
| Projekt | `<projekt>/.claude/skills/<name>/SKILL.md` | diesem Repository — lokal **und** in der Cloud |

**Eine Cloud-Sitzung liest `~/.claude/skills` nicht.** Wer Vorhaben vom Telefon
aus anfängt, hat deshalb genau einen Weg, der ohne Vorarbeit im Repository
funktioniert: die Skill **einmal** ins claude.ai-Konto laden. Danach ist sie in
jedem neuen Chat dabei, und der Abschnitt oben sorgt für den Rest.

### Auf einem Rechner mit Shell

Von Hand kopieren funktioniert genau einmal und dann nie wieder. Deshalb gibt
es `scripts/neues-projekt.sh`.

**Einmal auf dem Rechner, danach nie wieder:**

```bash
scripts/neues-projekt.sh --einrichten
```

Das setzt drei Dinge, und jedes deckt eine Lücke der beiden anderen:

1. **Verweis** auf `~/.claude/skills/projekt-baukasten` — die Skill gilt in
   jedem Projekt auf diesem Rechner.
2. **Ein Block in `~/.claude/CLAUDE.md`** — diese Datei wird in *jeder* Sitzung
   gelesen, auch in der ersten Minute eines leeren Ordners. Genau dann, wenn
   noch nichts dasteht, was eine Skill auslösen könnte. Darin die Anweisung:
   In einem Projekt ohne `scripts/pruefen.sh` oder ohne `CLAUDE.md` zuerst das
   Gerüst aufsetzen.
3. **Die Funktion `neu` in `~/.zshrc`** — damit „neues Projekt" nicht heißt, an
   ein Skript in einem anderen Repository zu denken. Der Befehl, mit dem ein
   Vorhaben anfängt, **ist** das Aufsetzen:

```bash
neu wasserwacht          # ~/Code/wasserwacht anlegen, Gerüst, hineinspringen, Claude
```

Alles drei ist wiederholbar: Die Blöcke stehen zwischen Marken und werden
**ersetzt**, nicht angehängt. Sonst trüge eine `.zshrc` nach vier Einrichtungen
vier Fassungen derselben Funktion.

**Einzelne Teile, wenn nicht alles gewollt ist:**

```bash
scripts/neues-projekt.sh --ueberall        # nur der Verweis, ohne Shell
scripts/neues-projekt.sh ~/Code/neu Name   # nur ein Projekt aufsetzen
scripts/neues-projekt.sh --trocken …       # nur zeigen, was geschähe
```

**Zwei Wege, weil es zwei Orte gibt.** Gemessen an der Dokumentation von
Claude Code:

| Ort | Pfad | Wo es gilt |
|---|---|---|
| Persönlich | `~/.claude/skills/<name>/SKILL.md` | alle Projekte auf diesem Rechner |
| Projekt | `<projekt>/.claude/skills/<name>/SKILL.md` | dieses Repository — **auch in der Cloud** |
| Plugin | `<plugin>/skills/<name>/SKILL.md` | wo das Plugin eingeschaltet ist |

**Eine Cloud-Sitzung liest `~/.claude/skills` nicht.** Sie sieht nur, was im
geklonten Repository liegt. Der Verweis im Heimverzeichnis nützt also am Mac
und nirgends sonst — ein neues Repository braucht trotzdem seine eigene Kopie.
Wer es ohne Kopie über alle Rechner will, packt die Skill in ein Plugin und
deklariert es in `.claude/settings.json` des Repositories; solche Plugins
werden beim Sitzungsstart installiert.

`--ueberall` legt einen **Verweis** an, keine Kopie: Claude Code folgt an
dieser Stelle einem Symlink. Eine Kopie wäre am Tag der Erstellung richtig und
danach still veraltet — genau die Doppelung, gegen die diese Datei sonst
argumentiert.

Was das Aufsetzen mitbringt: die drei Skills, `melden.sh`, `publish-shots.sh`
und den Push-Haken unverändert, dazu ein Gerüst für `pruefen.sh`, einen
Arbeitsablauf mit getrennter Nebenläufigkeit je Auftrag, `CLAUDE.md`,
`CHANGELOG.md` und die Übergabe-Vorlage. Vorhandene Dateien werden **nie**
überschrieben, sondern benannt und übersprungen.

Von Hand bleibt danach: die Schritte in `pruefen.sh`, die Produktprinzipien in
`CLAUDE.md` — und bei einem iOS-Projekt die Abschnitte 4 und 5, **bevor** der
erste Bau läuft.

---

## 1. Wie ein Projekt aufgebaut wird

### Die vier Ideen

**1. Ein Befehl prüft alles.** Nicht vier Befehle in einer Reihenfolge, die
irgendwo beschrieben steht. Ein Skript, das an **beiden** Orten läuft, überall
dasselbe prüft und **benennt**, was es überspringt. Zwei Abläufe laufen
auseinander, und dann prüft der eine etwas anderes als der andere. Deshalb ist
es dasselbe Skript wie in der CI-Beschreibung.

**2. Der lokale Lauf ist der erste Durchgang, die CI die Gegenprobe.** Lokal
zwei Minuten, in der CI fünfzehn. Wer auf die CI wartet, wartet auf ein
Ergebnis, das er längst haben könnte.

**3. Zwei Zweige verbinden, was einander nicht sieht.** Eine Cloud-Sitzung
erreicht den Rechner des Nutzers nicht und umgekehrt. Verbunden sind sie über
git: `pruefungen` bekommt eine Zeile je lokalem Lauf (Zeitpunkt, Stand,
Ergebnis, Umfang, Dauer, Rechner), `screenshots` die Bilder des letzten Laufs.
Damit ist die CI für nichts mehr das Nadelöhr.

**4. Angefangenes wird zu Ende gebracht, ohne Nachfrage.** Wer einen Lauf
anstößt, plant die Nachschau selbst, bevor der Zug endet. Nie auf eine
Erinnerung warten, nie mit `sleep` blockieren.

### Die Teile

| Datei | Was sie tut | Übertragbar? |
|---|---|---|
| `scripts/pruefen.sh` | ein Befehl für alles, mit Umfängen (`schnell`, `app`, `bilder`) und Schaltern (`--nur`, `--melden`) | Gerüst allgemein, Schritte projektspezifisch |
| `scripts/mac-start.sh` | Stand holen → einrichten → prüfen → melden → Bilder zeigen | fast unverändert |
| `scripts/melden.sh` | schreibt eine Zeile je Lauf in den Zweig `pruefungen` | unverändert |
| `scripts/publish-shots.sh` | schiebt Bilder in den Zweig `screenshots`, aus CI **und** vom Rechner | fast unverändert |
| `.githooks/pre-push` | die schnellen Prüfungen vor jedem Push | unverändert |
| `.github/workflows/ci.yml` | schneller Auftrag auf Linux, langsamer auf macOS | Aufbau allgemein |
| `CLAUDE.md` | Arbeitsweise, Prüfschritte, Sprachregeln, die Regeln | teils allgemein |
| `.claude/skills/release-discipline` | Version, Release Notes und Tests als Pflicht je Änderung | unverändert |
| `.claude/settings.json` | die Befehle des Projekts ohne Rückfrage, `sudo` gesperrt | Liste anpassen |
| `docs/06-uebergabe.md` | der laufende Zustand für eine Sitzung, die kalt startet | Vorlage, wird **überschrieben**, nicht fortgeschrieben |

### Die Prüfungen — und was jede gekostet hat, bevor es sie gab

**Die Tabelle oben beschreibt das Gerüst. Diese hier beschreibt den Inhalt, und
der ist das eigentliche Erbe.** Jede dieser Prüfungen ist aus einem Schaden
entstanden, nicht aus einer Vorstellung von Gründlichkeit. Wer sie in ein neues
Vorhaben mitnimmt, kauft elf bezahlte Lehrgelder für eine Kopieroperation.

Jede Datei trägt ihren Anlass im eigenen Kopf — vor dem Übernehmen einmal
lesen; dort steht, ob sie für das neue Vorhaben überhaupt zutrifft.

| Prüfung | Was sie fängt | Was es ohne sie gekostet hat | Übertragbar? |
|---|---|---|---|
| `check-strings.py` | ein `„` in einem Swift-Literal, das die Zeichenkette zerreißt; ungültiges Python, YAML und Shell in Arbeitsabläufen; Store-Felder über ihrer Zeichengrenze | ein macOS-Lauf von fünfzehn Minuten für ein einzelnes Zeichen; zweimal ein TestFlight-Lauf an kaputter Shell; eine Beschreibung mit 4152 von 4000 Zeichen, die Apple erst am Ende einer Einreichung abgelehnt hätte | **unverändert**, sobald Swift und ein Store im Spiel sind |
| `check-namen.py` | Namen, die kein Import und keine Zuweisung kennt (pyflakes) | Bau 24 lag schon in TestFlight, als ein fehlendes `import re` den Schritt danach umbrachte — die Testhinweise fielen aus, die Nummer war verbraucht | **unverändert**, überall wo Python-Skripte laufen |
| `check-sicherheit.sh` | Netzverkehr, Protokollausgabe, Analyse-Bausteine, fremde Pakete, öffentliche Cloud-Datenbank, ungenutzte Berechtigungen, widersprüchliche Privacy-Manifeste | nichts — sie war früh da. Genau das ist der Punkt: Ein Datenschutzversprechen hält so lange, wie niemand an einem Dienstagnachmittag eine bequeme Zeile einbaut | **Liste anpassen**, Aufbau unverändert |
| `check-versprechen.py` | Beträge und Anzahlen auf der Website gegen die eine Quelle im Quelltext; Markup gegen sichtbaren Text | zwei Wochen lang bot eine öffentliche Seite ein Feature gratis an, das 0,99 € kostet — während die Preisseite daneben stimmte | **Muster übertragbar**, Pfade projektspezifisch |
| `check-trefferflaechen.py` | Knöpfe ohne `contentShape`, die nur dort reagieren, wo sie zeichnen | ein Fehlerbericht vom Gerät: zwei Drittel einer Zeile reagierten nicht, und wer dort tippt, tippt ein zweites und drittes Mal | **unverändert** bei SwiftUI |
| `check-aktualisierung.py` | eine Ansicht, die eine Änderung an den Daten nicht mitbekommt | ein gelöschter Eintrag blieb auf einem anderen Schirm stehen — vom Gerät gemeldet, nicht von einer Prüfung | **unverändert** bei SwiftUI mit geteiltem Bestand |
| `check-prototype.mjs` | Hauptflüsse, JS-Fehler, horizontaler Überlauf, Hell **und** Dunkel im Klick-Dummy | der Entwurf ist der produktivste Fehlerfinder des Projekts und wurde geprüft, wenn jemand daran dachte | **Muster übertragbar**, wenn es einen Klick-Dummy gibt |
| `check-nichtfunktional.mjs` | Trefferflächen, Kontrast nach AA, Zeiten, und die Produktprinzipien als **gezählte** Bedingung | „drei Berührungen" und „fünf Sekunden" standen als Zusage im Strategiepapier und wurden nie gemessen | **Aufbau übertragbar**, Prinzipien austauschen |
| `check-website.mjs` | Aufbau, Verweise ins Leere, Überlauf von 320 bis 1280 Pixel, fremde Anfragen — und den **Ton**: Gedankenstriche je 250 Wörter, verbotene Werbewörter | eine Regel, die niemand zählt, wird nicht befolgt: 25 Gedankenstriche auf 1150 Wörter, obwohl die Regel seit Wochen dastand | **unverändert**, wenn eine Website dazugehört |
| `check-buendel.mjs` | dasselbe für die zu einer Datei gepackte Fassung | ein Bündel zeigte im Dunkeln drei leere Rahmen, weil nur `src` ersetzt wurde und nicht `srcset` | nur mit Bündel |
| `check-entwuerfe.mjs` | Vorschlagsseiten, die beim Antippen nichts tun | ein Entwurf sieht auf einem Bild fertig aus, auch wenn nichts dahinterliegt | nur mit Entwurfsseiten |

**Die Reihenfolge in `pruefen.sh` ist nach Kosten sortiert, nicht nach
Wichtigkeit.** Die ersten sechs zusammen brauchen unter fünf Sekunden. Was in
einer Sekunde brechen kann, soll auch in einer Sekunde brechen — und nicht nach
sechzehn Minuten auf einem gemieteten Mac.

`scripts/neues-projekt.sh <ordner>` bringt die vier ohne Projektbezug
(`check-strings.py`, `check-namen.py`, `check-sicherheit.sh`,
`check-trefferflaechen.py`) direkt mit und trägt sie in das erzeugte
`pruefen.sh` ein. Die übrigen sind Vorlagen: hinsehen, anpassen, übernehmen.

### In zehn Schritten übertragen

1. `scripts/`, `.githooks/`, `.claude/` und `.github/workflows/ci.yml` kopieren.
2. In `pruefen.sh` die Schritte austauschen. **Nach Kosten sortieren, nicht
   nach Wichtigkeit** — was in einer Sekunde brechen kann, soll auch in einer
   Sekunde brechen.
3. Die Bedingung finden, die „hier fehlt das schwere Werkzeug" bedeutet (hier:
   `xcodebuild`). Übersprungenes wird **benannt**, nie verschwiegen.
4. `mac-start.sh` auf den Zielzweig einstellen.
5. `melden.sh` und `publish-shots.sh` unverändert übernehmen — beide brauchen
   nur `origin`.
6. Im Arbeitsablauf beide Aufträge trennen: einer schnell und abbrechbar, einer
   langsam und **nicht** abbrechbar.
7. Bilder — oder was das Gegenstück ist — **auch bei rotem Lauf** erzeugen.
8. `CLAUDE.md` schreiben: wo was liegt, wie geprüft wird, welche Wörter
   verboten sind, und die Regel, dass Angefangenes zu Ende gebracht wird.
9. `release-discipline` übernehmen.
10. `06-uebergabe.md` anlegen und bei jeder Übergabe überschreiben.

---

## 2. Wie dokumentiert wird

**Nummerierte Dokumente, ein Thema je Datei, Entscheidungen als ADR.**
Strategie, Architektur, Datenmodell, UX, Monetarisierung, Roadmap,
Sichtbarkeit, Sicherheit, Auslieferung. Ein Dokument beantwortet eine Frage;
wer die Frage hat, findet die Datei am Namen.

**Was ein gutes Dokument von einem schlechten trennt:**

- **Zahlen sind gemessen oder gekennzeichnet.** „Fünf Läufe, vier Befunde",
  „80 bis 130 Sekunden", „27 Stellen". Eine Annahme steht als Annahme da
  („Wette", „geschätzt", „nicht gemessen").
- **Der Fehlschlag steht drin, nicht nur die Lösung.** Der Abschnitt „was uns
  das gekostet hat" ist der wertvollste. Er verhindert, dass jemand denselben
  Weg noch einmal geht, weil er plausibel aussieht.
- **Auch die falsche Vermutung steht drin.** Zweimal war meine Diagnose falsch
  und das Protokoll richtig. Das gehört ins Dokument, sonst wirkt der Weg
  gerade, und der nächste hält seine erste Vermutung wieder für die Antwort.
- **Kommentare im Code begründen *warum*, nicht *was*.** Ein Kommentar, der
  den Code nacherzählt, veraltet still.

**Keine Annahmen in Texten, die jemand anderes liest.** Was über den Betreiber,
sein Gewerbe, seine Anschrift oder seine Zahlen behauptet wird, muss von ihm
bestätigt sein. Sonst: weglassen. Geht es nicht ohne, dann als Platzhalter in
eckigen Klammern mit einem `PLATZHALTER`-Kommentar daneben — sichtbar, zählbar,
prüfbar. Das gilt besonders für Rechtstexte; ein Impressum ist keine Textsorte,
in der sich etwas plausibel ergänzen lässt.

---

## 3. Wie Konzepte entstehen

**Der Prototyp rechnet echt.** Der Klick-Dummy enthält eine verkürzte Fassung
des Rechenkerns und arbeitet mit echten Zeitreihen über Jahre, nicht mit
Platzhalterzahlen. Das ist der Grund, warum er sich lohnt: **Bisher hat jede
Runde am Prototyp einen echten Fehler im Rechenkern aufgedeckt, den kein
ausgedachter Unit-Test gefunden hätte.**

**Weicht der Prototyp von der App ab, ist das ein Fehler, kein Zustand.** Eine
falsche Beschriftung überlebte fünf Versionen, weil der Prototyp die Karte an
dieser Stelle gar nicht zeigte — es gab dort nichts, was hätte auffallen
können.

**Vorschläge statt Vorschlag.** Wenn eine Ansicht nicht trägt: drei Optionen
mit Mehrwert, kurz begründet, der Nutzer wählt eine. Nicht eine bauen und
hoffen.

**Produktprinzipien sind Prüfsteine, keine Präambel.** Jede Änderung wird
gegen sie gehalten. Bei uns: 60 Sekunden bis zur ersten Nutzung ohne Konto,
3 Berührungen bis zur Folgeaktion, 5 Sekunden Blickzeit, keine Sackgasse,
Datenfreiheit, kein technisches Vokabular, **nie stillschweigend rechnen**.

**Selbstsprechend statt erklärt.** Wenn ein Text erklären muss, was daneben
steht, stimmt die Beschriftung nicht. Erst die Beschriftung richtig machen,
dann den Erklärsatz streichen. Anlass: Über einer Zahl stand „August", die
Zahl meinte drei Tage, und ein Satz darunter erklärte das. Die Zahl war
richtig, die Überschrift falsch — und der Erklärsatz hat den Fehler nicht
behoben, sondern verdeckt.

**Kein Schema ersetzt, dass jemand das Produkt benutzt.** Sieben
Darstellungsfehler hat kein Test gefunden, sondern der Blick auf ein Bild —
und der Fehler, der den Kernfluss zur Sackgasse machte, fiel auf, weil jemand
die App in die Hand genommen hat.

---

## 4. Ausliefern ohne Mac

### Die eine Erkenntnis, die alles trägt

**Ein iOS-Projekt braucht keinen Mac, sondern einen macOS-Läufer.** Wer eine CI
mit `runs-on: macos-*` hat, hat den Mac schon. Es fehlen zwei Dinge, und beide
gehen ohne Bildschirm:

- **Signieren** mit einem Schlüssel statt eines Anmeldefensters
  (`-authenticationKeyPath`, `-authenticationKeyID`, `-authenticationKeyIssuerID`).
- **Hochladen** mit `xcrun altool --upload-app --apiKey … --apiIssuer …`.

Meine erste Antwort war „nein, iOS-Apps brauchen Xcode". Das stimmt — und war
trotzdem falsch, weil das Projekt längst einen hatte. **Wenn eine Antwort auf
eine Voraussetzung verweist, prüfe zuerst, ob sie nicht schon erfüllt ist.**

### Die Reihenfolge, die funktioniert

| # | Was | Wo | Dauer |
|---|---|---|---|
| 1 | API-Schlüssel in App Store Connect, Rolle **App Manager** | Browser | 5 min |
| 2 | Vier Geheimnisse im Repository: Key-ID, Issuer-ID, `.p8`-Inhalt, Team-ID | Browser | 5 min |
| 3 | Verteilzertifikat **einmalig** über die Schnittstelle anlegen und als Geheimnis ablegen | Ablauf | 2 min |
| 4 | **App-Eintrag** in App Store Connect anlegen | Browser | 10 min |
| 5 | Bauen, signieren, hochladen | Ablauf | 3 min |
| 6 | Exportbestimmungen, Testergruppe, Tester, Bau zuweisen | Browser | 5 min |

Schritt 4 kommt vor Schritt 5, und das ist nicht offensichtlich: Die **App-ID**
entsteht beim ersten Bau von selbst, der **App-Eintrag** nicht — aber vor dem
ersten Bau steht die Kennung nicht in Apples Auswahlliste. Also einmal bauen
lassen und den Eintrag anlegen, während der Lauf läuft.

### Die Befunde, in der Reihenfolge, in der sie zuschlagen

**Die Bundle-ID gehört nicht auf eine fremde Domain.**
`com.<produkt>.app` ist eine Wette gegen alle anderen Apple-Entwickler und geht
oft verloren. Nimm `de.<nachname>.<produkt>`. **Und entscheide es vor allem
anderen:** Die Kennung steckt in der Projektdatei, in beiden
Berechtigungsdateien, in der App-Gruppe, im iCloud-Container, in jeder
Kauf-Kennung, in Tests und Skripten — bei uns an 27 Stellen. Solange in App
Store Connect keine App und kein Kauf existiert, ist das Suchen und Ersetzen.
Danach kostet es jeden Käufer seinen Kauf.

**`xcodebuild archive` will ein Development-Profil.** Mit
`CODE_SIGN_STYLE=Automatic` besorgt sich `archive` ein Entwicklungsprofil, und
das verlangt mindestens ein registriertes Gerät. Ein Konto ohne Kabel hat
keins — **dieser Weg kann nie durchgehen.** Ausweg: App-Store-Profile über
`POST /v1/profiles` (`profileType: IOS_APP_STORE`), Inhalt nach
`~/Library/MobileDevice/Provisioning Profiles/<uuid>.mobileprovision`, bauen mit
`CODE_SIGN_STYLE=Manual`, `CODE_SIGN_IDENTITY="Apple Distribution"` und
`PROVISIONING_PROFILE_SPECIFIER` **je Ziel**.
(Meine erste Erklärung — die fehlende Angabe `-configuration Release` — war
falsch und hat einen Lauf gekostet. Die Profilart hängt nicht an der
Konfiguration.)

**Bauvorgaben auf der Kommandozeile gelten für *alle* Ziele.**
`CODE_SIGN_ENTITLEMENTS=…` hinter `xcodebuild` trifft App **und** Erweiterung.
Also je Ziel in der Projektdatei über Variablen, leer als Vorgabe:

```yaml
settings:
  base:
    PULSE_PROFILE_APP: ""      # leer = automatisch, für Simulator und CI
    PULSE_PROFILE_WIDGET: ""
targets:
  App:    { settings: { base: { PROVISIONING_PROFILE_SPECIFIER: $(PULSE_PROFILE_APP) } } }
  Widget: { settings: { base: { PROVISIONING_PROFILE_SPECIFIER: $(PULSE_PROFILE_WIDGET) } } }
```

Dasselbe Muster trägt `aps-environment`: `development` in Debug, `production`
in Release — fest eingetragen ist einer der beiden Wege immer falsch.

**Der Läufer hat mehrere Xcodes, und das voreingestellte ist zu alt.**
`SDK version issue … must be built with the iOS 26 SDK or later`, während der
Läufer auf 16.4 stand und 26.3 danebenlag. **Nie das voreingestellte Xcode
nehmen.** Höchste vorhandene Fassung suchen, `xcode-select` setzen — und wenn
keine reicht, **auflisten, was da ist**, statt über das Läuferbild zu raten.
**Und das SDK prüfen, nicht die Xcode-Nummer:** ITMS-90725 („built with the
iOS 26.2 SDK … must be built with the iOS 27 SDK") kam zu einem Bau, dessen
Prüfung „Xcode ≥ 26" grün war — Xcode 26.3 trägt das 26.2-SDK. Maßgeblich ist
`xcrun --sdk iphoneos --show-sdk-version`. Neue Xcode-Hauptfassungen haben bei
GitHub ein eigenes Bild (`runs-on: xcode-27`); `macos-26` bleibt bei 26.x.
Die Mail kommt nur als Warnung und erst nach dem Hochladen — eine Prüfung
in der CI fängt sie Monate vor der Frist ab.

**Hochgeladen ist nicht testbar.** Vier getrennte Dinge, jedes hält den Bau
unsichtbar: Exportbestimmungen beantworten (sonst „Missing Compliance"),
Gruppe für interne Tests anlegen, **sich selbst als Tester eintragen**
(Kontoinhaber zu sein genügt nicht), Bau der Gruppe zuweisen.

**Die Testhinweise hängen nicht am Paket.** `altool` lädt nur hoch. „Was ist
neu" hängt am Bau in App Store Connect und geht nur über die Schnittstelle —
erreichbar erst, wenn Apple den Bau verarbeitet hat. Zehn Bauten lang stand bei
den Testern nichts, und niemandem ist es aufgefallen. Also: auf `VALID` warten,
Lokalisierung `de-DE` anlegen oder ändern, melden, wann der Bau bereitsteht.
Dauert die Verarbeitung zu lange, grün enden mit Hinweis — ein roter Lauf für
etwas, das niemand beheben kann, ist eine Meldung ohne Handlung.

### Die Kleinigkeiten, die je einen Lauf kosten

| Falle | Was zu tun ist |
|---|---|
| **Buildnummer doppelt** | App Store Connect nimmt jede Nummer **einmal**. `CURRENT_PROJECT_VERSION=${{ github.run_number }}` — sie zählt auch bei rotem Lauf weiter |
| **Drei Zertifikate, dann Schluss** | Zertifikat **einmal** anlegen und als Geheimnis ablegen. Ein frischer Läufer legt sonst jedes Mal ein neues an |
| **PKCS#12 lässt sich nicht einlesen** | `openssl pkcs12 -export -legacy`. OpenSSL 3 erzeugt sonst ein Format, das der Schlüsselbund mit „MAC verification failed" ablehnt — das sieht nach falschem Kennwort aus und ist keins |
| **`codesign` wartet auf ein Kennwort** | `security set-key-partition-list -S apple-tool:,apple:,codesign:` nach dem Import, sonst läuft der Auftrag in die Zeitgrenze |
| **Falsches Profil am falschen Ziel** | Apples `filter[identifier]` filtert als **Präfix**: `de.x.app` liefert auch `de.x.app.widget`. Genau vergleichen, nicht das erste Ergebnis nehmen |
| **Zugangsdaten fehlen** | Die Prüfung darauf als **ersten** Schritt, sonst scheitert der Lauf nach zwanzig Minuten an einer Meldung, die das fehlende Geheimnis nicht nennt |
| **Geheimnisse abtippen** | Nicht abtippen. Öffentlichen Schlüssel des Repositories holen, Wert in eine Sealed Box legen, `PUT /actions/secrets/<name>`. Dafür braucht es ein **fein granuliertes** Token mit „Secrets: Read and write" — ein klassisches mit `repo` genügt nicht |
| **CI auf `push` und `pull_request`** | Nur `push` (die Prüfungen hängen am Commit und erscheinen trotzdem am PR). Sonst laufen je Push zwei volle Läufe, bei Gruppen ohne Abbruch **nacheinander**: zwei bis drei Stunden statt einer |
| **Nebenläufigkeit je Auftrag** | Eine Gruppe für den **ganzen** Lauf: Arbeitszweig mit `cancel-in-progress: true`, `main` je Commit (`github.sha`). Ein verdrängter wartender **Auftrag** macht den Lauf „failure" — jede Verdrängung eine Fehler-Mail ohne Fehler. Ein abgebrochener **Lauf** heißt „cancelled" und schickt keine |
| **`timeout` um `playwright install --with-deps`** | `timeout` beendet `npx`, nicht das `sudo apt-get` darunter. Das hält die dpkg-Sperre, und der nächste Anlauf scheitert an „Could not get lock". Vorher `DPkg::Lock::Timeout` setzen, Pakete (`install-deps`) und Browser getrennt holen |
| **Wackelige Oberflächenprüfung kostet einen ganzen Lauf** | In der CI `-retry-tests-on-failure -test-iterations 2`, und was erst im zweiten Anlauf grün wird, als `::warning::` mit Namen ausgeben. Lokal ohne Wiederholung |
| **Grüner PR liegt über Nacht** | Zusammenführen darf nicht an einer wachen Sitzung hängen: Marke am PR, Ablauf auf `workflow_run` (CI grün) und `labeled`, Squash mit `--match-head-commit`. Ein Zusammenführen mit `GITHUB_TOKEN` löst **keine** Abläufe auf main aus — die danach per `workflow_dispatch` anstoßen |
| **Vorgabetext, der nichts sagt** | Ein `default:` wie „Neuer Stand zum Ausprobieren." lässt den Schritt grün melden und liefert den Testern nichts. Vorgabe **leer** lassen und aus dem Änderungsprotokoll ableiten — das steht ohnehin da |

### Ein Schritt, der nur mit Apple spricht, darf nicht an einem Bau hängen

Zweimal dieselbe Rechnung: erst die Berechtigungen, dann die Testhinweise. Beide
liefen zunächst nur im TestFlight-Lauf mit. Das genügt, solange es einmal
richtig ist — und ist falsch, sobald man nachbessern muss. Jeder Versuch kostet
dann einen gemieteten Mac, zwanzig Minuten und eine **verbrauchte Buildnummer**,
für eine Zeile Text.

> Was nur HTTP macht, bekommt zusätzlich einen eigenen `workflow_dispatch` auf
> Linux. **Dasselbe Skript an zwei Orten, nicht zwei Skripte:** im Bau als
> Selbstheilung, daneben zum Nachbessern in Sekunden.

Erkennungsmerkmal für „das gehört auch nach Linux": Der Schritt braucht weder
Xcode noch Simulator noch das Paket — nur den Schlüssel.

---

## 5. App Store Connect über die Schnittstelle

Alles unten ist **gemessen**, nicht aus einer Anleitung übernommen.

### Was geht und was nicht

| Vorgang | Antwort |
|---|---|
| `POST /v1/bundleIdCapabilities` — `APP_GROUPS`, `ICLOUD` (Einstellung `XCODE_6`), `PUSH_NOTIFICATIONS` | 200 — geht, an App **und** Erweiterung |
| `POST /v1/appGroups` | **404** — gibt es nicht, im Portal anlegen |
| `POST /v1/cloudContainers` | **404** — gibt es nicht, im Portal anlegen |
| `POST /v2/inAppPurchases` samt Beschriftung, Preis, Verfügbarkeit, Prüfbild | geht vollständig |
| Verträge (bezahlte Apps, Bank, Steuer) | keine Schnittstelle, nur Browser |

Es bleiben also genau **zwei Klicks im Portal**: die App-Gruppe und der
iCloud-Behälter. Angelegt werden sie dort, **zugeordnet** an der App-ID — und
die Häkchen dafür setzt der Lauf.

### Eine Fortschrittsliste von Hand ist am nächsten Tag falsch

Im Projektdokument stand „was vor dem Einreichen noch fehlt", gepflegt von
Hand. Beim Nachsehen war der Punkt StoreKit offen — obwohl die fünf Käufe seit
Tagen bereit waren und sich in TestFlight kaufen ließen. Nach der Liste hätte
man Arbeit gemacht, die längst getan war.

> Für alles, was eine Schnittstelle beantworten kann, wird **gefragt statt
> erinnert**: ein Lauf, der liest und nichts schreibt, in Sekunden, so oft man
> will. Von Hand bleibt nur, was keine Schnittstelle kennt — Entscheidungen,
> Angaben über Menschen, Messungen am Gerät.

Nützlich ist dabei die Dreiteilung der Ausgabe: **steht** / **mache ich** /
**kann nur der Auftraggeber**. Der dritte Block ist die Liste, die er wirklich
braucht; die ersten beiden gehen ihn nichts an.

### Der Berechtigungsteil gehört nicht in den TestFlight-Lauf

Er spricht nur HTTP: kein Xcode, kein Simulator, kein Mac. Als Schritt im
TestFlight-Lauf kostet **jeder Versuch** einen gemieteten Mac und eine
verbrauchte Buildnummer. Als eigener `workflow_dispatch`-Ablauf auf Ubuntu
läuft er in Sekunden, so oft man will.

Im TestFlight-Lauf bleibt derselbe Schritt trotzdem stehen — dort ist er die
Selbstheilung vor dem Signieren. **Zwei Orte, dasselbe Skript.**

> `workflow_dispatch` verlangt die Datei auf dem Standardzweig, kann aber jeden
> `ref` fahren. So lässt sich ein Zweigstand ausprobieren, ohne ihn zu
> verschmelzen.

### In-App-Käufe anlegen

Vier Schritte je Kauf: anlegen, Beschriftung, Preis, Verfügbarkeit. Dazu das
Prüfbild. Was dabei zuschlägt:

- **`MISSING_METADATA` heißt: StoreKit liefert den Kauf nicht aus** — auch
  nicht in der Sandbox, auch nicht in TestFlight. Die Kaufseite zeigt dann ihre
  Merkmale ohne Knopf. Erst ab `READY_TO_SUBMIT` kommt das Produkt in der App
  an.
- **Das Prüfbild ist Pflicht** für `READY_TO_SUBMIT`, nicht Beiwerk. Genau
  daran hing „ich kann im TestFlight nichts kaufen".
- **Hochladen ist dreiteilig:** reservieren, Bytes per `PUT` an die von Apple
  genannte Adresse, dann mit md5-Prüfsumme bestätigen.
- **Die Maße müssen einer echten Gerätauflösung entsprechen**, nicht bloß ein
  Minimum überschreiten. 640×1000 ist größer als das dokumentierte Minimum und
  wird trotzdem mit `IMAGE_INCORRECT_DIMENSIONS` abgelehnt; 1242×2208 wurde
  angenommen. Welche gilt, steht nirgends verbindlich — also der Reihe nach
  durchprobieren und die siegreiche Größe für die übrigen Käufe merken.
- **Bild lieber ergänzen als vergrößern.** Hochskalieren macht die Schrift
  matschig; ein breiterer Rand in der Eckfarbe des Bildes lässt es in Ruhe.
- **Beziehungsnamen sind nicht durchgängig abgekürzt.** `iapPriceSchedule`
  funktioniert, `iapAvailability` gibt es nicht — sie heißt
  `inAppPurchaseAvailability`. Mit dem falschen Namen sah das Skript 404, hielt
  die Verfügbarkeit für ungesetzt, legte sie bei **jedem** Lauf neu an und
  meldete jedes Mal Erfolg.
- **Store-Text ist eine andere Textsorte als App-Text.** 30 Zeichen für den
  Anzeigenamen, 45 für die Beschreibung. Der Anzeigename ist zugleich Suchfeld —
  beim Kürzen bleiben die Wörter stehen, nach denen jemand sucht.
- **Die Produkt-Kennung ist das einzig Unveränderliche.** Ein umbenannter Kauf
  ist für jeden Käufer ein verlorener Kauf. Deshalb kommt sie im Skript aus
  derselben Regel wie in der App, nie aus einer abgetippten Liste.
- **Ein neu angelegter Kauf ist ein Entwurf**, kein Verkaufsangebot: in der
  Sandbox sichtbar und dort kostenlos, verkauft wird er erst mit der
  Einreichung der App.
- **Die App selbst muss in Ländern verfügbar sein.** Der Kauf hat eine
  Verfügbarkeit *und die App auch*, und die des Kaufs beschreibt nur, wo er
  gälte, wenn es die App dort gäbe. Fehlt sie an der App, antwortet
  `GET /v1/apps/<id>/appAvailabilityV2` mit **404** — „There is no resource of
  type 'appAvailabilities'". Setzen über `POST /v2/appAvailabilities`; die
  Länder gehen als `included` mit und ihre Kennung muss wörtlich `${AFG}`
  lauten, mit geschweiften Klammern. Das veröffentlicht nichts: Die App bleibt
  auf `PREPARE_FOR_SUBMISSION`.
- **Vertrag für bezahlte Apps.** Steht auch nur eine Zeile unter „Geschäftlich"
  — Kontaktangaben, Bankverbindung, Steuerangaben — nicht auf „Aktiv", gibt
  StoreKit in der Sandbox eine **leere** Produktliste zurück, ohne Fehler und
  ohne Hinweis. Das ist die häufigste Ursache für „im TestFlight kommt nichts",
  wenn an den Käufen nachweislich alles steht. Eine Schnittstelle dafür gibt es
  nicht — nur der Browser, unter **appstoreconnect.apple.com/business**.

### Was in TestFlight mit Käufen wirklich geht

Nachgeschlagen, nachdem ich es drei Tage lang **behauptet** hatte:

| Frage | Antwort |
|---|---|
| Kann man in einem TestFlight-Bau kaufen? | **Ja.** TestFlight-Bauten laufen gegen die Sandbox |
| Kostet es den Tester etwas? | **Nein**, in der Sandbox ist jeder Kauf kostenlos |
| Muss der Kauf genehmigt sein? | **Nein**, `READY_TO_SUBMIT` genügt |
| Muss die App genehmigt sein? | **Nein** |
| Braucht es einen Sandbox-Zugang? | **Nein**, in TestFlight nicht |

Bleibt die Produktliste trotzdem leer, sind es erfahrungsgemäß zwei Dinge:
die **Verfügbarkeit der App** und der **Vertrag für bezahlte Apps**. Beide
liegen außerhalb des Kaufs, und genau deshalb sucht man sie zuletzt.

### Die Reihenfolge, in der ein Kauf einzurichten ist

Von unten nach oben zu suchen hat drei Tage gekostet. **Von oben nach unten
einzurichten kostet zwanzig Minuten**, und in dieser Reihenfolge fällt jeder
Fehler dort auf, wo er entsteht:

| # | Was | Wo | Woran man merkt, dass es fehlt |
|---|---|---|---|
| 1 | **Verträge**: bezahlte Apps, Bank, Steuer — alle drei auf „Aktiv" | Browser, `appstoreconnect.apple.com/business` | keine Schnittstelle; nur im Browser sichtbar |
| 2 | **Preisplan der App** | `GET /v1/apps/<id>/appPriceSchedule` | Antwort 404 |
| 3 | **Verfügbarkeit der App** in Ländern | `GET /v1/apps/<id>/appAvailabilityV2` | **404 — „There is no resource of type 'appAvailabilities'"** |
| 4 | **Kauf** anlegen, beschriften, bepreisen, verfügbar machen | `/v2/inAppPurchases` und Beziehungen | Zustand `MISSING_METADATA` |
| 5 | **Prüfbild** je Kauf | `/v1/inAppPurchaseAppStoreReviewScreenshots` | Zustand bleibt `MISSING_METADATA` |
| 6 | Nachlesen: **Zustand**, nicht Existenz | `state` je Kauf | `READY_TO_SUBMIT` = wird ausgeliefert |

**Punkt 3 war bei uns der Blocker**, und er ist der unauffälligste: Die fünf
Käufe standen vollständig auf `READY_TO_SUBMIT`, mit Preis, Beschriftung und
angenommenem Prüfbild — und die App gab es in **keinem** Land. Ein Kauf in
einer App, die in keinem Laden existiert, hat keinen Laden, in dem er
angeboten werden könnte. Die Verfügbarkeit des *Kaufs* half nicht: Sie
beschreibt, wo er gälte, wenn es die App dort gäbe.

**Nach dem Setzen nicht sofort nachmessen.** Zwischen „Verfügbarkeit gesetzt"
und „Preise stehen auf dem Telefon" lagen bei uns **mehrere Stunden**. Ein
Nachmessen nach zehn Minuten hätte „geht immer noch nicht" ergeben und die
richtige Änderung fälschlich verworfen. Wer etwas an der Storefront ändert,
misst am nächsten Tag nach — oder wartet mindestens ein paar Stunden, bevor er
weitersucht.

### Jedes Store-Feld hat eine Zeichengrenze, und Apple prüft sie zuletzt

Name 30, Untertitel 30, Werbetext 170, Schlagworte 100, Beschreibung 4000. Wer
darüber liegt, erfährt es **am Ende einer Einreichung** — nicht beim Schreiben,
nicht beim Übertragen, sondern nachdem alles andere schon stand.

Zwei Fallen darin, beide erlebt:

- **Die Schlagworte wurden stillschweigend abgeschnitten.** Die Liste kam auf
  101 Zeichen, und App Store Connect hat sie beim Einfügen am Ende gekürzt.
  Kein Fehler, keine Warnung, ein Wort weniger.
- **Eine von Hand gepflegte Zahl im Dokument war beim nächsten Satz falsch.**
  Unter der Beschreibung stand „3844 Zeichen". Nach einer Korrektur waren es
  4152, und die Zahl stand unverändert da.

> **Schreib die Grenze in die Überschrift des Feldes und lass sie von dort
> lesen.** „Beschreibung (max. 4000 Zeichen)" ist dann nicht Zierde, sondern
> die Prüfvorschrift: Ein Ausdruck zieht die Zahl heraus und misst den Block
> darunter. Kein zweiter Ort, keine gepflegte Zahl, keine Abweichung möglich.

Das ist derselbe Handgriff wie bei den Preisen: Wo sich der zweite Ort nicht
abschaffen lässt, wird er gemessen statt gepflegt.

### Die Währung kommt vom Gerät, nicht vom Entwickler

Im TestFlight standen `$2,99` und `$9,99` statt Euro. Das ist **kein
Konfigurationsfehler**: Angezeigt wird der Laden der Apple-ID, die auf dem
Gerät angemeldet ist, nicht das Land des Entwicklerkontos. Dasselbe im
CI-Simulator, der in der US-Region läuft.

- Prüfen unter **Einstellungen → App Store → Apple-Account**; im TestFlight
  zusätzlich der Sandbox-Zugang unter **Einstellungen → Entwickler → Sandbox
  Apple Account**.
- Die hinterlegten Beträge sind davon unberührt: Ein Preispunkt gilt in allen
  Ländern, Apple rechnet ihn je Laden um.
- **Deshalb nie einen Betrag fest in die App schreiben.** Was der Store nennt,
  ist die einzige richtige Zahl; ein eigener Vorschlagswert gehört sichtbar
  gekennzeichnet („ca.") und verschwindet, sobald der Store antwortet.

---

## 6. Die zwei Fehlerklassen, die immer wiederkommen

### „Vorhanden" ist nicht „wirkt"

Dreimal an einem einzigen Tag, jedes Mal in anderer Verkleidung:

1. Das Nachlesen der Berechtigungen gab bei einer **Fehlantwort** eine leere
   Menge zurück — und leer heißt für den Aufrufer „nichts eingeschaltet".
   „Konnte ich nicht lesen" und „ist nicht da" sahen gleich aus.
2. Bei den Käufen habe ich die **Existenz** geprüft, nicht den Zustand. Alle
   fünf standen in der Liste und keiner wurde ausgeliefert.
3. Das Prüfbild **existiert**, sobald es reserviert ist. Ob die Bytes ankamen
   und die Maße gelten, sagt `assetDeliveryState` — ein Bild in `FAILED` ist
   vorhanden und zählt trotzdem nicht.

Und ein viertes Mal, diesmal in der Diagnose selbst: Drei Abfragen kamen mit
`400 — nicht lesbar` zurück und sahen aus wie eine Auskunft von Apple. Es war
ein Fehler in meiner Abfrage — ein `limit` an einem Einzelstück statt an einer
Liste. Ausgerechnet die zwei Felder, wegen derer die Aufstellung geschrieben
worden war.

Und ein fünftes Mal, im eigenen Programm — die teuerste Zeile der ganzen Suche:

```swift
if let geladen = try? await Product.products(for: kennungen) { … }
```

Dieses `try?` legt „der Store hat einen Fehler geworfen" und „der Store kennt
keine unserer Kennungen" unter einen Wert. Beides endet in einer leeren Liste,
und die Oberfläche sagte dazu einen Satz, den niemand geprüft hatte. Drei Tage
lang wurde überall gesucht, nur nicht an der Stelle, die die Antwort hatte.

> **Jedes Nachlesen muss zwei Fragen stellen: Ist es da, und wirkt es?** Und
> zwei Sachverhalte gehören nie unter einen Wert. Auch nicht „ich konnte nicht
> fragen" und „die Gegenseite sagt nein": Ein Fehler auf der eigenen Seite darf
> nie wie eine Antwort der Gegenseite aussehen.

### Ein Werkzeug, das „FAILED" schreibt und 0 zurückgibt

`xcrun altool --upload-app` meldet einen abgelehnten Bau so:

    UPLOAD FAILED with 1 error
    Validation failed (409) Invalid bundle. …

— und beendet sich mit **Rückgabewert 0**. Der Schritt wird grün, der Lauf wird
grün, und beim Gegenüber kommt nichts an. Zwei Bauten und zwei gemietete Macs
sind so vergangen, während die Suche in die falsche Richtung lief: „die
Gegenseite ist langsam" statt „es wurde nie abgeschickt". Der Grund stand die
ganze Zeit wörtlich im Protokoll, zwei Zeilen über dem Häkchen.

> **Bei einem Werkzeug, dessen Erfolg man nicht selbst nachprüfen kann, wird die
> Ausgabe gelesen — nicht der Rückgabewert geglaubt.** Ausgabe in eine Datei,
> auf die bekannte Fehlerzeile prüfen, und zusätzlich auf die
> **Erfolgsbestätigung**: Fehlt sie, ist das mindestens eine Warnung. Ein
> Rückgabewert ist eine Behauptung des Werkzeugs über sich selbst.

Zwei Dinge, die den Fall überhaupt sichtbar gemacht haben, beide aus demselben
Vormittag: die Unterscheidung „nicht in der Liste" gegen „noch in Verarbeitung"
(sonst hätte man weiter gewartet), und eine Untergrenze beim Ausliefern (sonst
wäre der vorherige, schlechtere Stand hinausgegangen). **Eine Sicherung zeigt
ihren Wert nicht dann, wenn sie greift, sondern wenn eine zweite danebensteht.**

### Ein grüner Lauf, der seine Aufgabe nicht erledigt hat, wird geglaubt

Ein Ablauf, dessen einzige Aufgabe es war, einen Text an einen Bau zu hängen,
lief an einem Vormittag zweimal durch und meldete beide Male Erfolg. Beim ersten
Mal hatte er den Text an den **vorigen** Bau gehängt — ohne Nummer nimmt er den
neuesten, den die Gegenseite kennt, und der gemeinte stand dort noch nicht.
Beim zweiten Mal, gezielt mit Nummer, endete er mit „ist noch in Verarbeitung"
und einem Rückgabewert von null.

Ergebnis: Der neue Bau hatte keine Auskunft, der alte hatte seine zweimal, und
in der Übersicht stand zweimal grün.

> **Wer ein Ergebnis nicht erreicht hat, meldet das rot — auch wenn niemand
> etwas falsch gemacht hat.** „Die Gegenseite war noch nicht so weit" ist ein
> Grund, kein Erfolg. Grün heißt: Die Aufgabe ist erledigt.

Zwei Regeln, die daraus folgen und beide billig sind:

- **Ob ein Ausbleiben ein Fehlschlag ist, hängt an der Aufgabe des Laufs, nicht
  am Ereignis.** Derselbe Zustand — Bau noch in Verarbeitung — ist im
  Upload-Lauf ein Hinweis und im Nachtrag-Lauf ein Fehler. Ein Schalter in der
  Umgebung trennt das sauber; dieselbe Sache zweimal zu programmieren nicht.
- **Eine Vorgabe wie „nimm den neuesten" sagt laut, was sie genommen hat.**
  Still das Falsche zu treffen ist teurer als eine Warnung zu viel — besonders
  dann, wenn das Richtige gerade fehlt und deshalb etwas anderes an seine
  Stelle rutscht.

### Ein Zugang, der abläuft, gehört erneuert — nicht einmal geholt

Ein Bau lag hochgeladen bei Apple, und der Schritt danach scheiterte:

    401 NOT_AUTHORIZED — Provide a properly configured and signed bearer
    token, and make sure that it has not expired.

Dieselben Zugangsdaten hatten im selben Lauf drei Minuten vorher noch Profile
angelegt. Die Ursache war eine Rechnung, die nicht aufging und deren beide
Hälften weit auseinander standen: Der Zugang wurde für **900** Sekunden
signiert, die Warteschleife auf denselben Bau lief bis zu **1200**. Der Kopf
entstand einmal im Konstruktor und wurde danach zwanzig Minuten weiterbenutzt.

Zweiunddreißig Bauten lang ist das nie aufgefallen, weil die Gegenseite immer
schneller war als die Frist.

> **Wo eine Gültigkeit auf eine Wartezeit trifft, prüft man beide Zahlen
> gegeneinander — und verlässt sich dann auf keine von beiden.** Ein Zugang
> wird beim Benutzen erneuert, nicht beim Anlegen geholt. Neu zu signieren
> kostet Mikrosekunden; ein abgelaufener Zugang kostet den ganzen Lauf, und
> zwar an seinem teuersten Ende, nachdem die Arbeit schon getan ist.

Der verräterische Zuschnitt: **Der Fehler tritt weit nach dem Start auf, und
frühere Schritte mit denselben Zugangsdaten waren grün.** Wer in dieser Lage
den Schlüssel, die Rolle oder die Rechte prüft, sucht am falschen Ort — die
haben alle funktioniert. Nachzusehen ist, wie alt das Ticket war.

### Eine Zeitgrenze wird gegen den schlechtesten Lauf gesetzt, nicht gegen den mittleren

Ein Auftrag auf einem gemieteten Mac wurde nach 76 Minuten abgebrochen —
mitten im letzten Prüfschritt, nach dem Bau und beiden Bildersätzen, also nach
der teuersten Stunde und ohne jedes Ergebnis. Die Grenze war auf 75 Minuten
gesetzt, mit der Begründung „rund 52 Minuten plus Puffer".

Nachgemessen an drei Läufen schwankte derselbe Auftrag zwischen 55 und über 76
Minuten — Faktor zwei, bei unverändertem Inhalt. Der Lauf davor kam mit zwei
Minuten Abstand durch; das war kein Spielraum, das war Glück.

> **Eine Zeitgrenze soll einen Hänger abfangen, nicht einen langsamen Tag.**
> Sie gehört deshalb weit über den schlechtesten *gemessenen* Lauf gesetzt und
> nicht knapp über den mittleren geschätzten. Trifft sie den Lauf selbst,
> kostet sie genau das, wovor sie schützen soll — und schlimmer: Sie meldet
> „cancelled", also weder grün noch rot, und die nächste Sitzung liest daraus
> einen Fehler, den es nicht gab.

Der bessere Ausweg, wenn ein Auftrag zwei Geräte nacheinander abarbeitet: ihn
in zwei nebeneinander laufende Aufträge trennen. Halbe Wartezeit, und jede
Familie ist für sich beantwortbar. Aber **nicht mitten in eine Fehlersuche
hinein** — erst die Grenze hochsetzen, damit der laufende Versuch überhaupt ein
Ergebnis liefert, und den Umbau danach.

### Ein Zeitplan bei GitHub ist keine Zusage

Ein Ablauf mit `schedule: cron: "23 * * * *"` lag ab 12:12 UTC auf dem
Hauptzweig. Bis 18:26 hätte er sechsmal feuern müssen. Gefeuert hat er
**einmal**, um 16:47 — nicht zur Minute, nicht zur Stunde, und danach wieder
nicht. GitHub reiht geplante Läufe bei Last ein und lässt sie aus; in einem
Depot, in dem wenig los ist, sind Verzögerungen von Stunden normal und
ausgelassene Fenster ebenfalls.

Der Fehler daraus war nicht der Ablauf, sondern **meine Aussage darüber**. Um
16:13 standen null Läufe da, und ich habe dem Gründer gemeldet, der Ablauf
feuere nicht. Eine halbe Stunde später hatte er gefeuert. Aus „bisher nicht"
war „tut es nicht" geworden — dieselbe Verwechslung wie überall sonst in dieser
Liste, nur mit der Uhr statt mit einer Schnittstelle.

> **Ein ausgebliebener Lauf ist kein Befund, sondern ein fehlender.** Für eine
> Aussage über einen Zeitplan braucht es mehrere Fenster, und selbst dann heißt
> das Ergebnis „unzuverlässig", nicht „kaputt".

Die Folge fürs Bauen: Ein Zeitplan taugt für Dinge, die auch drei Stunden
später noch richtig sind. Alles, was zu einem **Zeitpunkt** geschehen muss,
bekommt zusätzlich `workflow_dispatch` und einen Satz in der Anleitung, dass am
Tag X von Hand ausgelöst und **nachgesehen** wird.

### Ein Push aus einem Ablauf löst keinen zweiten Ablauf aus

Absicht von GitHub, damit sich Abläufe nicht gegenseitig im Kreis anstoßen: Was
mit dem `GITHUB_TOKEN` gepusht wird, feuert keinen `on: push`. Wer die Folge
trotzdem braucht, stößt den zweiten Ablauf ausdrücklich an — und **das** braucht
`permissions: actions: write`. Ohne die Zeile antwortet GitHub mit

```
403 Resource not accessible by integration
```

Bei uns hat das die Freigabe im App Store einen halben Tag lang verdeckt: Der
Ablauf legte das Abzeichen auf der Website richtig um und pushte, der
Veröffentlichungslauf wurde nie angestoßen. Die App stand im Laden, die eigene
Seite sagte „Bald im App Store" — genau der Zustand, gegen den es diesen Ablauf
gibt.

> **Ein Lauf, dessen sichtbares Ergebnis stimmt, wird für erfolgreich gehalten.**
> Der Commit war da, also war die Sache erledigt — dass der Lauf danach rot
> wurde, hat niemand angesehen. Ein Ablauf, der etwas nach außen bringt, prüft
> deshalb am Ende das **Außen**: die Seite abrufen, nicht den Push zählen.

Und die Bedingung des letzten Schritts hängt an der **Tat**, nicht am Anlass.
Stand dort „wenn die App im Laden ist", stößt der Stundenplan von der Freigabe
an jede Stunde eine Veröffentlichung an, die nichts ändert. Richtig ist „wenn
dieser Lauf gerade etwas umgelegt hat".

### Eine Warnung, die bei jedem Lauf dasteht, ist keine Warnung mehr

Ein Bau meldete seit dem ersten Mal:

```
::warning::Die Berechtigungen stehen noch nicht vollständig. Der Bau fährt
ohne sie — die App läuft, nur Widget und Abgleich bleiben aus.
```

Das war eine bewusste Entscheidung und zum Zeitpunkt der Entscheidung richtig:
Die Eigennutzung war wichtiger als der Abgleich. Der Lauf endete grün, die
Zeile stand unter zwölfhundert anderen, und sie stand dort **jedes Mal**.

Zwei Bauten später ging die App in den Laden — mit einer Beschreibung, die das
Widget bewirbt, und einer Kaufseite, die den Abgleich als kostenlos nennt.
Beides konnte der ausgelieferte Bau nicht. Aufgefallen ist es nicht durch eine
Prüfung, sondern durch eine beiläufige Frage vier Wochen später.

> Der Anlass einer Warnung wechselt irgendwann die Bedeutung, die Warnung
> nicht. **Wer einen bewussten Kompromiss als Warnung schreibt, notiert dazu,
> wann er aufhört, einer zu sein** — und macht sie an dem Tag zum Fehler. Bei
> uns: Vor dem Store fährt der Bau ohne Berechtigungen, seit dem Store hält er
> an, und ein Haken beim Start lässt es trotzdem zu.

**Und dann ist die Beförderung selbst danebengegangen.** Der neue Torwächter
hing an einem `bereit=ja`, das nie herauskommen konnte: Zwei der geprüften
Dinge — eine App-Gruppe und ein iCloud-Behälter — gibt es in Apples
Schnittstelle überhaupt nicht, jeder Pfad darauf antwortet 404. Der Code
zählte das als „fehlt". Solange es eine Warnung war, fiel es zwanzig Bauten
lang nicht auf; als Torwächter sperrte es sofort jeden Bau aus, auch nachdem
beide Kennungen wirklich angelegt waren.

> **Wer eine Warnung zum Fehler befördert, prüft zuerst, ob ihr Signal
> überhaupt umschlagen kann.** Ein Zustand, der nie eintritt, ist von einem,
> der zu Recht nicht eintritt, im Protokoll nicht zu unterscheiden.

Die Bauregel daraus: **„fehlt" und „nicht prüfbar" sind zwei Listen, nicht
eine.** Nur die erste darf gegen ein Ergebnis zählen. Und wo die Gegenseite
keine Auskunft gibt, ist die Probe die Handlung selbst — hier das Signieren,
das ohne die Kennungen an einem unpassenden Profil scheitert.

### Eine Kennung anzulegen ist nicht, sie zuzuordnen

Der nächste Bau kam bis zum Signieren und blieb dort stehen:

```
error: Provisioning profile "… App Store" doesn't match the entitlements
file's values for the com.apple.developer.icloud-container-identifiers and
com.apple.security.application-groups entitlements.
```

Die App-Gruppe und der iCloud-Behälter waren angelegt. Sie hingen nur nicht an
der App-ID — und ein Verteilprofil trägt ausschließlich, was die App-ID trägt.
Im Portal sind das zwei getrennte Handgriffe an zwei verschiedenen Stellen, und
der zweite sieht aus wie eine Wiederholung des ersten.

> **Bei Apple hat fast alles zwei Schritte: den Gegenstand erzeugen und ihn
> dort eintragen, wo er wirken soll.** Wer nur den ersten tut, bekommt keine
> Fehlermeldung — sondern eine Meldung an ganz anderer Stelle, zwanzig Minuten
> später.

**Verschärfend kommt hinzu, dass die Oberfläche den zweiten Schritt als getan
ausweist.** Das Häkchen an der Fähigkeit setzt das Einrichtungsskript selbst,
über die Schnittstelle. Wer danach die Kennung im Portal öffnet, sieht eine
angehakte Zeile — und die Liste dahinter, die sagt **welche** Gruppe und
**welcher** Behälter, ist leer und hinter einem zweiten Knopf versteckt. Der
Gründer hat den Schritt zweimal für erledigt gehalten, völlig zu Recht.

> Wo ein Skript die halbe Einrichtung übernimmt, beschreibt die Anleitung nicht
> nur den Rest, sondern auch **woran man den Rest erkennt** — sonst sieht
> „halb" wie „ganz" aus.

Dasselbe Muster ist in diesem Projekt schon dreimal aufgetreten: Der Kauf
existiert und hängt nicht an der Fassung; der Bau ist hochgeladen und hängt
nicht an der Fassung; die Preisstufe existiert und ist nicht gewählt.

Und der Ablauf sagt das jetzt dazu: Er schreibt das Bauprotokoll mit und hängt
bei genau dieser Meldung die Handgriffe an. Dabei die Falle, die fast einen
grünen Lauf ohne Bau erzeugt hätte: **`befehl | tee` gibt den Rückgabewert von
`tee` zurück, nicht den des Befehls.** Ohne `${PIPESTATUS[0]}` gilt ein
gescheiterter Bau als gelungen.

Die zweite Hälfte der Lehre: **Was ein Ablauf nicht setzen kann, gehört in die
Übergabe, nicht nur ins Protokoll.** Apple bietet für App-Gruppe und
iCloud-Container keine Schnittstelle (404) — das ist kein Fehler, sondern eine
Handarbeit, die jemand einmal tun muss. Sie stand in keiner Liste, die jemand
liest, und wartete deshalb vier Wochen.

### CloudKit hat zwei Umgebungen, und die des Ladens wächst nicht von selbst

Berechtigung, Behälter und App-ID standen, der Bau lief durch, und der Abgleich
über iCloud tat im Laden trotzdem nichts. Gemeldet hat es ein Käufer, zwei
Monate nach dem Start: „Ich sehe die Daten nur auf einem Gerät.“

**Ein Gerätebau mit Entwicklungsprofil spricht mit der Entwicklungsumgebung von
CloudKit, TestFlight und der Laden mit der Produktionsumgebung.** In der
Entwicklungsumgebung legt CloudKit Datensatztypen beim ersten Speichern selbst
an. In der Produktion nie: Dort lehnt es jedes Hochladen ab, dessen Typ es
nicht kennt. Die Typen kommen nur in der CloudKit-Konsole hinüber, mit „Deploy
Schema Changes“, angemeldet mit der Apple-ID des Kontos. Eine Schnittstelle
dafür gibt es nicht.

SwiftData meldet den Fehlschlag nirgends sichtbar. Der Speicher öffnet, lokal
wird gesichert, und der Abgleich scheitert im Hintergrund. Von außen sieht eine
App ohne Abgleich genauso aus wie eine mit.

> **Vor der ersten Fassung mit CloudKit, und nach jeder Änderung am Modell:**
> Schema in der Entwicklung anlegen (`initializeCloudKitSchema()` über
> `NSManagedObjectModel.makeManagedObjectModel(for:)`, im Debug-Bau), dann in
> der Konsole übertragen. Hier: `scripts/cloudkit-schema.sh`. Und geprüft wird
> der Abgleich mit **zwei Geräten und einem Bau aus TestFlight**, nie mit einem
> Bau vom Kabel, denn der redet mit der anderen Umgebung.

### Ein Schlüssel hat eine Rolle, und nicht jede Auskunft hängt an derselben

Derselbe Schlüssel, der bei Apple die App anlegt, Käufe pflegt, Bilder hochlädt
und einreicht, bekommt auf jede Anfrage nach den Analytics-Berichten

```
403 FORBIDDEN_ERROR — The API key in use does not allow this request
```

Es liegt also nicht an der App, nicht an der Fassung und nicht am Pfad, sondern
an der **Rolle** des Schlüssels. Wer eine neue Ecke der Schnittstelle anfasst,
rechnet damit als Erstes — und zwar bevor er anfängt, den Aufruf zu debuggen.

> **Ein 403 auf einen Pfad, an dem sicher etwas hängt, ist eine Auskunft über
> den Schlüssel, nicht über die Sache.** Steht schon weiter oben in dieser
> Datei; hier ist die Stelle, an der es zum zweiten Mal zugeschlagen hat.

**Und der eigentliche Fehler war meiner.** Das Skript sammelte die 403er ein,
druckte sie brav ins Protokoll — und schloss mit „Noch keine Zahlen … Kein
Grund, hier etwas zu reparieren." Grüner Lauf, falsche Aussage, in derselben
Stunde geschrieben, in der ich die Regel dazu aufgeschrieben hatte.

Daraus die Bauregel: **„nichts gefunden" braucht zwei Ausgänge.** Einen für
„die Gegenseite hat geantwortet und hatte nichts", einen für „die Gegenseite
hat nicht geantwortet". Der zweite ist ein Fehler, kein Ergebnis, und ein
Aufrufmantel, der jeden Fehlschlag mitzählt, kostet fünf Zeilen.

### „Vorhanden" ist auch nicht „richtig"

Die Stufe nach „vorhanden ist nicht wirkt", und sie kostet mehr, weil nichts
rot wird. Ein Einrichtungslauf las nach, **ob** ein Preisplan existiert, und
meldete „Preis stand schon". Als die Preise geändert wurden, lief er grün durch
und änderte nichts: Bei Apple standen die alten Beträge, in der App die neuen.
Aufgefallen wäre es einem Käufer, der einen anderen Preis sieht als
angeschrieben.

> Ein Nachlesen, das nur die **Existenz** prüft, macht jede spätere Änderung
> unsichtbar. Verglichen wird der **Wert** — und wenn er abweicht, wird er
> gesetzt und das im Protokoll benannt: „war X, soll Y sein, wird geändert."

Erkennungsmerkmal: Steht im Code `if vorhanden: return`, gehört daneben die
Frage, was passiert, wenn sich der Sollwert ändert.

### Eine vollständige Liste beweist nur, dass alle Punkte darauf abgehakt sind

Die dritte Stufe, und die stillste: Der Lauf meldete „15 steht, 0 offen". Was
fehlte, war der Hinweistext an die Prüfung — er stand im Dokument, wurde nie
übertragen und **stand auch auf keiner Liste**. Keine rote Zeile, kein Einwand,
niemand hat ihn vermisst. Eine Prüfliste sagt nichts über das, was nicht auf
ihr steht.

Zwei Dinge helfen, und beide kosten Minuten:

1. **Von der Gegenseite her zählen.** Nicht die eigene Liste durchgehen,
   sondern das fremde Formular: Welche Felder gibt es dort, und welche davon
   berührt der Lauf? Was er nicht anfasst, gehört auf die Liste oder ausdrücklich
   in ein „braucht einen Menschen".
2. **Jeder Text im Dokument braucht einen Abnehmer.** Steht ein Block da, den
   kein Aufruf liest, ist er Deko. Ein Test, der jede Überschrift mit einem
   Codeblock einmal abfragt, findet das in Sekunden.

Der Nachschlag: Der Leser fand die Überschrift gar nicht — er suchte nur nach
`###`, dieser eine Block stand unter `##` mit einer Nummer davor. Und er gab
dann keinen Fehler zurück, sondern **einen leeren Text**. Ein Sucher, der bei
Misserfolg etwas Harmloses liefert statt zu lärmen, verschiebt den Fehler
dorthin, wo ihn niemand mehr mit ihm in Verbindung bringt.

### Ein Punkt auf der Liste, der drei Dinge zusammenfasst, lügt über zwei davon

„Kontakt für die Prüfung — Name, Telefon, E-Mail" stand als **ein** offener
Punkt. Zwei der drei Angaben waren längst bekannt und standen im Impressum; nur
die Telefonnummer fehlte. Die Zeile war formal richtig und in der Wirkung
falsch: Wer sie las, hielt den ganzen Block für ungeklärt und fragte nach
allem, statt nach dem einen.

> Ein Punkt, der mehrere Felder bündelt, ist erst dann erledigt, wenn das
> letzte davon steht — und meldet bis dahin die anderen als offen mit. Ein Feld,
> ein Punkt.

Das gilt besonders für die Grenze zwischen „hole ich selbst" und „braucht einen
Menschen": Sie verläuft fast nie an einer Gruppe, sondern mitten hindurch.

**Und die Gegenprobe, eine Stunde später kassiert:** Die Aufteilung ist nur
richtig, wenn die Gegenseite die Felder auch einzeln annimmt. Apple nahm Name
und E-Mail ohne Telefonnummer **gar nicht** — „You must provide a value for the
attribute 'contactPhone'". Drei getrennte Zeilen hätten zwei davon als erledigt
gemeldet, während bei Apple nichts stand.

> Die Aufteilung folgt der **Annahme drüben**, nicht der Zählung hier. Wo ein
> Formular nur ganz annimmt, ist ein Punkt richtig — und er nennt, welches
> einzelne Feld ihn aufhält.

### Zwei Felder mit fast demselben Namen, und eines davon ist öffentlich

Apple fragt zweimal nach Kontaktangaben, und die Antworten gehen an
entgegengesetzte Orte:

| Feld | Wer sieht es |
|---|---|
| App Review Information (`appStoreReviewDetail`) | nur der Prüfer bei Apple |
| Händlerangaben nach dem Digitale-Dienste-Gesetz | **öffentlich** auf der Produktseite in der EU |

Beide wollen Name, Telefon und E-Mail. Wer sie für dasselbe hält, gibt eine
private Nummer in ein Feld, das sie veröffentlicht — und merkt es erst, wenn
sie im Laden steht.

> Bei jeder Angabe über eine Person **vor** dem Eintragen fragen, wo sie
> herauskommt. Bei einer Plattform ist „an wen geht das" eine andere Frage als
> „wo trage ich das ein", und die Antwort steht selten neben dem Feld.

Der zweite Punkt hat noch eine Eigenschaft, die ihn gefährlich macht: **Die
Schnittstelle kennt ihn nicht.** Der Prüflauf, der sonst alles nachsieht, wird
ihn nie melden — weder grün noch rot. Was kein Skript sehen kann, gehört
ausdrücklich in die Liste für Menschen, mit dem Satz dazu, warum es dort steht.

### Eine Prüfung, die anschlägt, hat meistens recht — auch gegen den Auftrag

Aus einer kostenlosen Funktion eine kostenpflichtige zu machen, ließ drei
Prüfungen fallen. Der erste Reflex ist, sie anzupassen, weil ja die Änderung
gewollt war. Bei einer davon war das richtig, bei zweien nicht:

| Was fiel | Was stimmte nicht |
|---|---|
| Preis muss über 0,99 € liegen | Die **Prüfung**. Der Preis war eine Entscheidung, die Grenze eine Vermutung |
| Bündel zählt mehr Zeilen auf als erlaubt | Die **Prüfung**, aber nur fürs Bündel — es nennt, was es ersetzt, und das ist keine Wahl |
| Titel enthält das Wort „Ablesung" | Der **Titel**. Die Prüfung wachte darüber, dass Ablesungen nie verkauft werden, und der Titel las sich genau so |

> Vor jeder Anpassung einer gefallenen Prüfung: **Was verteidigt sie?** Steht
> dahinter ein Prinzip, wird der Code geändert. Steht dahinter eine Zahl aus
> einer alten Lage, wird die Prüfung geändert — mit einem Kommentar, der die
> neue Lage nennt.

Was dabei außerdem auffiel: Eine Zusage und eine Sperre über derselben Sache
sind der Fehler, den niemand bemerkt, weil **beide Stellen für sich stimmen**.
Die Liste „dauerhaft kostenlos" und die Liste der Käufe standen einen Commit
lang beide richtig da und widersprachen einander. Dagegen hilft nur eine
Prüfung, die beide Listen gegeneinander hält.

### Zwei Formulare bei Apple, an die kein Schlüssel kommt

Die Schnittstelle deckt fast alles ab — Texte, Bilder, Preise, Käufe,
Altersfreigabe, Kontakt, Bau, Einreichung. **Zwei Dinge nicht**, und beide sind
harte Sperren vor der ersten Einreichung:

| Was | Wo | Über die Schnittstelle |
|---|---|---|
| Datenschutz-Fragebogen („Welche Daten erfasst die App?") | App Store → App-Datenschutz | acht Pfade probiert, acht „does not exist" |
| Händlerstatus nach dem Digitale-Dienste-Gesetz | Business → Agreements → Compliance | drei Pfade probiert, drei „does not exist" |

**Der Fragebogen ist nicht die Datenschutz-URL.** Die URL steht am App-Eintrag,
lässt sich setzen und war bei uns seit Tagen gesetzt — sie hat mit dem
Fragebogen nichts zu tun außer dem Namen. Wer „Datenschutz: steht" auf seiner
Liste hat, hat womöglich nur die Hälfte.

**Und die beiden sind nicht gleich teuer.** Diese Zeile stand hier als „sie
kosten fünf Minuten und blockieren sonst am Ende einen Tag". Das gilt für den
Fragebogen. Für den Händlerstatus ist es falsch, und zwar gemessen:

| | Ausfüllen | Bis es gilt |
|---|---|---|
| Datenschutz-Fragebogen | fünf Minuten | sofort |
| Händlerstatus (DSA) | fünf Minuten | **Apple prüft. Bei uns über drei Tage** |

Am 27. August eingetragen, am 30. August immer noch „In Prüfung" — während
Bau, Store-Texte, Bilder, Käufe und Länder seit zwei Tagen vollständig
dastanden. Der Starttermin des Gründers ist daran verstrichen, und es gab
nichts zu beheben: Die Verzögerung liegt vollständig bei Apple.

> **Der Händlerstatus wird als Erstes eingetragen, nicht als Letztes — und
> zwar Wochen vor dem geplanten Start.** Er ist der einzige Punkt der ganzen
> Auslieferung, den man nicht durch Arbeit beschleunigen kann. Alles andere
> lässt sich an dem Tag noch bauen, an dem es auffällt; dieser eine nicht.

Der Fragebogen bleibt der Fünf-Minuten-Fall — aber auch er **zuerst**, bevor
irgendetwas automatisiert wird.

Woran man in der Oberfläche erkennt, ob er es ist: Unter *Agreements →
Compliance* steht je Verordnung eine Zeile mit Status. Steht dort bei „Gesetz
über digitale Dienste" **In Prüfung** statt **Aktiviert**, ist das die Sperre —
und es ist die einzige Stelle, an der sie sichtbar wird.

Und die Meldung, an der es hängt, nennt keines von beidem:

    appStoreVersions with id '…' is not in valid state.
    This resource cannot be reviewed, please check associated errors to see why.

Die „associated errors" stehen **nur in der Oberfläche**, als rote Punkte neben
den Feldern. Über die Schnittstelle sind sie nicht abrufbar. Wer nur die
Schnittstelle hat, rät — und genau das hat hier drei Versuche gekostet.

### Nie nach einem Feld sortieren, das bei den Gesuchten leer ist

Ein Einreichungsskript fragte Apple nach vorhandenen Einreichungen — mit
`sort=-submittedDate`. Eine Einreichung, die noch **nicht abgeschickt** ist, hat
kein Absendedatum; genau die also, nach denen gesucht wurde. Apple lieferte sie
nicht aus, das Skript hielt die Bahn für frei, legte eine zweite an, und der
Fehlschlag kam mit einer Meldung über die **Fassung**:

    appStoreVersions with id '…' is not in valid state.

**Der Grund war ein anderer, und das gehört dazu:** Ich hielt die doppelte
Einreichung für die Ursache, räumte auf, und derselbe Fehler kam an einer
nachweislich leeren wieder. Die Sortierung war trotzdem ein echter Fehler — nur
eben nicht *der* Fehler. Eine gefundene Ursache, die den Befund erklärt, ist
noch nicht die Ursache; erst der Gegentest zeigt es.

> Ein `sort` ist ein stiller Filter. Vor jedem Sortierfeld die Frage: Ist es
> bei dem Datensatz gefüllt, den ich finden **will** — oder gerade bei dem
> nicht?

Dieselbe Runde brachte noch zwei Verwandte davon zutage:

- **Ein Zustandsname, der etwas anderes heißt, als er klingt.**
  `READY_FOR_REVIEW` bedeutet „angelegt und bereit zum Abschicken", nicht „bei
  der Prüfung". Er stand in der Liste der Zustände, bei denen das Skript nichts
  tut — und hätte damit jede zweite Einreichung verhindert.
- **Ein Fehlschlag, der eine Leiche hinterlässt.** Die angelegte Einreichung
  blieb leer stehen und sah für jeden späteren Lauf aus wie eine laufende. Wer
  in einem fremden System etwas anlegt und danach scheitert, räumt es weg —
  sonst wird die Sperre gegen ein Versehen selbst zur Sperre.

### Ein unbekannter Name ist nicht immer ein Fehler — manchmal nur ein Rückfall

`var(--bg)` stand im Stil eines Knopfes, und die Datei kannte nur `--ground`,
`--raised` und `--surface`. Der Browser meldet das **nicht**: Ein `var()` auf
einen unbekannten Namen fällt auf den geerbten Wert zurück. Im dunklen
Erscheinungsbild war das fast dasselbe Weiß wie der Hintergrund — auf dem
Telefon des Gründers stand ein leerer grauer Kasten, und keine der 393
Prüfungen sah etwas. Der Text war da, nur unsichtbar.

> Wo eine Sprache einen unbekannten Namen **still** auflöst statt abzubrechen,
> gehört eine Prüfung daneben, die die Namen gegeneinander hält. Zehn Zeilen:
> alle Definitionen sammeln, alle Verwendungen sammeln, die Differenz melden.

Dieselbe Form auch anderswo: Umgebungsvariablen, die leer statt undefiniert
sind; Wörterbuchzugriffe mit Vorgabewert; Vorlagen, die einen fehlenden
Platzhalter als leere Zeichenkette einsetzen.

### Der Einwand der Gegenseite nennt oft das Feld — dann wird gelesen, nicht geraten

Zwei Ablehnungen beim ersten Eintragen der Store-Daten:

```
Unexpected json type provided for attribute 'messagingAndChat'.
Expected a BOOLEAN but got STRING

Attribute 'whatsNew' cannot be edited at this time
```

Beides ließe sich mit abgetippten Listen erschlagen: welche Felder
Wahrheitswerte sind, und dass die **erste** Fassung keine Versionshinweise
annimmt. Solche Listen veralten still — die Gegenseite ändert Feldnamen, und
niemand merkt es, bis ein Lauf rot wird.

> Nennt der Fehler das Feld, **beantwortet der Aufruf ihn**: falscher Typ →
> umdrehen, nicht änderbar → weglassen und den Rest trotzdem eintragen. Das
> überlebt jede Umbenennung, die eine Liste nicht überlebt hätte.

Erkennungsmerkmal: Wo im Code eine Aufzählung von Feldnamen der Gegenseite
steht, gehört die Frage daneben, woher man wüsste, dass sie noch stimmt.

### Wer nur dort sucht, wo der Fehler auftritt, findet ihn nicht

Der Kauf war vollständig, fünfmal. Die Ursache saß eine Ebene höher, an der
App, nach der niemand gefragt hatte. Dieselbe Form wie beim Prüfbild und beim
Profil, das der Bau nicht bekam:

> Bei jedem Fehlschlag mitfragen, **worin** das Fehlgeschlagene steckt — und ob
> das seinerseits vollständig ist.

Dieselbe Regel greift beim Signieren: Erst wenn die App-ID **noch einmal
abgefragt** wurde und alles steht, darf der Bau die Berechtigungsdateien
anziehen. Ein Bau, der auf einer Vermutung signiert, scheitert zwanzig Minuten
später an einer Meldung, die den Grund nicht nennt.

### Eine richtige Meldung mit einer falschen Ursache dahinter

Der Einreichungslauf meldete fünfmal „Bild liegt nicht im Zweig". Die Meldung
war wahr — an der Stelle, an der er nachsah, lag nichts. Nur lag es woanders:
`tar -x --strip-components=1` schneidet die erste Pfadebene ab, und genau die
war der Ordner, um den es ging. Das Archiv führte `store/…`, gestrippt landete
alles direkt daneben, und `store/` blieb leer.

> Eine Meldung sagt, **wo** vergeblich gesucht wurde, nie **warum** dort nichts
> liegt. Bevor die Quelle verdächtigt wird, einmal auflisten, was am Zielort
> tatsächlich angekommen ist.

Zwei Minuten, die den Fehler sofort zeigen:

```bash
git archive origin/<zweig> <ordner> | tar -x -C /tmp/probe && find /tmp/probe
```

Und die Verallgemeinerung, die mehr trägt als der eine Schalter: **Jeder
Schritt, der Dateien von einem Ort zum anderen bringt, zählt danach und meldet
die Zahl.** Null ist dann eine Warnung an Ort und Stelle statt fünf Fehlzeilen
zwei Schritte später, die auf den falschen Verdächtigen zeigen.

### Zwei Zeitausschnitte, die einander nicht decken

Bisher entstand **jeder** gefundene Rechenfehler dadurch, dass ein Zeitraum,
den die Daten abdecken, gegen einen verglichen wurde, den sie nicht abdecken —
in fünf Verkleidungen: Hochrechnung, Vorjahresvergleich, Plausibilitätsprüfung,
Tabellensummen, Abschlagssaldo.

> Beide Seiten müssen denselben Zeitausschnitt beschreiben — und bei saisonalen
> Daten denselben Ausschnitt des Jahres.

Der Zwilling davon in der Oberfläche: **zwei verschiedene Register unter einer
Beschriftung.** Ein Oberflächentest fiel, weil der neueste Wert die Einspeisung
war und die Karte zu Recht unverändert blieb.

### Eine Rechnung, die `nil` zurückgibt, ist eine leere Stelle, die niemand meldet

Die Verbrauchsprognose gab `nil` zurück, sobald im laufenden Zeitraum noch
keine Ablesung lag — also bei jedem, der am Monatsende abliest, fast den ganzen
Monat. Die Oberfläche blendete die Zeile dann aus. Kein Test fiel, keine
Prüfung schlug an, und monatelang sah der Gründer „keinen wirklichen Forecast".
Dazu kam, dass die Übersicht die Hochrechnung nur als Abschlagsausblick zeigte,
also nur mit Abschlag **und** gekauften Preisen.

**Die Regel:** Für jede Rechnung, die „keine Antwort" kennt, aufschreiben,
**wann** sie das tut, und für jeden dieser Fälle entscheiden: Rückfall mit
Kennzeichnung (hier: aus dem Verbrauch bis zur letzten Ablesung, mit Datum),
oder ein sichtbarer Satz, was fehlt („ab der zweiten Ablesung"). Ein stilles
Ausblenden ist keine der beiden Möglichkeiten. Und für jeden Fall einen Test,
der den Rückfall verlangt — der fehlende Test war hier „erster Tag des Monats".

### „Es gibt keine Vorhersage" heißt oft: Sie steht woanders

Zweimal am selben Tag meldete der Gründer, die App sage nichts übers Jahr.
Beim zweiten Mal rechnete der Rechenkern längst; die Zahl stand auf der
Karte, im Verlauf aber nur, wenn „Jahr" eingestellt war. Wer beim Monat
schaut, sieht das Jahr nicht.

**Erst nachrechnen, dann umbauen.** Eine Probe mit den gemeldeten Daten (hier:
zwei Ablesungen, ein Monat auseinander, je Zählerart) zeigt in zwei Minuten,
ob die Rechnung fehlt oder die Anzeige. Dieselbe Probe im Entwurf fand dabei
nebenbei eine Abweichung zwischen App und Entwurf (54 statt 110 m³). Beide
Seiten mit denselben Eingaben durchzurechnen ist billiger als jede
Vermutung.

### Eine Zahl, die stimmt, unter einer Beschriftung, die einen Zustand behauptet

Über einem vergangenen Monat stand „≈ 9 m³ · aus 21 von 30 Tagen". Der
Gründer las das als Schätzung für einen offenen Monat und meldete es als
Fehler mit Vorrang. Die Rechnung war richtig: Wer erst am 10. abliest und dann
am 12. des Folgemonats, bekommt den Monatsrand zeitanteilig, wie bei jedem
Versorger. Die Tageszahl hatte aber zwei verschiedene Dinge zusammengefasst
(„noch offen" und „Rand anteilig"), und für den Leser sahen beide gleich aus.
Im selben Bildschirmfoto stand „10.–1. September", weil ein halboffener
Zeitraum am Ersten des Folgemonats endet und dieser Tag als letzter gedruckt
wurde.

**Die Regel:** Eine Beschriftung neben einer Zahl nennt den **Grund**, nicht
eine Kennzahl, aus der man den Grund erraten muss. Laufend, spät begonnen,
Rand anteilig und Rand fehlt noch sind vier Fälle mit vier Sätzen. Und jedes
Datum, das aus einem halboffenen Bereich kommt, vor dem Drucken fragen: Ist
das der letzte Tag, oder der erste danach? Geprüft wird beides im Entwurf mit
genau den Daten vom Bildschirmfoto, nicht mit den Beispieldaten, die immer
am Ersten ablesen.

### Eine Mail der Search Console ist meistens kein Fehler — aber nachmessen

„Seite mit Weiterleitung" und „noindex" klingen nach Problemen und sind es
fast nie: Google listet dort Umleitungen (`www.`, `http://`, alte Endungen)
und bewusst ausgeschlossene Seiten (Impressum, 404). Die erste Vermutung am
12. Oktober war trotzdem falsch: `.html` in Sitemap und `canonical` im
Repository. Ausgeliefert wurde längst ohne, weil `website-fertig.sh` umschreibt.
**Gemessen wird an der echten Seite**, mit einem kleinen Durchlauf über die
Sitemap: Status jeder Adresse, `canonical` gleich der eigenen, kein `noindex`
in der Sitemap, jeder interne Verweis 200.

Gefunden hat der Durchlauf dabei etwas anderes: **Cloudflares „Email
Obfuscation"** macht aus jedem `mailto:` einen Verweis auf
`/cdn-cgi/l/email-protection`, der für Crawler eine 404 ist und ohne
JavaScript keine Adresse zeigt. Im Impressum ist das mehr als ein
Schönheitsfehler. `<!--email_off-->…<!--/email_off-->` um die Adresse nimmt sie
aus.

### Ein Import ohne Einstellungen: was die Erkennung wirklich braucht

Gebaut für 1.5 („so benutzerfreundlich wie möglich"), mit Listen, wie sie
Menschen führen, nicht wie sie sein sollten. Was dabei teuer war:

- **Schwellen nicht zu streng.** Achtzig Prozent erkannte Werte je Spalte
  klang vorsichtig; eine einzige Zeile „im Urlaub" unter fünf reichte, damit
  gar nichts eingelesen wurde. Sechzig Prozent, und der Rest wird je Zeile
  gemeldet.
- **Gleicher Name ist kein Beweis.** Automatisch zugeordnet wird nur, was
  zwischen die vorhandenen Stände passt. Sonst landet eine Liste wegen „Strom"
  in einem Zähler mit viermal so hohen Ständen und macht dessen Reihe kaputt.
  Gefunden hat das der Klick-Dummy, nicht ein Test.
- **Regex je Zelle ist teuer.** `range(of:options:.regularExpression)`
  übersetzt den Ausdruck jedes Mal neu. Zehn Jahre täglicher Stände brauchten
  damit zwei Sekunden, mit Zeichenprüfungen 0,8 im Debug-Bau.
- **Foundation ist nicht überall gleich.** `String.Encoding.windowsCP1252` gibt
  es auf dem iPhone, unter Linux nicht. Selbst übersetzt (32 Zeichen Tabelle),
  prüft die Testreihe dasselbe, was das Telefon tut. Und `"³".isNumber` ist
  wahr: Für Ziffern nur ASCII nehmen.
- **Dieselben Tabellen in beiden Fassungen prüfen.** Der Klick-Dummy rechnet
  die Fälle aus `TableImportTests` noch einmal (Regel 2). Weicht eine Zahl ab,
  fällt es sofort auf.

### Grüne Tests, falsches Bild: das Bildschirmfoto ansehen

0.131.0 lief in der CI vollständig grün, und auf dem ersten Bildschirmfoto
standen trotzdem zwei Fehler: „Erwartet für 2,026" und zwei Grundlagen
übereinander, die sich widersprachen. Kein Test prüfte die Jahreszahl als
Text, und keiner hielt zwei Zeilen gegeneinander.

- **SwiftUI formatiert Ganzzahlen in `Text("… \(jahr)")`** mit
  Tausenderzeichen, weil das Literal ein übersetzbarer Schlüssel ist. Jahre
  gehören als `String(jahr)` oder per `Text(verbatim:)` hinein.
  `check-strings.py` sucht das Muster jetzt.
- **Nach jedem Lauf, der an der Oberfläche etwas ändert, das Bild aus dem
  Zweig `screenshots` öffnen** und lesen wie ein Nutzer. Das kostet eine
  Minute und findet, was keine Zusicherung abdeckt.

### Ein Knopf in einer zusammengefassten Zeile verliert seine Ansage

SwiftUI: Eine Zeile mit `.accessibilityElement(children: .combine)` und einem
`Button` darin liest VoiceOver nur mit dem Text vor, der **kein** Knopf ist.
Auf der Karte stand „Erwartet für 2026 ≈ 2.809 kWh“, vorgelesen wurde
„Erwartet für 2026“. Die Kennung wanderte dabei mit auf das zusammengefasste
Element, also las auch der Oberflächentest die falsche Beschriftung, und nur
deshalb fiel es auf.

**So geht es:** Die ganze Zeile in den `Button` legen und ihm selbst die
Ansage geben (`.accessibilityElement(children: .ignore)` plus
`.accessibilityLabel`). Das ≈ wird dabei als „ungefähr“ ausgeschrieben.

**Und die Reihenfolge war falsch:** Der TestFlight-Lauf war angestoßen, bevor
die CI durch war. Der Bau kam durch und hatte den Fehler. Erst grün, dann bauen.
Das steht in Regel 4 und gilt auch dann, wenn es eilt.

### Eine frische Cloud-Sitzung hat nicht, was die letzte hatte

Am 11. Oktober fehlten im neuen Container die Swift-Toolchain, `pyflakes` und
ein Playwright, das sich per `import` laden ließ. Drei Dinge, drei Umwege:

- **Swift**: Tarball von `download.swift.org` für die passende Ubuntu-Fassung,
  **Signatur prüfen** (`gpg --verify` gegen Apples Release-Schlüssel), nach
  `/opt/swift` entpacken. Dauert zwei Minuten.
- **`pyflakes`**: `pip3 install` landete bei einem anderen Python als dem, das
  `python3` aufruft (`/usr/local/bin` vor `/usr/bin`). Immer
  `python3 -m pip install` — dann stimmt das Ziel.
- **Playwright**: Nur global installiert, findet ein ES-Modul es nicht.
  `npm install --no-save playwright@<Fassung>` im Projekt. Eine Prüfung mit
  `require.resolve` meldet es trotzdem als vorhanden; geprüft wird mit
  `node --input-type=module -e "await import('playwright')"`, so wie es benutzt
  wird.

Und eine Prüfung, die vorher grün war, kann im neuen Container fallen, ohne dass
sich etwas geändert hat (hier: 6 px Überlauf bei 300 % Text, andere Schrift im
System). Erst auf dem committeten Stand nachmessen, dann beheben — nicht als
Folge der eigenen Änderung suchen.

### Zwei Zustände für eine Sache geraten aus dem Takt

Ein Blatt in SwiftUI stand über einem Schalter „ist es offen?" und daneben lag
in einer zweiten Merkstelle, **was** darauf stehen soll. Der Tipp schrieb beide
im selben Atemzug. Das Blatt ging mit dem Inhalt von vorher auf — sichtbar der
falsche Kauf. Ein Lauf auf einem gemieteten Mac, fünfundzwanzig Minuten.

> Ein Zustand kann nicht mit sich selbst aus dem Takt geraten, zwei können es
> immer. Das Blatt hängt am Gegenstand (`sheet(item:)`), nicht an einem Schalter
> daneben.

Es stand sogar eine Begründung dabei, warum es zwei sein müssten: Der Typ liege
im Rechenkern, und ihm eine Kennung anzuhängen hieße, eine Anforderung der
Oberfläche in die Domäne zu tragen. Sie trug nicht — `Identifiable` steht in der
Standardbibliothek, nicht in SwiftUI. **Eine Begründung, die im Code steht, ist
deshalb noch nicht geprüft.**

### Dieselbe Sache an zwei Orten läuft auseinander — jedes Mal

Drei Fälle an einem Nachmittag, alle mit derselben Form:

| Was doppelt stand | Was passierte |
|---|---|
| Welche Dateien ausgeliefert werden | Ein Weg entfernte die privaten Anleitungen, der andere hätte sie **ins Netz gestellt** |
| Die Version des Prüfbrowsers | Drei Orte, zwei Versionen, und einer installierte nur den Browser ohne das Paket — Lauf rot mit einer Meldung, die nach einem Fehler in der Prüfung aussah |
| Ein Schalter „Blatt offen" plus die Merkstelle, **was** darauf steht | Das Blatt ging mit dem Inhalt von vorher auf |
| Der Preis eines Kaufs: im Quelltext und auf zwei Seiten der Website | Ein Kauf wurde von 1,99 € auf 0,99 € gesenkt. Die Preisseite zog mit, die Hilfeseite nicht — und bot ihn **zwei Wochen lang öffentlich als kostenlos an** |

> Wo etwas zweimal steht, steht es früher oder später verschieden. Der Ausweg
> ist immer derselbe: **ein Ort**, an dem es steht, und alle rufen ihn auf.

Erkennungsmerkmal beim Schreiben: Wenn zwei Stellen denselben Satz enthalten —
eine Versionsnummer, eine Dateiliste, einen Pfad —, ist das keine Wiederholung,
sondern eine Verabredung ohne Vertrag.

**Und wenn sich der zweite Ort nicht abschaffen lässt?** Ein Preis muss auf
einer Verkaufsseite stehen; man kann dort nicht auf den Quelltext verweisen.
Dann tritt eine Prüfung an die Stelle des einen Ortes: Sie liest die Quelle und
hält den Text dagegen. Das ist kein Ersatz, sondern die zweitbeste Bauart — und
sie ist billig. Zwanzig Zeilen, die die Beträge aus einer Datei ziehen und im
sichtbaren Text der Seiten suchen, hätten diesen Fall am Tag seiner Entstehung
gemeldet.

### Prüfdaten sind kein Schaufenster, und eine Wortliste, die niemand zählt, gilt nicht

Zwei Befunde an einem Nachmittag, beide beim Ansehen der Store-Bilder:

- **Die Bilder im App Store kamen aus den Prüfdaten.** Dort ist ein Zähler mit
  Absicht seit Monaten überfällig, damit der Fällig-Zustand geprüft wird. Im
  Laden hieß das zweite Bild deshalb „Gas ist seit 105 Tagen nicht
  abgelesen", und das erste war ein leerer Ziffernblock. Jedes Bild war ein
  richtiger Beleg und ein schlechtes Verkaufsargument. **Die Regel:** Wer
  Bilder für den Laden braucht, baut einen eigenen Ausgangszustand dafür,
  neben den Prüfdaten und nicht an ihrer Stelle, und setzt die Bilder mit
  Überschrift aus einem Skript, damit sie bei jeder Oberflächenänderung neu
  entstehen.
- **„Zählwerk" stand an fünf Stellen in der Oberfläche**, obwohl es seit
  August auf der Liste der verbotenen Wörter in `CLAUDE.md` steht. Die Liste
  hat niemand gezählt. Dieselbe Lehre wie bei den Gedankenstrichen auf der
  Website: **Eine Regel über Wörter wird erst befolgt, wenn ein Skript sie
  zählt.** Zwanzig Zeilen, die jede Zeichenkette außerhalb von Kommentaren und
  Einfügungen gegen die Liste halten.

### Der Tokenverbrauch kommt von der Länge der Sitzung, nicht von den Anweisungen

Der Gründer hatte das Gefühl, mehr Token zu verbrauchen. Die erste Vermutung
waren die langen Anweisungsdateien und der 150 KB große Baukasten. **Gemessen
(`scripts/token-bericht.py`, aus dem Sitzungsprotokoll) war es etwas anderes:**
eine Sitzung über 13 Tage und 990 Antworten, im Schnitt 411 000 Token
Kontext. Jede Antwort liest den ganzen Kontext neu (58 bis 67 % der Kosten),
und 22 Mal wurde er komplett neu in den Zwischenspeicher geschrieben (22 bis
30 %): 19 Mal nach einer Pause über einer Stunde, 3 Mal nach einem
Modellwechsel. Allein am 19. Oktober waren es acht, davon fünf durch meine
Wecker im Abstand von drei Stunden.

Der Baukasten wurde in der ganzen Sitzung kein einziges Mal als Ganzes geladen
(45 Zeilen gezielt gelesen), `CLAUDE.md` stand fünf Mal im Kontext (34 000
Token). Beides ist nicht nichts, aber ein Zehntel dessen, was die Länge der
Sitzung kostet.

**Die Regeln daraus:**

* **Eine Sitzung je Auftrag**, Übergabe ins Repository, neu anfangen, sobald
  der Kontext über 300 000 Token liegt. Der Kontext hat bei einer Sitzung, die
  alles weiterträgt, kein Ende; bei einer frischen beginnt er bei etwa 100 000.
* **Ein Modell je Sitzung.** Ein Wechsel mitten drin kostet den ganzen
  Zwischenspeicher.
* **Wecker nach der erwarteten Dauer, nicht im Takt.** Nach einer Stunde ohne
  Antwort ist der Zwischenspeicher weg; ein Wecker alle drei Stunden zahlt den
  Neuaufbau jedes Mal. Und kurze Weckertexte, die auf ein Rezept verweisen.
* **Ergebnisse klein halten**: Logs nur bei Rot, Bilder verkleinert, Dateien
  mit `offset`. Was einmal im Kontext steht, wird bei jeder Antwort mitgelesen,
  bis die Sitzung verdichtet wird.
* **Verbundene Dienste, die das Vorhaben nicht braucht, abschalten.** Jede
  Meldung über verbundene oder getrennte Dienste legt die Werkzeugnamen und
  Anweisungen aller Server neu in den Kontext (hier 111 000 Token in 95
  Meldungen); allein 237 der rund 360 Werkzeugnamen gehörten zu einem einzigen
  Dienst, den das Vorhaben nie benutzt hat.

**Messen vor Vermuten:** Das Werkzeug zählt je Sitzung und lässt sich nach
jeder Änderung wiederholen.

### Ein 500 beim Absenden direkt nach dem Hochladen: noch einmal, dieselbe Einreichung

Am 19. Oktober kamen zwölf neue Bildschirmfotos hoch, eine Minute später
antwortete Apple auf das Absenden mit `500 An unexpected error occurred`.
Zwei Minuten danach ging derselbe Aufruf durch. Wahrscheinlich verarbeitete
Apple die Bilder noch; belegt ist das nicht, Apple sagt es nicht.

**Die Regel:** Ein 500 an dieser Stelle ist kein Grund zum Umbauen, sondern zum
zweiten Versuch nach ein, zwei Minuten. Entscheidend ist, dass der zweite
Versuch **dieselbe** Einreichung nimmt (`vorbereitete()` in
`asc-einreichen.py`): Eine zweite neben der ersten hätte die Fassung doppelt
vergeben und mit einem 409 geendet, der nach etwas ganz anderem aussieht.

### Was ein Mensch „danach noch tut", tut am Ende niemand

1.5 ging am 14. Oktober in den Laden, und die Website nannte fünf Tage lang
1.4.1 als neueste Fassung. Das Nachziehen stand als letzter Handgriff in einer
Nachschau, die für drei Stunden später geplant war und erst kam, als die
Sitzung wieder aufwachte. Niemand hatte es vergessen; es war schlicht kein
Schritt, der von selbst losging.

**Die Regel:** Was nach einem Ereignis stimmen muss (Fassung im Laden, Seite
nennt sie), gehört in einen Ablauf, der das Ereignis abfragt, und nicht in
eine Erinnerung. Zwei Hälften: **Der Inhalt entsteht vorher**, wenn jemand Zeit
und Kopf dafür hat (hier als Datei neben den Versionshinweisen), **das
Eintragen passiert beim Ereignis** und fragt den öffentlichen Stand (hier
`itunes.apple.com/lookup`, ohne Schlüssel). Und die Sperre sitzt an der Stelle
davor: Wer einreicht, ohne dass der Text bereitliegt, kommt nicht weit. Zuletzt
sieht der Ablauf auf der **veröffentlichten** Seite nach, nicht im Push.

Zum Selbsttest gehört, dass der Erzeuger den bestehenden Eintrag Zeichen für
Zeichen nachbaut. Sonst weicht sein Markup beim nächsten Umbau der Seite still
ab, und der automatische Eintrag sieht anders aus als alle davor.

### Die Verkaufsseite ist eine Behauptung über den Code, und niemand prüft sie

Vor dem Launch wurde die Website Satz für Satz gegen den Quelltext gehalten.
Von rund dreißig Zusagen waren **drei falsch und vier zu absolut** — bei einem
Projekt, dessen Prüfsuite an dem Tag 228 Unit-Tests, 407 Website-Prüfungen und
neun Sicherheitsprüfungen grün meldete.

| Auf der Seite | Im Quelltext |
|---|---|
| „Ein Feld auf dem Sperrbildschirm" | `supportedFamilies([.systemSmall, .systemMedium])` — nur Homescreen |
| „Oktober bis April gegen Oktober bis April" | Es gibt Monat, Quartal, Jahr. Sonst nichts |
| „Zeitraum frei wählbar" | Sechs Vorgaben in einer Liste |
| „Die App fragt nirgendwo an" | StoreKit, CloudKit und die stille Mitteilung reden mit Apple |
| „Du entfernst die App, und die Daten sind weg" | Die Kopie in der privaten Cloud bleibt |

Keine dieser Zusagen war gelogen; jede war einmal geplant, teilweise gebaut
oder großzügig formuliert. Genau deshalb fällt so etwas nicht auf: Es gibt
keinen Ort, an dem eine Werbeaussage und ihre Umsetzung nebeneinanderstehen.
Der Code kennt die Website nicht, und die Website kennt den Code nicht.

> **Was die Prüfsuite prüft, ist die Innenseite.** Sie sagt, dass die App tut,
> was der Code sagt. Ob der Code tut, was die Verkaufsseite verspricht, sagt
> sie nicht — und das ist die Seite, an der ein Nutzer enttäuscht wird und ein
> App-Store-Prüfer ablehnt.

Der Handgriff, der es findet, ist billig und einmalig: **jede Zusage der
Verkaufsseite einzeln aufschreiben und den Beleg im Quelltext danebenlegen —
Datei und Zeile, nicht „ist implementiert".** Wo kein Beleg steht, ist die
Zusage entweder zu streichen oder zu bauen. Eine Stunde vor dem Launch, und
danach vor jeder Änderung am Umfang.

Zwei Regeln, die dabei den Unterschied machen:

- **Ein Modell zu finden genügt nicht.** Eine `ForecastEngine` im Repo beweist
  nicht, dass irgendeine Ansicht sie aufruft, und ein Aufruf beweist nicht,
  dass das Ergebnis auf einem Schirm landet. Der Beleg reicht von der Zusage
  bis zur sichtbaren Zeile.
- **Die kostenlose Fassung ist auch ein Versprechen.** In diesem Projekt gab
  ein ungeschützter Knopf „Beispieldaten anlegen" drei von fünf Käufen
  dauerhaft frei, weil die Sperre danach fragte, *ob Tarife vorhanden sind*,
  statt *ob gekauft wurde*. Wer eine Grenze prüft, prüft sie am Kauf und nie
  an einem Nebenprodukt davon.

**Nachtrag, 24. Oktober: Der Quelltext ist dem Laden voraus, die Website darf es nicht sein.** Sobald ein neuer
Kauf in der App steht (`ProductID.camera`), rechnet eine Prüfung „Website gegen Quelltext" ihn mit — und
verlangt „alle sechs" und eine neue Summe, obwohl im Laden noch die alte Fassung steht. Statt die Website
vorzuziehen oder die Prüfung zu lockern, gibt es eine **ausdrückliche Liste** `NOCH_NICHT_IM_LADEN` in der Prüfung:
Was darin steht, zählt für die Website noch nicht. Beim Einreichen kommt der Eintrag heraus, und die Prüfung
erzwingt den Rest. Dieselbe Vorsicht gilt für die Beschreibung des Bündels in App Store Connect: Eine
Anzahl im Text („alle fünf") lässt sich erst ändern, wenn sie zur eingereichten Fassung passt.

### Ein Zeitlimit, das fast so lang ist wie der Lauf, bricht den Neustart ab

Der Lauf eines Telefons braucht 45 Minuten, der eines iPads 55, das Zeitlimit stand auf 60. Am 24. Oktober
fiel der erste Oberflächentest durch (Start des Simulators, 70 Sekunden gegen eine Dauer von 72 in grünen
Läufen), der Neustart erwischte einen langsamen Läufer, und das Limit hat ihn nach 60 Minuten mitten in den
Bildern abgebrochen. **Mit dem Abbruch fehlte das Protokoll des roten Schritts**: Das Archiv des Laufs
enthielt nur den Bilder-Auftrag. Drei Stunden, und am Ende stand die Vermutung statt des Fehlers.

- Das Limit soll einen hängenden Lauf stoppen, nicht einen langsamen: mindestens das Eineinhalbfache der
  normalen Dauer.
- Die Dauer **jedes einzelnen Tests** gehört in die Auswertung. Ein Test, der in grünen Läufen 72 Sekunden
  braucht, während die anderen zwei bis zwölf brauchen, steht an einer Grenze (hier 70) und ist kein stabiler
  Test, auch wenn er bis dahin immer bestand.
- Ein Protokoll mitten im Lauf holt man nicht über `get_job_logs` mit Inhalt, sondern über dessen `logs_url` und
  `curl`. **Beim ersten Versuch ging das mitten im Lauf** (die Zeilen bis zum laufenden Schritt waren da), **beim
  Neustart nicht** (`BlobNotFound`, bis der Auftrag fertig war), und bei einem vom Limit abgebrochenen Auftrag
  fehlt das Protokoll des Schritts ganz. Den Fehler im Protokoll zu suchen setzt also voraus, dass der Auftrag zu
  Ende läuft; deshalb das Limit großzügig.
- **Die Vermutung wurde am nächsten Lauf bestätigt, nicht vorher geglaubt:** Nach `simctl bootstatus -b` vor dem
  ersten Test stand `testAddingAMeterFromTheMetersTab` bei 36 statt 72 Sekunden. Ein Ergebnis, das man messen
  kann, gehört in den Changelog mit der Zahl, nicht mit „sollte helfen".

### Eine Gegenprobe wird zurückgenommen, nicht zurückgesetzt

Eine neue Prüfung ist erst dann eine, wenn sie mit dem alten Verhalten **rot**
wird. Also wird das alte Verhalten kurz wiederhergestellt, der Lauf angesehen
und der Eingriff rückgängig gemacht. Der letzte Schritt ist die Falle.

Ich habe dafür `git checkout <datei>` benutzt. Die Datei enthielt neben den
zwei Zeilen der Gegenprobe **drei echte, noch nicht committete Korrekturen**,
und die waren damit weg. Gemerkt habe ich es nur, weil die Umgebung mir den
neuen Dateiinhalt vorlegte.

> **`git checkout <datei>` nimmt nicht die letzte Änderung zurück, sondern
> alle.** Für eine Gegenprobe gilt deshalb: entweder vorher committen und
> danach den einen Eingriff mit derselben Ersetzung rückwärts aufheben, oder
> die Gegenprobe an einer **Kopie** durchführen und die Quelle nie anfassen.

Der billigste Weg ist die gezielte Umkehrung: Wer mit `sed 's/A/B/'` verändert,
stellt mit `sed 's/B/A/'` wieder her. Das trifft genau eine Stelle, und wenn es
danebengeht, sagt es der Vergleich.

### Ein zweiter Versuch, der über den ersten hinweggeht, meldet das Falsche

Die Prüfhilfe tippte einen Knopf, wartete auf einen Anker und tippte bei
Ausbleiben ein zweites Mal — gedacht gegen verlorene Tipps. Der erste Tipp war
aber angekommen und hatte ein Blatt geöffnet, nur das falsche. Der zweite lief
gegen dieses Blatt, und gemeldet wurde `not hittable`: eine Aussage über die
Zeile, die mit der Ursache nichts mehr zu tun hatte. Die Suche ging danach eine
Stunde lang in die falsche Richtung.

> Wer beim zweiten Versuch nicht mehr an den Knopf herankommt, **hat ihn beim
> ersten getroffen.** Dann ist die Frage nicht, ob die Zeile antippbar ist,
> sondern was aufgegangen ist. Ein Wiederholungsversuch prüft vorher, ob die
> Voraussetzung des ersten überhaupt noch gilt.

Erkennbar war es an der Uhr, bevor es an der Meldung erkennbar war: Der Test
lief 24 Sekunden, und die Wartezeit auf den Anker beträgt 10. Wer nicht
hinkommt, wartet nicht.

### Ein Test, der ein Bedienelement festhält, hält die falsche Sache fest

Die App bekam eine zweite Oberfläche: schmal weiter die Tableiste, breit eine
Seitenleiste. Der erste Lauf auf dem größeren Gerät fiel neunzehnmal von
einundvierzig, jedes Mal mit demselben Satz — „Die Tab-Leiste kennt den
Eintrag Verlauf nicht". Am Produkt war nichts falsch. Die Prüfhilfe hieß
`wechsel(zu:)` und griff auf `app.tabBars.buttons[name]`; auf dem breiten
Gerät gibt es diese Leiste nicht.

> Ein Oberflächentest hält eine **Zusage** fest, nicht eine Bauform. Die
> Zusage lautete nie „es gibt eine Tab-Leiste", sondern „von jedem Schirm aus
> kommt man an alle drei Ziele". Welches Bedienelement dorthin führt, ist
> Sache des Fensters — und darf sich ändern, ohne dass eine Prüfung fällt.

Am Namen war es vorher zu sehen: `testAppLaunchesAndShowsTabs` benennt ein
Bedienelement. Wo im Namen einer Prüfung ein Bauteil steht statt einer
Wirkung, steht es meistens auch im Rumpf.

Zwei Nachwirkungen derselben Erweiterung, beide leicht zu übersehen, weil sie
nichts rot färben:

- **Die Zeitgrenze des Auftrags war noch die von vorher.** Zwei Durchgänge
  statt einem brauchen rund 52 Minuten, die Grenze stand auf 45. Der Lauf war
  vollständig durch und wurde trotzdem als „abgebrochen" gemeldet. Wer eine
  Prüfung verdoppelt, verdoppelt ihre Uhr — sonst sagt das Ergebnis nichts
  mehr über den Stand aus, sondern nur noch über die Grenze.
- **Der zweite Bildersatz kam nirgends an.** Er landet in einem eigenen
  Ordner, und sowohl der Zweig als auch das Artefakt kannten nur den ersten.
  Zehn Minuten gemieteter Rechner für Dateien, die niemand je zu sehen bekam.
  Ein zweiter Aufruf desselben Skripts hätte es nicht behoben, sondern
  verschlimmert: Der Zweig trägt einen Stand und wird erzwungen geschoben —
  der zweite Aufruf hätte den ersten weggeworfen. Beide Sätze gehören in
  **einen** Aufruf.

> Wer einen Durchgang verdoppelt, prüft **drei** Dinge nach: die Zeitgrenze,
> wohin die Ergebnisse gehen, und ob sie einander dabei überschreiben.

**Und beim zweiten Anlauf lag der Fehler dann doch am Produkt.** Der Test war
nachgezogen, dieselben neunzehn Prüfungen fielen wieder — nur sagte die
Fehlermeldung diesmal, was auf dem Schirm zu sehen war. Darin standen die
beiden gesuchten Ziele **überhaupt nicht**, dafür ein Knopf „Seitenleiste
ausblenden". Die Leiste war zugeklappt: Wer die App öffnete, sah einen von drei
Schirmen und den Rest hinter einem Symbol in der Ecke. Auf dem kleinen Gerät
stehen dieselben drei Ziele die ganze Zeit da.

> Ein zweiter Durchlauf mit derselben Meldung heißt nicht, dass die Korrektur
> nichts gebracht hat. Hier hat sie das Entscheidende gebracht: **eine
> Fehlermeldung, die den Zustand mitliefert.** Die erste Runde sagte „nicht
> gefunden", die zweite sagte, was stattdessen da war — und darin stand die
> Ursache.

Zwei Lehren daraus, die über diesen Fall hinausgehen:

- **Jede Fehlermeldung einer Oberflächenprüfung trägt den sichtbaren Zustand
  bei sich.** Ein Abzug aller Texte und Knöpfe kostet drei Zeilen Code und hat
  hier eine ganze Runde auf einem gemieteten Rechner gespart. Ohne ihn wäre die
  nächste Vermutung wieder eine Vermutung gewesen.
- **Eine Prüfhilfe, die sich selbst hilft, deckt den Fehler zu, für den es sie
  gibt.** Die naheliegende Reparatur war, die Leiste vor dem Suchen aufzuklappen
  — dann wären alle Prüfungen grün gewesen und der Mangel unentdeckt geblieben.
  Aufklappen darf die Hilfe dort, wo es um den **Weg** geht; die eine Prüfung,
  die die **Zusage** festhält, muss ohne Nachhilfe bestehen. „Erreichbar nach
  einem Tipp" ist nicht „da".

Nebenbei widerlegt: Der Stil einer geteilten Ansicht bestimmt, wie der Platz
aufgeteilt wird, **wenn** beide Spalten stehen. Ob sie stehen, ist eine andere
Angabe. Diese Zeile stand hier als Begründung im Code und war eine Annahme.

### Der Abzug des Zustands ist nur so viel wert, wie er von sich preisgibt

Der Absatz oben endete mit „die Fehlermeldung trägt den sichtbaren Zustand bei
sich, und darin stand die Ursache". **Darin stand nicht die Ursache.** Die
daraus abgeleitete Diagnose — die Seitenleiste sei zugeklappt — war falsch, und
der nächste Lauf ging dafür drauf.

Zwei Dinge haben in die Irre geführt, und beide sind vermeidbar:

- **Ein Knopf „Seitenleiste ausblenden" belegt, dass sie eingeblendet ist.**
  Ich habe ihn als Zeichen fürs Zuklappen gelesen. Was sich ausblenden lässt,
  ist da.
- **Der Abzug war auf 40 Einträge gedeckelt und hat es nicht gesagt.** Es waren
  genau 40. Ob der gesuchte Eintrag fehlte oder nur abgeschnitten war, ließ
  sich nicht unterscheiden — und ich habe „fehlt" gelesen.

> Ein Abzug, dem man nicht ansieht, dass er unvollständig ist, führt in die
> Irre statt aus ihr heraus. Jede gekappte Liste nennt, wie viel sie
> weggelassen hat. Und sie führt die Kennungen mit, denn danach greifen die
> Prüfungen — ohne sie sagt der Abzug nichts darüber, warum ein Griff
> danebengeht.

**Was die Sache in zwei Minuten geklärt hat, war das Bildschirmfoto.** Es lag
die ganze Zeit im Zweig und zeigte die Seitenleiste offen, mit allen drei
Zielen. Drei Läufe auf einem gemieteten Rechner sind vergangen, bevor jemand
hingesehen hat.

> Bei allem, was die Oberfläche betrifft, kommt **das Bild vor der Deutung des
> Baums**. Ein Zugänglichkeitsbaum sagt, was ein Programm sieht; ein Foto sagt,
> was ein Mensch sieht. Wenn beide auseinandergehen, hat das Foto recht und die
> Frage lautet, warum der Baum etwas anderes meldet.

Die Antwort auf diese Frage ist übrigens nie zu erraten: **Wie eine Oberfläche
ihre Bestandteile meldet — als Zelle, als Knopf, als Text —, ist nichts, worauf
sich eine Prüfung stützen darf.** Eine Kennung am Element ist es. In diesem
Projekt gehen mehrere Prüfungen seit Langem diesen Weg und halten; die drei
verlorenen Läufe hat der eine Griff gekostet, der es anders versuchte.

### Eine Formprüfung löst keine Namen auf

Der Bau danach lief neunzig Sekunden und fiel: Eine Umarbeitung hatte eine
Variable gelöscht und eine Verwendung vierzig Zeilen weiter unten stehen
lassen. Keine der Prüfungen, die ohne die Werkzeugkette der Zielplattform
laufen, hat es gesehen — und das war kein Versehen:

> **`swiftc -parse` (und jede andere reine Formprüfung) liest die Struktur und
> löst keine Namen auf.** Eine gelöschte Variable ist syntaktisch einwandfrei.
> Wer daraus „die Quellen sind in Ordnung" liest, liest mehr, als dasteht.

Der Typprüfer, der es fände, braucht das SDK der Zielplattform und läuft
deshalb nur auf dem gemieteten Rechner — also erst, wenn er schon Geld kostet.
Die Lücke lässt sich aber billig schließen, und zwar **am Unterschied statt an
der Datei**: Welche Namen hat die Änderung entfernt, und kommt einer davon noch
vor, ohne noch erklärt zu sein? Das ist ein kurzes Skript und fängt genau
diesen Fall.

Zwei Dinge entscheiden, ob so eine Prüfung überlebt:

- **Kommentare und Fließtext gehören heraus.** Der erste Lauf meldete den
  gesuchten Namen viermal — aus einem Kommentar („zweiter Versuch"). Eine
  Prüfung, die bei jedem Nebensatz anschlägt, ist in drei Tagen abgeschaltet.
  Was in einer Zeichenkette in einer Einsetzung steht, bleibt dagegen stehen:
  Das ist eine echte Verwendung.
- **Der Vergleichsstand muss wirklich da sein.** In der CI klont der Lauf
  standardmäßig **einen** Commit. Der Vorgänger fehlt dann, der Schritt
  vergleicht den Stand mit sich selbst und ist immer grün. Also entweder tiefer
  klonen — oder sagen, dass nicht geprüft werden konnte. Grün, ohne
  hingesehen zu haben, ist die schlechtere Auskunft.

### Eine Kennung vererbt sich, und der Zugriff per Index verlangt Eindeutigkeit

Die Kennung war gesetzt, das Element wurde gefunden — und der Lauf fiel
trotzdem: „Failed to tap: **Multiple matching elements found**", darunter ein
Baum aus neun geschachtelten Elementen mit derselben Kennung. Eine Kennung an
einer Zeile gilt auch für alles, was in dieser Zeile steckt.

> Der Zugriff über den Index (`query["kennung"]`) fordert **genau ein**
> Element und bricht sonst beim Tippen ab — nicht beim Suchen, sondern eine
> Handlung später, was die Meldung erst spät und dann anderswo entstehen lässt.
> `matching(identifier:).firstMatch` fordert das nicht.

Bemerkenswert daran: Im selben Projekt gingen mehrere ältere Prüfungen längst
den zweiten Weg und hielten. Ich habe für dieselbe Sache einen anderen Griff
gewählt, ohne zu prüfen, warum die vorhandenen so aussehen, wie sie aussehen.

> **Wenn im Bestand ein Muster mehrfach vorkommt, ist die Abweichung davon
> begründungspflichtig — nicht das Muster.** Es steht meistens dort, weil
> jemand den kürzeren Weg schon bezahlt hat.

Der nächste Lauf hat dann gezeigt, **warum** die vorhandenen Prüfungen so
aussehen: Sie sitzen alle auf Elementen, deren Unterbau zu **einem** Element
zusammengefasst ist. Ohne das bleiben Symbol und Schrift zwei Elemente, die
Kennung gilt für beide, und der erste Treffer war das Symbol — das allein
keinen Tipp entgegennimmt.

> Eine Kennung gehört auf ein Element, das auch **eines** ist. Wo ein Ziel aus
> Symbol und Schrift besteht, wird der Unterbau zusammengefasst, sonst greift
> jede Suche irgendwohin. Und ein Griff, der eine Handlung ausführt, nimmt den
> ersten Treffer, der sich **bedienen lässt**, nicht einfach den ersten.

### Eine danebengreifende Prüfung nennt manchmal einen echten Mangel

Dieselbe Meldung lautete vollständig: `identifier: 'ziel-Zähler', label:
'gauge.medium'`. Das zweite Feld ist die Beschriftung für die Vorlesefunktion —
und es enthielt den **Namen des Symbols aus dem Zeichensatz des Herstellers**.
Wer die App hört statt sie zu sehen, bekam an dieser Stelle technisches
Vokabular vorgelesen. Danach hatte niemand gesucht; die Prüfung ist nur
zufällig daran vorbeigekommen.

> Die Fehlermeldung einer Oberflächenprüfung führt Beschriftungen mit, und die
> sind das, was ein blinder Nutzer hört. **Beim Lesen eines Fehlschlags lohnt
> der Blick auf die Beschriftungen, auch wenn sie mit dem Fehlschlag nichts zu
> tun haben.** Ein Symbol neben einem Wort, das schon dasteht, gehört stumm
> gestellt.

Und noch eine Falle desselben Tages, dieselbe Familie: **Auf einem großen
Bildschirm bleibt hinter einem Blatt alles ansprechbar** — und das ist so oft
zugeschlagen, dass es eine eigene Hilfe verdient hat:

Und wo eine Prüfung auf **Sichtbarkeit** besteht, gilt dasselbe eine Ebene
höher: Ein Blatt, das auf dem kleinen Gerät den ganzen Schirm füllt, ist auf dem
großen ein Formularblatt in der Mitte — also viel kürzer. Inhalt, der dort
weiter unten steht, ist vorhanden und lesbar, nur außerhalb des Sichtfensters.

> Eine Prüfung auf „ist zu sehen" **blättert erst hin**. Sonst wird aus einer
> anderen Fenstergröße ein Fehler, den es nicht gibt. Die Zusage bleibt dabei
> unangetastet: Was gar nicht gezeichnet wird, kommt auch durch Blättern nicht
> in Sicht.

Und beim Blättern schlug dieselbe Falle **ein drittes Mal** zu, jetzt in der
Hilfe selbst. Sie wählte den Behälter, auf dem sie wischt, nach **Bauart** —
Sammlungen vor Bildlaufansichten. Auf dem großen Gerät ist die Seitenleiste
eine Sammlung und liegt damit vor jeder Bildlaufansicht, auch wenn ein Blatt
darüber steht. Gewischt wurde hinter dem Blatt, das Blatt bewegte sich nie, und
gemeldet wurde „auch nach dem Blättern nicht zu sehen": wieder eine Aussage
über das Produkt, wo nur am falschen Ort gezogen worden war.

> **Eine Rangfolge nach Bauart ist keine Rangfolge nach „liegt oben".** Wo
> etwas bewegt werden soll, wird durchprobiert, bis sich etwas bewegt — nicht
> einmal gewählt und dann achtmal ins Leere gewischt.

Beim Durchprobieren kam sofort die nächste Falle, und die gilt für jede
Oberflächenprüfung: Eine Liste von Kandidaten wurde **einmal** gebaut, aus einer
Zählung von vorhin. Eine Abfrage in XCUITest löst sich aber erst beim Benutzen
auf. Zwischen dem Bauen und dem Zugreifen ging ein Blatt zu, aus drei
Bildlaufansichten wurden zwei, und der Griff nach der dritten brach hart ab —
„No matches found for Element at index 2".

> **Eine Kandidatenliste hält Vorschriften, keine Elemente.** Jeder Eintrag
> zählt beim Aufruf neu, und was es dann nicht gibt, wird übersprungen statt
> angefasst. Ein Index, der aus einer alten Zählung stammt, ist eine Behauptung
> über einen Baum, den es so nicht mehr gibt.

### Die Regel gegen das Weiterraten muss man sich selbst zurufen

Der eigentliche Fehler dieser Serie steht nicht oben. Er ist, dass **fünf**
Läufe hintereinander mit fünf verschiedenen plausiblen Erklärungen verbraucht
wurden — und in derselben Datei, an der gearbeitet wurde, seit Langem der Satz
stand: *nach dem zweiten Fehlversuch nicht weiterraten, sondern die Ansicht ihre
eigenen Zahlen berichten lassen.* Er war aus genau demselben Grund einmal
aufgeschrieben worden und hatte damals vier Läufe beendet.

> **Zwei Fehlversuche an derselben Stelle sind das Signal, das Werkzeug zu
> wechseln** — von der Erklärung zur Messung. Nicht drei, nicht fünf. Wer beim
> dritten Anlauf wieder eine Geschichte hat, sollte misstrauisch werden: Eine
> Erklärung, die zur Meldung passt, ist noch kein Befund.
>
> Eine Messung kostet **denselben** einen Lauf wie die nächste Vermutung und
> liefert im Gegensatz zu ihr eine Antwort, auch wenn sie unerwartet ausfällt.

Und dazu gehört: **In diesem Lauf sonst nichts ändern.** Eine
Verhaltensänderung neben der Messung macht einen grünen Lauf unerklärlich, und
die nächste Eigenheit kostet wieder von vorn.

Dreimal dieselbe Wurzel, dreimal eine andere Stelle: **Auf einem großen
Bildschirm ist „vorne" nicht dasselbe wie „zuerst gefunden".** Wer von einem
kleinen Gerät kommt, hat diese Unterscheidung nie gebraucht, weil dort ein
Blatt den ganzen Schirm füllt.

> **Wer eine Handlung ausführt, nimmt den ersten Treffer, der sie auch
> entgegennehmen kann** — nicht den ersten. Vier Zeilen, die über die Treffer
> laufen und den ersten bedienbaren zurückgeben, fangen beide Ursachen ab: die
> vererbte Kennung (dann trifft man das Symbol) und den Schirm hinter dem Blatt
> (dann trifft man das Falsche daneben). Beide melden „not hittable" und nennen
> eine Stelle, die mit der Ursache nichts zu tun hat.

Die längere Fassung des zweiten Falls: Eine Prüfung suchte
„den ersten Text, der mit *Einspeisung* anfängt" und fand die Zeile der Karte
hinter dem Blatt statt der im Blatt. Auf dem kleinen Gerät verdeckt ein Blatt
den ganzen Schirm, und der Griff ging jahrelang gut. Wer auf einem größeren
Gerät prüft, prüft jeden `firstMatch` nach.

### Eine Fehlermeldung darf nichts anfassen, was es vielleicht nicht gibt

Die Messung aus dem vorigen Abschnitt kam nie an. Statt der Zahlen stand im
Protokoll „Failed to get matching snapshot: No matches found" — und zwar in der
Zeile, die den Fehlschlag beschreiben sollte. `frame` auf einer Abfrage ohne
Treffer bricht den Test hart ab. Die Meldung hatte `frame` vor `exists`
abgefragt, und bei einem Element, das gerade verschwunden war, kam sie über das
erste Wort nicht hinaus.

> **Ein Fehlertext ist selbst Code und kann selbst scheitern.** Alles, was er
> abfragt, wird erst auf Vorhandensein geprüft und sonst als „nicht da"
> ausgeschrieben. Sonst kostet die Messung denselben Lauf wie die Vermutung und
> liefert weniger.

Und doch war es eine Auskunft — nur eine andere als geplant: Das Element war
Sekunden zuvor noch da und beim Aufschreiben nicht mehr auffindbar. Der
Unterschied zwischen *unsichtbar* und *nicht gefunden* war damit gemacht, und
er zeigte auf die nächste Zeile im selben Protokoll.

### Dasselbe Element, zwei Arten — je nachdem, wann man fragt

Unter dem Fehlschlag stand als Nebenbemerkung:

    Automation type mismatch: computed Other from legacy attributes
    vs StaticText from modern attribute … ElementBaseType = UILabel

XCUITest ordnet dasselbe `UILabel` nicht dauerhaft gleich ein. Eine Abfrage
über `staticTexts` findet es dann erst und später nicht mehr, obwohl es
unverändert auf dem Schirm steht — besonders in stark skalierten Ansichten.

> **Wer einen Text sucht, sucht ihn typunabhängig**
> (`descendants(matching: .any)` mit einer Bedingung auf die Beschriftung),
> nicht über `staticTexts`. Die Art eines Elements ist eine Auskunft der
> Prüfumgebung über sich selbst, keine Eigenschaft der App.

### „Nicht da" heißt beim einen *noch nicht* und beim anderen *nicht mehr*

Die Folgerung daraus — wer blättert, hört auf, sobald das Ziel aus dem Baum
fällt — stimmt nur zur Hälfte, und die andere Hälfte hat sofort drei Prüfungen
gekostet. Ein Formular baut nur, was sichtbar ist: Ein Feld weiter unten
existiert im Zugänglichkeitsbaum **erst, nachdem** man dorthin gewischt hat.
Der Abbruch griff damit schon vor dem ersten Wisch, und die Meldung lautete
„Das Feld fehlt" über einem Feld, das es gab.

> **Der Unterschied hängt daran, ob das Ziel schon einmal da war.** Nie
> gesehen: weiterblättern, es wird gerade erst gebaut. Einmal gesehen und jetzt
> weg: aufhören, die Ansicht ist abgeräumt — weiterwischen bewegt einen
> Bildschirm, der mit dem Fehler nichts mehr zu tun hat, und macht den Zustand
> unlesbar, in dem er entstand.

Ein Merksatz dazu, der teurer war als er aussieht: **Die Begründung stand drei
Zeilen über der Prüfung, die daran fiel.** Wer eine gemeinsam benutzte Hilfe
umbaut, liest zuerst, was ihre Aufrufer über sie voraussetzen — die Stellen,
die von ihr abhängen, haben ihre Bedingungen oft längst aufgeschrieben.

### Ein flacher Behälter blättert nicht — und steht gern ganz vorn

Als die Messung endlich ankam, war die Antwort banal und keine der fünf
Vermutungen davor:

    Fenster:                (0, 0, 1032, 1376)
    Ziel vor dem Blättern:  (286, 1533, 190, 11)  hittable=false
    Bildlaufansicht (2):  0: (320, 0, 712, 1376) · 1: (338, 134, 676, 33)

Das Ziel stand 157 Punkte unter dem Rand — ein Wisch. Geblättert wurde aber
„von hinten nach vorn", und das zuletzt Aufgebaute war eine **waagerechte**
Leiste von 33 Punkten Höhe. Wische darauf bewegen entweder nichts oder schlagen
an die Ansicht darunter durch und schießen weit über das Ziel hinaus.

> **Eine Bildlaufansicht ist nicht schon deshalb die richtige, weil sie zuletzt
> im Baum steht.** Wer nach Reihenfolge greift, prüft vorher die Maße: Was für
> die gemeinte Richtung zu flach (oder zu schmal) ist, ist keine Blätterfläche,
> sondern eine Leiste. Ein Schnitt, der weit von beiden Größenordnungen entfernt
> liegt, kostet nichts und fängt den ganzen Fall ab.

Und die allgemeine Form, die diese Serie über sechs Läufe getragen hat: **Der
Fehler saß jedes Mal im Griff, nie in der Sache** — falscher Behälter, falscher
Treffer, falsche Art, zu viele Wische. Die Ansicht war immer in Ordnung. Wenn
eine Prüfung auf einem größeren Gerät fällt und auf dem kleinen läuft, ist die
erste Frage nicht „was ist an der Ansicht anders", sondern „was greife ich
dort, das ich auf dem Telefon nicht greifen konnte".

### Ein Zeichen wird auf jedem Grund geprüft, den es später trifft

Drei Entwürfe für ein App-Symbol, jeder auf drei Kacheln gezeigt: dunkel, in
der Akzentfarbe, auf Papier. Zwei der drei waren auf der Akzentkachel kaputt —
beim einen verschwanden die beiden Punkte, die das ganze Zeichen ausmachen,
beim anderen das halbe Zeichen. Der Grund stand in der Zeichnung selbst:

```html
<circle … fill="var(--tint)"/>    <!-- fest auf Bernstein -->
```

Bernstein auf Bernstein ist kein Punkt, sondern ein Loch. Und die Kachel, auf
der es auffällt, ist keine erfundene Übung: Der Store zeigt das Symbol vor
wechselndem Hintergrund, eine Mail zeigt es auf Weiß, ein dunkles System auf
Schwarz.

> **Die sichere Antwort ist eine Farbe.** Ein Zeichen wird einfarbig gezeichnet,
> und was nach einer zweiten Farbe aussieht, ist eine **Aussparung** — ein Loch,
> durch das der Grund scheint. Dann kann kein Teil verschwinden, egal worauf es
> liegt, und es trägt auch geprägt, gestickt, gefaxt und schwarz auf einem
> Kassenbon.
>
> Braucht es doch zwei Farben, werden sie als **Rollen** gesetzt, nicht als
> Werte: Masse und Akzent sind zwei Variablen (`currentColor` und ein
> `--akzent` mit Rückfall), und jeder Grund setzt beide — auf der Akzentfläche
> tauschen sie.

Dazu die Gattungsfrage, die eine ganze Runde gekostet hat: Die erste Vorlage
waren drei Piktogramme, mittig in einer Kachel — Symbole für einen
Startbildschirm, keine Marke. Empfohlen wurde ein Buchstabe im abgerundeten
Quadrat, also die häufigste Vorlage überhaupt; **dass sie die häufigste ist,
stand in derselben Bewertung**, die sie empfohlen hat. Vom Gründer in einem
Satz abgelehnt.

> **Wer drei Vorschläge macht, macht sie unterscheidbar** — drei Silhouetten
> (rund, rechteckig, diagonal), nicht dreimal dieselbe Zeichnung in drei
> Motiven. Drei Varianten einer Form sind eine Auswahl der Pinselführung; drei
> Silhouetten sind eine Entscheidung. Und eine Schwäche, die man selbst
> hinschreibt, ist ein Ausschlussgrund und keine Fußnote.

### `app.open(URL)` startet die App neu — und ein Blatt beim Start braucht die aktive Szene

Ein Tipp von außen (Adresse, Mitteilung) soll ein Blatt öffnen. Drei Läufe,
dreimal kein Blatt, und zweimal habe ich die falsche Ursache behoben:

1. Lauf 439: Die Prüfung stand im Verlauf, rief `app.open(URL)` auf, danach
   stand die Übersicht da. Gelesen als: Die Wurzel schaltet auf die Übersicht,
   und die nimmt den Wunsch, solange sie verborgen ist. Behoben mit „erst
   nehmen, wenn sichtbar".
2. Lauf 440: dasselbe Bild. Gelesen als: Auch ein Blatt mitten im Tabwechsel
   wird verworfen. Behoben, indem das Blatt an die Wurzel kam und nichts mehr
   umschaltet.
3. Lauf 441: **Es schaltete nichts mehr um, und trotzdem stand die Übersicht
   da.** Das geht nur auf einem Weg: Die App war neu gestartet.

> **`XCUIApplication.open(_:)` beendet die App und startet sie neu.** Wer
> damit „die laufende App bekommt eine Adresse" prüfen will, prüft etwas
> anderes. Und ob die Adresse auf diesem Weg beim Neustart in `onOpenURL`
> ankommt, hat in vier Läufen keiner belegt; der Ziffernblock ging nie auf.
> **Für beide Fälle `XCUIDevice.shared.system.open(_:)`:** bei laufender App
> für den warmen Weg (in Lauf 442 grün), nach `app.terminate()` für den
> Kaltstart. Das ist der Weg, den ein Tipp aufs Widget nimmt. Der Simulator
> fragt dabei unter Umständen nach, ob geöffnet werden soll.

> **Ein Blatt, das beim Kaltstart von außen ausgelöst wird, wartet auf
> `scenePhase == .active` und einen Takt danach.** Die Adresse kommt, während
> die Szene noch aufgebaut wird, und eine Präsentation in diesem Moment
> verwirft SwiftUI ohne Meldung. Der Wunsch bleibt so lange stehen.

An der Wurzel hängt das Blatt trotzdem weiter, aus einem anderen Grund als
dem, den ich zuerst genannt hatte: Es geht über dem Schirm auf, der gerade
offen ist, und nach dem Schließen steht man wieder dort.

**Die eigentliche Lehre ist die über das Lesen eines Abzugs.** Das Bild
„Übersicht statt Verlauf" passte zu zwei Erklärungen, und ich habe zweimal die
genommen, die zu meinem Code passte, statt die, die zur Prüfung passte. Wenn
ein Abzug einen Zustand zeigt, den der Code gar nicht mehr herstellen kann,
**hat jemand anderes ihn hergestellt**, und das ist zuerst das Werkzeug.
Und: Eine Oberflächenprüfung für eine Kette meldet, an welchem Glied sie
reißt. Ohne die Meldung aus 0.116.1 wäre Lauf 441 nicht lesbar gewesen.

### Nach einer Umbenennung wird das Schlagwortfeld neu geschrieben

Das Schlagwortfeld im App Store ist **gegen Name und Untertitel** geschrieben:
Was dort steht, fehlt im Feld absichtlich, weil Apple jedes Wort nur einmal
wertet. Ändert sich der Name, stimmt die Lücke nicht mehr. Hier wurde aus
„Zählora – Zählerstände" der Name „Zählora – Zähler & Verbrauch", und
`zählerstand` stand danach vier Wochen lang **in keinem durchsuchten Feld**:
das meistgetippte Wort der Kategorie, bei einem Mitbewerber, der wörtlich so
heißt. Apple zerlegt deutsche Zusammensetzungen nicht; aus `zähler` wird kein
`zählerstand`.

> **Name, Untertitel und Schlagwortfeld sind ein Feld in drei Teilen.** Wer
> einen Teil ändert, prüft die anderen beiden im selben Zug.

Und eine zweite Lehre aus derselben Analyse: **Eine Reihenfolge in einem
Dokument ist kein Auftrag.** „Bewertungsfrage nach der dritten Ablesung" stand
seit dem 13. August als Punkt 1 in `10-sichtbarkeit.md` und wurde nie gebaut,
weil nichts darauf zeigte. Was gebaut werden soll, gehört in den Plan
(`05-roadmap.md`) mit einer Fassung dahinter.

**Und zwei Fehler im Konzept selbst, beide vom Gründer am nächsten Tag
gefunden:**

- **Eine Saison, die es nicht gibt.** Ich hatte geschrieben, gefunden werde
  die App zwischen Oktober und März, weil dann die Abrechnungen kämen. Die
  App selbst rechnet mit einem Abrechnungsjahr ab jedem Stichtag; abgelesen,
  gewechselt und umgezogen wird das ganze Jahr. **Bevor eine These über die
  Nutzer ins Konzept kommt, gegen das eigene Produkt halten.** Wenn die App
  etwas anders modelliert, als die These annimmt, ist meist die These falsch.
- **Der Store vor dem Netz.** Im Store sucht, wer schon eine App will. Wer eine
  Frage hat, fragt Google oder eine KI und bekommt eine Seite. Bei einer
  Nischen-App ohne Bekanntheit ist die Website der Eingang, der Store der
  Abschluss. Und die Produktseite im Store ist bei Google selbst ein Treffer;
  dort zählt der Anfang der Beschreibung, den Apple für die eigene Suche
  ignoriert.

### Eine Website prüft man, indem man sie ansieht, und dann schreibt man auf, was man gesehen hat

Die Prüfung der Website war grün, 493 Punkte, hell und dunkel, drei Breiten.
Ein Blick auf die Bildschirmfotos fand trotzdem sechs Fehler, und keiner davon
war ein Überlauf, ein toter Verweis oder ein JavaScript-Fehler:

| Gesehen | Ursache | Jetzt geprüft |
|---|---|---|
| Rechts in jedem Telefonrahmen ein weißer Streifen | `<picture>` ist inline, das Bild trägt `width="460"`, die Spalte war breiter | Bild so breit wie sein Rahmen |
| Telefonbilder über 1000 Punkte hoch, Seite zehn Bildschirme lang | Bild in voller Spaltenbreite | höchstens 800 px |
| Felder im Rechner um 7 bis 16 Punkte versetzt | Rastereintrag streckt sich nach dem zweizeiligen Hinweis nebenan | Felder einer Reihe auf einer Höhe |
| Absatz klebt an der Kartenreihe | kein Abstand nach dem Raster | mindestens 24 px |
| Unterseiten mit drei statt fünf Einträgen in der Kopfleiste | von Hand gepflegt, einmal vergessen | dieselbe Leiste auf jeder Seite |
| Im Bericht auf dem Bild stand „PulseMeter" | Bilder von Hand kopiert, am 2. September | `scripts/website-bilder.sh` holt sie aus dem Zweig `screenshots` |

> **Eine Prüfung, die nur nach Fehlern sucht, die man schon kennt, findet die
> neuen nicht.** Deshalb gehört vor jede Änderung an einer Website ein Blick auf
> die Bilder, und nach jedem Fund eine Prüfung, die genau diesen Fund meldet.
> Und die Gegenprobe: den alten Fehler absichtlich wieder einbauen und sehen,
> dass sie rot wird. Hier schlugen alle sechs an.

Dazu: **Ein Rechner auf einer Website wird mit Zahlen geprüft, nicht mit
Anwesenheit.** „1.267 m³" kam als 14 kWh heraus, weil der Punkt als Komma
gelesen wurde. Die Seite war da, fehlerfrei und schön; nur die Zahl war um den
Faktor tausend falsch.

### Cloudflare Pages ohne `404.html` beantwortet jede Adresse mit der Startseite

Gemessen, nicht vermutet: `curl -w "%{http_code}"` auf `/gibt-es-nicht`,
`/favicon.ico` und `/ratgeber/xyz` gab jedes Mal **200** und die Startseite.
Cloudflare Pages behandelt eine Website ohne `404.html` wie eine Einzelseiten-
Anwendung und fällt auf `index.html` zurück. Für Google sind das beliebig viele
Kopien der Startseite; im Browser fällt es niemandem auf.

> **Vor dem ersten Veröffentlichen eine `404.html` mit `noindex`, ohne
> kanonische Adresse und mit absoluten Pfaden für Stil und Symbole.** Sie
> antwortet unter jeder Adresse, auch unter `/a/b/c`, und dort zeigt
> `stil.css` auf `/a/b/stil.css`.

Zwei Folgefunde aus derselben Messung:

- **Ein eingebettetes Symbol (`data:image/svg+xml`) sieht Google nicht.** In
  der Trefferliste steht dann ein Platzhalter. Es braucht eine Datei, am
  einfachsten `favicon.ico` mit 48 × 48 und dazu `favicon.svg`. Eine ICO-Datei
  lässt sich ohne Grafikprogramm bauen: sechs Byte Kopf, sechzehn Byte
  Eintrag, dann ein PNG.
- **Eine Prüfung, die Seiten als `file://` öffnet, kann absolute Pfade nicht
  prüfen.** `/favicon.ico` zeigt dort auf die Wurzel der Festplatte. Ein
  kleiner Webserver in der Prüfung (`node:http`, dreißig Zeilen) liefert die
  Dateien so aus wie die echte Seite.

Und die allgemeine Lehre: **Was beim Ausliefern umgeschrieben wird, muss auch
in der Prüfung umgeschrieben werden.** `website-fertig.sh` lief nur beim
Veröffentlichen; dass es `index.html#preise` stehen ließ, hat keine Prüfung
gesehen.

### Eine eigene Domain bei netcup: erst das Nameserver-Set, dann die Domain

Hat einen Tag gekostet. Die Zone bei Cloudflare stand nach einer Minute, aber
bei netcup ließen sich die Cloudflare-Nameserver nicht eintragen: Unter
„Individuelle Nameserver" erschien kein Feld, nur „Speichern". Desktop-Ansicht,
Typ neu wählen und Neuladen haben nichts geändert.

Der Grund steht in netcups eigener Hilfe, nur in zwei getrennten Artikeln.
**Domains, die neu mit CloudDNS registriert sind, haben im Reiter
„Nameserver" kein Eingabefeld.** Dort wählt man nur ein fertiges Set aus:

1. Links im Menü **„Nameserver Set"** → **„Erstellen"**, die Nameserver
   eintragen, speichern.
2. **Domains** → Lupe → Reiter **„Nameserver"** → Typ **„Eigene Nameserver
   verwenden"** → das Set wählen → **Speichern**.

Der Knopf „+ weiterer Nameserver" im Reiter „DNS" gilt nur für ältere
Domains („Bestand-Domains"). Die meisten Anleitungen im Netz beschreiben
diesen Weg.

Dazu: Ob netcups Schnittstelle (`updateDomain`) einem Endkunden die
Nameserver ändern lässt, ist **nicht ausprobiert**. Sie gilt als den
Wiederverkäufern vorbehalten, und sie braucht neben dem Schlüssel
Kundennummer und API-Passwort. **Bis das jemand gemessen hat, macht diesen
Schritt der Kontoinhaber von Hand.** Die Anleitung dafür gehört in die
Zusammenfassung des Ablaufs, mit dem Set zuerst.

### Zwei App-Einträge, sobald eine Fassung im Laden steht

`GET /v1/apps/{id}/appInfos` liefert dann zwei: den der laufenden Fassung
(`READY_FOR_DISTRIBUTION`, gesperrt) und den der nächsten (bearbeitbar). Wer
den ersten nimmt, bekommt bei Name, Untertitel, Datenschutz-Adresse,
Kategorien und Altersfreigabe 409 „can not be modified in the current state“,
und das liest sich wie eine Sperre bei Apple. Den Eintrag nach `state` wählen.
Bis 1.3 fiel es nicht auf, weil sich diese Felder nicht geändert hatten.

### Der Umzug auf eine eigene Domain, wenn die Nameserver stehen

Drei Dinge, die beim Umzug auf `zaehlora.de` auffielen:

- **Cloudflare merkt die Umstellung nicht sofort.** Die DENIC nannte schon die
  neuen Nameserver, die Zone stand trotzdem eine Dreiviertelstunde auf
  „pending“. `PUT /zones/{id}/activation_check` stößt die Prüfung an. Der
  Ablauf ruft sie auf, sobald die Abfrage der Nameserver (über
  DNS-over-HTTPS) die von Cloudflare zeigt.
- **Ein Suchen und Ersetzen nur in `canonical` und `og` reicht nicht.** Die
  strukturierten Daten (`@id`, `logo`, `item`, `mainEntityOfPage`) nennen die
  Adresse ebenso. Jede volle Adresse mit `https://` ersetzen; Fließtext ohne
  Schema bleibt dabei stehen.
- **Die Search Console bestätigt eine Domain bei Cloudflare von selbst.** Sie
  erkennt den Anbieter, lässt sich bei Cloudflare anmelden und schreibt den
  TXT-Eintrag selbst. Einen Code abzutippen und über einen Ablauf zu setzen
  war nicht nötig; das gehört vor jede Anleitung, die ihn verlangt.
- **Die alte Adresse leitet weiter, statt abgeschaltet zu werden**, und zwar
  in der Funktion, die ohnehin jede Seite ausliefert: Host prüfen, 301 mit
  Pfad und Zusatz. Vorschauadressen (`abc123.projekt.pages.dev`) nicht
  umleiten, mit ihnen prüft man einen Stand, bevor er gilt.

### Ein GitHub-Geheimnis kommt nie wieder heraus, aber es lässt sich umziehen

Wer einen Schlüssel einmal als Geheimnis hinterlegt hat, kann ihn auf GitHub
nicht mehr ansehen, auch als Besitzer nicht. Braucht ein zweites Projekt
denselben Schlüssel, sieht das nach „neu anlegen" aus. Muss es nicht: **Ein
Lauf liest das Geheimnis und schreibt es versiegelt ins andere Repository**,
mit demselben Weg, auf dem `gh-geheimnis.py` das Zertifikat ablegt
(öffentlicher Schlüssel des Ziels, Sealed Box, `PUT`).

Was es dafür braucht, ist ein fein granuliertes Token mit „Secrets: Read and
write" auf dem **Ziel**. Ein vorhandenes lässt sich nachträglich um ein
Repository erweitern; ein neues ist nicht nötig. Der Ablauf zählt die
Geheimnisse einzeln auf und lässt nur ein Ziel beim selben Besitzer zu.

Bei einem Konto ohne Organisation gibt es keine geteilten Geheimnisse über
mehrere Repositories. Das wäre der andere Weg, und er braucht eine
Organisation.

### Eine Nachschau, die nach außen wirkt, gehört nicht in die Sitzung

`CronCreate` lebt nur, solange die Sitzung läuft, und feuert nur, wenn sie
ruhig ist. Die Nachschau auf die Freigabe von 1.4 war so geplant und lief nie:
Die Fassung stand 14 Stunden im Laden, bevor die Website es wusste. `send_later`
bleibt, wo es eine Freigabe braucht, die Antwort. Bei einer Aufgabe, die etwas
Öffentliches auslöst, dann **im selben Zug um die Freigabe bitten**, statt auf
den Ausweichweg zu gehen, und die Zeile in der Antwort nennen, damit der
Gründer sieht, worauf sich verlassen wird.

### Die Rolle eines App-Store-Connect-Schlüssels lässt sich messen

Apple nennt sie nirgends. Nur Admin (und der Kontoinhaber) darf
`GET /v1/userInvitations` und `GET /v1/users` lesen; **beide** mit 200 heißt
Admin. Die Teamliste allein war zu wenig: Derselbe Schlüssel bekam dort 200 und
auf die Analytics-Berichte 403, und erst die Einladungen und eine Tabelle
breiterer Anfragen (`asc-rechte.yml`) haben gezeigt, dass an der Rolle nichts
fehlt. Mehr als den Statuscode gehört nicht ins Protokoll, die Antworten
enthalten Namen und Adressen des Teams.

**Der Analytics-403 liegt nicht an der Rolle.** Auch Admin-Schlüssel bekommen
`analyticsReportRequests` mit 403 beantwortet; Apples Foren kennen das für
Verkaufsberichte genauso. Einen zweiten Schlüssel anzulegen kostet dann nur
eine Stunde. Messen geht über die Bildschirmansicht „Analyse › Übersicht“ in
App Store Connect, alle zwei Wochen als Bildschirmfoto an die Sitzung.

### Die Suche im App Store lässt sich ohne Konto messen — mit curl, nicht mit Python

`https://itunes.apple.com/search?term=…&country=de&entity=software&limit=50`
liefert die Trefferliste; der Rang der eigenen App ist die Stelle ihrer
`trackId`. **Am 7. Oktober antwortete der Proxy auf `urllib` mit 403, auf `curl`
mit 200** — die Vermutung „Apple sperrt die Cloud" war falsch, es war der
Kennsatz des Programms. Dazu gibt Apple nach etwa zehn Anfragen hintereinander
403 zurück: vier Sekunden Pause je Begriff, sonst fehlt die Hälfte der Zeilen.
Eine Zeile „FEHLER" ist keine Messung; der Begriff wird wiederholt, nicht
ausgelassen.

**Was die Messung über die Felder gezeigt hat:** Ein Wort im **Namen** wiegt
viel mehr als dasselbe Wort im Schlagwortfeld. `zählerstand` stand vier Tage
im Schlagwortfeld, ohne Platz unter den ersten 50; zwei Apps mit dem Wort im
Namen und zwei bis drei Bewertungen standen auf 3 und 4. Das Wort, nach dem in
der Kategorie am meisten gesucht wird, gehört deshalb in den Namen, auch wenn
die Marke dafür kürzer tritt. Und **deutsche Mehrzahl mit Umlaut ist für Apple
ein eigenes Wort** („zählerstand" und „zählerstände" geben verschiedene
Listen). Die verbreitete Regel „nie Einzahl und Mehrzahl" gilt dafür nicht.

### Jeder Schritt, der etwas aus dem Netz holt, braucht eine eigene Zeitgrenze

Am 7. Oktober hing `playwright install --with-deps` an einem Ubuntu-Spiegel,
fünfzehn Minuten ohne Ausgabe, bis die Zeitgrenze des **ganzen** Auftrags
griff. Ergebnis: „cancelled", keine Website, und von außen sah es aus wie ein
Fehler in der Prüfung. Ein Schritt, der lädt, bekommt eine eigene Zeitgrenze (`timeout 180`), kürzer als die des Auftrags, und einen
zweiten Anlauf, und es gibt einen Rückweg ohne den hängenden Teil
(`scripts/chromium-holen.sh`). Ein abgebrochener Lauf wird zuerst am
Protokoll gelesen, dann neu gestartet: Die letzte Zeile vor dem Abbruch sagt,
wer hing.

### Bei einer fremden Datenquelle zuerst die Nutzungsbedingungen lesen

Am 8. Oktober, beim Wärmepumpenrechner, stand auf der Seite des Heizspiegels:
„Im nicht-kommerziellen Bereich kann der Heizspiegel kostenlos genutzt werden.
Die Verarbeitung der Daten für kommerzielle Zwecke bedarf der ausdrücklichen
Genehmigung.“ Die Website einer App mit Käufen ist kommerziell. Und der
Stromvergleich vom 4. Oktober rechnete da schon seit vier Tagen die Klassen
des Stromspiegels desselben Herausgebers nach, ohne dass jemand die Bedingungen
gelesen hatte.

Die Reihenfolge ist deshalb: **Quelle finden, Bedingungen lesen, dann erst
Zahlen übernehmen.** Pressemitteilungen und Forschungsberichte (hier
Fraunhofer ISE) sind zum Zitieren gemacht; Tabellen eines Vergleichsportals
oft nicht. Ist es unklar, wird verlinkt statt nachgerechnet, und die Anfrage
geht an den Herausgeber.

**Quellen, die kommerziell nutzbar sind, mit Quellenangabe:** Eurostat
(„Reuse ... for commercial or non-commercial purposes is authorised provided
the source is acknowledged"; Änderungen wie Umrechnen und Übersetzen sind zu
nennen, dazu der Satz, dass Eurostat für die Darstellung nicht verantwortlich
ist) und Destatis („Vervielfältigung und Verbreitung, auch auszugsweise, mit
Quellennachweis gestattet"). Die Daten von Eurostat kommen als JSON über eine
offene Schnittstelle; ein Skript, das sie holt, ist besser als eine
abgeschriebene Tabelle (`scripts/strompreis-holen.py`). „Nur Fakten, mit Quelle“ heißt auch: die Quelle darf
genutzt werden.

**Fragen lohnt sich.** Die Anfrage an co2online war kurz, ehrlich (die Werte
standen schon auf der Seite) und nannte genau, was genutzt werden soll. Nach
fünf Tagen kam ein Ja, mit einer Bedingung: die Quelle ausdrücklich nennen.
Eine solche Bedingung gehört **in eine Prüfung**, nicht nur in den Text,
sonst verschwindet sie beim nächsten Umformulieren
(`check-website.mjs` sucht „co2online gGmbH“ auf beiden Seiten). Werte aus
einem PDF werden aus dem Textauszug übernommen **und** am Seitenbild
gegengelesen; im Textauszug standen die Größenangaben zwischen den Zeilen.

### Ein Baustein außerhalb seines gewohnten Rahmens: erst klicken, dann glauben

Der Umschalter der Website (Knöpfe nebeneinander, das Feld unsichtbar
darüber) stand am 8. Oktober zum ersten Mal außerhalb eines Rechners. Die
Regel, die jedem Knopf `position: relative` gibt, hieß aber
`.rechner .umschalter label`. Ohne sie lagen alle vier unsichtbaren Felder
übereinander, und **jeder Tipp traf den letzten Knopf**. Im Bild sah alles
richtig aus. Gefunden hat es nur die Prüfung, die wirklich klickt
(`page.check`), mit „subtree intercepts pointer events“.

Wer einen Baustein an neuer Stelle einsetzt, sucht deshalb nach Regeln, die
ihn an einen Elternteil binden (`grep "\.rechner \.umschalter"`), und prüft
ihn mit einem Klick, nicht mit einem Bildschirmfoto.

### Vor einem neuen Abschnitt nach dem vorhandenen suchen

Am 4. Oktober bekam die Startseite einen Abschnitt mit Rechnern, und einen
solchen gab es schon, zwanzig Zeilen weiter oben, unter einer anderen
Überschrift. Die Analyse vorher hatte nur die Überschriften der Abschnitte
gelesen und ihn übersehen. Dazu ein neuer Rechner, der zu neun Zehnteln
dasselbe rechnete wie ein vorhandener. Der Gründer: „es sind doppelte
Rechner jetzt da".

> **Bevor etwas Neues auf eine Seite kommt: nach den Verweisen suchen, die
> es schon gibt (`grep -o 'href="…"' | sort | uniq -c`), und für ein neues
> Werkzeug die Eingaben und Ergebnisse der vorhandenen danebenlegen.**
> Überschneidet es sich zum größten Teil, wird es erweitert, nicht verdoppelt.

Eine Prüfung hält es seitdem fest: Auf der Startseite hat jedes Ziel genau
eine Karte.

### Formularfelder gleich hoch machen: die Hülle trägt den Rahmen

Eingabe, Auswahl und Datum haben in jedem Browser eine eigene Höhe, auch mit
derselben `min-height` (gemessen 48, 52 und 55 Pixel). Verlässlich wird es
erst, wenn eine Hülle Rahmen, Hintergrund und feste Höhe trägt und das Feld
darin nur `height: 100%`, ohne Rahmen und mit `appearance: none` hat. Die
Einheit steht dann als zweites Kind in derselben Hülle, und der Fokus zeigt
sich über `:focus-within`.

Und beim Ergebnis: **Ein Raster mit `auto-fit` und einem Element, das alle
Spalten belegt, behält leere Spalten.** Zwei Kacheln unter einer breiten
Hauptkachel blieben deshalb links stehen, rechts eine Lücke. Die Spaltenzahl
nach der Zahl der Kacheln setzen (`--spalten`), nicht raten lassen.

### Apple-Zugänge in ein weiteres Projekt bringen: der Ablauf, die Namen, was nicht mitgeht

Beim zweiten Vorhaben (CardBeacon, `SKKJbeer/NewIdea`) am 7. Oktober so
gelöst, und so geht es beim dritten wieder:

**1. Erst lesen, was das Ziel erwartet.** Nicht raten: In den Abläufen des
Ziels nach `secrets.` suchen (`grep -rhoE "secrets\.[A-Za-z0-9_]+" .github |
sort | uniq -c`). Die Namen unterscheiden sich von Projekt zu Projekt, bei
Zählora `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `ASC_TEAM_ID`, bei
CardBeacon `APP_STORE_CONNECT_KEY_ID`, `…_ISSUER_ID`, `…_KEY_P8` und
`APPLE_TEAM_ID`. Ein schreibgeschütztes Klonen genügt dafür
(`add_repo` mit `access: "read"`, bei öffentlichen Repositories).

**2. Es kommt auf die Art der Signatur an, wie viel mitgehen muss.**
- **Signatur in der Cloud** (`xcodebuild -allowProvisioningUpdates` mit
  `-authenticationKeyPath`, wie bei CardBeacon): vier Werte, sonst nichts.
  Der Schlüssel braucht dafür die Rolle **Admin**.
- **Eigene Signatur** (Zertifikat und Profile aus der Schnittstelle, wie bei
  Zählora): zusätzlich `DIST_P12_BASE64` und `DIST_P12_PASSWORD`. Das
  Verteilzertifikat gehört dem Team, nicht dem Projekt, und lässt sich
  mitbenutzen. Profile entstehen bei jedem Bau neu und sind kein Geheimnis.
- **Nicht mit, solange das Ziel sie nicht liest:** die Kontaktdaten für die
  Prüfung (`ASC_KONTAKT_TELEFON`, `ASC_KONTAKT_MAIL`). Das sind persönliche
  Angaben, und was niemand liest, wandert nicht in ein weiteres Repository.

**3. Übertragen wird mit einem Lauf, nie von Hand und nie über den Chat.**
`apple-zugaenge-weitergeben.yml` liest die Geheimnisse der Quelle, legt sie
versiegelt im Ziel ab (`scripts/gh-geheimnis.py`, Sealed Box) und fragt das
Ziel danach, ob der Name dort steht. Mitnehmen in ein anderes Quellprojekt:
beide Abläufe (`apple-zugaenge-weitergeben.yml`,
`geheimnisse-weitergeben.yml`) und die zwei Skripte `gh-geheimnis.py` und
`asc-rolle-pruefen.py`. Das neue Zielprojekt braucht davon nichts.

**4. `GH_PAT` muss das Ziel umfassen.** Ein fein granuliertes Token mit
„Secrets: Read and write" lässt sich um ein Repository erweitern, ein neues
Token ist nicht nötig.

**5. Die Rolle des Schlüssels messen, nicht annehmen.** `GET /v1/users` darf
nur Admin lesen (siehe oben). Der Ablauf überträgt nur einen Schlüssel, der
200 bekommt, und sagt sonst, dass nichts übertragen wurde.

**6. Nur Namen ausgeben.** Die Läufe in einem öffentlichen Repository sind
öffentlich: Werte laufen als Umgebung, nie als Argument oder Protokollzeile,
und die Rollenprüfung gibt nur den Statuscode aus, weil die Antwort Namen und
Adressen des Teams enthält. Die Zusammenfassung nennt die Namen der Geheimnisse
im Ziel, gelesen von GitHub selbst.

**Und in jedem Zielprojekt einmal:** die App muss in App Store Connect
angelegt sein, ein Eintrag lässt sich über die Schnittstelle nicht erzeugen
(`docs/12-auslieferung.md`). Die Bundle-ID dagegen legt der Ablauf selbst an.

### Chromium ist nicht Safari, und das neueste Safari ist nicht das alte

Jedes iPhone und jedes iPad zeigt eine Website mit WebKit, auch in Chrome. Eine
Prüfung, die nur in Chromium läuft, prüft also nicht, was die Zielgruppe sieht.
Am 26. September zeigte WebKit einen versetzten Pfad, den Chromium nicht
zeigte. WebKit läuft unter Linux mit `npx playwright install --with-deps
webkit`; in der CI ist das ein Schritt von zwei Minuten.

Das **neueste** WebKit sagt aber nichts über ein iPhone 8 mit iOS 16. Was dort
fehlt, findet man nur, indem man die Funktionen zählt:

| Funktion | Safari ab | Was ohne passiert |
|---|---|---|
| `color-mix()` | iOS 16.2 | die ganze Angabe fällt weg; eine stehende Kopfleiste wird durchsichtig |
| `hyphens` ohne `-webkit-` | iOS 17 | keine Silbentrennung, lange deutsche Wörter brechen hart |
| `inset` | iOS 14.5 | Lage des Elements falsch |
| `:focus-visible` | iOS 15.4 | kein Fokusrahmen, sonst harmlos |
| `<input type="date">` | jedes Safari | das Innere hat eine eigene Breite und ragt aus dem Feld; bei 300 % Textgröße lief die Seite 9 Pixel über. `overflow: hidden` am Feld |

**Und die Prüfung in WebKit gehört auch an den eigenen Rechner**, nicht nur in
die CI. 0.117.4 ging lokal grün hinaus, weil `pruefen.sh` nur Chromium kannte,
und kam in drei Läufen rot zurück. Jetzt läuft WebKit dort mit, wenn es
installiert ist, und die Zusammenfassung sagt, wenn nicht.

> **Jede Farbe aus `color-mix()` bekommt davor eine Zeile mit einer einfachen
> Farbe.** Und die Probe dafür: das Stylesheet ohne `color-mix()` ausliefern
> und nachsehen, ob Kopfleiste und Hervorhebungen noch stimmen. **Vorher die
> Kommentare entfernen**, sonst greift der Suchausdruck von einem Kommentar,
> der `color-mix()` erwähnt, bis in die Rückfall-Zeile und entfernt genau die.

**Die Textgröße in Safari ist eine eigene Bildschirmbreite.** Über „aA" lässt
sich jede Seite bis 300 % vergrößern, und Safari bricht sie dann um, als wäre
der Bildschirm um den Faktor schmaler: 188 Pixel bei 200 % auf einem iPhone SE,
125 bei 300 %. Bei 200 % lief hier jede Seite über, obwohl 320 Pixel sauber
waren. Die Ursache war immer dieselbe: **eine Rasterspalte ohne Untergrenze**
(`minmax(248px, 1fr)` oder die stille Spalte `auto`) bleibt so breit wie ihr
breitestes Wort, ein `<input>` so breit wie zwanzig Zeichen. Die Antwort ist
`minmax(min(248px, 100%), 1fr)`, `minmax(0, 1fr)` und `min-width: 0` am Feld.
Und ein Element, das mit festem Versatz aus dem Bild geschoben ist (der
Sprungverweis mit `top: -70px`), schaut heraus, sobald sein Text umbricht; um
die eigene Höhe verschieben, `translateY(calc(-100% - 8px))`.

Und für kleine Telefone: Eine Kopfleiste mit fünf Einträgen bricht bei 320 bis
390 Punkten in zwei Zeilen um. Bleibt sie beim Scrollen stehen, nimmt sie auf
einem iPhone SE ein Fünftel des Bildschirms. Ziele für den Finger (Fuß, Pfad,
Mailadresse) brauchen 44 Punkte, mit `@media (pointer: coarse)` nur dort, wo
ein Finger tippt.

### „Kein Tracking" und „keine Zahlen" sind zwei verschiedene Versprechen

Die Website versprach keine Cookies und kein Zustimmungsfenster und hielt sich
daran, indem sie gar nichts zählte. Nach einem Monat wusste niemand, ob sie
überhaupt jemand fand. Das Versprechen gilt dem Besucher, nicht der Statistik:
**Gezählt werden darf, was keinen Menschen erkennen lässt, und zwar auf dem
Server.** Eine Cloudflare Pages Function (`functions/_middleware.js`) schreibt
je Aufruf eine Zeile in Workers Analytics Engine (kostenlos, drei Monate):
Seite, Name der Herkunftsseite, Land, Geräteart. Keine IP, keine Kennung,
nichts im Browser, also auch nichts, wofür es eine Einwilligung bräuchte.

Was dabei je einen Umweg kostet:

- Wrangler sucht `functions/` im Ordner, **in dem es läuft**, nicht im
  hochgeladenen. Liegt die Funktion bei den Seiten, wird ihr Quelltext als
  Datei ausgeliefert. Ein eigenes Paket (`inhalt/`, `functions/`,
  `wrangler.toml`) und `workingDirectory` in `wrangler-action` lösen beides.
- Ohne `_routes.json` läuft die Funktion auch für jedes Bild, und jeder Aufruf
  zählt gegen die 100 000 am Tag. Die Ausnahmen aus dem Ordner erzeugen,
  nicht von Hand.
- Ob `_headers` für Antworten gilt, die durch eine Funktion laufen, ist nicht
  belegt. Die Sicherheitsangaben setzt die Funktion deshalb selbst.
- Die Zählung darf die Seite nie aufhalten: `next()` zuerst, Schreiben in
  `try`, Antwort immer zurück.
- Lokal probieren geht ohne Zugang: `npx wrangler pages dev` im Paketordner.
- **Analytics Engine muss im Konto einmal von Hand eingeschaltet werden**
  (Workers & Pages → Analytics Engine). Dabei fragt Cloudflare nach einem
  Namen für den Datensatz: genau der aus `wrangler.toml`, danach zeigt es die
  Bindung zum Abgleich. Am 30. September so erledigt. Vorher scheitert jedes
  Hochladen mit Bindung an „You need to enable Analytics Engine", und kein
  Token kann das umlegen. Deshalb ein Rückfall ohne Funktion im Ablauf: Die
  Seite darf nie an ihrer Statistik hängen bleiben.

Und die Prüfung liest mit, was die Funktion schreibt, und scheitert an einer
IP-Adresse in der Zeile. Ein Datenschutzversprechen, das nur im Text steht,
hält bis zur ersten gut gemeinten Erweiterung.

### Ein Index aus einer Zählung ist keine Adresse

Zwei Läufe, derselbe Abbruch, zwei verschiedene Indizes:

    No matches found for Element at index 2 from input {( ScrollView )}
    No matches found for Element at index 1 from input {( ScrollView )}

Beim ersten Mal lautete die Lehre „nicht die Elemente vorab auflösen, sondern
bei jedem Aufruf neu zählen". **Das war zu wenig, und das zweite Mal hat es
bewiesen.** Zählen und Zugreifen sind *zwei* Auflösungen des Baums, nicht eine:
`count` liest ihn jetzt, `element(boundBy:)` liest ihn beim Benutzen noch
einmal. Dazwischen legt sich ein Blatt über die Ansicht darunter oder eine
Tastatur kommt hoch — und der Index von eben zeigt ins Leere.

> **Ein Index, der aus einer Zählung stammt, ist nach dem nächsten Umbau
> falsch.** `firstMatch` hat das Problem nicht: Index 0 gibt es, solange es
> überhaupt einen Treffer gibt. Wer wirklich unterscheiden muss, unterscheidet
> an einer **Eigenschaft** — Höhe, Beschriftung, Kennung —, nicht an der
> Reihenfolge.

Der Auslöser war harmlos und deshalb lehrreich: Ein `GeometryReader` um eine
Bildlaufansicht ließ diese **hinter** einem Blatt im Baum stehen. Aus einer
Bildlaufansicht wurden zwei, und ein Griff, der jahrelang gehalten hatte, weil
es immer nur eine gab, brach.

### Was groß gesetzt wird, wird auch groß gemeldet

Eine Prüfung suchte den Abschnitt „Erinnerungen" und meldete, er fehle — auf
dem Bildschirmfoto desselben Laufs war er zu sehen. Die Überschrift trägt
`.textCase(.uppercase)`, und die Bedienhilfen melden dann **ERINNERUNGEN**. Der
Vergleich war `label CONTAINS`, also mit Unterscheidung von Groß und Klein.

> **Eine Textsuche in einer Oberflächenprüfung greift nie eine Überschrift, die
> der Stil umformt.** Entweder auf eine Zeile ausweichen, die in normaler
> Schreibweise dasteht, oder ausdrücklich `CONTAINS[c]` schreiben. Und die
> Fehlermeldung „X fehlt" ist in diesem Fall gelogen: Sie beschreibt den
> Griff, nicht die Ansicht.

### Eine Größenklasse ist keine Breite

Ein Tablet hat zwei Lagen, und die Größenklasse kennt beide nicht auseinander.
`.regular` heißt nur „kein Telefon" und gilt für die 710 Punkte der
Detailspalte im Hochformat genauso wie für die 1050 im Querformat. Wer daran
entscheidet, ob zwei Spalten stehen, bekommt im Hochformat eine Bühne von 334
Punkten — schmaler als das Telefon, für das die Ansicht ursprünglich entworfen
war.

> **Am Layout entscheidet die Breite, die wirklich da ist.** Ein
> `GeometryReader` um den Bildlauf herum kostet nichts und misst das Fenster,
> nicht das Gerät. Die Schwelle wird von unten gedacht: nicht „ab wann ist es
> breit", sondern „was muss der Hauptspalte danach mindestens bleiben".

Und die Regel darunter, die zweimal gekostet hat: **Ein einspaltiger Aufbau,
über ein doppelt so breites Fenster gezogen, ist nicht großzügig, sondern
kaputt.** Eine Zeile aus zwei Wörtern hat ihren Pfeil dann tausend Punkte
weiter rechts. Die Antwort ist eine **feste** zweite Spalte — kein Anteil: Der
Inhalt einer Leiste hat eine natürliche Breite, und ein Anteil ließe sie
mitwachsen und genau den Fehler wiederholen.

**Eine Lage, die keine Prüfung je einnimmt, ist nicht geprüft.** Das Querformat
stand seit einer Fassung in `Info.plist` — Apple verlangt auf dem iPad alle
vier Lagen, sonst wird der Bau abgelehnt. Angesehen hatte es niemand: Kein Lauf
hat je gedreht, und ein Simulator startet im Hochformat. Wer eine Lage
freischaltet, schreibt im selben Zug die Prüfung, die sie einnimmt.

### Ein Bild, das niemand gegen etwas hält, prüft nichts

Seit 0.27.0 entstand bei jedem Lauf ein Bild der Übersicht in größter Schrift,
auf iPhone und iPad. Angesehen hat es bis 0.117.3 niemand gründlich. Darauf
stand auf dem iPad „1.9" über „58" (eine Zahl, in einer schmalen Karte mitten
in den Ziffern umgebrochen), „FÄL-" über „LIG" und zwei Karten versetzt. Den
Versatz gab es auch in normaler Schrift: `LazyVGrid` setzt eine Zelle in ihrer
Zeile **senkrecht mittig**, wenn man `GridItem(alignment: .top)` nicht sagt,
und Karten verschiedener Höhe stehen dann treppenartig.

> **Was nicht umbrechen darf, sagt es:** `lineLimit(1)` mit
> `minimumScaleFactor` für Zahlen, `fixedSize()` für Einheiten und Schilder.
> **Was fest breit ist, wächst mit:** `@ScaledMetric` statt einer Zahl, auch
> für die Mindestbreite eines adaptiven Rasters. **Was ab AX1 nebeneinander
> nicht mehr passt, steht untereinander:** `dynamicTypeSize.isAccessibilitySize`
> mit `AnyLayout(HStackLayout …)` / `AnyLayout(VStackLayout …)`, dann behält
> die Ansicht ihren Zustand beim Umschalten.

Und die Prüfung dazu kostet eine Momentaufnahme: `app.snapshot()` holt den
ganzen Baum auf einmal, und jeder Text, dessen Rahmen links oder rechts über
das Fenster reicht, ist ein Fund. Texte in Knöpfen bleiben draußen, weil
eine Wischleiste ihre Knöpfe mit Absicht halb aus dem Bild setzt. Die Schrift
stellt das Startargument `-UIPreferredContentSizeCategoryName
UICTContentSizeCategoryAccessibilityXXXL` ein, für jeden Start einzeln.

### Die Ausschlüsse werden gesammelt, bevor gezeichnet wird

Drei Runden Entwürfe, und die zweite ist an etwas gescheitert, das mit der
Zeichnung nichts zu tun hatte: **Das lateinische Z ist seit 2022 das
Erkennungszeichen für den russischen Angriffskrieg**, in mehreren deutschen
Bundesländern wird das öffentliche Zeigen als Billigung verfolgt. Ein Monogramm
für eine App namens Zählora ist damit erledigt — unabhängig davon, wie gut es
gezeichnet ist und was gemeint war.

Das war vorher wissbar. Es kam nur nicht zur Sprache, weil niemand danach
gefragt hat.

> **Ein Zeichen wird nicht nur gegen die Nachbarschaft geprüft, sondern gegen
> die Gegenwart.** Ein Buchstabe, eine Farbe, eine Geste trägt mit, was die Welt
> in den letzten Jahren damit gemacht hat. Das steht in keinem Stilhandbuch und
> fällt auch keiner automatischen Prüfung auf.

Und daraus die Arbeitsform: **Vor der ersten Zeichnung wird die Liste der
Ausschlüsse aufgestellt** — was das Zeichen nicht sein darf, welche Formen die
Nachbarschaft besetzt, welche Symbole verbrannt sind, was der Auftraggeber
nicht mag. Die Liste kommt sichtbar in die Mappe, damit sie widersprochen
werden kann. Ein Ausschluss, der vorher genannt wird, kostet einen Satz; einer,
der nachher auffällt, kostet eine ganze Runde.

### Der Maßstab ist das Bestehende, nicht das leere Blatt

Drei Runden Entwürfe, drei Ablehnungen, und die letzte lautete: „das aktuelle
logo sieht um welten besser aus." Sie war richtig. Jede Runde ist abstrakter und
kälter geworden, und **in jeder habe ich eine andere Nummer empfohlen** — erst
die 2, dann die 2, dann die 1. Drei verschiedene Empfehlungen in drei Runden
sind kein Standpunkt, sondern Raten mit Selbstbewusstsein.

Der Fehler war nicht zeichnerisch. Er lag im Aufbau der Mappe: **Auf jedem
Blatt standen drei Entwürfe nebeneinander, und das Bestehende stand auf keinem.**
Verglichen wurde also immer gegen nichts — und gegen nichts gewinnt jeder
Entwurf.

> **Wer etwas Bestehendes ablösen soll, stellt es in die Mappe.** Groß, in
> derselben Größe, in derselben Anwendung. Ein Entwurf, der daneben nicht
> gewinnt, gewinnt auch nicht auf dem Startbildschirm. Und wenn keiner gewinnt,
> ist das ein Ergebnis und kein Fehlschlag: Dann bleibt das Bestehende, und die
> Runde hat genau das geklärt.

Dazu das Abbruchkriterium, das gefehlt hat: **Zwei abgelehnte Runden sind eine
Aussage über die Methode, nicht über die Zeichnungen.** Nach der zweiten wird
nicht ein drittes Mal dasselbe gemacht, sondern die Frage umgestellt — kleine
Operation am Bestehenden statt Neuentwurf, oder ein Mensch, der das beruflich
macht. Ein Sprachmodell kann eine entschiedene Richtung sauber durch Icon,
Website und Store ziehen. Eine Marke aus dem Nichts erfinden kann es
erkennbar nicht.

---

## 7. Wie ermittelt wird, wenn etwas nicht geht

**Die Voraussetzung wird zuerst geprüft, nicht zuletzt.** Drei Tage lang stand
in jedem Lauf „In einem TestFlight-Bau lassen sie sich kostenlos ausprobieren."
Nachgeschlagen hatte ich das nie. Es stimmte — aber es war eine **Annahme**, und
sie war die Grundlage aller anderen Schritte. Hätte sie nicht gestimmt, wäre die
ganze Suche in die falsche Richtung gelaufen, und niemand hätte es gemerkt.

> **Was die Suche trägt, wird belegt, bevor gesucht wird.** Und solange es nicht
> belegt ist, steht es als Annahme da — nicht als Satz im Protokoll, den beim
> zehnten Lesen niemand mehr hinterfragt. Der Gründer hat es benannt: „rate
> niemals."

**Der Fehlschlag ist die Auskunft.** Der Reflex, aus einer Meldung eine
Erklärung zu bauen und danach zu handeln, hat mehr gekostet als das Lesen.

**Ein schneller Fehlschlag ist billig.** Die Läufe scheiterten nach 80 bis 130
Sekunden. Bei dieser Länge lohnt es, zu probieren statt zu grübeln — und genau
deshalb gehört die Zugangsprüfung nach vorn.

**Eine Anzeige, die Leeres wegfiltert, versteckt genau das, was fehlt.** Eine
Diagnose warf `None`, `""`, `[]` und `{}` weg, damit die Zeilen lesbar bleiben.
Drei Tage lang stand in jedem Protokoll, was gesetzt war, und nie, was fehlte —
und gesucht wurde ein **nicht ausgefülltes Pflichtfeld**, also genau ein leerer
Wert. Es fehlte in der Ausgabe und sah dadurch aus, als gäbe es das Feld nicht.

> Wer nach etwas Fehlendem sucht, gibt **roh** aus: jedes Feld, auch das leere,
> und das leere ausdrücklich markiert. Eine gekürzte Ansicht ist zum Lesen da,
> nicht zum Ermitteln.

**Ein Behälter, den es gibt, ist nicht ein Behälter mit Inhalt.** Vier Tage
Suche endeten an dieser Zeile im eigenen Protokoll:

```
── Preisplan
   v1/apps/…/appPriceSchedule  →  200
   {}
```

Gelesen als „vorhanden, hat eben keine Attribute". Gemeint war: **kein Preis
gewählt** — und ohne gewählte Preisstufe lässt Apple keine Prüfung zu. Der
Preisplan ist ein Objekt ohne eigene Attribute; seine Aussage steckt
ausschließlich in dem, was an ihm hängt.

> Bei jedem Behälter — Plan, Satz, Einreichung, Liste — wird **das Enthaltene**
> gezählt, nie das Vorhandensein. „Es gibt einen Preisplan" und „ein Preis ist
> gewählt" sind zwei Sätze, und nur der zweite ist die Frage.

**`or` verschluckt die Null.** Der erste Versuch, die kostenlose Preisstufe zu
finden, filterte mit `(wert or "")` — und `0.0 or ""` ergibt `""`. Ausgerechnet
der eine gesuchte Wert fiel durch. Zahlen werden als Zahlen verglichen, und ein
Vorgabewert per `or` ist überall dort falsch, wo `0`, `""` oder `False`
zulässige Werte sind.

**Ein 403 auf einen Pfad ist eine Auskunft über den Schlüssel, nicht über die
Sache.** Drei Beziehungen einer Einreichung antworteten mit 403 — darunter
`app`, und die App gibt es zweifelsfrei. Genau das ist der Maßstab: **Eine
Abfrage, von der man weiß, dass sie etwas finden muss**, gehört neben jede, deren
Ergebnis man deutet. Antwortet die Kontrollabfrage genauso, deutet man nichts,
sondern hat nur keinen Zugang. (404 ist etwas anderes: „gibt es nicht" ist eine
Aussage über die Gegenseite — solange der Pfad richtig geschrieben ist.)

**Beim zweiten Danebengreifen wird instrumentiert, nicht weitergeraten.** Nach
zwei falschen Vermutungen zu `MISSING_METADATA` habe ich eine Diagnose
geschrieben, die **alles** ausgibt, was Apple über einen Kauf führt: jedes
Attribut und zu jeder Beziehung, ob sie existiert und mit welcher Antwort. Der
genaue Fehlercode stand danach in **einem** Lauf da. Dasselbe hat bei einem
roten Oberflächentest der halbe Zugänglichkeitsbaum geleistet.

**Zwei rote Läufe mit derselben Meldung sind kein Fortschritt.** Beim zweiten
Mal derselben Diagnose liegt die Ursache nicht im Code — dann melden statt
basteln. Bei uns fehlte der App-Eintrag, und den kann kein Skript anlegen.

**Eine plausible Erklärung ist keine gemessene.** Ein Test fiel zweimal mit
„Knopf fehlt". Die erste Erklärung war „zu kurz gewartet", alle Wartezeiten
wurden verdoppelt. Beim zweiten Mal sagten die Zeitstempel, die schon im
**ersten** Protokoll standen, etwas anderes: Der Start dauerte vierzehn
Sekunden, der Tipp fiel in dieses Fenster und ging verloren. Der Knopf war nie
langsam, er war auf einem anderen Schirm.

> **Eine Bedienhandlung, deren Wirkung nicht nachgeprüft wird, ist eine
> Annahme.** Wo ein Test etwas antippt, gehört die Gegenprobe daneben — an
> einem Merkmal, das der Tipp selbst nicht schon erfüllt.

**Eine Prüfung, die grundlos anschlägt, ist schlechter als keine.** Die Suche
nach einem deutschen Anführungszeichen mit geradem Schlusszeichen fand 24
Stellen, von denen keine einzige schadete — in einem Kommentar ist das Zeichen
harmlos. Die richtige Prüfung testet nicht das Zeichen, sondern die **Folge**:
Python übersetzen, YAML laden, jeden `run:`-Block durch `bash -n`. Wer den
Kommentar nicht ausblendet, baut eine Prüfung, die ignoriert wird.

**Was sich nicht setzen lässt, bringt den Lauf nicht zu Fall.** Es wandert in
eine Liste zum Anklicken, mit Adresse dazu, und der Bau fährt mit dem Rückfall
weiter. Voraussetzung: Der Code muss den Ausfall aushalten — bei uns in drei
Stufen, und die **mittlere** ist die wichtige. Ohne sie fiele der Simulator auf
einen flüchtigen Speicher zurück und jede Oberflächenprüfung wäre rot, ohne
dass irgendwo der Grund stünde.

**Ein Skript, das etwas erzeugt, wird ausgeführt, nicht gelesen.** Zweimal
hintereinander bewiesen, beide Male in Sekunden durch einen Durchlauf in einen
Wegwerfordner:

- Das Gerüst setzte das Ausführbit in der Kopierphase — da gab es die erzeugte
  Datei noch gar nicht. Das neue Projekt scheiterte beim allerersten Aufruf mit
  „Permission denied".
- **Erzeugter Code hat zwei Lagen Anführung, und die zweite sieht man nicht.**
  Ein Backtick im Kommentar eines Here-Dokuments, das in einer
  Kommandoersetzung steht, wird trotz Rückstrich noch einmal ausgewertet und
  reißt alles bis zum nächsten Backtick mit hinein. Der Fehler zeigt auf eine
  Zeile weit unterhalb der Ursache. Im erzeugten Text also keine Backticks —
  und was erzeugt wurde, danach selbst durch `bash -n` schicken.

**Deutsche Prosa gehört nicht durch die Shell.** Zwei Ausprägungen desselben
Fehlers, beide in einer Sitzung:

- Ein deutsches Anführungszeichenpaar „…" endet auf einem **geraden** `"`. In
  einer Python-Zeichenkette in einem Here-Dokument beendet genau das die
  Zeichenkette, und der Fehler zeigt auf eine Zeile weiter unten.
- Wer solchen Ärger umgeht, indem er „Prüfung" als „Pruefung" schreibt, hat
  ihn nicht umgangen, sondern in den Text verlegt. Sechs Changelog-Einträge
  liefen so ohne Umlaute — niemandem fiel es auf, weil jeder für sich lesbar
  war.

Prosa wird also mit dem Datei-Werkzeug geschrieben, nicht über ein
Here-Dokument. Die Shell ist für Befehle da.

**Ein Arbeitsverzeichnis auf einem veralteten Zweig sieht vollständig aus.**
Eine Sitzung hat zwei Versionen alten Code vollständig geprüft, grün gemeldet
und für den aktuellen Stand gehalten. Deshalb: **zuerst holen**, dann Zweig und
Version nennen, dann loslaufen.

---

### Fremde Fotos als Prüfmaterial (Kamera, Texterkennung)

Am 20. Oktober für die Zählerkamera gelernt; gilt für jede Funktion, die etwas
aus Bildern liest.

- **Wikimedia Commons verlangt einen `User-Agent`**, sonst antwortet die
  Schnittstelle mit 429, auch bei der ersten Anfrage. Mit Kennung (Projekt und
  Adresse) und einer Sekunde Pause geht es. Vorschaubilder holen
  (`iiurlwidth=900`), nicht die Originale; die Lizenz steht in `extmetadata`
  (`LicenseShortName`, `Artist`). Genommen wird nur CC0, Public Domain, CC BY und
  CC BY-SA.
- **In einem öffentlichen Repository ist die Namensnennung Pflicht, nicht
  Höflichkeit.** `scripts/check-kamerafotos.py` bricht ab, wenn bei einem Foto
  Urheber, Quelle oder freie Lizenz fehlt oder ein Foto nicht eingetragen ist.
- **Soll-Werte an der Vergrößerung ablesen, nicht am Übersichtsbild.** Von acht
  Ständen hatte ich zwei aus dem verkleinerten Bild falsch gelesen: ein Display,
  das das Datum zeigt (`27:08:22`), und einen Dezimalpunkt, der aus 4,67 ein 467
  gemacht hätte. Beides sind Fallen, die auch die Funktion trifft; sie gehören in
  die Sammlung, nicht in den Papierkorb.
- **Übersichtsblätter** (4×3 Bilder, nummeriert, 420 Pixel) statt 48
  Einzelbilder: ein Blick sortiert Kandidaten, und ein Bild kostet weniger als
  zwölf.
- **Tesseract ist als Maßstab für Apples Vision untauglich**, vor allem bei
  Siebensegment-Anzeigen (1 von 9 auf ganzen Fotos, 0 von 7 auf dem Ausschnitt,
  einmal eine falsche Zahl). Brauchbar ist es als **Quelle echten Rauschens** für
  Testfälle: Es zeigt, was eine Erkennung vor dem eigentlichen Wert findet
  (Typenschild, Seriennummer, Baujahr). Wie gut die Funktion ist, sagt nur die
  Messung mit dem echten Werkzeug, und die gibt es nur auf dem Mac.
- **Zwei Fassungen derselben Regeln (Swift und Klick-Dummy) lesen eine Datei mit
  Fällen**, nicht je eine eigene Liste: `docs/kamera/vektoren.json`, geprüft von
  einem Swift-Test und `check-kamera-js.mjs`, das die JavaScript-Fassung über
  Marken im Klick-Dummy herauslöst. Die erste Gegenüberstellung war sofort
  identisch, und genau deshalb lohnt sie sich: Sie fängt die zweite, die es nicht ist.
- **Ein Messwerkzeug an den echten Fotos findet, was ausgedachte Tests nicht
  finden, aber es muss so streng messen wie die App.** `kamera-messen` meldete
  beim ersten Lauf einen falschen Vorschlag (Typenschild `B11538` wurde durch die
  Buchstabenkorrektur zu `811538`) und deckte damit auch `D12345` auf, das kein
  Test enthielt. Zugleich war sein erster Bereich für Fotos ohne Stand so weit,
  dass jede Zahl hindurchging: Die App hat nach einer Ablesung immer einen engen
  Bereich, und ein Werkzeug, das lockerer prüft als die App, prüft eine Frage,
  die niemand stellt. Und: **Ein Schritt, der unter Linux nicht übersetzbar ist,
  meldet beim ersten Mal nur** (`continue-on-error`, in `pruefen.sh` ohne
  Fehlschlag), sonst färbt ein Tippfehler im Vision-Aufruf den Haken vor dem Push.
- **`continue-on-error` macht den Schritt grün, nicht heil.** Der Vision-Schritt
  stand in der Auflistung der Schritte auf „success", und im Protokoll darunter
  stand ein Übersetzungsfehler. Wer einen Schritt tolerant stellt, damit ein
  ungeprüfter Teil nichts rot färbt, **liest beim ersten Lauf das Protokoll**, nicht
  die Auflistung. Und: Das Protokoll eines laufenden Jobs gibt GitHub nicht heraus
  (404), man wartet auf das Jobende; deshalb eine eigene, kurze Schleife
  (`kamera.yml`, fünf Minuten statt der Stunde der großen CI) für alles, woran man
  iteriert. Zweite Lehre aus demselben Fehler: **Ein eigener Typname kollidiert
  mit dem eines Apple-Rahmens, der später dazukommt.** Vision hat seit macOS 15
  ein `RecognizedText`; der Name in PulseCore war ein Fehler, der erst auftrat, als
  beide in einer Datei standen.
- **Die Swift-Signatur: Der Schlüsselring von swift.org (`all-keys.asc`) kommt
  gzip-komprimiert.** `gunzip` davor, sonst meldet `gpg --import` „no valid
  OpenPGP data found" und die Prüfung sieht aus wie ein Fehler der Signatur.

### Ein eigenes Erkennungsnetz, wenn das Systemwerkzeug eine Klasse nicht trägt

Am 22. Oktober für die Siebensegment-Anzeigen der Zählerkamera gelernt. Apples
Texterkennung hatte 1 von 9 getroffen; die Messung stand fest, die Entscheidung
war, es selbst zu können.

- **Handgebaute Bildverarbeitung auf sieben Fotos ist eine Falle.** Der erste
  Versuch (Schwelle, Zusammenhangskomponenten, Segmentprobe) las 0 von 9, und jede
  Nachbesserung behob ein Foto und brach das nächste. Was trug, war ein kleines
  Faltungsnetz mit CTC-Ausgabe (liest eine ganze Ziffernzeile, kein Einzelschnitt),
  **trainiert auf nachgebauten Anzeigen**, an den echten Fotos nur **geprüft**.
  Dann ist die Zahl ehrlich: Kein Foto hat je ein Gewicht bewegt.
- **Der Generator ist das Produkt.** Gut wurde das Netz erst durch das, was im
  Generator nach den ersten Messungen dazukam: Nebenzeichen, die nicht zur Zahl
  gehören (Einheit, Kennzahl `1.8.0`, eine große Tarifziffer links, Symbole),
  Uhrzeit und Datum mit Doppelpunkt, gedruckte Ziffern vom Typenschild als „nichts“,
  Geisterbilder abgeschalteter Segmente, schräge Schriften, wenig Kontrast. Nach
  jeder Messung die Fehler **ansehen** (`„00400000“` statt `00000` heißt: Die
  kleine „004“ links wird mitgelesen), dann den Generator ändern, nicht das Netz.
- **Am Produkt messen, nicht am Einzelbild.** Das Netz bekommt im Betrieb sechs
  Bilder und braucht vier gleiche (bis 0.139.1 drei). Die Messung macht dasselbe (`evaluate.py`):
  je Foto viele Versuche mit verwackeltem Rahmen, dazu der Leser im Modus der App.
  Einzelbildzahlen sehen schlechter aus und sagen weniger.
- **Dieselbe Verkleinerung überall.** Trainiert und gemessen mit flächengemittelter
  Verkleinerung, gebaut in Python, Swift und JavaScript Punkt für Punkt gleich und
  gegen Referenzwerte geprüft (`lcd-vektoren.json`). Die erste Messung benutzte
  `warpAffine` (bilinear) und maß damit ein anderes Netz als das, das in der App läuft.
- **Das Netz in Swift ausschreiben statt Core ML**, wenn es klein ist (160 000
  Gewichte, 70 Millionen Multiplikationen): Es läuft unter Linux in den Tests, gegen
  dieselben Referenzwerte wie das Training, und die JavaScript-Fassung im Klick-Dummy
  rechnet dasselbe. Ein Modellformat, das nur ein Mac laden kann, hätte nichts davon
  geprüft. Die Gewichte stehen als Zeichenkette im Quelltext, nicht als Ressource
  (`Bundle.module` hätte erst ein Mac-Lauf gezeigt).
- **Eine lange Trainingsschleife auf vier Kernen kostet zehn Minuten je Epoche.**
  Nach jeder Epoche speichern und messen, nicht auf das Ende warten; und bei einer
  Änderung am Generator **ab dem Zwischenstand weitertrainieren**, nicht von vorn.
- **Wenn das Netz an seiner Grenze ist, hilft die Regel dahinter mehr als ein weiteres Training.** In Zählora
  machte eine fünfte Trainingsrunde (Generator erweitert, 160 000 Bilder, 90 Minuten) auf einer blinden Sammlung
  aus 9 falschen Vorschlägen 23. Vier statt drei gleiche Bilder in der Einigung senkten dieselben Fehler über alle
  Sammlungen von 28 auf 8, blind von 12 auf 0, und kosteten ein Sechstel der richtigen. Zuerst die blinde Sammlung
  ablesen, dann beides messen, dann entscheiden. Eine Abwandlung (vier von acht) gab die richtigen zurück und die
  Fehler auch; eine dritte (Stellenzahl) änderte nichts. Beides steht nur in der Messung, nicht im Code.
- **Wikimedia sperrt die Programmierschnittstelle von Cloud-Rechnern** (HTTP 429). Die Kategorieseiten
  (`/wiki/Category:…`) und `Special:FilePath/<Datei>?width=330|1280` gehen, mit eigenem `User-Agent` und einer
  Pause von einigen Sekunden; Lizenz und Urheber stehen in der Dateiseite (`licensetpl_short`, `fileinfotpl_aut`).
- **Die Fotos, an denen man gebaut hat, sind kein Test mehr.** Nach vier Runden „Fehlerbild ansehen, Generator ändern“
  stand auf den sieben Fotos null Fehler, auf neun neuen aber 16 in 1.500 Versuchen. **Vor der Behauptung neue Fotos holen**
  (Wikimedia Commons, `scripts/kamera-netz/README.md`) und die alten Zahlen nicht mehr als Beleg nehmen. Die erste
  Fassung des Eintrags sagte „nie etwas Falsches“; das musste zurückgenommen werden.
- **Neue, realistischere Trainingsdaten machen ein Netz nicht automatisch besser.** Echte Siebensegment-Schriften (DSEG)
  im Generator machten es schlechter: Die Buchstaben „REC“ in Segmentschrift las es als Ziffer. Erst Buchstaben als
  Nebenzeichen, Spiegelungen und kleine Zahlen mit vielen Nullen (so stehen neue Zähler) halfen. Jede Runde an beiden
  Sammlungen messen, nicht nur auf den Trainingsverlust schauen.
- **Zwei Netze, die sich einig sein müssen, fingen die meisten Fehler**, die ein einzelnes machte (17 und 33 auf 360 und 240
  Versuchen, danach 4 und 3), zum Preis von mehr „nichts“. Was beide gleich falsch lesen (eine matte `1` als `7`), fängt
  auch das nicht.
- **Rechenintensive Tests laufen im Release-Bau.** Das Netz rechnet in Swift im Debug-Bau auf dem Mac-Läufer etwa 18-mal
  langsamer als im Release-Bau; 50 Bilder in den Tests machten aus vier Minuten PulseCore 38 und rissen das
  Zeitlimit des iPhone-Auftrags (60 Minuten) — als „abgebrochen“, nicht als Fehler. `scripts/test-core.sh`: alles
  außer den Netz-Tests im Debug-Bau, diese mit `-c release -Xswiftc -enable-testing`. `@_optimize(speed)` auf den
  Rechenschleifen allein brachte nichts Messbares. Ein „abgebrochen“ im Lauf zuerst mit der Laufzeit der Schritte
  gegen das Zeitlimit vergleichen, bevor man einen Fehler im Code sucht.
- **`pkill -f <Muster>` und `ps | grep <Muster> | xargs kill` töten die eigene
  Shell**, wenn das Muster in der eigenen Befehlszeile steht (Ausstieg 144, ohne
  Meldung). Mit `pgrep -af "^python3 train.py"` die Nummer holen und gezielt beenden.
- **Der Schlüsselring von swift.org liegt hinter einer Umleitung**: `curl -L` und
  `www.swift.org`. Ohne beides steht im „Schlüsselring“ eine HTML-Seite
  („Document Has Moved“), und `gpg --import` meldet nur „0 processed“.

## 8. Wann etwas fertig ist

**Fertig heißt: beim Nutzer.** Nicht gepusht, nicht zusammengeführt — bei uns:
ein Bau verarbeitet in TestFlight, belegt mit `Bau N: VALID` aus dem Protokoll,
nicht mit einer Vermutung.

Nach jedem Push und jedem angestoßenen Lauf:

1. **Nachschau planen**, bevor der Zug endet. Nie auf eine Erinnerung warten,
   nie mit `sleep` blockieren.
2. **Grün** → zusammenführen, Auslieferung anstoßen, Zeile im
   Auslieferungsprotokoll nachtragen, zusammengeführte Arbeitszweige löschen,
   Ergebnis melden. Aus einer Cloud-Sitzung heraus geht das Löschen **nicht**:
   `git push origin --delete` antwortet mit `HTTP 403` und darunter mit
   „Everything up-to-date", was wie Erfolg aussieht und keiner ist. Der Zwischen-
   knoten lässt nur Schreiben zu, kein Entfernen. Also einmal versuchen, das
   Ergebnis am `ls-remote` nachsehen und den Zweig sonst stehen lassen — er ist
   zusammengeführt und schadet nicht.
3. **Rot** → Begründung aus dem Protokoll holen, einordnen (Prüf- oder
   Produktfehler), **beheben** und von vorn. Melden, was los war, statt auf
   eine Freigabe zu warten.
4. **Noch offen** → nächste Nachschau planen und **nichts** melden. Eine
   Zwischenmeldung ohne Ergebnis ist eine Störung.

**Nicht jede Version geht den ganzen Weg.** Was nur Dokumente, Prüfskripte oder
den Prototyp anfasst, endet im Hauptzweig. Alles, was am Bau etwas ändert, geht
bis aufs Gerät. Mehrere Versionen dürfen in **einem** Bau zusammenkommen; jeder
Bau kostet einen gemieteten Mac und eine Nummer, die verbraucht ist.

**Pushen darf man, aber jeder Push zählt allein.** Aus „`cancel-in-progress`
hat drei Läufe gekostet" war erst „nie pushen, solange ein Lauf läuft"
geworden, dann Gruppen je Auftrag ohne Abbruch. Die zweite Lösung hat mit dem
Auslöser `pull_request` zusammen jeden Push zweimal hintereinander geprüft und
Fehler-Mails für verdrängte Aufträge erzeugt (Zählora, 24. November). Jetzt:
eine Gruppe je Zweig mit Abbruch, `main` je Commit, und Zusammenführen über
eine Marke am PR, sobald CI grün ist, damit niemand wach sein muss.

> Eine Regel, die aus einem Schaden entstand, gilt nicht weiter, weil der
> Schaden einmal echt war. Sie gilt, solange die **Ursache** steht. Wer sie
> aufschreibt, schreibt die Ursache dazu — sonst überlebt sie ihre Behebung.

---

## 9. Diese Datei fortführen

Am Ende einer Runde, in der etwas Neues teuer war, gehört der Befund hierher —
**im selben Commit wie die Änderung**, nicht in einem Folgeticket.

Was hier hineingehört:

- Ein Befund, der einen Lauf, einen Bau oder mehr als eine Stunde gekostet hat.
- Eine Vermutung, die falsch war, samt dem, was stattdessen zutraf.
- Eine gemessene Antwort von einer fremden Schnittstelle — auch ein 404.
- Eine Regel, die aus einem Fehler entstanden ist, der sich wiederholen kann.

Was nicht hineingehört: was in einer Anleitung steht und beim ersten Versuch
funktioniert hat.

**Beim Eintragen gelten dieselben Regeln wie für alle Dokumente hier:** die
Zahl gemessen oder gekennzeichnet, die falsche Vermutung mit aufgeschrieben,
und der Satz sagt, was zu tun ist — nicht nur, was war.

**Und wenn eine Zeile hier widerlegt wird, wird sie geändert, nicht ergänzt.**
Zwei Stände derselben Auskunft nebeneinander sind schlimmer als keine.

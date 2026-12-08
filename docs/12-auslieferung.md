# 12 – Auslieferung: vom Code in den App Store, ohne Mac

Stand: 2026-09-10, Version 0.113.23

Am 17. August ist Zählora zum ersten Mal in TestFlight gelandet — **ohne
Kabel, ohne Xcode auf dem Rechner des Gründers, ohne einen Klick im
Entwicklerportal.** Gebaut, signiert und hochgeladen hat es ein macOS-Läufer bei
GitHub, gestartet mit einem Knopf im Browser.

Das hat **fünf Läufe** gebraucht. Vier davon sind an je einem echten Befund
gescheitert, und keiner dieser Befunde stand in einer Anleitung, die ich vorher
gelesen hätte. Dieses Dokument hält sie fest, damit das nächste Projekt sie
nicht neu bezahlt.

> **Gegenstück zu `08-baukasten.md`.** Der Baukasten beschreibt, wie geprüft
> wird. Dieses Dokument beschreibt, wie ausgeliefert wird. Beide sind
> unabhängig voneinander übertragbar.

---

## 1. Die eine Erkenntnis, die alles trägt

**Ein iOS-Projekt braucht keinen Mac, sondern einen macOS-Läufer.** Wer eine CI
mit `runs-on: macos-*` hat, hat den Mac schon — es fehlen nur zwei Dinge, und
beide gehen ohne Bildschirm:

- **Signieren** mit einem Schlüssel statt eines Anmeldefensters
  (`-authenticationKeyPath`, `-authenticationKeyID`, `-authenticationKeyIssuerID`).
- **Hochladen** mit `xcrun altool --upload-app --apiKey … --apiIssuer …`.

Meine erste Antwort auf die Frage „geht das nicht auch ohne Mac?" war im Kern
„nein, iOS-Apps brauchen Xcode". Das stimmt — und war trotzdem falsch, weil das
Projekt längst einen hatte. **Wenn eine Antwort auf eine Voraussetzung
verweist, prüfe zuerst, ob sie nicht schon erfüllt ist.**

---

## 2. Die Reihenfolge, die funktioniert

Alles im Browser, auch vom Telefon aus. Die Zahlen sind gemessen, nicht
geschätzt.

| # | Was | Wo | Dauer |
|---|---|---|---|
| 1 | API-Schlüssel in App Store Connect, Rolle **App Manager** | Browser | 5 min |
| 2 | Vier Geheimnisse im Repository: Key-ID, Issuer-ID, `.p8`-Inhalt, Team-ID | Browser | 5 min |
| 3 | **Verteilzertifikat einmalig** über die Schnittstelle anlegen und als Geheimnis ablegen | Ablauf | 2 min |
| 4 | **App-Eintrag** in App Store Connect anlegen | Browser | 10 min |
| 5 | Bauen, signieren, hochladen | Ablauf | 3 min |
| 6 | Exportbestimmungen, Testergruppe, Tester, Bau zuweisen | Browser | 5 min |

**Schritt 4 kommt vor Schritt 5, und das ist nicht offensichtlich:** Die
**App-ID** entsteht beim ersten Bau von selbst, der **App-Eintrag** nicht. Vor
dem ersten Bau steht die Kennung aber nicht in der Auswahlliste von App Store
Connect. Also: einmal bauen lassen (scheitert am Upload), dann den Eintrag
anlegen, dann erneut bauen. Oder Schritt 5 starten und den Eintrag anlegen,
während der Lauf läuft — das Zeitfenster reicht.

---

## 3. Die Befunde, in der Reihenfolge, in der sie zuschlagen

### 3.1 Die Bundle-ID gehört nicht auf eine fremde Domain

```
The app identifier "com.pulsemeter.app" cannot be registered to your
development team because it is not available.
```

`com.pulsemeter.app` war von einem anderen Team belegt. Umgekehrte
Namensschreibweise auf eine Domain, die man **nicht besitzt**, ist eine Wette
gegen alle anderen Apple-Entwickler der Welt — und `com.<produkt>.app` verliert
sie oft.

**Nimm den eigenen Namen:** `de.<nachname>.<produkt>`. Der kollidiert nicht.

**Und entscheide es vor allem anderen.** Die Kennung steckt in der Projektdatei,
in beiden Berechtigungsdateien, in der App-Gruppe, im iCloud-Container, in jeder
Kauf-Kennung, in Tests und Skripten — bei uns an **27 Stellen**. Solange in App
Store Connect noch keine App und kein Kauf existiert, ist das ein Suchen und
Ersetzen. Danach ist es unmöglich, ohne jeden Käufer seinen Kauf zu kosten.

### 3.2 `xcodebuild archive` will ein Development-Profil

```
Communication with Apple failed: Your team has no devices from which to
generate a provisioning profile.
```

**Das ist der teuerste Befund des Tages.** Mit `CODE_SIGN_STYLE=Automatic`
besorgt sich `archive` ein **Development**-Profil und signiert erst beim
Ausführen auf Verteilung um. Ein Entwicklungsprofil verlangt mindestens ein
registriertes Gerät. Ein Konto ohne Kabel hat keins. **Dieser Weg kann nie
durchgehen.**

**Meine erste Erklärung war falsch**, und sie hat einen Lauf gekostet: Ich
hielt die fehlende Angabe `-configuration Release` für die Ursache. Sie wurde
übergeben, und die Meldung blieb wörtlich dieselbe. **Die Profilart hängt nicht
an der Konfiguration.**

Der Ausweg ist **manuelle Signierung**:

1. App-Store-Profile über `POST /v1/profiles` (`profileType: IOS_APP_STORE`)
   anlegen, mit dem Verteilzertifikat verknüpft.
2. Inhalt nach `~/Library/MobileDevice/Provisioning Profiles/<uuid>.mobileprovision`.
3. Bauen mit `CODE_SIGN_STYLE=Manual`,
   `CODE_SIGN_IDENTITY="Apple Distribution"` und
   `PROVISIONING_PROFILE_SPECIFIER` **je Ziel**.

### 3.3 Bauvorgaben auf der Kommandozeile gelten für **alle** Ziele

`CODE_SIGN_ENTITLEMENTS=…` oder `PROVISIONING_PROFILE_SPECIFIER=…` hinter
`xcodebuild` trifft App **und** Erweiterung. Das Widget bekäme dann die
iCloud-Berechtigung der App, die seine eigene Kennung nicht hat.

**Also je Ziel in der Projektdatei, über Variablen:**

```yaml
settings:
  base:
    PULSE_PROFILE_APP: ""          # leer = automatisch, für Simulator und CI
    PULSE_PROFILE_WIDGET: ""
targets:
  App:
    settings: { base: { PROVISIONING_PROFILE_SPECIFIER: $(PULSE_PROFILE_APP) } }
  Widget:
    settings: { base: { PROVISIONING_PROFILE_SPECIFIER: $(PULSE_PROFILE_WIDGET) } }
```

Der Lauf übergibt dann nur die Variablen. Dasselbe Muster trägt
`aps-environment`: `development` in Debug, `production` in Release — fest
eingetragen ist einer der beiden Wege immer falsch.

### 3.4 Berechtigungen brauchen Häkchen an der App-ID

App-Gruppe, iCloud und Push müssen an der App-ID im Portal freigeschaltet sein,
sonst lehnt Apple das **Profil** ab — nicht den Bau, das Profil, und die Meldung
sagt es nicht deutlich.

**Die erste Auslieferung darf ohne sie fahren.** Wir haben die
Berechtigungsdateien für den ersten Bau leer gelassen: Die App läuft
vollständig, nur das Widget bleibt leer und der iCloud-Abgleich aus. Für beides
gab es im Code schon einen Rückfall. **Die zwei Wochen echte Eigennutzung sind
mehr wert als der Abgleich** — sie können sofort anfangen, und die Häkchen
kommen später.

**Seit 0.79.0 versucht der Lauf die Häkchen selbst.**
`scripts/asc-berechtigungen.py` steht vor dem Anlegen der Profile und schaltet
über dieselbe Schnittstelle frei, über die schon Zertifikat und Profile kommen:
`APP_GROUPS`, `ICLOUD` und `PUSH_NOTIFICATIONS` über
`POST /v1/bundleIdCapabilities`.

**Bau 18 hat es beantwortet, und zwar gemessen:**

| Was | Antwort |
|---|---|
| `APP_GROUPS`, `ICLOUD`, `PUSH_NOTIFICATIONS` an der App | 200 — geht |
| `APP_GROUPS` am Widget | 200 — geht |
| `POST /v1/appGroups` | **404** — gibt es nicht |
| `POST /v1/cloudContainers` | **404** — gibt es nicht |

**Hier stand „es bleiben also genau zwei Klicks im Portal". Es waren fünf, und
das hat vom 29. August bis zum 6. September gedauert — fünf verbrauchte
Baunummern und einen Bau im Store, der zwei beworbene Sachen nicht konnte.**

Der Satz stimmte nur zur Hälfte. Die Kennungen **anlegen** sind zwei Klicks,
richtig. Sie **zuordnen** sind drei weitere, an einer anderen Stelle des
Portals, und der Satz „die Häkchen dafür stehen schon" hat genau darüber
hinweggetäuscht: Das Häkchen an der Fähigkeit setzt das Skript, die Liste
dahinter füllt es nicht.

| Schritt | Wo | Was |
|---|---|---|
| Anlegen | *Identifiers* → App Groups | `group.de.karjoth.pulsemeter` |
| Anlegen | *Identifiers* → iCloud Containers | `iCloud.de.karjoth.pulsemeter` |
| Zuordnen | *App IDs* → `de.karjoth.pulsemeter` → App Groups → **Configure** | Gruppe ankreuzen |
| Zuordnen | dieselbe App-ID → iCloud → **Configure** | Behälter ankreuzen |
| Zuordnen | *App IDs* → `…pulsemeter.widget` → App Groups → **Configure** | Gruppe ankreuzen |

Und nach jedem Zuordnen das **Save oben rechts**, samt Rückfrage „Modify App
Capabilities". Ohne das äußere Speichern sieht die Auswahl getroffen aus und ist
es nicht — daran ist es zweimal gescheitert.

**Woran man sieht, dass es steht: an nichts außer einem Bau.** `warum` zeigt
seit 0.108.4 die Fähigkeiten roh — welche eingeschaltet sind, sieht man dort,
welche Kennung ihnen zugeordnet ist, nicht. Am 6. September gegengeprüft,
nachdem Bau 32 durchgegangen war: Die Ausgabe sah aus wie vorher. Apples
Schnittstelle gibt die Zuordnung nirgends her; nur das Signieren beantwortet
die Frage.

Derselbe Lauf hat einen Fehler im Skript aufgedeckt, der teurer hätte werden
können als die 404er: Das Nachlesen gab bei einer Fehlantwort eine **leere
Menge** zurück, und leer heißt für den Aufrufer „nichts eingeschaltet". „Konnte
ich nicht lesen" und „ist nicht da" sahen gleich aus. Seit 0.79.1 sagt es
beides getrennt — dieselbe Regel wie bei den Zeiträumen: zwei Sachverhalte
gehören nicht unter einen Wert.

Es kann den Lauf nicht zu Fall bringen. Was sich nicht setzen lässt, wandert in
eine Liste zum Anklicken, und der Bau fährt wie zuvor mit leeren
Berechtigungen. Nur wenn am Ende alles steht — **nachgelesen, nicht geglaubt**,
also die App-ID noch einmal abgefragt — meldet das Skript `bereit=ja`, und erst
dann zieht `xcodebuild` die beiden Berechtigungsdateien an. Ein Bau, der auf
einer Vermutung signiert, scheitert zwanzig Minuten später an einer Meldung,
die den Grund nicht nennt.

Voraussetzung dafür: Der Code muss den Ausfall aushalten. Bei uns tut er es in
drei Stufen — iCloud, sonst lokal, sonst flüchtig —, und die **mittlere** Stufe
ist die wichtige. Ohne sie fiele der Simulator auf einen flüchtigen Speicher
zurück, die App würde nichts sichern, und **jede** Oberflächenprüfung wäre rot,
ohne dass irgendwo der Grund stünde.

### 3.5 Der Läufer hat mehrere Xcodes, und das voreingestellte ist zu alt

```
Validation failed (409) SDK version issue. This app was built with the
iOS 18.5 SDK. All iOS and iPadOS apps must be built with the iOS 26 SDK
or later.
```

Der Läufer stand auf Xcode 16.4, obwohl 26.3 daneben lag. **Nie das
voreingestellte Xcode nehmen.** Die höchste vorhandene Fassung suchen, per
`xcode-select` setzen — und wenn keine reicht, **auflisten, was da ist**, statt
mit einer Vermutung über das Läuferbild neu zu starten.

**Und das SDK prüfen, nicht die Xcode-Nummer (seit 0.186.3).** Bau 59 ging
durch, kam aber mit einer Mail zurück:

```
ITMS-90725: SDK version issue - This app was built with the iOS 26.2 SDK.
Starting April 2027, iOS and iPadOS apps must be built with the iOS 27 SDK
or later, included in Xcode 27 or later
```

Der Lauf hatte „Xcode ≥ 26" geprüft und war grün: Xcode 26.3 bringt das
iOS-26.2-SDK. Und `macos-26` hilft nicht, das Bild bleibt bei Xcode 26.x —
Xcode 27 hat bei GitHub ein **eigenes Bild `xcode-27`**. Seitdem laufen
`ci.yml` (iPhone, iPad) und `testflight.yml` dort, und
`scripts/xcode-waehlen.sh` bricht in der ersten Minute ab, wenn
`xcrun --sdk iphoneos --show-sdk-version` unter `MIN_SDK` liegt.
`scripts/check-xcode.py` hält Bild, Grenze und Aufruf fest. Beim nächsten
Pflicht-SDK beides gemeinsam heben.

### 3.6 Hochgeladen ist nicht testbar

Vier getrennte Dinge, und jedes einzelne hält den Bau unsichtbar:

1. **Exportbestimmungen** beantworten. Ohne das steht der Bau auf „Missing
   Compliance" und **kein Tester sieht ihn**.
2. Eine **Gruppe für interne Tests** anlegen.
3. **Sich selbst als Tester eintragen** — Kontoinhaber zu sein genügt nicht.
   Das war bei uns der letzte Stolperstein.
4. Den **Bau der Gruppe zuweisen**.

### 3.8 Das CloudKit-Schema muss von Hand in die Produktion

Der iCloud-Abgleich lief seit 0.108.0 nur in der Entwicklungsumgebung. Laden
und TestFlight sprechen mit der Produktion, und dort kennt CloudKit nur die
Datensatztypen, die jemand übertragen hat. Das hat bis 0.141.0 niemand getan;
ein Käufer hat es am 14. Oktober gemeldet. Einmal je Änderung am Datenmodell:

1. `scripts/cloudkit-schema.sh` am Mac, Simulator in iCloud angemeldet. Am Ende
   steht „CLOUDKIT-SCHEMA: angelegt".
2. https://icloud.developer.apple.com → `iCloud.de.karjoth.pulsemeter` →
   Schema → „Deploy Schema Changes…" → Deploy.

**Ohne Mac (seit 0.142.0):** Actions › „CloudKit-Schema“, Modus `hochladen`.
Der Lauf lädt `cloudkit/schema.ckdb` mit `cktool` nach Development und braucht
dafür den Verwaltungsschlüssel `CLOUDKIT_MANAGEMENT_TOKEN` (CloudKit-Konsole ›
Settings › Tokens & Keys). Die Datei wird aus dem Modell abgeleitet und von
`CloudKitSchemaTests` festgehalten. Schritt 2 bleibt in der Konsole, das geht
auch am Telefon.

Ein neuer Bau ist dafür nicht nötig. Woran man es erkennt: In der Konsole
stehen unter Production die Typen `CD_ReadingRecord`, `CD_MeteringPointRecord`
und die übrigen sechs. Die Begründung steht im Baukasten.

### 3.7 Die Käufe stehen im Baukasten

Am 26. August kam die Kette der In-App-Käufe dazu: anlegen, beschriften,
bepreisen, verfügbar machen, Prüfbild hochladen — und die fünf Befunde, die das
gekostet hat, vom Zustand `MISSING_METADATA` über den Beziehungsnamen
`inAppPurchaseAvailability` bis zu den Bildmaßen.

Sie stehen **nicht hier**, sondern in
[`.claude/skills/projekt-baukasten/SKILL.md`](../.claude/skills/projekt-baukasten/SKILL.md),
Abschnitt 5. Diese Datei beschreibt einen Bau; der Baukasten ist die
übertragbare Fassung und lässt sich in ein anderes Projekt kopieren. Zwei
Stände derselben Auskunft wären schlimmer als einer.

---

## 4. Was wann in TestFlight lag

`CHANGELOG.md` sagt, was sich geändert hat. Diese Tabelle sagt, **was auf einem
Telefon gelandet ist** — das ist eine andere Frage, und sie stand bis 0.69.2
nirgends.

Die **Buildnummer ist die Laufnummer** des Arbeitsablaufs
(`CURRENT_PROJECT_VERSION=${{ github.run_number }}`), nicht die Version. Sie
zählt auch bei einem gescheiterten Lauf weiter; die Nummern 1 bis 4 hat App
Store Connect deshalb nie gesehen.

| Build | Version | Datum | Ergebnis | Was neu war |
|---|---|---|---|---|
| 1 | 0.59.1 | 17.08. 09:53 | ✗ | Erster Versuch überhaupt. Bezeichner `com.pulsemeter.app` war bei Apple vergeben |
| 2 | 0.60.0 | 17.08. 10:00 | ✗ | Neuer Bezeichner `de.karjoth.pulsemeter`; Archiv suchte ein Entwicklungsprofil |
| 3 | 0.60.1 | 17.08. 10:08 | ✗ | Verteilprofile über die API; dasselbe Profil-Problem |
| 4 | 0.60.1 | 17.08. 10:18 | ✗ | Wiederholung; Apple lehnte das iOS-18-SDK ab |
| 5 | 0.60.2 | 17.08. 10:25 | ✓ | **Erster Build auf dem Gerät.** Xcode 26 wird jetzt selbst gewählt |
| 6 | 0.62.1 | 17.08. 12:08 | ✓ | Herunterladen-Menü im Verlauf, CSV und PDF |
| 7 | 0.64.0 | 17.08. 18:13 | ✓ | Datum **und Uhrzeit** bei der Ablesung; mehrere Einträge pro Tag |
| 8 | 0.66.0 | 18.08. 06:56 | ✓ | Szenarienprüfungen, Kontraste nach AA, Schaltjahr-Fehler im Vergleich behoben |
| 9 | 0.67.2 | 21.08. 19:41 | ✓ | Hochrechnung für den laufenden Monat, erste Fassung |
| 10 | 0.69.2 | 22.08. 11:43 | ✓ | Der laufende Monat als eigene Leiste unter dem Verlauf |
| 11 | 0.69.2 | 22.08. 14:57 | ✗ | Abgebrochen: derselbe Stand ein zweites Mal geschickt, weil ich nicht nachgesehen hatte, ob Build 10 schon lief |
| 12 | 0.71.0 | 22.08. 14:59 | ✓ | Vergleichskarte nennt ihren Ausschnitt, Vorschau bei allen Zählern — **erster Bau mit Testhinweisen** |
| 13 | 0.72.0 | 22.08. 17:41 | ✓ | Kein Prozentwert mehr, wo zwei Tage gegen acht Monate stehen; knappe Zeilen nennen ihre Tage |
| 14 | 0.73.0 | 22.08. 20:01 | ✓ | Zeilen und Knöpfe auf ihrer ganzen Fläche antippbar, Eintragen und Öffnen ohne Verzögerung, Karte führt in den Verlauf |
| 15 | 0.75.2 | 23.08. 16:53 | ✓ | Die große Zahl folgt dem angetippten Monat; Ablesungen lassen sich ändern und löschen |
| 16 | 0.76.0 | 24.08. 10:31 | ✓ | Jahresansicht zeigt das laufende Jahr statt einer Summe über alle Jahre |
| 17 | 0.77.0 | 24.08. 12:04 | ✓ | Ist und Erwartung auch in der Jahresansicht |
| 18 | 0.79.0 | 26.08. 05:38 | ✓ | Zahlen und Grafiken ziehen überall sofort nach; erster Lauf, der die Häkchen an der App-ID selbst setzt |
| 19 | 0.80.0 | 26.08. 06:47 | ✓ | Die Vergleichskarte nennt den Zeitraum, den sie vergleicht |
| 20 | 0.81.1 | 26.08. 08:28 | ✓ | Die Jahresansicht zeigt, woher das Jahr kommt |
| 21 | 0.90.1 | 28.08. 09:50 | ✓ | **Erster Bau, in dem sich wirklich kaufen lässt.** Die Kaufseite sagt außerdem, was der Store geantwortet hat, statt eine Ursache zu behaupten |
| 22 | 0.92.1 | 28.08. 11:48 | ✓ | Kaufübersicht über eine eigene Zeile im Zähler-Schirm, Stichpunkte statt Fließtext, der Bericht an genau einer Stelle |
| 23 | 0.93.2 | 28.08. 14:51 | ✓ | Einkaufswagen an der Zeile, Preise im Verlauf für einen kostenlosen Nutzer — und dahinter das Blatt zum angetippten Kauf statt zum vorletzten |
| 24 | 0.100.1 | 29.08. 11:35 | ✓ | **Der erste Bau, der Zählora heißt.** Dazu die Erinnerungen als sechster Kauf zu 0,99 €. Die Testhinweise fielen zunächst aus — ein fehlendes `import re` — und wurden über „Testhinweise nachtragen" gesetzt, ohne einen zweiten Bau zu kosten |
| 25 | 0.104.0 | 29.08. 17:45 | ✓ | Kosten hängen am Kauf statt an „gibt es Tarife" — der Knopf „Beispieldaten anlegen" verschenkte bis dahin drei von fünf Käufen. Dazu das Widget auf dem Sperrbildschirm (`accessoryRectangular`, `accessoryInline`) |
| 26 | 0.106.3 | 04.09. 19:32 | ✓ | Kosten für Monat, Quartal und Jahr auf der Übersichtskarte, und das Erklärblatt „Wie diese Zahl entsteht“ hinter der Abschlagszahl — samt der Einspeisevergütung, die der Entwurf bis dahin abzog, ohne sie zu nennen |
| 32 | 0.108.4 | 06.09. 05:31 | ✓ | **Der erste Bau, der den iCloud-Abgleich und das Feld auf dem Sperrbildschirm wirklich mitbringt.** Am Code lag es nie — es fehlten zwei Kennungen im Entwicklerportal und, zweimal übersehen, das äußere *Save* danach. Die Bauten 27 bis 31 sind auf diesem Weg verbraucht worden |
| 33 | 0.113.12 | 10.09. 06:02 | ✗ | **Nie hochgeladen.** `altool` lehnte ab (409, fehlende iPad-Ausrichtungen) und gab trotzdem 0 zurück; der Schritt war grün. Die Suche ging deshalb stundenlang in die falsche Richtung |
| 34 | 0.113.19 | 10.09. 10:45 | ✗ | Derselbe Fehlschlag noch einmal, weil die Ursache im grünen Häkchen versteckt lag |
| 35 | 0.113.20 | 10.09. 11:16 | ✓ | **Erster Bau mit iPad-Unterstützung, der bei Apple ankam.** `UISupportedInterfaceOrientations~ipad` mit allen vier Ausrichtungen, und der Hochladeschritt liest jetzt die Ausgabe von `altool`, statt seinem Rückgabewert zu glauben. VALID nach 93 Sekunden |
| 36 | 0.114.1 | 22.09. 08:41 | ✓ | **Bühne und Leiste: `Verlauf` und `Zähler` stehen auf dem Tablet in zwei Spalten.** Dazu wächst das Diagramm mit der Breite, und das Querformat wird zum ersten Mal geprüft — `testTabletUsesItsWidthInLandscape` dreht und misst, wo die Leiste steht. VALID, Testhinweise eingetragen |
| 37 | 0.117.8 | 26.09. 10:48 | ✓ | **Größte Schrift auf iPad und iPhone SE.** Zahlen brechen nicht mehr in den Ziffern um, Karten stehen oben bündig, gestapelte Zeilen ab den Schriftgrößen für Bedienungshilfen, „Verbrauch je Monat“ statt eines zerbrochenen Tabellenkopfs. Dazu `testNoTextReachesPastTheEdge` auf allen Geräten der CI. Enthält 0.117.3 bis 0.117.6. Bauten zwischen 36 und 37 stehen hier nicht, die Nummern sind dort nicht nachgetragen worden. VALID, Testhinweise eingetragen (Apple nimmt × › ≈ nicht, der Lauf entfernt sie) |
| 38 | 0.118.1 | 29.09. 04:37 | ✓ | **Siri öffnet den Ziffernblock**, nach der dritten Ablesung fragt die App einmal nach einer Bewertung (in TestFlight zeigt iOS das Blatt nie), und die Tabelle im Verlauf nennt ihre Einheit. Enthält 0.118.0 und 0.118.1. VALID, Testhinweise eingetragen |
| 39 | 0.119.1 | 03.10. 12:53 | ✓ | **Der Rundgang.** Nach dem Sichern geht es mit dem nächsten fälligen Zähler weiter, „Überspringen“ und „Fertig“ als Auswege, die Bewertungsfrage erst nach dem Schließen. Enthält 0.119.0 und 0.119.1; der erste CI-Lauf fiel an einer Prüfung, die genau „Sichern“ suchte. VALID, Testhinweise eingetragen |
| 40 | 0.122.1 | 07.10. 11:05 | ✓ | **Für 1.4.1, am App-Code nichts geändert.** Die Fassung trägt nur die neuen Suchbegriffe im Laden („Zählora – Zählerstand ablesen“). VALID, Testhinweise eingetragen |
| 41 | 0.130.0 | 11.10. 12:23 | ✓ | **Immer ein Ausblick.** „Erwartet für 2026“ auf jeder Karte, Monatsausblick auch ohne Ablesung im Monat. Angestoßen vor dem Ende der CI; die fand danach, dass VoiceOver auf der Karte nur „Erwartet für 2026“ ohne Zahl vorlas (behoben in 0.130.1, Bau 42). VALID, Testhinweise eingetragen |
| 42 | 0.131.0 | 12.10. 05:27 | ✓ | **Das Jahresende überall.** Enthält 0.130.1 (VoiceOver liest die Jahreszahl) und 0.131.0 (Jahreszeile im Verlauf bei Monat und Quartal, Tage als Grundlage). Erst nach grüner CI angestoßen. Das Bildschirmfoto derselben CI zeigte danach „Erwartet für 2,026“ im Verlauf, behoben in 0.131.1. VALID, Testhinweise eingetragen |
| 43 | 0.131.2 | 12.10. 06:50 | ✓ | **Korrektur zu Bau 42.** „Erwartet für 2026“ ohne Tausenderzeichen, und ohne Ablesung im Monat nennt die Leiste das eigene Vorjahr, wenn es eins gibt (0.131.1). 0.131.2 betrifft nur die Website. Vor dem Bau am Bildschirmfoto der CI nachgesehen. VALID, Testhinweise eingetragen |
| 44 | 0.133.1 | 13.10. 17:07 | ✓ | **Import aus einer Tabelle** (0.133.0, für 1.5) und **abgeschlossene Monate sagen, woher ihre Zahl kommt** (0.133.1): „erst ab 10. September abgelesen · Monatsende anteilig aus der Ablesung am 12. Oktober“, Vergleichskarte bis zum Monatsletzten. Enthält 0.132.0 (Heizspiegel, nur Website). Erst nach grüner CI angestoßen, vorher die Bilder von Import und Verlauf aus derselben CI angesehen. VALID, Testhinweise eingetragen |
| 45 | 0.134.0 | 19.10. 07:15 | ✓ | **Für 1.5.1, mit den neuen Store-Bildern.** „Schritt 1 von 2“ statt „Zählwerk“, „in einem Tag“ statt „in 1 Tagen“, Importspalte „Zahl am Zähler“, Schaufenster-Haushalt für die Bilder (nur mit Startschalter, im Release-Bau wirkungslos). Gebaut von 8547763; am App-Code gleich mit 301600b, dessen CI auf iPhone und iPad grün war. Vorher alle zwölf gesetzten Store-Bilder angesehen. VALID, Testhinweise eingetragen |
| 46 | 0.138.0 | 23.10. 23:21 | ✓ | **Mit Kamera ablesen** (eigenes Ziffernnetz für Siebensegment-Anzeigen, Rollenzähler über die Texterkennung des Systems, Vorschlag nur zum Übernehmen). Gemessen auf ungesehenen Fotos liest sie etwa 36 % der Versuche richtig; Meterus und Kamstrup liest sie nicht, bei Elster stimmt eine Ziffer nicht. Am echten iPhone noch nicht erprobt. VALID, Testhinweise eingetragen. |
| 47 | 0.139.1 | 24.10. 11:01 | ✓ | **Die Kamera ist ein Kauf** (0.139.0): `ProductID.camera`, 1,99 €, im Bündel (einzeln 10,94 €, Bündel 4,99 €); ungekauft führt der Knopf „Mit Kamera ablesen“ mit Schloss aufs Kaufblatt, Tippen bleibt frei. Kaufseite zählt die Freischaltungen („Alle sechs“, vorher stand dort „vier“). **0.139.1:** Simulator wird vor dem ersten Oberflächentest gestartet (`testAddingAMeterFromTheMetersTab` 72 s → 36 s), Zeitlimit für die Geräteaufträge 90 statt 60 Minuten. In TestFlight kostet der Kauf nichts. VALID, Testhinweise eingetragen. Lauf 614 war nach zwei Fehlstarts in Lauf 613 grün, der iPad-Job im zweiten Versuch (Limit-Abbruch bei langsamem Läufer) |
| 48 | 0.140.0 | 03.11. 09:17 | ✓ | **Für 1.6.** Die Kamera schlägt erst vor, wenn sie dieselbe Zahl **viermal von sechs** gelesen hat (vorher dreimal); auf der blinden dritten Fotosammlung fielen falsche Vorschläge von 12 auf 0. Vorführung ohne Kamera wertet das gezeichnete Bild einmal aus (Oberflächentest). Vor dem Einreichen geprüft: acht Arten schlechter Bilder und Rahmen neben der Anzeige (0.140.1, `docs/kamera/README.md`). Gebaut von 03d689b nach grüner CI auf iPhone und iPad (Lauf 41409640478, iPad im zweiten Versuch nach Zeitlimit des Läufers). VALID, Testhinweise eingetragen |
| 49 | 0.144.0 | 11.11. 17:01 | ✓ | **Erster Schritt zu Kamera Stufe 2.** Die Kamera schlägt keine Zahl vor, die auch in den Bereich der anderen Zahl desselben Zählers passt (`RegisterChoice`), und sagt stattdessen, dass es die andere Zahl sein kann. Dazu die iCloud-Schemata aus 0.141.0/0.142.0. Gebaut von c62466c nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen |
| 50 | 0.148.0 | 12.11. 04:5x | ✓ | **1.7: neuer Preis ab einem Tag, Gas und Heizöl in kWh** (0.146.0 bis 0.147.2): Blatt „Neuer Preis ab …“, Preisverlauf mit Löschen, kWh-Zeile auf der Karte, Heizwert bei Heizöl, Hochrechnung je Preisabschnitt. Dazu aus 0.148.0 die Kosten der Übersicht auf die abgedeckten Tage und Gas in kWh im Bericht. Gebaut von faaff5c nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen |
| 51 | 0.163.0 | 12.11. 10:3x | ✓ | **1.8 „Einfacher“ und 1.9 „Vorher und nachher“ in einem Bau** (0.150.0, 0.160.0 bis 0.163.0): kürzere Übersicht, Verlauf mit zwei Reihen oben, iCloud-Zeile; Wärmepumpenzähler mit Heizprofil, „Heizung gewechselt am …“, Karte „Gas und Wärmepumpe“, Vorher und nachher als teilbares Bild, Kauf „Wärmepumpe“. Gebaut von a389b0c (PR #24) nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen. Neuer iCloud-Typ `CD_HeatingChangeRecord` liegt in Development; ohne Deploy nach Production gleicht der Heizungswechsel nicht ab |
| 55 | 0.180.0 | 24.11. 07:2x | ✓ | **1.9: Kamera mit zwei Zählwerken und „Neu in Zählora“** (0.178.0 bis 0.180.0): Ablesen von Doppeltarif-Zählern mit der Kamera samt Korrekturen für das iPad, dazu das Blatt mit den Neuigkeiten einmal nach einem Update aus `docs/fassungen/1.9.json`. Gebaut von 790ab0d (PR #33) nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen |
| 56 | 0.183.0 | 01.12. 08:0x | ✓ | **1.10 „Heizung im Blick“** (0.182.x bis 0.183.0): Wetterzeile unter dem Monatsvergleich im Verlauf, Ort nur als Postleitzahl auf dem Gerät, Gradtage von zaehlora.de mit eigenem Archiv, Ersatzstation und ehrlichem Satz bei fehlendem Monat; Kauf „Heizung im Blick“ (1,99 €, im Bündel). Gebaut von 03df6f9 (PR #44) nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen |
| 57 | 0.185.0 | 01.12. 10:2x | ✓ | **1.10 bereit zum Einreichen** (0.184.0, 0.185.0): Wetter auf der Vorher-Nachher-Karte (wie kalt es nach dem Wechsel war, mit „Heizung im Blick“ der Strom bei gleichem Wetter), „Neu in Zählora“ für 1.10 aus `docs/fassungen/1.10.json`. Gebaut von 7f66e76 (PR #49) nach grüner CI auf iPhone und iPad. VALID, Testhinweise eingetragen. Diesen Bau an 1.10 hängen |
| 58 | 0.185.1 | 06.12. 17:07 | ✓ | **Verbrauchsblitz für 1.10.1**: neues App-Symbol in Hell, Dunkel und getönt. Gebaut von 4b5a33d (PR #52) nach grüner iPhone-, iPad- und Prototyp-CI. VALID, Testhinweise eingetragen |
| 59 | 0.186.0 | 07.12. 23:59 | ✓ | **Wechsel-Paket**: geschätzte Größe der Wärmepumpe, Angebot prüfen, Mappe als PDF, Kauf `switchpackage` 4,99 € (bei Apple angelegt, READY_TO_SUBMIT). Gebaut von 2ad6e33 (PR #56) nach grüner iPhone-, iPad- und Prototyp-CI. VALID, Testhinweise eingetragen |

Zeitangaben in UTC. Ein ✗ heißt: hochgeladen wurde nichts, die Nummer ist
trotzdem verbraucht.

### Beide Gerätefamilien grün — Lauf 409, 10. September

Seit 0.112.0 laufen die Oberflächenprüfungen zweimal, auf dem iPhone 17 Pro Max
und auf dem iPad Pro 13". **Grün auf beiden zugleich waren sie zum ersten Mal in
Lauf 409, mit 0.113.12.** Dazwischen liegen acht Läufe und rund sieben Stunden
gemieteter Mac.

| Lauf | Version | iPhone | iPad | Was dazwischen lag |
|---|---|---|---|---|
| 405 | 0.113.8 | ✓ | 1 Fehler | Messung eingebaut — und beim Aufschreiben selbst gescheitert |
| 406 | 0.113.9 | 3 Fehler | ✓ | Typunabhängige Suche behob das iPad, der Blätter-Abbruch zerschoss drei iPhone-Prüfungen |
| 407 | 0.113.10 | ✓ | 1 Fehler | Abbruch berichtigt; die Messung lieferte endlich Zahlen |
| 408 | 0.113.11 | ✓ | Abbruch | Zeitgrenze von 75 Minuten schlug zu, kein Ergebnis |
| 409 | 0.113.12 | ✓ | ✓ | **Beide** |

Der Befund am Ende war banal und keine der fünf Vermutungen davor: Der gesuchte
Text stand 157 Punkte unter dem Fensterrand, in normaler Größe, an der richtigen
Stelle. Geblättert wurde nur im falschen Behälter — in einer 33 Punkte hohen
waagerechten Leiste. **Der Fehler saß jedes Mal im Griff, nie in der Sache.**

Was daraus in die Ablaufbeschreibung eingeflossen ist: iPhone und iPad laufen
seit 0.113.13 in **zwei nebeneinander laufenden Aufträgen**. Die Wartezeit ist
die des längeren Zweiges statt der Summe — rund 35 statt rund 75 Minuten —, und
jede Familie ist für sich beantwortbar.

### Ein grünes Häkchen ist keine Ankunft — und `altool` lügt

**Hier stand zuerst, Bau 33 sei „unterwegs verschwunden". Das war falsch.** Er
wurde nie hochgeladen. Im Protokoll stand es wörtlich, zwei Zeilen über dem
grünen Häkchen:

    UPLOAD FAILED with 1 error
    Validation failed (409) Invalid bundle. The „UIInterfaceOrientationPortrait"
    orientations were provided … but you need to include all of the
    „…PortraitUpsideDown, …LandscapeLeft, …LandscapeRight" orientations to
    support iPad multitasking.

`xcrun altool --upload-app` schreibt diesen Fehler und beendet sich mit
**Rückgabewert 0**. Der Schritt wurde grün, der Lauf wurde grün, und die Suche
lief stundenlang in die falsche Richtung: „Apple verarbeitet langsam" statt „es
wurde nie abgeschickt". Zwei Bauten und zwei gemietete Macs.

> **Bei einem Werkzeug, dessen Erfolg man nicht selbst nachprüfen kann, wird die
> Ausgabe gelesen, nicht der Rückgabewert geglaubt.** Auf die Fehlerzeile prüfen
> *und* auf die Erfolgsbestätigung: Fehlt sie, ist das mindestens eine Warnung.

**Der Produktfehler dahinter:** Wer `TARGETED_DEVICE_FAMILY: "1,2"` deklariert,
muss auf dem iPad alle vier Ausrichtungen erlauben. Das gilt seit 0.112.0 und
ist niemandem aufgefallen, weil zwischen damals und dem 10. September kein Bau
zu Apple ging. **Eine Deklaration, die das Zielgerät ändert, ändert auch die
Bedingungen, unter denen das Paket angenommen wird** — und die stehen woanders
als im Code.

Zwei Sicherungen desselben Vormittags haben den Fall überhaupt sichtbar gemacht:
die Unterscheidung „nicht in der Liste" gegen „noch in Verarbeitung", sonst hätte
man weiter gewartet — und die Untergrenze `min_bau` beim Einreichen, sonst wäre
Bau 32 in den Laden gegangen, ohne iPad, während die Store-Seite es mit fünf
iPad-Bildern verspricht.

### Was bei den Testern steht

`altool --upload-app` lädt nur hoch. Die Testhinweise — „Was ist neu" — hängen
nicht am Paket, sondern am Bau in App Store Connect, und dorthin führt nur die
Schnittstelle. Erreichbar sind sie erst, wenn Apple den Bau verarbeitet hat.

Der Ablauf fragte von Anfang an nach diesem Text und schrieb ihn nirgends hin.
Zehn Bauten lang stand bei den Testern nichts. Seit 0.70.0 trägt
`scripts/asc-testflight.py` ihn nach dem Hochladen ein: Es wartet auf die
Verarbeitung, legt die Lokalisierung `de-DE` an oder ändert sie und meldet, wann
der Bau bereitsteht.

**Beim ersten echten Durchgang, Build 12, hat es auf Anhieb gehalten** — zwei
Minuten für Warten und Eintragen, und im Protokoll steht:

```
Bau 12: VALID
Bau 12 steht bereit, die Testhinweise sind eingetragen.
```

Build 13 lief genauso: zwei Minuten von „hochgeladen" bis „bereit". Dauert die
Verarbeitung länger als zwanzig Minuten, endet das Skript grün mit einem Hinweis
— der Bau kommt trotzdem an, und ein roter Lauf für etwas, das niemand beheben
kann, wäre eine Meldung ohne Handlung.

**Was der Ablauf bewusst nicht tut:** Er gibt nichts für **externe** Tester
frei. Das verlangt eine Beta-Prüfung durch Apple und ist eine Entscheidung,
keine Automatisierung. Für die interne Gruppe steht der Bau nach der
Verarbeitung sofort bereit.

**Die Zeile kommt nach jedem Lauf dazu, auch nach einem gescheiterten.** Ohne
sie lässt sich eine Rückmeldung vom Gerät nicht zuordnen: „bei mir sieht das
anders aus" ist ohne „welcher Build?" nicht zu beantworten, und die Antwort
steht sonst nirgends.

---

## 3a. Nachschau-Rezepte

Ein Wecker (`send_later`, `CronCreate`) trägt **zwei Zeilen**: Anlass und den
Namen eines Rezepts von hier, zum Beispiel „Nachschau 1.6, Rezept A". Das
volle Rezept steht nur hier. Vorher standen bis zu zehn Zeilen im Wecker, und
jeder Wecker steht dreifach im Kontext: in der Planung, in der Benachrichtigung
und in der Antwort darauf (`scripts/token-bericht.py`).

**Wann:** Für die Prüfung bei Apple eine Nachschau nach **12 Stunden**, danach
alle 6. Gemessen haben 1.4.1 zwei, 1.5 achtzehn und 1.5.1 dreizehn Stunden
gebraucht. Eine Nachschau alle drei Stunden kostet bei großem Kontext jedes Mal
einen Neuaufbau des Zwischenspeichers (Regel 5 in `CLAUDE.md`).

**Rezept A — Steht die Fassung im Laden?**

1. `python3 scripts/website-fassung.py` zeigt Laden, Repository und Startseite.
2. Im Laden und auf der Website: nichts zu tun außer dem Eintrag unten.
   `website-fassung.yml` hat sie selbst eingetragen; bei Zweifel
   `python3 scripts/website-fassung.py --netz`.
3. Im Laden, aber nicht auf der Website: `website-fassung.yml` von Hand
   auslösen. Fehlt `docs/fassungen/<fassung>.json`, wird der Lauf rot: Datei
   schreiben (Vorlage `1.5.json`).
4. Eintrag in diesem Dokument („Im Laden seit …", Beleg aus
   `itunes.apple.com/lookup`), Zeile in `05-roadmap.md`, mit `[skip ci]`
   committen, `main` und `claude/setup-pruefung-4qyr2u` pushen.
5. Dem Gründer melden, mit dem Link zur Produktseite. Offene Punkte aus
   `06-uebergabe.md` („Offen beim Gründer") erinnern.
6. **Noch in Prüfung:** `einreichen.yml` ohne Bestätigung (nur nachsehen), neue
   Nachschau in 6 Stunden, nichts melden. **Abgelehnt:** `einreichen.yml` mit
   `warum`, Grund einordnen.

**Rezept B — CI grün, dann Bau**

1. `ci.yml` auf `main`: `iphone`, `ipad` und `bilder` grün? Sonst Rezept D.
2. Bilder aus dem Zweig `screenshots` ansehen, **verkleinert**
   (`scripts/bild-klein.sh`).
3. `testflight.yml` anstoßen, Hinweistext aus dem CHANGELOG, auf
   „Bau N: VALID" warten, Zeile in der Tabelle in Abschnitt 3 ergänzen.

**Rezept D — Etwas ist rot**

Zuerst die Schritte des Auftrags über die API ansehen (welcher Schritt?), Logs
nur dort holen, mit `failed_only` und höchstens 40 Zeilen. Ein Log mit 90 Zeilen
ist zur Hälfte Aufräumen („Post job cleanup") und steht danach bei jeder
Antwort im Kontext.

---

## 4a. Der Starttag — er war am 4. September 2026

**Zählora 1.0 ist seit dem 4. September, 23:00 UTC im deutschen App Store.**
Belegt an der Stelle, die auch ein Käufer sieht, nicht am eigenen Skript:

```
https://itunes.apple.com/lookup?id=6802262743&country=de
Zählora – Zähler & Verbrauch | 1.0 | 2026-09-04T23:00:15Z | Gratis
https://apps.apple.com/de/app/id6802262743
```

Der Weg dahin: eingereicht am 2. September, abgelehnt in der Nacht zum
3. September nach Guideline 2.1 (kein Mangel an der App — ein Konto ohne
Prüfhistorie), beantwortet am 3. September mit Text und Bildschirmaufnahme,
erneut eingereicht am 4. September um 05:14, freigegeben nach knapp achtzehn
Stunden. `AFTER_APPROVAL` hat gehalten: Niemand musste einen Knopf drücken.

**Und der eine Handgriff, der automatisch laufen sollte, lief halb.**
`live-schalten.yml` legte das Abzeichen um 00:10 UTC richtig um und pushte —
und wurde danach rot:

```
POST …/actions/workflows/website.yml/dispatches
403 Resource not accessible by integration
```

Ein Push mit dem `GITHUB_TOKEN` löst keinen `on: push` aus, deshalb stößt der
Ablauf die Veröffentlichung ausdrücklich an — und dafür fehlte
`permissions: actions: write`. Fünf Stunden lang stand die App im Laden und die
eigene Seite sagte „Bald im App Store". Behoben in 0.106.6, samt einer Prüfung
am Ende des Ablaufs, die die **Seite abruft** statt den Push zu zählen.

### Die dreizehnte, 1.9 — eingereicht und freigegeben am 29. November

Kamera mit zwei Zählwerken und „Neu in Zählora“ nach einem Update. Vom
Gründer freigegeben („Jetzt einreichen“). Bau 55, VALID seit 24. November.
`einreichung.yml` mit `fassung=1.9` und `fuellen` legte die Fassung an
(20 von 21 stehen, offen nur die Zeile „Sechs Käufe bereit“, die mit 8 von 8
`APPROVED` erfüllt ist). Danach `einreichen.yml` mit `min_bau=55`
(Lauf 46266981328):

    ✓ Bau 55 an die Fassung gehängt
    ✓ Einreichung angelegt (cc12ee9f)
    ✓ Fassung 1.9 der Einreichung hinzugefügt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

**Im Laden seit 29. November**, gemessen am 30. November 01:2x UTC:
`itunes.apple.com/lookup?bundleId=de.karjoth.pulsemeter&country=de` nennt
1.9, `scripts/website-fassung.py` meldet Startseite und `entwicklung.html`
auf 1.9 (von `website-fassung.yml` selbst eingetragen). Unter einem Tag in
der Prüfung.

**Weiter offen:** Der Beschreibungstext von „Alles freischalten“ sagt bei
Apple noch „sechs“. `berechtigungen.yml` (Lauf 46266829161) bekam wieder
`409 Cannot edit InAppPurchaseLocalization when it is in ACTIVE state`. Über
die Schnittstelle geht es nicht, nur von Hand in App Store Connect.

### Die zwölfte, 1.8 — mit Heizungswechsel und Export, im Laden seit 17. November

**„Einfacher“, Heizungswechsel (früher als 1.9 geplant) und „Alle Zähler als
Tabelle“** in einer Fassung, so vom Gründer am 15. November auf der Karte
gewählt. Bau 54 (0.173.0 mit der Doku aus #26), eingereicht am 15. November um
19:35 UTC. Am 17. November um 00:03 UTC meldete `itunes.apple.com/lookup` 1.8.

**Zwei Vereinbarungen, nicht eine.** Der erste Bau scheiterte mit 403
`REQUIRED_AGREEMENTS_MISSING_OR_EXPIRED`. Nachdem der Gründer zugestimmt hatte,
lief der Bau durch, aber der neue Kauf „Wärmepumpe“ ging nicht mit:
`STATE_ERROR.IAP_SUBMISSION_NOT_ALLOWED_PROVIDER_MISSING_VALID_CONTRACT`.
Dahinter steckte die Vereinbarung für bezahlte Apps unter Business. Erst als er
die am 16. November auch angenommen hatte, ließ sich der Kauf nachreichen,
während die Fassung wartete (`asc-einreichen.py`, seit 0.173.1). Mit der
Freigabe kostet das Bündel 7,99 € für alle sieben Freischaltungen (0.173.2).

### Die elfte, 1.7 — eingereicht und freigegeben am 12. November

**Neuer Preis ab einem Tag, Gas und Heizöl in kWh**, aus der Mail eines
Käufers. Vom Gründer am 12. November freigegeben („mach 1.7 live"), statt bis
zum 2. Dezember zu warten. Bau 50 (0.148.0), eingereicht um ca. 06:20 UTC
(Lauf 43165418536), um 09:15 UTC noch `WAITING_FOR_REVIEW`, seit 16:59 UTC
im Laden (`itunes.apple.com/lookup`, Fassung 1.7). Die Website nennt 1.7 seit
dem 13. November (`website-fassung.yml`, a50a3e3).

**Gemessen:** Von der Einreichung bis in den Laden vergingen gut zehneinhalb
Stunden.

### Die zehnte, 1.6 — eingereicht am 3. November

**Ablesen mit der Kamera** als sechster Kauf (1,99 €), dazu „Alles freischalten"
mit allen sechs für 4,99 €. Vom Gründer freigegeben am 2. November („mache du
nochmal ausgiebige test als test und quantität experte und bringe es dann
live"); die Prüfungen davor stehen in `docs/kamera/README.md`, Abschnitt
„Geprüft vor 1.6". Bau 48 (0.140.0), VALID seit 03.11.

Eingereicht um 09:54 UTC (Lauf 41614691123):

    ✓ Bau 48 an die Fassung gehängt
    ✓ Kauf de.karjoth.pulsemeter.reminders zur Prüfung eingereicht
    ✓ Kauf de.karjoth.pulsemeter.camera zur Prüfung eingereicht
    ✓ Fassung 1.6 der Einreichung hinzugefügt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

**Befund dabei:** Der Kauf „Erinnerung" stand seit seiner Anlage auf
`READY_TO_SUBMIT`, also nie verkauft. Ein Kauf in diesem Zustand ist ein
Entwurf; erst `POST v1/inAppPurchaseSubmissions` schickt ihn mit. Das macht
`asc-einreichen.py` seit 0.140.1 bei jeder Einreichung von selbst
(`kaeufe_einreichen`).

**Offen:** Der Beschreibungstext von „Alles freischalten" steht bei Apple noch
auf dem alten Wortlaut. Ein freigegebener Kauf (`ACTIVE`) lässt sich über die
Schnittstelle nicht ändern (`409 Cannot edit InAppPurchaseLocalization when it
is in ACTIVE`).

### Die neunte, 1.5.1 — eingereicht am 19. Oktober

**Neue Bilder im Laden**, gesetzt mit Überschrift aus dem Schaufenster-Haushalt
(0.134.0), dazu „Schritt 1 von 2" statt „Zählwerk" und „in einem Tag". Vom
Gründer freigegeben („ja kannst einreichen"), nachdem er die zwölf Bilder
gesehen hatte. Bau 45, VALID seit 07:20 UTC.

Gefüllt 21 von 21 um 08:40 UTC; dabei die zehn alten Bilder entfernt und
zwölf neue hochgeladen. **Der erste Versuch zum Absenden scheiterte** eine
Minute nach dem Hochladen mit `500 An unexpected error occurred`. Der zweite
zwei Minuten später nahm die schon vorbereitete Einreichung wieder auf und
ging durch:

    ✓ Vorbereitete Einreichung gefunden (ddb7d387)
    · Die Fassung liegt bereits darin — es wird nur abgeschickt.
    Eingereicht. Zustand: WAITING_FOR_REVIEW

**Im Laden seit 19. Oktober, 22:04 UTC**, gut dreizehn Stunden nach dem
Einreichen, belegt an der Produktseite in drei Ländern
(`itunes.apple.com/lookup`, `country=de`, `at` und `ch`: `1.5.1 |
2026-10-19T22:04:26Z`, sechs Bilder, das erste `01-store-uebersicht.jpg`).

**Die Website zog zum ersten Mal von selbst nach:** `website-fassung.yml` lief
planmäßig um 00:19 UTC, trug 1.5.1 aus `docs/fassungen/1.5.1.json` ein,
zählte auf neun Fassungen hoch, stieß die Veröffentlichung an und fand die
Zeile danach auf `zaehlora.de/entwicklung`. Zwei Stunden und fünfzehn Minuten
nach der Freigabe statt fünf Tage wie bei 1.5.

**Länder:** Verkäuflich in 175 Ländern (`einreichung.yml`, „Verfügbarkeit"),
darunter Österreich, die Schweiz und Luxemburg, alle mit deutscher
Produktseite. Am 20. Oktober nachgesehen, weil der Gründer fragte, ob die App
nur in Deutschland steht.

### Die achte, 1.5 — eingereicht am 14. Oktober

**Import aus einer Tabelle, Ausblick aufs Jahresende, abgeschlossene Monate
beschriftet**, vom Gründer freigegeben („freigegeben“), drei Wochen vor dem
geplanten 4. November. Bau 44 (0.133.1), VALID seit 13. Oktober 17:13 UTC.
Gefüllt 21 von 21 um 04:29 UTC, eingereicht um 04:29 UTC, belegt aus dem
Protokoll:

    ✓ Bau 44 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

**Im Laden seit 14. Oktober, 22:44 UTC**, belegt an der Produktseite
(`itunes.apple.com/lookup`: `1.5 | 2026-10-14T22:44:49Z`). Gut achtzehn
Stunden nach dem Einreichen. Nachgesehen erst am 19. Oktober: Die Nachschau
war für 07:32 UTC am 14. geplant und kam erst fünf Tage später an, weil die
Sitzung bis dahin ruhte. `entwicklung.html` und die Startseite trugen bis
dahin noch 1.4.1 als neueste Fassung und den Import als „Als Nächstes“;
nachgezogen in 0.133.4. Daraus ist ein Ablauf geworden, kein Handgriff mehr:
`website-fassung.yml` trägt eine freigegebene Fassung selbst ein (0.133.5),
`einreichen.yml` lässt nicht einreichen, solange `docs/fassungen/<fassung>.json`
fehlt.

### Die siebte, 1.4.1 — eingereicht am 7. Oktober

**Nur die Suchbegriffe**, auf Ansage des Gründers („du kannst jetzt schon
ja“). Name „Zählora – Zählerstand ablesen“, Untertitel „Verbrauch: Strom,
Gas, Wasser“, neues Schlagwortfeld (`09-appstore.md`). Bau 40 aus
unverändertem App-Code, hochgeladen 11:05 UTC, VALID um 11:07. Gefüllt 21 von
21, eingereicht um 11:08 UTC, belegt aus dem Protokoll:

    ✓ Bau 40 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

**Im Laden um 13:16 UTC am 7. Oktober**, belegt an der Produktseite
(`itunes.apple.com/lookup`: `1.4.1 | Zählora – Zählerstand ablesen |
2026-10-07T13:16:44Z`). Gut zwei Stunden nach dem Einreichen, die kürzeste
Prüfung bisher. Aufgefallen erst am 8. Oktober: Die Nachschau hing wieder an
der Sitzung, und die Sitzung war neu gestartet. README, CLAUDE.md und das
JSON-LD der Startseite tragen den Namen seit 0.125.0.

Erste Messung mit `scripts/store-rang.py` am 8. Oktober, einen Tag danach:
„zählerstand ablesen", „gas ablesen" und „wasser ablesen" auf **1**,
„stromzähler ablesen" auf 2, „zählerstände" von über 50 auf 26. Nur
„zählerstand" allein blieb über 50.

### Die sechste, 1.4 — freigegeben am 5. Oktober

**Der Rundgang**, einen Tag nach 1.3, auf Ansage des Gründers („ok ja“).
Eingereicht um 14:30 UTC mit Bau 39 (0.119.1), belegt aus dem Protokoll:

    ✓ Bau 39 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

`min_bau: 39`, Füllen ohne Fehlschlag (21 von 21), Bildschirmfotos aus 1.3.

**Im Laden um 16:42 UTC am 5. Oktober**, belegt an der Produktseite
(`itunes.apple.com/lookup`: `1.4 | 2026-10-05T16:42:11Z`). Rund
sechsundzwanzig Stunden von der Einreichung, ein Sonntag dazwischen und damit
die längste Wartezeit bisher. Die Nachschau um 00:37 UTC lief nicht: Sie hing
an der Sitzung (`CronCreate`), und die war ruhig. Aufgefallen ist es erst am
nächsten Morgen, als der Gründer nach dem Stand fragte; die Website kannte
1.4 bis dahin nicht. Eine Nachschau für etwas, das öffentlich sichtbar wird,
gehört in `send_later`, nicht in die Sitzung.

### Die fünfte, 1.3 — freigegeben am 3. Oktober

**Vier Tage vor dem Termin, auf Ansage des Gründers** („wir können auch
schon heute das nächste releasen“). Direkt zum Ziffernblock aus Erinnerung,
Sperrbildschirm und Siri, die Einheit in der Tabelle, größte Schrift auf iPad
und iPhone SE, dazu die Bewertungsfrage. Eingereicht um 07:35 UTC mit Bau 38
(0.118.1), belegt aus dem Protokoll:

    ✓ Bau 38 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

`min_bau: 38`. Neue Beschreibung und Schlagwörter aus `09-appstore.md`,
Support- und Marketing-Adresse erstmals auf `zaehlora.de`. Die
Datenschutz-Adresse ging erst im zweiten Anlauf: Der erste nahm den
gesperrten App-Eintrag der laufenden Fassung (behoben in 0.118.13). Die
Bildschirmfotos übernimmt Apple aus 1.2.

**Im Laden um 19:06 UTC**, belegt an der Produktseite
(`itunes.apple.com/lookup`: `1.3 | 2026-10-03T19:06:14Z`). Rund elfeinhalb
Stunden von der Einreichung bis in den Laden, an einem Samstag. Um 16:41 UTC
stand die Fassung noch auf `WAITING_FOR_REVIEW`.

### Die vierte, 1.2 — freigegeben am 24. September

**Die erste Fassung im Zwei-Wochen-Takt.** Zwei Spalten auf dem iPad im
Querformat, und das Diagramm wächst mit der Breite. Eingereicht um 18:55 UTC
mit Bau 36, belegt aus dem Protokoll:

    ✓ Bau 36 an die Fassung gehängt
    Eingereicht. Zustand: WAITING_FOR_REVIEW

`min_bau: 36` stand dabei, damit kein älterer Bau ohne die Spalten angehängt
wird. Die Bildschirmfotos hat Apple aus 1.1 übernommen; sie zeigen das
Hochformat und sind damit nicht falsch, werden aber mit 1.3 erneuert.

`IN_REVIEW` um 00:04 UTC, im Laden am Morgen des 24. September. Die genaue
Uhrzeit ist nicht protokolliert: Die geplante Nachschau fiel mit der Sitzung
weg, und belegt ist erst die Abfrage um 18:26 UTC (`Fassung 1.2:
READY_FOR_SALE`); die Produktseite nannte da „vor 13 Stunden". Rund elf Stunden
von der Einreichung bis in den Laden.

### Und die dritte, 1.1 — freigegeben am 10. September

**Die erste Fassung, die auf dem iPad läuft.** Seitenleiste statt Tableiste,
Zähler nebeneinander statt untereinander. Eingereicht um 11:22 UTC mit Bau 35,
`IN_REVIEW` um 14:05, `READY_FOR_SALE` am selben Abend. Rund acht Stunden von
der Einreichung bis in den Laden.

Der Weg dorthin hat an einem Tag drei Bauten gekostet, und keiner der drei ist
am Produkt gescheitert:

| Bau | Was passierte |
|---|---|
| 33 | `altool` lehnte ab (fehlende iPad-Ausrichtungen) und gab 0 zurück. Der Schritt war grün, bei Apple kam nichts an |
| 34 | Derselbe Fehlschlag noch einmal, weil die Ursache im grünen Häkchen steckte |
| 35 | Ausrichtungen berichtigt, Hochladeschritt liest jetzt die Ausgabe. `VALID` nach 93 Sekunden |

Drei Sicherungen desselben Vormittags haben verhindert, dass daraus ein Schaden
wurde: die Unterscheidung „nicht in der Liste" gegen „noch in Verarbeitung",
die Untergrenze `min_bau` beim Einreichen — sonst wäre Bau 32 ohne iPad in den
Laden gegangen, während die Store-Seite es mit fünf iPad-Bildern verspricht —
und ein Nachtrag-Lauf, der rot wird, wenn er nichts eingetragen hat.

### Und die zweite Fassung, 1.0.1 — freigegeben am 7. September

```
Fassung 1.0.1: READY_FOR_SALE, appVersionState READY_FOR_DISTRIBUTION
reviewSubmissions 68046b63 — submittedDate 2026-09-06T05:53:26, state COMPLETE
```

Eingereicht am 6. September um 05:53 UTC, freigegeben gut sechsundzwanzig
Stunden später, ohne Rückfrage. Darin Bau 32 — der erste, der den
iCloud-Abgleich und das Feld auf dem Sperrbildschirm wirklich mitbringt.

**Eine zweite Fassung ist nicht dasselbe wie die erste**, und zwei Stellen
haben das bis dahin nicht gewusst:

- `versionString` stand fest auf `"1.0"`, und beide Skripte nahmen sonst den
  ersten Eintrag der Fassungsliste. Mit zwei Fassungen ist das eine Wette auf
  Apples Sortierung. Seit 0.110.0 kommt die Fassung aus `PULSE_FASSUNG`, und
  beide Abläufe fragen beim Start danach.
- Die Versionshinweise stehen in `09-appstore.md` je Fassung untereinander, und
  gelesen wurde der **erste** Block. 1.0.1 hätte den Text von 1.0 bekommen —
  ohne dass es auffällt, weil ein Text ja dasteht.

**Und das öffentliche Verzeichnis hinkt der Freigabe hinterher.** Als App Store
Connect `READY_FOR_SALE` meldete, gab `itunes.apple.com/lookup` noch 1.0
zurück. Kein Fehler, nur Verzögerung — aber wer das Verzeichnis für die
Auskunft hält, meldet „noch nicht durch", während es durch ist.

### Was am Starttag von Hand passiert

Zwei Handgriffe bleiben, und beide dauern eine Minute. Sie stehen hier, weil sie
am Starttag ganz unten auf einer langen Liste stehen würden.

**1. Den App-Store-Knopf auf der Website umlegen.** `live-schalten.yml` tut das
von selbst, sobald Apple die Fassung auf `READY_FOR_SALE` stellt — aber der
Stundenplan von GitHub ist keine Zusage. Gemessen am 29. August: Der Ablauf lag
ab 12:12 UTC auf `main` und feuerte in sechs Stunden **einmal**, um 16:47 statt
um :23. Geplante Läufe werden bei Last eingereiht und ausgelassen, und in einem
ruhigen Depot heißt das Stunden.

Also am Starttag selbst auslösen und **nachsehen**, nicht warten:

```
Actions → „Live schalten" → Run workflow → main
```

Danach `https://zaehlora.pages.dev` aufrufen: Steht dort statt „Bald im App
Store" das Abzeichen mit dem echten Verweis, ist es erledigt. Steht es nicht da,
sagt das Protokoll des Laufs, was Apple geantwortet hat — ein fehlgeschlagener
Aufruf schaltet **nicht** um, sondern lässt den Knopf stehen (das ist Absicht:
Eine unerreichbare Schnittstelle ist keine Aussage über den Laden).

**2. Den Bau für die Öffentlichkeit freigeben**, falls die Fassung auf
`PENDING_DEVELOPER_RELEASE` steht statt sich selbst zu veröffentlichen. Das
hängt daran, was in App Store Connect unter „Version Release" gewählt ist; bei
uns steht `AFTER_APPROVAL`, also erledigt Apple es selbst.

---

## 5. Die Kleinigkeiten, die je einen Lauf kosten

| Falle | Was zu tun ist |
|---|---|
| **Buildnummer doppelt** | App Store Connect nimmt jede Nummer **einmal**. `CURRENT_PROJECT_VERSION=${{ github.run_number }}` |
| **Drei Zertifikate, dann Schluss** | Zertifikat **einmal** anlegen und als Geheimnis ablegen. Ein frischer Läufer legt sonst jedes Mal ein neues an |
| **PKCS#12 lässt sich nicht einlesen** | `openssl pkcs12 -export -legacy`. OpenSSL 3 erzeugt sonst ein Format, das der Schlüsselbund mit „MAC verification failed" ablehnt — das sieht nach falschem Kennwort aus und ist keins |
| **`codesign` wartet auf ein Kennwort** | `security set-key-partition-list -S apple-tool:,apple:,codesign:` nach dem Import. Ohne das läuft der Auftrag in die Zeitgrenze |
| **Falsches Profil am falschen Ziel** | Apples `filter[identifier]` filtert als **Präfix**: Die Abfrage nach `de.x.app` liefert auch `de.x.app.widget`. Genau vergleichen, nicht das erste Ergebnis nehmen |
| **Zugangsdaten fehlen** | Die Prüfung darauf als **ersten** Schritt. Sonst läuft der Auftrag zwanzig Minuten und scheitert an einer Meldung, die nicht sagt, welches Geheimnis fehlt |

---

## 6. Geheimnisse schreiben, nicht abtippen

Ein Verteilzertifikat als Base64 sind rund viertausend Zeichen. Die aus einem
Protokoll in ein Formularfeld zu übertragen — auf einem Telefon — ist keine
Automatisierung, und ein privater Schlüssel, der durch die Zwischenablage geht,
liegt danach in der Zwischenablage.

GitHub nimmt Geheimnisse nur **versiegelt** an: öffentlichen Schlüssel des
Repositories holen, Wert in eine Sealed Box legen, `PUT` auf
`/actions/secrets/<name>`. Der Klartext verlässt den Lauf nie.

Dafür braucht der Ablauf ein **fein granuliertes** Token mit
„Secrets: Read and write". Ein klassisches Token mit `repo` genügt **nicht** —
das ist die häufigste Verwechslung.

**Ein Token mit Schreibrecht auf Geheimnisse ist nicht nichts.** Deshalb gibt es
den Weg auch ohne: dann legt der Ablauf die Werte als Artefakt ab und jemand
trägt sie von Hand ein. Diese Wahl gehört dem Betreiber, nicht dem Werkzeug.

---

## 7. Was das Vorgehen an sich gelehrt hat

**Der Fehlschlag ist die Auskunft.** Fünf Läufe, vier Befunde — und **zweimal
war meine Vermutung falsch und das Protokoll richtig**: einmal bei
`-configuration Release`, einmal bei der Ursache des roten Oberflächentests. Der
Reflex, aus einer Meldung eine Erklärung zu bauen und danach zu handeln, hat
mehr gekostet als das Lesen.

**Ein schneller Fehlschlag ist billig.** Die Läufe scheiterten nach 80 bis 130
Sekunden. Bei dieser Länge lohnt es, zu probieren statt zu grübeln. Genau
deshalb gehört die Zugangsprüfung nach vorn: Sie macht den billigen Fehlschlag
noch billiger.

**Zwei rote Läufe mit derselben Meldung sind kein Fortschritt.** Beim zweiten
Mal derselben Diagnose ist die Ursache nicht im Code — dann melden statt
basteln. Bei uns fehlte der App-Eintrag, und den kann kein Skript anlegen.

**Eine Prüfung, die grundlos anschlägt, ist schlechter als keine.** Nach vier
Fehlern durch ein deutsches Anführungszeichen mit **geradem** Schlusszeichen
habe ich eine Suche nach dem Muster gebaut. Sie fand 24 Stellen, von denen keine
einzige schadete — in einem Kommentar ist das Zeichen harmlos. Die richtige
Prüfung testet nicht das Zeichen, sondern die **Folge**: Python übersetzen,
YAML laden, **jeden `run:`-Block durch `bash -n`**. Dieselbe Lehre wie bei den
wackligen Oberflächenprüfungen, nur in einer anderen Sprache.

---

## 8. Auf ein neues Projekt übertragen

Vier Dateien tragen das Ganze. Auszutauschen ist darin nur die Kennung.

| Datei | Was sie tut |
|---|---|
| `.github/workflows/zertifikat.yml` | Einmal: Schlüsselpaar, Zertifikat über die Schnittstelle, PKCS#12, als Geheimnis |
| `.github/workflows/testflight.yml` | Jedes Mal: Xcode wählen, Zugang prüfen, Zertifikat einlesen, Profile anlegen, archivieren, ausführen, hochladen |
| `scripts/asc-zertifikat.py` | Spricht mit Apple über Zertifikate |
| `scripts/asc-profil.py` | Spricht mit Apple über Profile |
| `scripts/gh-geheimnis.py` | Versiegelt und schreibt Repository-Geheimnisse |

Dazu in der Projektdatei: `PROVISIONING_PROFILE_SPECIFIER` und
`CODE_SIGN_ENTITLEMENTS` je Ziel als Variable, leer als Vorgabe.

**Und die Reihenfolge aus Abschnitt 2 einhalten.** Sie ist nicht beliebig — sie
ist das, was von fünf Fehlschlägen übrig geblieben ist.

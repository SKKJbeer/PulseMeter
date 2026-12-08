#!/usr/bin/env bash
# Alles, was die CI prüft — nur hier, auf dem Mac, und in einem Bruchteil der
# Zeit.
#
# **Warum es das gibt.** Ein CI-Lauf braucht zwölf bis fünfzehn Minuten, und
# das meiste davon ist Arbeit, die auf einem Mac schon getan ist: Läufer
# anfordern, Repository holen, Homebrew, XcodeGen, und vor allem ein Build von
# null. Lokal bleibt das Ableseverzeichnis liegen; nach dem ersten Durchgang
# baut Xcode nur noch das Geänderte. Aus fünfzehn Minuten werden je nach
# Änderung zwanzig Sekunden bis zwei Minuten.
#
# Die Reihenfolge ist nach Kosten sortiert, nicht nach Wichtigkeit: Was in
# einer Sekunde bricht, soll auch in einer Sekunde brechen. Ein Tippfehler im
# Rechenkern darf nicht erst nach dem App-Build auffallen.
#
# Aufruf:
#   scripts/pruefen.sh              alles, wie die CI
#   scripts/pruefen.sh schnell      ohne App-Build — Sekunden statt Minuten
#   scripts/pruefen.sh app          nur App-Build und Oberflächentests
#   scripts/pruefen.sh bilder       nur die Screenshots (setzt einen Build voraus)
#
# Schalter:
#   --nur <Name>    nur eine Oberflächenprüfung (Teilname genügt)
#   --ohne-bilder   Screenshots überspringen
#   --seriell       Oberflächentests nacheinander statt auf mehreren Simulatoren
#   --sauber        Ableseverzeichnis vorher wegräumen (wie die CI, langsam)
#   --melden        Ergebnis in den Zweig `pruefungen` schreiben, damit eine
#                   Sitzung ohne Zugriff auf diesen Rechner es sehen kann
set -uo pipefail
cd "$(dirname "$0")/.."

SCOPE="alles"
ONLY=""
SHOTS=1
PARALLEL=1
CLEAN=0
REPORT=0

while [ $# -gt 0 ]; do
  case "$1" in
    alles|schnell|app|bilder) SCOPE="$1" ;;
    --nur) shift; ONLY="${1:-}" ;;
    --ohne-bilder) SHOTS=0 ;;
    --seriell) PARALLEL=0 ;;
    --sauber) CLEAN=1 ;;
    --melden) REPORT=1 ;;
    -h|--hilfe|--help) sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unbekannter Schalter: $1" >&2; exit 2 ;;
  esac
  shift
done

# ---------------------------------------------------------------- Darstellung

BOLD=$'\033[1m'; DIM=$'\033[2m'; RED=$'\033[31m'; GREEN=$'\033[32m'
YELLOW=$'\033[33m'; RESET=$'\033[0m'
START=$(date +%s)
FAILED=()

step() { printf "\n%s▸ %s%s\n" "$BOLD" "$1" "$RESET"; }
ok()   { printf "  %s✓%s %s %s(%ss)%s\n" "$GREEN" "$RESET" "$1" "$DIM" "$2" "$RESET"; }
bad()  { printf "  %s✗%s %s %s(%ss)%s\n" "$RED" "$RESET" "$1" "$DIM" "$2" "$RESET"; FAILED+=("$1"); }
note() { printf "  %s%s%s\n" "$DIM" "$1" "$RESET"; }

# Führt einen Schritt aus, misst ihn und merkt sich einen Fehlschlag, ohne
# abzubrechen: Wer drei Dinge kaputt gemacht hat, will alle drei sehen und
# nicht dreimal starten. Ausnahme ist der App-Build — was danach kommt, setzt
# ihn voraus.
run() {
  local name="$1"; shift
  local began; began=$(date +%s)
  if "$@" > /tmp/pulse-schritt.log 2>&1; then
    ok "$name" "$(( $(date +%s) - began ))"
    return 0
  fi
  bad "$name" "$(( $(date +%s) - began ))"
  tail -25 /tmp/pulse-schritt.log | sed 's/^/    /'
  return 1
}

# ------------------------------------------------------------------ Vorsorge

# Auf einem Mac läuft alles. Unter Linux läuft, was ohne Xcode geht — und der
# Rest wird benannt statt verschwiegen. Dasselbe Skript an beiden Orten heißt:
# Der Ablauf kann nicht auseinanderlaufen, und niemand muss sich zwei merken.
# Unter Linux liegt die Swift-Toolchain nicht auf dem Pfad (siehe CLAUDE.md).
# Ohne diese Zeile bricht der Rechenkern mit „swift: command not found“ ab —
# ein Fehlschlag, der wie ein Testfehler aussieht und keiner ist.
if ! command -v swift >/dev/null 2>&1 && [ -x /opt/swift/usr/bin/swift ]; then
  PATH="/opt/swift/usr/bin:$PATH"
  export PATH
fi

APPLE=0
if command -v xcodebuild >/dev/null 2>&1; then
  APPLE=1
elif [ "$SCOPE" = "app" ] || [ "$SCOPE" = "bilder" ]; then
  printf "%sxcodebuild fehlt.%s „%s“ braucht Xcode.“ Auf einem Mac: scripts/setup-mac.sh.\n" \
    "$RED" "$RESET" "$SCOPE"
  exit 1
fi

if [ "$CLEAN" = "1" ]; then
  step "Ableseverzeichnis wegräumen"
  rm -rf build/DerivedData
  note "Der nächste Build läuft von null — wie auf der CI."
fi

# ------------------------------------- 1. Was in einer Sekunde brechen könnte

if [ "$SCOPE" != "bilder" ]; then
  step "Sofortprüfungen"
  run "Zeichenketten" python3 scripts/check-strings.py || true
  # Fremde Fotos, öffentliches Repository: Eine Creative-Commons-Lizenz gilt nur
  # mit Namensnennung. Und der Kamera-Leser steht zweimal da, in Swift und im
  # Klick-Dummy; beide lesen dieselben Fälle (0.135.0).
  run "Kamerafotos" python3 scripts/check-kamerafotos.py || true
  run "Kamera-Leser und Ziffernnetz im Klick-Dummy" node scripts/check-kamera-js.mjs || true
  # Die Gewichte stehen als Quelle, in der App und im Klick-Dummy; die Beispielzähler
  # des Entwurfs kommen aus einem Skript. Weichen sie ab, prüft die App ein anderes
  # Netz als der Entwurf zeigt.
  run "Gewichte des Ziffernnetzes" python3 scripts/kamera-gewichte.py --pruefen || true
  run "Beispielzähler im Klick-Dummy" python3 scripts/kamera-beispiele.py --pruefen || true
  # Ein fehlender Import ist syntaktisch fehlerfrei und bricht erst beim
  # Ausführen ab — Bau 24 lag schon in TestFlight, als `import re` fehlte.
  run "Unbekannte Namen" python3 scripts/check-namen.py || true
  # Dasselbe für Swift, nur andersherum: Eine Umarbeitung löscht eine Variable
  # und lässt eine Verwendung stehen. `swiftc -parse` liest die Form und löst
  # keine Namen auf, der Fehler kommt also erst im Bau — in 0.112.3 nach
  # neunzig Sekunden auf einem gemieteten Mac.
  run "Verwaiste Namen" python3 scripts/check-verwaiste-namen.py || true
  # Ein Knopf, der breiter ist als sein Inhalt, reagiert ohne `contentShape`
  # nur dort, wo er zeichnet. Das sieht man ihm nicht an — es hat einen
  # Fehlerbericht vom Gerät gebraucht (0.72.2).
  run "Trefferflächen" python3 scripts/check-trefferflaechen.py || true
  # Eine Ablesung, die im Verlauf gelöscht wird, ändert die Zahl auf der
  # Übersicht mit. Bis 0.78.0 erfuhr die davon nichts — auch ein Fehlerbericht
  # vom Gerät.
  run "Aktualisierung" python3 scripts/check-aktualisierung.py || true
  # Kostet nichts und hält die Fläche klein, auf der überhaupt etwas
  # schiefgehen kann — siehe docs/11-sicherheit.md, Abschnitt 6.
  run "Angriffsfläche" scripts/check-sicherheit.sh || true
  # Der iCloud-Abgleich lief von 1.0 bis 1.6 nie, weil in der Produktion von
  # CloudKit kein Schema stand. Hier: nichts aus der Produktion umbenannt, und
  # ein Hinweis, was vor dem nächsten Bau noch übertragen werden muss (0.149.0).
  run "iCloud-Schema" python3 scripts/check-cloudkit-schema.py || true
  run "iCloud-Schema, Selbsttest" python3 scripts/check-cloudkit-schema.py --selbsttest || true
  # Vier Stellen, eine Version. Die Kopfzeile des Klick-Dummys stand sechs
  # Versionen lang auf 0.138.0, gesehen hat es ein Review (0.149.0).
  run "Xcode und iOS-SDK" sh -c 'python3 scripts/check-xcode.py --selbsttest && python3 scripts/check-xcode.py' || true
  run "Versionen" python3 scripts/check-versionen.py || true
  # Das Testkonzept zeigt nur auf Tests, die es gibt, und nennt jedes
  # Prüfskript (docs/15-testkonzept.md).
  run "Testkonzept" python3 scripts/check-testkonzept.py || true
  # App, Versionshinweise im Laden und Website erzählen zu jeder Fassung
  # dasselbe, aus docs/fassungen/ und 09-appstore.md (0.179.0).
  run "Neuigkeiten: App, Laden, Website" python3 scripts/check-neuigkeiten.py || true
  # Ein Preis steht auf der Website und in `Entitlement.swift`. Zwei Wochen
  # lang stand auf der Hilfeseite „Erinnerungen kostenlos" und „alle vier
  # zusammen", während sie 0,99 € kosteten und es fünf waren. Beide Seiten
  # waren online, keine Prüfung sah hin (0.103.1).
  run "Versprechen der Website" python3 scripts/check-versprechen.py || true
  # **Die Store-Texte sind die härtere Sorte.** Was auf der Website steht, ist
  # in zwei Minuten geändert; was im App Store steht, braucht eine neue Fassung
  # und eine Prüfung durch Apple. Geprüft wurde bis 0.111.0 nur die Website.
  run "Klang der Store-Texte" python3 scripts/check-store-texte.py || true
  # Ereignis und eigene Produktseite: Apples Längengrenzen, bevor ein Lauf
  # bei Apple daran scheitert, und die Bilder im Maß, wenn sie gebaut sind.
  run "Ereignis und Produktseite" python3 scripts/asc-schaufenster.py --pruefen || true
  # **Die Website nennt die Fassungen so, wie der Erzeuger sie schreibt.** Der
  # Eintrag für eine neue Fassung entsteht beim Freigeben von selbst
  # (`website-fassung.yml`); weicht das Markup vorher still ab, sieht er anders
  # aus als alle davor. Offline, ohne den Laden zu fragen.
  run "Fassungen auf der Website" python3 scripts/website-fassung.py --selbsttest || true
  # Gradtage des DWD (1.10): Einlesen und Plausibilität an einem Ausschnitt,
  # offline. Der echte Abruf läuft monatlich in `wetter.yml`.
  run "Gradtage, Selbsttest" python3 scripts/wetter-holen.py --selbsttest || true
  # Reines Parsen, ohne SDK und ohne Typprüfung — und deshalb auch unter Linux.
  #
  # Es findet nicht alles, aber eine ganze Fehlerklasse: einen Block, der in der
  # falschen Struktur gelandet ist, eine Klammer zu wenig, ein Anführungszeichen
  # an der falschen Stelle. Genau so ging 0.32.0 auf der CI zu Bruch — eine
  # Hilfsfunktion war in die benachbarte Struktur gerutscht, und der Lauf
  # meldete es nach fünfzehn Minuten. Hier kostet es drei Sekunden.
  if command -v swiftc >/dev/null 2>&1; then
    # `AppUITests` gehört dazu. Es fehlte, und das ist die schlechtere Hälfte:
    # Ein Tippfehler in einer Oberflächenprüfung fällt sonst erst nach dem
    # vollständigen App-Build auf — also nach der teuersten Minute des Laufs,
    # für einen Fehler, der drei Sekunden zum Finden braucht.
    # `PulseData` gehört dazu, obwohl es unter Linux nicht baubar ist — genau
    # deshalb. Für alles andere gibt es hier einen Bau, für den Speicher gar
    # nichts; ohne diese Zeile wäre eine falsche Klammer darin unter Linux
    # unsichtbar und käme erst auf dem gemieteten Mac heraus.
    run "Syntax der iOS-Quellen" swiftc -parse \
      App/*.swift Packages/PulseUI/Sources/PulseUI/*.swift Widget/*.swift \
      Packages/PulseData/Sources/PulseData/*.swift \
      AppUITests/*.swift || true
  fi
fi

# ----------------------- 2. Der Entwurf — läuft nebenher, er braucht kein Xcode

PROTO_PID=""
PROTO_LOG="build/pruefen-entwurf.log"
WEB_PID=""
WEB_LOG="build/pruefen-website.log"
WK_PID=""
WK_LOG="build/pruefen-website-webkit.log"
NF_PID=""
NF_LOG="build/pruefen-nichtfunktional.log"
if [ "$SCOPE" != "bilder" ] && [ "$SCOPE" != "app" ]; then
  mkdir -p build
  if [ ! -d node_modules/playwright ]; then
    step "Chromium für den Entwurf einrichten"
    note "Einmalig, danach nie wieder."
    # Dasselbe Skript wie in der CI. Die Version stand hier und dort getrennt,
    # und in einem dritten Ablauf stand eine andere — das hat einen Lauf
    # gekostet.
    scripts/chromium-holen.sh >/dev/null 2>&1
  fi
  # Nebenher: Der Entwurf braucht vierzehn Sekunden, Xcode braucht länger.
  # Beides gleichzeitig kostet nichts und spart die kürzere der beiden Zeiten.
  ( node scripts/check-prototype.mjs > "$PROTO_LOG" 2>&1 ) &
  PROTO_PID=$!
  # Die Website hängt am selben Chromium und läuft daneben mit. Sie kostet
  # damit keine zusätzliche Wartezeit — und wird geprüft, ohne dass jemand
  # daran denken muss. Genau daran ist der Klick-Dummy vorher gescheitert.
  ( node scripts/check-website.mjs > "$WEB_LOG" 2>&1 ) &
  WEB_PID=$!
  # **Und in WebKit, wenn es da ist.** Jedes iPhone zeigt die Seite mit
  # WebKit, und die CI prüft sie seit 0.117.2 auch darin. Hier lief nur
  # Chromium, und 0.117.4 ging grün hinaus und kam dreimal rot zurück: Ein
  # Datumsfeld ragte in Safari über den Rand, in Chromium nicht. Fehlt WebKit,
  # sagt die Zusammenfassung es, statt es stillschweigend auszulassen.
  if node -e "const p=require('playwright');process.exit(require('fs').existsSync(p.webkit.executablePath())?0:1)" 2>/dev/null; then
    ( PULSE_ENGINE=webkit node scripts/check-website.mjs > "$WK_LOG" 2>&1 ) &
    WK_PID=$!
  fi
  # Bedienbarkeit und Geschwindigkeit hängen am selben Chromium und laufen
  # ebenfalls nebenher. Sie prüfen nicht, ob die App das Richtige tut, sondern
  # ob man es auch kann: Trefferflächen, Kontrast, Namen für die
  # Vorlesefunktion, Zeiten — und die Produktprinzipien 2 bis 4, gezählt statt
  # behauptet.
  #
  # Dazu die Bedienung bei Fehlern (0.149.0): was der Ziffernblock sagt, wenn
  # jemand nichts, zu wenig, zu viel oder dasselbe eintippt. Beide laufen, auch
  # wenn die erste fällt; rot ist es, wenn eine von beiden fällt.
  ( node scripts/check-nichtfunktional.mjs; a=$?; node scripts/check-bedienung.mjs; b=$?
    [ "$a" -eq 0 ] && [ "$b" -eq 0 ] ) > "$NF_LOG" 2>&1 &
  NF_PID=$!
fi

# ------------------------------------------------------------- 3. Die Pakete

if [ "$SCOPE" = "alles" ] || [ "$SCOPE" = "schnell" ]; then
  step "Rechenkern und Speicher"
  # **Fehlt Swift, wird das gesagt und übersprungen — nicht als Fehlschlag
  # gemeldet.** Am 9. September stand in einem Container plötzlich kein
  # `/opt/swift` mehr; der Lauf meldete daraufhin „PulseCore gefallen", und das
  # ist eine Aussage über den Rechenkern, wo nur das Werkzeug fehlte. Dieselbe
  # Unterscheidung wie bei `PulseData` eine Zeile weiter, und dieselbe wie bei
  # den Berechtigungen: „nicht prüfbar" ist nicht „rot".
  if command -v swift >/dev/null 2>&1; then
    run "PulseCore" scripts/test-core.sh || true
  else
    note "PulseCore übersprungen — keine Swift-Toolchain auf diesem Rechner."
  fi
  if [ "$APPLE" = "1" ]; then
    run "PulseData" swift test --package-path Packages/PulseData || true
    # Was die Texterkennung des Telefons auf den Zählerfotos liest und was der
    # Leser daraus macht. **Meldet nur, und ein Scheitern zählt nicht als
    # Fehlschlag**, bis der Schritt einmal gelaufen ist: Der Vision-Aufruf ist die
    # eine Stelle des Pakets, die unter Linux nicht übersetzt werden kann, und ein
    # Tippfehler dort soll nicht den Haken vor dem Push färben. Mit `--streng`
    # bräche er bei jedem falschen Vorschlag.
    if swift run --package-path Packages/KameraMessung kamera-messen > /tmp/pulse-kamera.log 2>&1; then
      note "Kamera, Vision an den Zählerfotos:"
      grep -E "Fotos, davon|Ablesung \(" /tmp/pulse-kamera.log | sed 's/^/    /'
    else
      note "Kamera: Messung nicht gelaufen (zählt nicht als Fehlschlag), Protokoll /tmp/pulse-kamera.log"
    fi
  else
    note "PulseData übersprungen — SwiftData gibt es nur auf einer Apple-Plattform."
  fi
fi

# ---------------------------------------------------------------- 4. Die App

APP_OK=1
SHOTS_RAN=0
if { [ "$SCOPE" = "alles" ] || [ "$SCOPE" = "app" ]; } && [ "$APPLE" = "0" ]; then
  step "App"
  note "Übersprungen — SwiftUI und der Simulator brauchen Xcode."
elif [ "$SCOPE" = "alles" ] || [ "$SCOPE" = "app" ]; then
  step "App bauen und Oberflächentests"
  # Auch dann neu erzeugen, wenn `project.yml` jünger ist als das Projekt.
  # Die CI baut immer von null und merkt das nie; lokal bleibt das Projekt
  # liegen, und eine Änderung an `project.yml` — eine neue Datei im Ziel, eine
  # andere Versionsnummer, ein zusätzliches Ziel — wäre stillschweigend nicht
  # im Build gewesen. Genau der Unterschied, der einen lokalen Lauf grün und
  # die CI danach rot macht.
  if [ ! -d PulseMeter.xcodeproj ] || [ project.yml -nt PulseMeter.xcodeproj ]; then
    note "Xcode-Projekt fehlt oder ist älter als project.yml — wird erzeugt."
    xcodegen generate >/dev/null
  fi
  DEVICE=$(scripts/sim.sh 2>/dev/null)
  # Der Simulator wird einmal gestartet und bleibt es. Ein kalter Start kostet
  # bei jedem Lauf zwanzig Sekunden, und niemand schaltet seinen Mac zwischen
  # zwei Testläufen aus.
  xcrun simctl bootstatus "$DEVICE" -b >/dev/null 2>&1 || xcrun simctl boot "$DEVICE" >/dev/null 2>&1 || true

  ARGS=(test -project PulseMeter.xcodeproj -scheme PulseMeter
        -destination "id=$DEVICE"
        -derivedDataPath "${PULSE_DERIVED_DATA:-build/DerivedData}"
        CODE_SIGNING_ALLOWED=NO)
  if [ -n "$ONLY" ]; then
    # Ein Teilname genügt: Wer eine Prüfung gerade repariert, will sie einzeln
    # laufen lassen und nicht neunzehn.
    # Datei und Name zusammen: Seit 0.149.0 gibt es mehr als eine Klasse
    # (`BedienungTests` neben `LaunchTests`), und die Klasse heißt wie ihre Datei.
    TREFFER=$(grep -oH "func test[A-Za-z0-9_]*" AppUITests/*.swift \
            | sed 's/func //' | grep -i -- "$ONLY" | head -1)
    MATCH=${TREFFER#*:}
    KLASSE=$(basename "${TREFFER%%:*}" .swift)
    [ -n "$MATCH" ] || { printf "%sKeine Prüfung passt auf „%s“.%s\n" "$RED" "$ONLY" "$RESET"; exit 2; }
    note "Nur $MATCH"
    ARGS+=(-only-testing:"PulseMeterUITests/$KLASSE/$MATCH")
  elif [ "$PARALLEL" = "1" ]; then
    # Auf geklonten Simulatoren parallel. Die Prüfungen setzen ihren
    # Ausgangszustand selbst (`-pulse-reset`) und hängen deshalb nicht
    # voneinander ab — sonst wäre das hier verboten.
    ARGS+=(-parallel-testing-enabled YES -maximum-parallel-testing-workers 3)
  fi

  mkdir -p build
  LOG="build/xcodebuild-test.log"
  began=$(date +%s)
  set +e
  xcodebuild "${ARGS[@]}" 2>&1 \
    | tee "$LOG" \
    | grep --line-buffered -E "Test Case .*(passed|failed)|Executed [0-9]+ test|error:|\*\* TEST" \
    | sed 's/^/    /'
  status=${PIPESTATUS[0]}
  set -e
  if [ "$status" -eq 0 ]; then
    ok "App und Oberflächentests" "$(( $(date +%s) - began ))"
  else
    bad "App und Oberflächentests" "$(( $(date +%s) - began ))"
    APP_OK=0
    printf "\n  %sGefallene Prüfungen, mit Begründung%s\n" "$YELLOW" "$RESET"
    # `-A 12`, weil eine Begründung mehrzeilig sein darf. Ohne das kam nur die
    # erste Zeile an — und eine Prüfung, die bei einem Fehlschlag den halben
    # Zugänglichkeitsbaum ausgibt, war damit genau dort stumm, wo sie helfen
    # sollte. Die Aufstellung ließ sich nur noch aus dem Artefakt der CI holen.
    grep -A 12 -E "error:|Assertion Failure|XCTAssert|Failing tests:" "$LOG" \
      | tail -45 | sed 's/^/    /'
  fi
fi

# ------------------------------------------------------------ 5. Die Bilder

# **Auch bei einem gefallenen Lauf.** Bis 0.32.7 hing dieser Abschnitt an
# `APP_OK`, und damit unterdrückte eine einzige rote Prüfung alle sechzehn
# Bilder. Genau verkehrt herum: Wenn etwas nicht stimmt, will man die Bilder
# *mehr* als sonst — sieben der bisher gefundenen Darstellungsfehler hat kein
# Test gefunden, sondern der Blick auf ein Bild. Ein ganzer Nachmittag ist so
# blind vergangen, weil eine Prüfung rot war und deshalb nichts zu sehen gab.
#
# Voraussetzung bleibt ein fertig gebautes Programm: Ist schon die Übersetzung
# gescheitert, gibt es nichts zu fotografieren, und ein zweiter Bauversuch
# kostet nur Minuten.
GEBAUT=$(find "${PULSE_DERIVED_DATA:-build/DerivedData}/Build/Products" \
           -name "PulseMeter.app" -maxdepth 3 2>/dev/null | head -1 || true)
if [ "$SHOTS" = "1" ] && [ "$APPLE" = "1" ] && [ -n "$GEBAUT" ] \
   && { [ "$SCOPE" = "alles" ] || [ "$SCOPE" = "bilder" ]; }; then
  step "Screenshots"
  note "Verwendet den vorhandenen Build weiter — es wird nicht neu übersetzt."
  [ "$APP_OK" = "1" ] || note "Der Lauf ist gefallen — die Bilder entstehen trotzdem."
  run "Bilder in build/" scripts/run.sh build || true
  SHOTS_RAN=1
  # Der Zweig soll sagen, aus welchem Zustand die Bilder stammen. Bilder eines
  # roten Laufs sind nützlich, aber sie sind keine Aussage über einen Stand,
  # der durchgelaufen wäre.
  [ "$APP_OK" = "1" ] && export PULSE_LAUF="grün" || export PULSE_LAUF="rot"
  # Mit `--melden` gehen die Bilder auch in den Zweig `screenshots`. Ohne das
  # war die CI der einzige Weg, wie eine Sitzung ohne Zugriff auf diesen Mac
  # sie je zu sehen bekam — und damit war sie das Nadelöhr für eine Prüfung,
  # die hier längst fertig in `build/` liegt.
  if [ "$REPORT" = "1" ]; then
    run "Bilder in den Zweig screenshots" scripts/publish-shots.sh build || true
  fi
fi

# ------------------------------------------------- 6. Auf den Entwurf warten

if [ -n "$PROTO_PID" ]; then
  step "Klick-Dummy"
  if wait "$PROTO_PID"; then
    GRUEN=$(grep -c '  ok   ' "$PROTO_LOG" || true)
    GESAMT=$(grep -cE '  (ok|FEHL) ' "$PROTO_LOG" || true)
    ok "$GRUEN von $GESAMT Prüfungen, hell und dunkel" "—"
  else
    bad "Klick-Dummy" "—"
    grep "FEHL" "$PROTO_LOG" | sed 's/^/    /'
  fi
fi

if [ -n "$WEB_PID" ]; then
  step "Website"
  if wait "$WEB_PID"; then
    GRUEN=$(grep -c '  ok   ' "$WEB_LOG" || true)
    ok "$GRUEN Prüfungen, hell und dunkel, 320 bis 1280 Pixel" "—"
    grep '  offen ' "$WEB_LOG" | sed 's/^  offen /    noch offen: /' || true
  else
    bad "Website" "—"
    grep "FEHL" "$WEB_LOG" | sed 's/^/    /'
  fi
  if [ -n "$WK_PID" ]; then
    if wait "$WK_PID"; then
      ok "$(grep -c '  ok   ' "$WK_LOG" || true) Prüfungen in WebKit, wie Safari" "—"
    else
      bad "Website in WebKit" "—"
      grep "FEHL" "$WK_LOG" | sed 's/^/    /'
    fi
  else
    printf "  %sWebKit übersprungen — npx playwright install --with-deps webkit%s\n" "$DIM" "$RESET"
  fi
fi

if [ -n "$NF_PID" ]; then
  step "Bedienbarkeit und Geschwindigkeit"
  if wait "$NF_PID"; then
    GRUEN=$(grep -c '  ok   ' "$NF_LOG" || true)
    ok "$GRUEN Prüfungen — Trefferflächen, Kontrast, Zeiten, Prinzipien" "—"
    grep -E '  ok   (Verbrauchsbericht bauen|Folge-Ablesung)' "$NF_LOG" | sed 's/^  ok   /    /' || true
  else
    bad "Bedienbarkeit und Geschwindigkeit" "—"
    grep "FEHL" "$NF_LOG" | sed 's/^/    /'
  fi
fi

# ------------------------------------------------------------------- Ergebnis

DAUER=$(( $(date +%s) - START ))
printf "\n"
if [ ${#FAILED[@]} -eq 0 ]; then
  printf "%sAlles durchgelaufen — %ss.%s\n" "$GREEN" "$DAUER" "$RESET"
  [ "$SHOTS_RAN" = "1" ] && note "Bilder in build/ — hell und dunkel."
  [ "$REPORT" = "1" ] && scripts/melden.sh "grün" "$DAUER" "$SCOPE" || true
  exit 0
fi
printf "%s%s Schritt(e) gefallen: %s — nach %ss.%s\n" "$RED" "${#FAILED[@]}" "${FAILED[*]}" "$DAUER" "$RESET"
printf "%sVollständige Protokolle: build/xcodebuild-test.log, %s, %s, %s%s\n" "$DIM" "$PROTO_LOG" "$WEB_LOG" "$NF_LOG" "$RESET"
# Auch ein Fehlschlag wird gemeldet. Ein Zweig, in dem nur die grünen Läufe
# stehen, sagt genau das Falsche: Er sieht aus wie eine lückenlose Erfolgsreihe.
[ "$REPORT" = "1" ] && scripts/melden.sh "gefallen" "$DAUER" "$SCOPE" "${FAILED[*]}" || true
exit 1

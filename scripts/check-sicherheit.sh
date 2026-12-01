#!/usr/bin/env bash
# Hält die Angriffsfläche klein — der billige Teil von `docs/11-sicherheit.md`.
#
# **Warum als Prüfung und nicht als Notiz.** Die Sicherheit dieser App beruht
# fast vollständig darauf, dass es Dinge **nicht** gibt: keinen Netzverkehr,
# keine fremden Pakete, keine Protokollausgabe mit Zählerständen. So etwas
# schleicht sich nicht durch einen Angriff ein, sondern durch eine bequeme
# Zeile an einem Dienstagnachmittag. Die fällt hier auf.
#
# Läuft überall, braucht kein Xcode. Aufruf: scripts/check-sicherheit.sh
set -uo pipefail
cd "$(dirname "$0")/.."

GRUEN=$'\033[32m'; ROT=$'\033[31m'; AUS=$'\033[0m'; MATT=$'\033[2m'
FEHLER=0
QUELLEN=(App Widget Shared Packages/PulseCore/Sources Packages/PulseData/Sources Packages/PulseUI/Sources)

# **Die Liste oben ist projektspezifisch, und das ist die Gefahr.**
#
# Wird diese Datei in ein anderes Vorhaben kopiert — wozu sie ausdrücklich
# gedacht ist —, heißen die Ordner dort anders. `grep -r` über nicht
# existierende Pfade findet nichts, nichts ist kein Treffer, und die Prüfung
# meldet neun grüne Haken über einen Quelltext, den sie nie gesehen hat.
#
# Das ist die teuerste Fehlerart dieses Projekts in ihrer stillsten Form: eine
# Prüfung, die sich selbst abschaltet, meldet für immer grün. Also wird zuerst
# geprüft, ob es überhaupt etwas zu prüfen gibt.
VORHANDEN=()
for ordner in "${QUELLEN[@]}"; do
  [ -d "$ordner" ] && VORHANDEN+=("$ordner")
done
if [ "${#VORHANDEN[@]}" -eq 0 ]; then
  printf "%s✗ Keiner der Quellordner existiert: %s%s\n" "$ROT" "${QUELLEN[*]}" "$AUS"
  printf "%s  Beim Übernehmen in ein anderes Projekt QUELLEN anpassen — sonst%s\n" "$MATT" "$AUS"
  printf "%s  meldet diese Prüfung grün, ohne eine Zeile gelesen zu haben.%s\n" "$MATT" "$AUS"
  exit 1
fi
QUELLEN=("${VORHANDEN[@]}")

pruefe() {           # pruefe "Name" "Muster" [zusätzliche grep-Schalter]
  local name="$1" muster="$2"; shift 2
  local treffer
  treffer=$(grep -rnE "$muster" --include=*.swift "$@" "${QUELLEN[@]}" 2>/dev/null \
            | grep -v "^\S*: *//" | grep -v "^\S*: *///" || true)
  if [ -z "$treffer" ]; then
    printf "  %s✓%s %s\n" "$GRUEN" "$AUS" "$name"
  else
    printf "  %s✗%s %s\n" "$ROT" "$AUS" "$name"
    printf "%s\n" "$treffer" | sed 's/^/      /' | head -5
    FEHLER=$((FEHLER + 1))
  fi
}

printf "\033[1mAngriffsfläche\033[0m\n"

# **Eine Ausnahme, seit 1.10, und nur diese** (docs/11-sicherheit.md, 3.x):
# `App/Wetter.swift` lädt die Gradtag-Tabelle von zaehlora.de, für alle
# dieselbe Datei, nur mit eingetragener Postleitzahl. Überall sonst bleibt
# Netzverkehr ein Fehler, und in Wetter.swift darf keine andere Adresse stehen.
pruefe "Kein Netzverkehr außer dem Wetter" 'URLSession|URLRequest|https?://[a-z]' --exclude=Wetter.swift
if [ -f App/Wetter.swift ]; then
  fremd=$(grep -noE 'https?://[^"]+' App/Wetter.swift | grep -v 'https://zaehlora.de/wetter/gradtage-v1.json' || true)
  if [ -z "$fremd" ]; then
    printf "  %s✓%s %s\n" "$GRUEN" "$AUS" "Wetter nur von zaehlora.de/wetter"
  else
    printf "  %s✗%s %s\n" "$ROT" "$AUS" "Wetter nur von zaehlora.de/wetter"
    printf "%s\n" "$fremd" | sed 's/^/      /'
    FEHLER=$((FEHLER + 1))
  fi
fi
pruefe "Keine Zwischenablage"        'UIPasteboard'
pruefe "Keine Protokollausgabe"      '(^|[^a-zA-Z])(print|NSLog|os_log)\(|Logger\('
# **Der Satz auf der Website, als Prüfung.** Dort steht „kein Tracking, keine
# Werbung, keine Absturzberichte" — und das ist keine Haltung, sondern eine
# Tatsache, die genau so lange stimmt, wie niemand eine Zeile einbaut. Ein
# Absturzmelder ist die wahrscheinlichste: Er wird eingebaut, weil er nützlich
# ist, und er schickt Daten weg.
pruefe "Keine Analyse, Werbung oder Absturzberichte" \
       'AppTrackingTransparency|ATTrackingManager|AdSupport|ASIdentifierManager|SKAdNetwork|import (Firebase|Sentry|Mixpanel|Amplitude|Bugsnag|Crashlytics|TelemetryDeck|PostHog)'
# **Nur die private iCloud-Datenbank.** `.automatic` legt in der privaten
# Datenbank des Nutzers ab; `.public` wäre ein gemeinsamer Topf, in dem fremde
# Zählerstände lesbar sind. Der Unterschied ist ein Wort im Quelltext.
pruefe "iCloud nur privat" 'cloudKitDatabase: *\.(public|shared)|CKDatabase.*public|\.publicCloudDatabase'
# `Startschalter.swift` ist die eine erlaubte Stelle: Sie schaltet die
# Startargumente im Auslieferungsbau ab. Überall sonst wären sie wieder scharf.
pruefe "Startschalter nur an einer Stelle" 'processInfo\.arguments' --exclude=Startschalter.swift

fremd=$(grep -rn '\.package(' Packages/*/Package.swift 2>/dev/null | grep -v 'path: "\.\.' || true)
if [ -z "$fremd" ]; then
  printf "  %s✓%s Keine fremden Pakete\n" "$GRUEN" "$AUS"
else
  printf "  %s✗%s Fremdes Paket:\n%s\n" "$ROT" "$AUS" "$fremd"; FEHLER=$((FEHLER + 1))
fi

# Eine Berechtigung, die niemand braucht, ist ein Ablehnungsgrund und ein
# Datenschutzversprechen weniger.
#
# **Seit der Kamera (0.138.0) genau eine, und keine zweite.** `NSCameraUsageDescription`
# steht in der App, weil der Sucher sie braucht (`App/KameraSitzung.swift`). Alles andere
# bleibt verboten: Fotos, Ort, Kontakte, Mikrofon. Das Widget braucht gar keine.
rechte=$(grep -oE 'NS[A-Za-z]+UsageDescription|NSAllowsArbitraryLoads' \
         App/Info.plist Widget/Info.plist 2>/dev/null \
         | grep -v '^App/Info.plist:NSCameraUsageDescription$' || true)
if [ -z "$rechte" ]; then
  printf "  %s✓%s Keine unbenutzten Berechtigungen in Info.plist\n" "$GRUEN" "$AUS"
else
  printf "  %s✗%s In Info.plist steht:\n%s\n" "$ROT" "$AUS" "$rechte"; FEHLER=$((FEHLER + 1))
fi
# Die eine Berechtigung muss auch benutzt werden: eine Kamerafreigabe ohne Kamera wäre die
# unbenutzte Berechtigung, vor der diese Prüfung warnt.
if grep -q 'NSCameraUsageDescription' App/Info.plist 2>/dev/null && ! grep -q 'AVCaptureSession' App/*.swift 2>/dev/null; then
  printf "  %s✗%s Kameraberechtigung in Info.plist, aber keine Kamera im Code\n" "$ROT" "$AUS"; FEHLER=$((FEHLER + 1))
fi
# **Die Kamera speichert nichts und schickt nichts.** Gesagt wird den Leuten: „Die Bilder
# werden nur auf deinem Gerät ausgewertet und nicht gespeichert." Das gilt, solange es
# keinen Foto- oder Filmausgang und keinen Zugriff auf die Fotomediathek gibt. Die
# Vorschau und die Helligkeitsebene eines laufenden Bildes sind kein Speichern.
pruefe "Kamerabilder werden nicht gespeichert" \
       'AVCapturePhotoOutput|AVCaptureMovieFileOutput|AVCaptureStillImageOutput|UIImageWriteToSavedPhotosAlbum|PHPhotoLibrary|PHAssetCreationRequest|\.jpegData\(|\.pngData\('

# **Genau ein Adressschema, und genau das, das die App auch zerlegt.**
#
# Bis 0.115.4 schlug hier jedes `CFBundleURLSchemes` an, weil es keines gab
# und jedes eine unbenutzte Tür gewesen wäre. Seit 0.116.0 gibt es eines:
# `zaehlora://erfassen` führt vom Widget in den Ziffernblock.
#
# Ein Schema kann jede Website und jede App auslösen. Deshalb zählt, was diese
# Tür kann, und das ist wenig: Sie öffnet einen Ziffernblock. Sie liest nichts,
# sie schreibt nichts, und gesichert wird erst, wenn jemand Ziffern tippt und
# „Sichern" drückt. `AppAddress` weist alles ab, was nicht genau so aussieht.
#
# Geprüft wird deshalb dreierlei: Es gibt nur dieses eine Schema, das Widget
# meldet keines an, und es ist dasselbe, das `AppAddress` erwartet. Ein
# zweites Schema, und sei es ein Tippfehler, fällt hier auf.
schemata=$(python3 -c '
import plistlib
def lies(pfad):
    try:
        with open(pfad, "rb") as f:
            d = plistlib.load(f)
    except OSError:
        return []
    return [s for t in d.get("CFBundleURLTypes", []) for s in t.get("CFBundleURLSchemes", [])]
print(",".join(lies("App/Info.plist")) + "|" + ",".join(lies("Widget/Info.plist")))
')
erwartet=$(grep -oE 'static let scheme = "[a-z]+"' \
           Packages/PulseCore/Sources/PulseCore/Engine/AppAddress.swift 2>/dev/null \
           | sed -E 's/.*"([a-z]+)"/\1/')
if [ -n "$erwartet" ] && [ "$schemata" = "${erwartet}|" ]; then
  printf "  %s✓%s Ein Adressschema, %s, und AppAddress erwartet dasselbe\n" "$GRUEN" "$AUS" "$erwartet"
else
  printf "  %s✗%s Adressschemata App|Widget: %s, erwartet: %s|\n" "$ROT" "$AUS" "$schemata" "$erwartet"
  FEHLER=$((FEHLER + 1))
fi

# **Das Privacy-Manifest muss dasselbe sagen wie die Startseite.**
#
# Apple verlangt es seit Mai 2024 je Bündel — App und Widget getrennt. Der
# teure Fehler ist nicht das fehlende Manifest, sondern das **widersprüchliche**:
# Wenn hier „keine Daten erfasst" steht und im Fragebogen etwas anderes, fällt
# das bei der Prüfung auf und kostet eine Runde. Geprüft wird deshalb der
# Inhalt, nicht die Anwesenheit.
manifest_fehler=0
for ziel in App Widget; do
  datei="$ziel/PrivacyInfo.xcprivacy"
  if [ ! -f "$datei" ]; then
    printf "      %s fehlt\n" "$datei"; manifest_fehler=$((manifest_fehler + 1)); continue
  fi
  # Wohlgeformtheit zuerst: Eine kaputte Plist lehnt Apple beim Hochladen ab,
  # und die Fehlermeldung dort nennt die Zeile nicht.
  if ! python3 -c "import plistlib,sys; plistlib.load(open(sys.argv[1],'rb'))" "$datei" 2>/dev/null; then
    printf "      %s ist keine gültige Plist\n" "$datei"; manifest_fehler=$((manifest_fehler + 1)); continue
  fi
  befund=$(python3 - "$datei" <<'PY'
import plistlib, sys
p = plistlib.load(open(sys.argv[1], "rb"))
schlecht = []
if p.get("NSPrivacyTracking") is not False:
    schlecht.append("NSPrivacyTracking ist nicht false")
if p.get("NSPrivacyTrackingDomains"):
    schlecht.append("es sind Tracking-Domänen eingetragen")
if p.get("NSPrivacyCollectedDataTypes"):
    schlecht.append("es sind erfasste Daten eingetragen — das widerspricht „Keine Daten erfasst\"")
for key in ("NSPrivacyTracking", "NSPrivacyTrackingDomains",
            "NSPrivacyCollectedDataTypes", "NSPrivacyAccessedAPITypes"):
    if key not in p:
        schlecht.append(f"{key} fehlt")
print("; ".join(schlecht))
PY
)
  if [ -n "$befund" ]; then
    printf "      %s: %s\n" "$datei" "$befund"; manifest_fehler=$((manifest_fehler + 1))
  fi
done
if [ "$manifest_fehler" -eq 0 ]; then
  printf "  %s✓%s Privacy-Manifeste sagen „keine Daten erfasst\"\n" "$GRUEN" "$AUS"
else
  printf "  %s✗%s Privacy-Manifest\n" "$ROT" "$AUS"; FEHLER=$((FEHLER + 1))
fi

printf "\n"
if [ "$FEHLER" -eq 0 ]; then
  printf "%sDie Fläche ist so klein wie in docs/11-sicherheit.md beschrieben.%s\n" "$MATT" "$AUS"
else
  printf "%s%d Abweichung(en). Entweder zurücknehmen oder in docs/11-sicherheit.md begründen.%s\n" \
    "$ROT" "$FEHLER" "$AUS"
fi
exit "$FEHLER"

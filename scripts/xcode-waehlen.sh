#!/usr/bin/env bash
# Wählt das neueste Xcode auf dem Läufer und bricht ab, wenn dessen iOS-SDK
# älter ist, als Apple beim Hochladen verlangt.
#
# **Geprüft wird das SDK, nicht die Xcode-Nummer (seit 0.186.1).** Bau 59
# (0.186.0) kam mit ITMS-90725 zurück: „built with the iOS 26.2 SDK. Starting
# April 2027, iOS and iPadOS apps must be built with the iOS 27 SDK or later."
# Die alte Prüfung in `testflight.yml` verlangte „Xcode 26 oder neuer" und war
# grün — Xcode 26.3 bringt aber das iOS-26.2-SDK mit, und Apple misst am SDK.
#
# CI und TestFlight rufen dasselbe Skript: So prüft der Simulatorbau in der CI
# dasselbe SDK, das später hochgeladen wird. Ein zu altes SDK übersetzt sauber
# und fällt sonst erst als Mail von Apple auf.
#
# Das Läuferbild heißt bei GitHub nach Xcode, nicht nach macOS (`xcode-27`);
# `macos-26` bleibt bei Xcode 26.x. Beim nächsten Pflicht-SDK werden `MIN_SDK`
# hier und `runs-on` in den Abläufen gemeinsam gehoben —
# `scripts/check-xcode.py` verlangt beides.
set -euo pipefail
MIN_SDK="${MIN_SDK:-27}"

echo "Vorhanden:"
ls -d /Applications/Xcode*.app 2>/dev/null || echo "  (keins)"
beste=""; bestev=""
for app in /Applications/Xcode*.app; do
  [ -d "$app" ] || continue
  v=$(defaults read "$app/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo 0)
  if [ -z "$bestev" ] || [ "$(printf '%s\n%s\n' "$bestev" "$v" | sort -V | tail -1)" = "$v" ]; then
    bestev="$v"; beste="$app"
  fi
done
[ -n "$beste" ] || { echo "::error::Kein Xcode auf dem Läufer."; exit 1; }
sudo xcode-select -s "$beste/Contents/Developer"
sdk=$(xcrun --sdk iphoneos --show-sdk-version)
echo "Gewählt: $beste ($bestev), iOS-SDK $sdk"
xcodebuild -version
xcrun simctl list runtimes | grep iOS || true
if [ "${sdk%%.*}" -lt "$MIN_SDK" ]; then
  echo "::error::Xcode $bestev bringt das iOS-SDK $sdk, Apple verlangt $MIN_SDK oder neuer. In runs-on das Bild xcode-$MIN_SDK (oder neuer) nehmen."
  exit 1
fi

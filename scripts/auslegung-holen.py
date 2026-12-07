#!/usr/bin/env python3
"""Leitet je Station die Temperatur „sehr kalter Tage" aus DWD-Tagesmitteln ab.

Ergebnis: `daten/wetter/auslegung.csv` mit `Kennung;Grad;Tage`, gelesen von
`scripts/wetter-holen.py`, das den Wert als `auslegung` je Station in
`gradtage-v1.json` schreibt. Das Wechsel-Paket schätzt damit die Heizlast
(Konzept `docs/konzepte/wechsel-paket.md`, Abschnitt Methodik).

**Verfahren.** Wie die Norm-Außentemperatur gebildet wird (DIN EN 12831-1,
nationaler Anhang DIN/TS 12831-1): das tiefste Zweitagesmittel der
Lufttemperatur, das in 20 Jahren zehnmal erreicht oder unterschritten wurde.
Gerechnet wird über 1995 bis 2012, den Zeitraum, auf dem auch die Werte der
DIN/TS beruhen; 18 Jahre, also das neunte Ereignis. Zwei Ereignisse liegen
mindestens fünf Tage auseinander, sonst zählte eine einzige Kältewelle
mehrfach.

**Was es nicht ist.** Nicht der amtliche Normwert: Die Tabelle der DIN/TS zu
übernehmen ist lizenzrechtlich ungeklärt, und sie rechnet zusätzlich mit
Höhe und Lage der Postleitzahl. Die App beschriftet den Wert entsprechend und
lässt ihn unter „Für Fachleute“ durch den des Fachbetriebs ersetzen.

**Einmal holen genügt.** Der Zeitraum ist abgeschlossen, die Werte ändern sich
nicht mehr. Der Ablauf läuft nur, wenn eine Station dazukommt oder das
Verfahren geändert wird. Rund 520 Dateien zu je etwa 700 KB.

Quelle: DWD Climate Data Center, `observations_germany/climate/daily/kl/
historical`, CC BY 4.0.

Aufruf:
  scripts/auslegung-holen.py              alle Stationen aus gradtage-v1.json
  scripts/auslegung-holen.py 00433 01975  nur diese, Ausgabe auf den Schirm
  scripts/auslegung-holen.py --selbsttest Verfahren an erfundenen Reihen prüfen
"""
import datetime
import io
import json
import pathlib
import re
import sys
import urllib.request
import zipfile

WURZEL = pathlib.Path(__file__).resolve().parent.parent
ZIEL = WURZEL / "daten/wetter/auslegung.csv"
TABELLE = WURZEL / "docs/website/wetter/gradtage-v1.json"
QUELLE = "https://opendata.dwd.de/climate_environment/CDC/observations_germany/climate/daily/kl/historical/"
ERSTES_JAHR, LETZTES_JAHR = 1995, 2012
# Zehn Ereignisse in 20 Jahren, auf 18 Jahre umgelegt.
EREIGNIS = 9
ABSTAND_TAGE = 5
# Unter 90 % der Tage ist eine Reihe zu löchrig: Gerade die kalten Tage
# fehlen gern, wenn ein Gerät einfriert.
MIN_ANTEIL = 0.9


def kaltwert(tage: dict) -> float | None:
    """Tagesmittel je Datum → tiefstes Zweitagesmittel, neuntes Ereignis."""
    soll = (datetime.date(LETZTES_JAHR, 12, 31) - datetime.date(ERSTES_JAHR, 1, 1)).days + 1
    if len(tage) < soll * MIN_ANTEIL:
        return None
    zwei = []
    for d, v in tage.items():
        e = d + datetime.timedelta(days=1)
        if e in tage:
            zwei.append(((v + tage[e]) / 2, d))
    zwei.sort()
    ereignisse = []
    for v, d in zwei:
        if all(abs((d - e).days) >= ABSTAND_TAGE for _, e in ereignisse):
            ereignisse.append((v, d))
            if len(ereignisse) == EREIGNIS:
                return round(v, 1)
    return None


def lies(roh: bytes) -> dict:
    z = zipfile.ZipFile(io.BytesIO(roh))
    name = next(n for n in z.namelist() if n.startswith("produkt_klima_tag"))
    zeilen = z.read(name).decode("latin1").splitlines()
    kopf = [k.strip() for k in zeilen[0].split(";")]
    spalte = kopf.index("TMK")
    tage = {}
    for zeile in zeilen[1:]:
        f = [x.strip() for x in zeile.split(";")]
        if len(f) <= spalte:
            continue
        d = f[1]
        j = int(d[:4])
        if not ERSTES_JAHR <= j <= LETZTES_JAHR:
            continue
        v = float(f[spalte])
        if v > -999:
            if not -45 <= v <= 40:
                raise SystemExit(f"Tagesmittel {v} am {d}: unplausibel")
            tage[datetime.date(j, int(d[4:6]), int(d[6:8]))] = v
    return tage


def selbsttest() -> int:
    start = datetime.date(ERSTES_JAHR, 1, 1)
    ende = datetime.date(LETZTES_JAHR, 12, 31)
    tage, d = {}, start
    while d <= ende:
        tage[d] = 5.0
        d += datetime.timedelta(days=1)
    # Neun Kältewellen mit -1 bis -9 Grad, je zwei Tage, weit auseinander.
    for k in range(1, 12):
        w = datetime.date(ERSTES_JAHR + k, 1, 15)
        tage[w] = tage[w + datetime.timedelta(days=1)] = -float(k)
    assert kaltwert(tage) == -3.0, kaltwert(tage)  # -11 … -3 sind neun Ereignisse
    # Eine einzige lange Kältewelle zählt nur, soweit fünf Tage dazwischen liegen.
    for k in range(20):
        tage[datetime.date(2000, 2, 1) + datetime.timedelta(days=k)] = -20.0
    assert kaltwert(tage) == -7.0, kaltwert(tage)  # vier Ereignisse in der Welle, dann -11 … -7
    lueckig = dict(list(tage.items())[: len(tage) // 2])
    assert kaltwert(lueckig) is None
    print("Selbsttest in Ordnung.")
    return 0


def main(args: list[str]) -> int:
    if args == ["--selbsttest"]:
        return selbsttest()
    liste = urllib.request.urlopen(QUELLE, timeout=60).read().decode()
    ids = args or [s["id"] for s in json.loads(TABELLE.read_text())["stationen"]]
    zeilen = []
    for sid in ids:
        m = re.search(r"tageswerte_KL_%s_\d+_\d+_hist\.zip" % sid, liste)
        wert = None
        tage = 0
        if m:
            reihe = lies(urllib.request.urlopen(QUELLE + m.group(0), timeout=120).read())
            tage = len(reihe)
            wert = kaltwert(reihe)
        zeilen.append(f"{sid};{'' if wert is None else wert};{tage}")
        if args:
            print(zeilen[-1])
    if not args:
        mit = sum(1 for z in zeilen if z.split(";")[1])
        # Gemessen 07.12.2026: 290 von 523. Jüngere Stationen haben keine
        # Reihe ab 1995; für sie nimmt die App die nächste Station mit Wert.
        if mit < 250:
            raise SystemExit(f"Nur {mit} Stationen mit Wert, nichts geschrieben.")
        ZIEL.write_text(
            f"# Kälteste Zweitagesmittel (9. Ereignis {ERSTES_JAHR}–{LETZTES_JAHR}), "
            "abgeleitet aus DWD-Tagesmitteln, CC BY 4.0. Kein amtlicher Normwert.\n"
            "# Kennung;Grad Celsius;Tage mit Messwert\n" + "\n".join(zeilen) + "\n")
        print(f"{mit} von {len(zeilen)} Stationen mit Wert → {ZIEL.relative_to(WURZEL)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

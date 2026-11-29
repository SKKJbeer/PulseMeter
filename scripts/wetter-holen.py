#!/usr/bin/env python3
"""Holt die Monatsgradtage des Deutschen Wetterdienstes und baut daraus zwei Tabellen.

Ergebnis in `docs/website/wetter/`:

- `gradtage-v1.json`: alle Stationen mit Namen, Lage und Höhe, je Monat seit
  Januar 2018 die Gradtage (VDI 3807, Raum 20 °C, Heizgrenze 15 °C) und je
  Station das Mittel 2016 bis 2025 für jeden Kalendermonat.
- `plz-v1.json`: je Postleitzahl die drei nächsten Stationen mit Entfernung.

Beide Dateien sind für alle Nutzer dieselben. Die Website liest sie, und die
App lädt dieselben (Konzept `docs/konzepte/1.10-wetter-heizmonate.md`). Eine
Postleitzahl geht nie über das Netz: Wer nachschlägt, tut das im Browser oder
auf dem Telefon in der zweiten Datei.

**Quellen.** DWD Climate Data Center, `derived_germany/techn/monthly/
heating_degreedays/hdd_3807/recent`, und die Stationsliste der Monatswerte
(`observations_germany/climate/monthly/kl`) für Namen und Höhe. Lizenz CC BY 4.0,
Quellenangabe „Deutscher Wetterdienst". Postleitzahlen: GeoNames
(`export/zip/DE.zip`), CC BY 4.0.

**Warum es lieber scheitert als etwas schreibt.** Ein Fehler hier landet in jeder
Rechnung jedes Nutzers. Fehlt ein Monat mitten in der Reihe, sind es weniger als
400 Stationen oder liegt ein Wert außerhalb von 0 bis 1.550, bricht das Skript
ab, und die alten Dateien bleiben stehen.

Dazu schreibt es den Satz zum letzten Monat, die drei Kacheln und das Datum in
`gradtagzahlen.html` und in die Sitemap, damit die Seite auch ohne JavaScript
die Zahlen trägt und Suchmaschinen sehen, dass sie neu ist.

Aufruf:
  scripts/wetter-holen.py              holen und schreiben
  scripts/wetter-holen.py --nur-seite  aus den vorhandenen Dateien nur die Seite schreiben
  scripts/wetter-holen.py --selbsttest Einlesen an der Testdatei prüfen, ohne Netz
"""
import calendar
import datetime
import io
import json
import math
import pathlib
import re
import subprocess
import sys
import zipfile

WURZEL = pathlib.Path(__file__).resolve().parent.parent
ZIEL = WURZEL / "docs/website/wetter"
TESTDATEI = WURZEL / "scripts/testdaten/gradtage_202601_ausschnitt.csv"

DWD = "https://opendata.dwd.de/climate_environment/CDC"
GRADTAGE = DWD + "/derived_germany/techn/monthly/heating_degreedays/hdd_3807/recent/"
STATIONEN = DWD + "/observations_germany/climate/monthly/kl/recent/KL_Monatswerte_Beschreibung_Stationen.txt"
GEONAMES = "https://download.geonames.org/export/zip/DE.zip"

ERSTER_MONAT = "2018-01"
MIN_STATIONEN = 400
# Höchstens 31 Tage zu je 20 °C minus −30 °C. Die Zugspitze kommt im Januar über 1.000.
MAX_GRADTAGE = 1550.0
# Bergstationen messen nicht das Wetter im Tal darunter. Über dieser Höhe kommt
# eine Station nur in Frage, wenn es im Umkreis keine andere gibt.
BERG_M = 1000
BERG_UMKREIS_KM = 40
# Aktiv heißt: in mindestens 20 der letzten 24 Monate ein Wert.
AKTIV_MONATE, AKTIV_MIN = 24, 20
JE_PLZ = 3


class Fehler(Exception):
    pass


def holen(adresse: str) -> bytes:
    # curl statt urllib: Der Proxy der Cloud-Sitzung lehnt urllib ab (Baukasten).
    for versuch in range(3):
        r = subprocess.run(["curl", "-sS", "-L", "--fail", "--max-time", "120", adresse],
                           capture_output=True)
        if r.returncode == 0:
            return r.stdout
    raise Fehler(f"nicht erreichbar: {adresse} ({r.stderr.decode(errors='replace').strip()})")


def zahl(text: str):
    """-999.9 ist beim DWD „kein Wert"."""
    v = float(text)
    return None if v <= -999 else v


def lies_monat(text: str, monat: str) -> dict:
    """Eine Monatsdatei: {id: (name, breite, laenge, gradtage, mittel, mittel_zeitraum)}."""
    zeitraum = None
    zeilen = {}
    jahr, mon = int(monat[:4]), int(monat[5:])
    tage_soll = calendar.monthrange(jahr, mon)[1]
    for zeile in text.splitlines():
        if not zeile.strip():
            continue
        if zeile.startswith("#"):
            m = re.search(r"Mittelwert (\d{4})-(\d{4})", zeile)
            if m:
                zeitraum = f"{m.group(1)}-{m.group(2)}"
            continue
        teile = [t.strip() for t in zeile.split(";")]
        if len(teile) < 9:
            raise Fehler(f"{monat}: Zeile mit {len(teile)} Feldern: {zeile!r}")
        sid, breite, laenge, name, mon_feld, tage, gt, _heiztage, mittel = teile[:9]
        if mon_feld != monat.replace("-", ""):
            raise Fehler(f"{monat}: Zeile gehört zu {mon_feld}")
        if int(tage) != tage_soll:
            raise Fehler(f"{monat}: {sid} meldet {tage} Tage statt {tage_soll}")
        # Die Dateien von 2019 schreiben die Kennung ohne führende Nullen.
        if not re.fullmatch(r"\d{1,5}", sid):
            raise Fehler(f"{monat}: Stationskennung {sid!r}")
        sid = sid.zfill(5)
        if sid in zeilen:
            raise Fehler(f"{monat}: Station {sid} doppelt")
        wert, mw = zahl(gt), zahl(mittel)
        for v in (wert, mw):
            if v is not None and not 0 <= v <= MAX_GRADTAGE:
                raise Fehler(f"{monat}: {sid} hat {v} Gradtage")
        zeilen[sid] = (name, float(breite), float(laenge), wert, mw)
    if zeitraum is None:
        raise Fehler(f"{monat}: Kopfzeile mit dem Mittelwert-Zeitraum fehlt")
    return {"zeitraum": zeitraum, "zeilen": zeilen}


def monate_von(erster: str, letzter: str) -> list[str]:
    j, m = int(erster[:4]), int(erster[5:])
    aus = []
    while f"{j:04d}-{m:02d}" <= letzter:
        aus.append(f"{j:04d}-{m:02d}")
        m += 1
        if m == 13:
            j, m = j + 1, 1
    return aus


def stationsliste() -> dict:
    """Namen mit Umlauten und Höhe aus der Liste der Klimastationen."""
    text = holen(STATIONEN).decode("latin-1")
    aus = {}
    for zeile in text.splitlines()[2:]:
        m = re.match(r"\s*(\d{5})\s+\d{8}\s+\d{8}\s+(-?\d+)\s+[\d.]+\s+[\d.]+\s+(.+?)\s{2,}", zeile)
        if m:
            aus[m.group(1)] = (m.group(3).strip(), int(m.group(2)))
    if len(aus) < 500:
        raise Fehler(f"Stationsliste: nur {len(aus)} Einträge")
    return aus


def schoener_name(roh: str) -> str:
    """GROSSENKNETEN → Grossenkneten, nur wenn die Klimaliste die Station nicht kennt."""
    return "-".join(" ".join(w.capitalize() for w in t.split(" ")) for t in roh.split("-"))


def km(a, b) -> float:
    (la1, lo1), (la2, lo2) = a, b
    p = math.pi / 180
    h = (math.sin((la2 - la1) * p / 2) ** 2
         + math.cos(la1 * p) * math.cos(la2 * p) * math.sin((lo2 - lo1) * p / 2) ** 2)
    return 2 * 6371 * math.asin(math.sqrt(h))


def postleitzahlen() -> dict:
    """Mittelpunkt je Postleitzahl, gemittelt über die Orte darin."""
    roh = zipfile.ZipFile(io.BytesIO(holen(GEONAMES))).read("DE.txt").decode("utf-8")
    summen = {}
    for zeile in roh.splitlines():
        t = zeile.split("\t")
        if len(t) < 11 or not re.fullmatch(r"\d{5}", t[1]):
            continue
        s = summen.setdefault(t[1], [0.0, 0.0, 0])
        s[0] += float(t[9]); s[1] += float(t[10]); s[2] += 1
    if len(summen) < 8000:
        raise Fehler(f"GeoNames: nur {len(summen)} Postleitzahlen")
    return {plz: (s[0] / s[2], s[1] / s[2]) for plz, s in sorted(summen.items())}


def naechste(punkt, stationen: list[dict], aktiv: set) -> list:
    kandidaten = sorted((km(punkt, (s["lat"], s["lon"])), i)
                        for i, s in enumerate(stationen) if s["id"] in aktiv)
    tal = [(d, i) for d, i in kandidaten
           if (stationen[i]["hoehe"] or 0) <= BERG_M]
    # Eine Bergstation nur, wenn im Umkreis keine Station im Tal steht.
    wahl = tal if tal and tal[0][0] <= BERG_UMKREIS_KM else kandidaten
    return [[stationen[i]["id"], round(d)] for d, i in wahl[:JE_PLZ]]


def bauen() -> tuple[dict, dict]:
    liste = holen(GRADTAGE).decode("utf-8", errors="replace")
    vorhanden = sorted(set(re.findall(r"gradtage_(\d{6})\.csv", liste)))
    vorhanden = [f"{v[:4]}-{v[4:]}" for v in vorhanden if f"{v[:4]}-{v[4:]}" >= ERSTER_MONAT]
    if not vorhanden:
        raise Fehler("keine Monatsdateien gefunden")
    monate = monate_von(ERSTER_MONAT, vorhanden[-1])
    fehlend = sorted(set(monate) - set(vorhanden))
    if fehlend:
        raise Fehler(f"Lücke in der Reihe: {', '.join(fehlend)}")

    gelesen = {}
    for monat in monate:
        text = holen(GRADTAGE + f"gradtage_{monat.replace('-', '')}.csv").decode("latin-1")
        gelesen[monat] = lies_monat(text, monat)
    letzter = gelesen[monate[-1]]
    if len(letzter["zeilen"]) < MIN_STATIONEN:
        raise Fehler(f"{monate[-1]}: nur {len(letzter['zeilen'])} Stationen")

    klima = stationsliste()
    # Lage: aus dem jüngsten Monat, in dem die Station vorkommt.
    lage = {}
    for monat in monate:
        for sid, z in gelesen[monat]["zeilen"].items():
            lage[sid] = z
    ids = sorted(lage)
    stationen = []
    for sid in ids:
        name, breite, laenge = lage[sid][:3]
        k = klima.get(sid)
        stationen.append({"id": sid, "name": k[0] if k else schoener_name(name),
                          "lat": breite, "lon": laenge, "hoehe": k[1] if k else None})

    werte = [[gelesen[m]["zeilen"].get(sid, (None,) * 4)[3] for sid in ids] for m in monate]
    # Mittel je Kalendermonat: aus der jüngsten Datei dieses Kalendermonats,
    # damit alle zwölf Werte denselben Zeitraum beschreiben, soweit der DWD es tut.
    mittel = [[None] * 12 for _ in ids]
    zeitraeume = set()
    for kal in range(1, 13):
        juengster = max(m for m in monate if int(m[5:]) == kal)
        zeitraeume.add(gelesen[juengster]["zeitraum"])
        for j, sid in enumerate(ids):
            z = gelesen[juengster]["zeilen"].get(sid)
            mittel[j][kal - 1] = z[4] if z else None

    heute = datetime.date.today().isoformat()
    gradtage = {
        "version": 1,
        "stand": monate[-1],
        "abgerufen": heute,
        "quelle": "Deutscher Wetterdienst (DWD), Monatsgradtage nach VDI 3807, CC BY 4.0",
        "verfahren": "Raumtemperatur 20 °C, Heizgrenze 15 °C",
        "mittelZeitraum": sorted(zeitraeume),
        "erster": monate[0],
        "stationen": stationen,
        "monate": werte,
        "mittel": mittel,
    }

    juengste = range(max(0, len(monate) - AKTIV_MONATE), len(monate))
    aktiv = {sid for j, sid in enumerate(ids)
             if sum(werte[k][j] is not None for k in juengste) >= AKTIV_MIN}
    plz = {p: naechste(punkt, stationen, aktiv) for p, punkt in postleitzahlen().items()}
    zuordnung = {
        "version": 1,
        "stand": monate[-1],
        "abgerufen": heute,
        "quelle": "Postleitzahlen: GeoNames, CC BY 4.0. Stationen: Deutscher Wetterdienst, CC BY 4.0",
        "regel": f"die {JE_PLZ} nächsten Stationen mit Werten in {AKTIV_MIN} der letzten {AKTIV_MONATE} Monate; "
                 f"über {BERG_M} m nur ohne Station im Tal innerhalb von {BERG_UMKREIS_KM} km",
        "plz": plz,
    }
    return gradtage, zuordnung


def schreiben(name: str, inhalt: dict) -> None:
    ZIEL.mkdir(parents=True, exist_ok=True)
    text = json.dumps(inhalt, ensure_ascii=False, separators=(",", ":"))
    (ZIEL / name).write_text(text + "\n", encoding="utf-8")


MONATSNAMEN = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August",
               "September", "Oktober", "November", "Dezember"]
SEITE = WURZEL / "docs/website/gradtagzahlen.html"
SITEMAP = WURZEL / "docs/website/sitemap.xml"


def deutschland(g: dict) -> dict:
    """Mittel über die Stationen, die in den letzten 24 Monaten und im Mittel
    überall einen Wert haben. Dieselbe Auswahl wie im Skript der Seite, damit
    der Satz im Quelltext und die Zahl im Browser übereinstimmen."""
    n = len(g["monate"])
    von = max(0, n - 24)
    ids = [i for i in range(len(g["stationen"]))
           if all(g["monate"][k][i] is not None for k in range(von, n))
           and all(v is not None for v in g["mittel"][i])]
    schnitt = lambda werte: sum(werte) / len(werte)
    return {"letzter": schnitt([g["monate"][n - 1][i] for i in ids]),
            "vorjahr": schnitt([g["monate"][n - 13][i] for i in ids]),
            "mittel": schnitt([g["mittel"][i][int(g["stand"][5:]) - 1] for i in ids]),
            "stationen": len(ids)}


def prozent(a: float, b: float) -> int:
    return round((a / b - 1) * 100)


def kaelter(p: int) -> str:
    """„28 % kälter“: so steht es auch in der App (Konzept 1.10, Bedienung)."""
    return "gleich kalt" if p == 0 else f"{abs(p)} % {'kälter' if p > 0 else 'wärmer'}"


def seite_schreiben(g: dict) -> None:
    """Der Satz und die drei Kacheln stehen auch ohne JavaScript in der Seite."""
    d = deutschland(g)
    jahr, mon = int(g["stand"][:4]), int(g["stand"][5:])
    name = f"{MONATSNAMEN[mon - 1]} {jahr}"
    pv, pm = prozent(d["letzter"], d["vorjahr"]), prozent(d["letzter"], d["mittel"])
    def mehr(p, ziel):
        if p == 0:
            return f"genauso viele wie {ziel}"
        return f"{abs(p)} % {'mehr' if p > 0 else 'weniger'} als {ziel}"
    satz = (f"Im {name} kamen die Wetterstationen in Deutschland im Mittel auf "
            f"{round(d['letzter'])} Gradtage, {mehr(pv, f'im {MONATSNAMEN[mon - 1]} {jahr - 1}')} "
            f"und {mehr(pm, 'im langjährigen Mittel')}.")
    seite = SEITE.read_text(encoding="utf-8")
    seite, n = re.subn(r'(<!-- DATEN-ANFANG[^>]*-->\s*<p id="gt-zuletzt">).*?(</p>)',
                       lambda m: m.group(1) + satz + m.group(2), seite, flags=re.S)
    if n != 1:
        raise Fehler("gradtagzahlen.html: Markierung DATEN-ANFANG nicht gefunden")
    ersetzungen = [
        (r'(<b id="gt-monat-wert">)[^<]*', str(round(d["letzter"]))),
        (r'(<span id="gt-monat-text">)[^<]*', f"Gradtage im {name}"),
        (r'(<b id="gt-vorjahr-wert">)[^<]*', kaelter(pv)),
        (r'(<span id="gt-vorjahr-text">)[^<]*', f"als im {MONATSNAMEN[mon - 1]} {jahr - 1}"),
        (r'(<b id="gt-mittel-wert">)[^<]*', kaelter(pm)),
        (r'(<span id="gt-mittel-text">)[^<]*', "als im Mittel der zehn Jahre davor"),
        (r'(<span id="gt-stand">)[^<]*', name),
        (r'("dateModified": ")[^"]*', g["abgerufen"]),
    ]
    for muster, wert in ersetzungen:
        seite, n = re.subn(muster, lambda m: m.group(1) + wert, seite)
        if n != 1:
            raise Fehler(f"gradtagzahlen.html: {muster} nicht genau einmal gefunden")
    SEITE.write_text(seite, encoding="utf-8")
    karte = SITEMAP.read_text(encoding="utf-8")
    karte, n = re.subn(r"(<loc>https://[^<]+/gradtagzahlen\.html</loc><lastmod>)[^<]*",
                       lambda m: m.group(1) + g["abgerufen"], karte)
    if n != 1:
        raise Fehler("sitemap.xml: gradtagzahlen.html fehlt")
    SITEMAP.write_text(karte, encoding="utf-8")


def selbsttest() -> int:
    """Einlesen an einem echten Ausschnitt vom Januar 2026, ohne Netz."""
    d = lies_monat(TESTDATEI.read_text(encoding="latin-1"), "2026-01")
    z = d["zeilen"]
    pruefungen = [
        (d["zeitraum"] == "2016-2025", "Mittelwert-Zeitraum aus dem Kopf gelesen"),
        (z["00433"][3] == 671.6, "Berlin-Tempelhof, Januar 2026: 671,6 Gradtage"),
        (z["01420"][3] == 589.9, "Frankfurt/Main, Januar 2026: 589,9 Gradtage"),
        (z["00096"][4] is None, "-999.9 im Mittel wird zu „kein Wert“"),
    ]
    for kaputt, erwartet in [("00433;52.47;13.40;X;202601;30;671.6;31;544.9", "Tage"),
                             ("00433;52.47;13.40;X;202601;31;1671.6;31;544.9", "Gradtage"),
                             ("00433;52.47;13.40;X;202512;31;671.6;31;544.9", "gehört zu")]:
        try:
            lies_monat("#Mittelwert 2016-2025\n" + kaputt, "2026-01")
            pruefungen.append((False, f"Kaputte Zeile ({erwartet}) wird abgewiesen"))
        except Fehler as f:
            pruefungen.append((erwartet in str(f), f"Kaputte Zeile ({erwartet}) wird abgewiesen"))
    pruefungen.append((monate_von("2025-11", "2026-02") == ["2025-11", "2025-12", "2026-01", "2026-02"],
                       "Monatsreihe über den Jahreswechsel"))
    pruefungen.append((round(km((52.52, 13.40), (48.14, 11.58))) == 504, "Entfernung Berlin–München 504 km"))
    for ok, text in pruefungen:
        print(("  ok   " if ok else "  FEHL ") + text)
    return 0 if all(ok for ok, _ in pruefungen) else 1


def main() -> int:
    if "--selbsttest" in sys.argv:
        return selbsttest()
    if "--nur-seite" in sys.argv:
        seite_schreiben(json.loads((ZIEL / "gradtage-v1.json").read_text(encoding="utf-8")))
        return 0
    try:
        gradtage, zuordnung = bauen()
    except Fehler as f:
        print(f"Abbruch, nichts geschrieben: {f}", file=sys.stderr)
        return 1
    try:
        seite_schreiben(gradtage)
    except Fehler as f:
        print(f"Abbruch, nichts geschrieben: {f}", file=sys.stderr)
        return 1
    schreiben("gradtage-v1.json", gradtage)
    schreiben("plz-v1.json", zuordnung)
    print(f"{len(gradtage['stationen'])} Stationen, {len(gradtage['monate'])} Monate "
          f"({gradtage['erster']} bis {gradtage['stand']}), {len(zuordnung['plz'])} Postleitzahlen")
    return 0


if __name__ == "__main__":
    sys.exit(main())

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

**Eigene Kopie: Was einmal geholt ist, braucht den DWD nicht mehr** (0.183.0,
vom Gründer am 30. November verlangt). Jede Monatsdatei liegt roh, wie der DWD
sie liefert, in `daten/wetter/dwd/`, dazu die Stationsliste und die Mittelpunkte
der Postleitzahlen. Geholt werden nur Monate, die dort fehlen, und die letzten
zwei noch einmal, weil der DWD dort nachbessern kann. Ist eine Quelle nicht
erreichbar, rechnet das Skript mit der Kopie weiter; räumt der DWD alte Monate
aus `recent/`, bleibt die Reihe trotzdem vollständig. `--aus-archiv` baut beide
Tabellen ganz ohne Netz.

**Nie rückwärts.** Eine neue Tabelle mit älterem Stand, weniger Monaten oder
weniger als 90 % der Stationen der veröffentlichten wird nicht geschrieben.

Dazu schreibt es den Satz zum letzten Monat, die drei Kacheln und das Datum in
`gradtagzahlen.html` und in die Sitemap, damit die Seite auch ohne JavaScript
die Zahlen trägt und Suchmaschinen sehen, dass sie neu ist.

Aufruf:
  scripts/wetter-holen.py              holen und schreiben
  scripts/wetter-holen.py --nur-seite  aus den vorhandenen Dateien nur die Seite schreiben
  scripts/wetter-holen.py --aus-archiv nur aus daten/wetter bauen, ohne Netz
  scripts/wetter-holen.py --pruefe-stand rot, wenn der Stand älter ist, als er sein dürfte
  scripts/wetter-holen.py --selbsttest Einlesen an der Testdatei prüfen, ohne Netz
"""
import calendar
import datetime
import io
import json
import math
import os
import pathlib
import re
import subprocess
import sys
import zipfile

WURZEL = pathlib.Path(__file__).resolve().parent.parent
ZIEL = WURZEL / "docs/website/wetter"
TESTDATEI = WURZEL / "scripts/testdaten/gradtage_202601_ausschnitt.csv"
ARCHIV = WURZEL / "daten/wetter"
# Diese Monate werden auch dann neu geholt, wenn sie im Archiv liegen: Der DWD
# bessert die jüngsten Dateien gelegentlich nach.
NACHLADEN = 2
# Weniger Stationen als 90 % der veröffentlichten Tabelle: eher ein Fehler beim
# DWD als ein Abbau. Dann bleibt die alte stehen.
MIN_ANTEIL_STATIONEN = 0.9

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
        sid, breite, laenge, name, mon_feld, tage, gt, heiztage, mittel = teile[:9]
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
        ht = zahl(heiztage)
        if ht is not None and not 0 <= ht <= tage_soll:
            raise Fehler(f"{monat}: {sid} hat {ht} Heiztage")
        # Ohne Gradtage keine Heiztage: Sonst stünde ein halber Monat da.
        zeilen[sid] = (name, float(breite), float(laenge), wert, mw, None if wert is None else ht)
    if zeitraum is None:
        raise Fehler(f"{monat}: Kopfzeile mit dem Mittelwert-Zeitraum fehlt")
    return {"zeitraum": zeitraum, "zeilen": zeilen}


def auslegung_lesen() -> dict:
    """Kennung → Grad aus `daten/wetter/auslegung.csv`; leer, wenn die Datei fehlt."""
    datei = ARCHIV / "auslegung.csv"
    if not datei.exists():
        return {}
    werte = {}
    for zeile in datei.read_text(encoding="utf-8").splitlines():
        if not zeile.strip() or zeile.startswith("#"):
            continue
        sid, grad, _tage = zeile.split(";")
        if grad:
            v = float(grad)
            if not -35 <= v <= 5:
                raise Fehler(f"auslegung.csv: {sid} hat {v} Grad")
            werte[sid] = v
    return werte


def monate_von(erster: str, letzter: str) -> list[str]:
    j, m = int(erster[:4]), int(erster[5:])
    aus = []
    while f"{j:04d}-{m:02d}" <= letzter:
        aus.append(f"{j:04d}-{m:02d}")
        m += 1
        if m == 13:
            j, m = j + 1, 1
    return aus


def stationsliste(offline: bool, archiv: dict) -> dict:
    """Namen mit Umlauten und Höhe aus der Liste der Klimastationen.

    Ohne Netz oder bei einer kaputten Liste aus der eigenen Kopie."""
    datei = ARCHIV / "stationen.csv"
    if not offline:
        try:
            aus = stationsliste_lesen(holen(STATIONEN).decode("latin-1"))
            merken(archiv, datei, "".join(f"{k};{n};{h}\n" for k, (n, h) in sorted(aus.items())).encode("utf-8"))
            return aus
        except Fehler as f:
            warnen(f"Stationsliste vom DWD: {f}. Nehme die eigene Kopie.")
    if not datei.exists():
        raise Fehler("Stationsliste: weder vom DWD noch aus dem Archiv")
    aus = {}
    for zeile in datei.read_text(encoding="utf-8").splitlines():
        k, n, h = zeile.split(";")
        aus[k] = (n, int(h))
    return aus


def stationsliste_lesen(text: str) -> dict:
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


def postleitzahlen(offline: bool, archiv: dict) -> dict:
    """Mittelpunkt je Postleitzahl; ohne GeoNames aus der eigenen Kopie."""
    datei = ARCHIV / "plz-mittelpunkte.csv"
    if not offline:
        try:
            roh = zipfile.ZipFile(io.BytesIO(holen(GEONAMES))).read("DE.txt").decode("utf-8")
            aus = postleitzahlen_lesen(roh)
            merken(archiv, datei, "".join(f"{p};{a!r};{b!r}\n" for p, (a, b) in aus.items()).encode("utf-8"))
            return aus
        except (Fehler, zipfile.BadZipFile, KeyError) as f:
            warnen(f"Postleitzahlen von GeoNames: {f}. Nehme die eigene Kopie.")
    if not datei.exists():
        raise Fehler("Postleitzahlen: weder von GeoNames noch aus dem Archiv")
    aus = {}
    for zeile in datei.read_text(encoding="utf-8").splitlines():
        p, a, b = zeile.split(";")
        aus[p] = (float(a), float(b))
    if len(aus) < 8000:
        raise Fehler(f"Archiv: nur {len(aus)} Postleitzahlen")
    return aus


def postleitzahlen_lesen(roh: str) -> dict:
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


def warnen(text: str) -> None:
    # Als Hinweis im Lauf sichtbar, ohne ihn rot zu machen: Die Kopie trägt.
    print(f"::warning::{text}" if "GITHUB_ACTIONS" in os.environ else f"Warnung: {text}",
          file=sys.stderr)


def merken(archiv: dict, datei: pathlib.Path, inhalt: bytes) -> None:
    """Fürs Archiv vormerken, nur wenn es sich von der Kopie unterscheidet."""
    if not datei.exists() or datei.read_bytes() != inhalt:
        archiv[datei] = inhalt


def archivdatei(monat: str) -> pathlib.Path:
    return ARCHIV / "dwd" / f"gradtage_{monat.replace('-', '')}.csv"


def monate_im_archiv() -> list[str]:
    aus = []
    for datei in (ARCHIV / "dwd").glob("gradtage_*.csv"):
        m = re.fullmatch(r"gradtage_(\d{4})(\d{2})\.csv", datei.name)
        if m:
            aus.append(f"{m.group(1)}-{m.group(2)}")
    return sorted(aus)


def monatsdateien(offline: bool, archiv: dict) -> dict:
    """Alle Monate seit ERSTER_MONAT, gelesen; neue und nachgebesserte vom DWD.

    Was im Archiv liegt, wird nicht noch einmal geholt, außer den jüngsten
    NACHLADEN Monaten. Ist der DWD nicht erreichbar, reicht das Archiv: Der Lauf
    bringt dann nichts Neues, aber auch nichts Falsches."""
    lokal = [m for m in monate_im_archiv() if m >= ERSTER_MONAT]
    beim_dwd = []
    if not offline:
        try:
            liste = holen(GRADTAGE).decode("utf-8", errors="replace")
            beim_dwd = [f"{v[:4]}-{v[4:]}" for v in sorted(set(re.findall(r"gradtage_(\d{6})\.csv", liste)))]
            beim_dwd = [m for m in beim_dwd if m >= ERSTER_MONAT]
        except Fehler as f:
            warnen(f"DWD nicht erreichbar: {f}. Rechne mit der eigenen Kopie.")
    alle = sorted(set(lokal) | set(beim_dwd))
    if not alle:
        raise Fehler("keine Monatsdateien, weder beim DWD noch im Archiv")
    monate = monate_von(ERSTER_MONAT, alle[-1])
    fehlend = sorted(set(monate) - set(alle))
    if fehlend:
        raise Fehler(f"Lücke in der Reihe: {', '.join(fehlend)}")
    neu_holen = set(beim_dwd) & (set(monate) - set(lokal) | set(beim_dwd[-NACHLADEN:]))

    gelesen = {}
    for monat in monate:
        roh = None
        if monat in neu_holen:
            try:
                roh = holen(GRADTAGE + f"gradtage_{monat.replace('-', '')}.csv")
            except Fehler as f:
                if monat not in lokal:
                    raise
                warnen(f"{monat} vom DWD: {f}. Nehme die eigene Kopie.")
        if roh is None:
            roh = archivdatei(monat).read_bytes()
        gelesen[monat] = lies_monat(roh.decode("latin-1"), monat)
        if monat in neu_holen:
            merken(archiv, archivdatei(monat), roh)
    return gelesen


def bauen(offline: bool = False) -> tuple[dict, dict, dict]:
    """Beide Tabellen und was ins Archiv kommt (Pfad → Bytes), erst geschrieben,
    wenn alles geprüft ist."""
    archiv = {}
    gelesen = monatsdateien(offline, archiv)
    monate = sorted(gelesen)
    letzter = gelesen[monate[-1]]
    if len(letzter["zeilen"]) < MIN_STATIONEN:
        raise Fehler(f"{monate[-1]}: nur {len(letzter['zeilen'])} Stationen")

    klima = stationsliste(offline, archiv)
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

    werte = [[gelesen[m]["zeilen"].get(sid, (None,) * 6)[3] for sid in ids] for m in monate]
    # Heiztage je Monat (0.186.0, Wechsel-Paket): Damit rechnet die App die
    # Heizgradtage über 15 °C, HGT15 = G20/15 − 5 K × Heiztage.
    heiztage = [[gelesen[m]["zeilen"].get(sid, (None,) * 6)[5] for sid in ids] for m in monate]
    auslegung = auslegung_lesen()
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
        "heiztage": heiztage,
        # Temperatur sehr kalter Tage je Station, aus `daten/wetter/auslegung.csv`
        # (`scripts/auslegung-holen.py`). Kein amtlicher Normwert.
        "auslegung": [auslegung.get(sid) for sid in ids],
    }

    juengste = range(max(0, len(monate) - AKTIV_MONATE), len(monate))
    aktiv = {sid for j, sid in enumerate(ids)
             if sum(werte[k][j] is not None for k in juengste) >= AKTIV_MIN}
    plz = {p: naechste(punkt, stationen, aktiv) for p, punkt in postleitzahlen(offline, archiv).items()}
    zuordnung = {
        "version": 1,
        "stand": monate[-1],
        "abgerufen": heute,
        "quelle": "Postleitzahlen: GeoNames, CC BY 4.0. Stationen: Deutscher Wetterdienst, CC BY 4.0",
        "regel": f"die {JE_PLZ} nächsten Stationen mit Werten in {AKTIV_MIN} der letzten {AKTIV_MONATE} Monate; "
                 f"über {BERG_M} m nur ohne Station im Tal innerhalb von {BERG_UMKREIS_KM} km",
        "plz": plz,
    }
    return gradtage, zuordnung, archiv


def nicht_rueckwaerts(neu: dict, alt: dict | None) -> None:
    """Eine Tabelle, die weniger weiß als die veröffentlichte, wird nicht geschrieben."""
    if alt is None:
        return
    if neu["stand"] < alt["stand"]:
        raise Fehler(f"Stand {neu['stand']} ist älter als der veröffentlichte {alt['stand']}")
    if neu["erster"] != alt["erster"] or len(neu["monate"]) < len(alt["monate"]):
        raise Fehler(f"Reihe kürzer: {neu['erster']}, {len(neu['monate'])} Monate statt "
                     f"{alt['erster']}, {len(alt['monate'])}")
    if len(neu["stationen"]) < MIN_ANTEIL_STATIONEN * len(alt["stationen"]):
        raise Fehler(f"nur {len(neu['stationen'])} Stationen statt {len(alt['stationen'])}")


def faelliger_stand(heute: datetime.date) -> str:
    """Der Monat, den die Tabelle spätestens tragen muss.

    Der DWD liefert um den 3. des Folgemonats; ab dem 10. muss der Vormonat
    da sein, davor reicht der Vorvormonat."""
    j, m = heute.year, heute.month - (1 if heute.day >= 10 else 2)
    while m < 1:
        j, m = j - 1, m + 12
    return f"{j:04d}-{m:02d}"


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
    global ARCHIV
    d = lies_monat(TESTDATEI.read_text(encoding="latin-1"), "2026-01")
    z = d["zeilen"]
    pruefungen = [
        (d["zeitraum"] == "2016-2025", "Mittelwert-Zeitraum aus dem Kopf gelesen"),
        (z["00433"][3] == 671.6, "Berlin-Tempelhof, Januar 2026: 671,6 Gradtage"),
        (z["01420"][3] == 589.9, "Frankfurt/Main, Januar 2026: 589,9 Gradtage"),
        (z["00096"][4] is None, "-999.9 im Mittel wird zu „kein Wert“"),
        (z["00433"][5] == 31, "Berlin-Tempelhof, Januar 2026: 31 Heiztage"),
    ]
    for kaputt, erwartet in [("00433;52.47;13.40;X;202601;30;671.6;31;544.9", "Tage"),
                             ("00433;52.47;13.40;X;202601;31;1671.6;31;544.9", "Gradtage"),
                             ("00433;52.47;13.40;X;202512;31;671.6;31;544.9", "gehört zu"),
                             ("00433;52.47;13.40;X;202601;31;671.6;32;544.9", "Heiztage")]:
        try:
            lies_monat("#Mittelwert 2016-2025\n" + kaputt, "2026-01")
            pruefungen.append((False, f"Kaputte Zeile ({erwartet}) wird abgewiesen"))
        except Fehler as f:
            pruefungen.append((erwartet in str(f), f"Kaputte Zeile ({erwartet}) wird abgewiesen"))
    pruefungen.append((monate_von("2025-11", "2026-02") == ["2025-11", "2025-12", "2026-01", "2026-02"],
                       "Monatsreihe über den Jahreswechsel"))
    pruefungen.append((round(km((52.52, 13.40), (48.14, 11.58))) == 504, "Entfernung Berlin–München 504 km"))
    d = datetime.date
    pruefungen += [
        (faelliger_stand(d(2026, 12, 9)) == "2026-10", "Am 9. Dezember reicht der Oktober"),
        (faelliger_stand(d(2026, 12, 10)) == "2026-11", "Ab dem 10. Dezember muss der November da sein"),
        (faelliger_stand(d(2027, 1, 5)) == "2026-11", "Über den Jahreswechsel: am 5. Januar der November"),
    ]
    alt = {"stand": "2026-10", "erster": "2018-01", "monate": [0] * 106, "stationen": [0] * 500}
    for neu, erwartet in [({**alt, "stand": "2026-09"}, "älter"),
                          ({**alt, "monate": [0] * 105}, "kürzer"),
                          ({**alt, "stationen": [0] * 440}, "Stationen")]:
        try:
            nicht_rueckwaerts(neu, alt)
            pruefungen.append((False, f"Rückschritt ({erwartet}) wird abgewiesen"))
        except Fehler as f:
            pruefungen.append((erwartet in str(f), f"Rückschritt ({erwartet}) wird abgewiesen"))
    try:
        nicht_rueckwaerts({**alt, "stand": "2026-11", "monate": [0] * 107}, alt)
        pruefungen.append((True, "Ein Monat mehr geht durch"))
    except Fehler:
        pruefungen.append((False, "Ein Monat mehr geht durch"))
    # Archiv ohne Netz: zwei Monate aus der Testdatei, der zweite fehlt → Lücke.
    import tempfile
    vorher = ARCHIV
    with tempfile.TemporaryDirectory() as tmp:
        ARCHIV = pathlib.Path(tmp)
        (ARCHIV / "dwd").mkdir()
        roh = TESTDATEI.read_bytes()
        archivdatei("2026-01").write_bytes(roh)
        global ERSTER_MONAT
        erster_vorher, ERSTER_MONAT = ERSTER_MONAT, "2026-01"
        try:
            g = monatsdateien(True, {})
            pruefungen.append((g["2026-01"]["zeilen"]["00433"][3] == 671.6,
                               "Ohne Netz liest das Skript den Monat aus der eigenen Kopie"))
            ERSTER_MONAT = "2025-12"
            try:
                monatsdateien(True, {})
                pruefungen.append((False, "Eine Lücke im Archiv wird abgewiesen"))
            except Fehler as f:
                pruefungen.append(("Lücke" in str(f), "Eine Lücke im Archiv wird abgewiesen"))
        finally:
            ERSTER_MONAT, ARCHIV = erster_vorher, vorher
    pruefungen.append((len(monate_im_archiv()) >= 106 and monate_im_archiv()[0] == "2018-01",
                       "Das Archiv im Repository reicht lückenlos ab Januar 2018"))
    for ok, text in pruefungen:
        print(("  ok   " if ok else "  FEHL ") + text)
    return 0 if all(ok for ok, _ in pruefungen) else 1


def main() -> int:
    if "--selbsttest" in sys.argv:
        return selbsttest()
    if "--nur-seite" in sys.argv:
        seite_schreiben(json.loads((ZIEL / "gradtage-v1.json").read_text(encoding="utf-8")))
        return 0
    if "--pruefe-stand" in sys.argv:
        stand = json.loads((ZIEL / "gradtage-v1.json").read_text(encoding="utf-8"))["stand"]
        soll = faelliger_stand(datetime.date.today())
        if stand < soll:
            print(f"Die Gradtage reichen nur bis {stand}, fällig wäre {soll}. App und Website "
                  f"rechnen weiter mit dem alten Stand und sagen, bis wann das Wetter reicht.",
                  file=sys.stderr)
            return 1
        print(f"Stand {stand}, fällig {soll}: in Ordnung.")
        return 0
    alt_datei = ZIEL / "gradtage-v1.json"
    alt = json.loads(alt_datei.read_text(encoding="utf-8")) if alt_datei.exists() else None
    try:
        gradtage, zuordnung, archiv = bauen(offline="--aus-archiv" in sys.argv)
        nicht_rueckwaerts(gradtage, alt)
        seite_schreiben(gradtage)
    except Fehler as f:
        print(f"Abbruch, nichts geschrieben: {f}", file=sys.stderr)
        return 1
    for datei, inhalt in archiv.items():
        datei.parent.mkdir(parents=True, exist_ok=True)
        datei.write_bytes(inhalt)
    schreiben("gradtage-v1.json", gradtage)
    schreiben("plz-v1.json", zuordnung)
    if archiv:
        print(f"Archiv: {len(archiv)} Dateien neu oder nachgebessert")
    print(f"{len(gradtage['stationen'])} Stationen, {len(gradtage['monate'])} Monate "
          f"({gradtage['erster']} bis {gradtage['stand']}), {len(zuordnung['plz'])} Postleitzahlen")
    return 0


if __name__ == "__main__":
    sys.exit(main())

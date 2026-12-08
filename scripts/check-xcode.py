#!/usr/bin/env python3
"""Jeder Auftrag, der die App baut, läuft auf einem Bild mit dem Pflicht-SDK.

Seit 0.186.1 (ITMS-90725 zu Bau 59). Ein Auftrag „baut die App", wenn er
`xcodegen generate`, `xcodebuild`, `scripts/test.sh` oder `scripts/run.sh`
aufruft. Für jeden solchen Auftrag gilt:

1. `runs-on: xcode-NN` mit NN ≥ MIN_SDK aus `scripts/xcode-waehlen.sh`.
   `macos-15`/`macos-26` tragen Xcode 26 und damit das iOS-26.2-SDK.
2. `scripts/xcode-waehlen.sh` steht vor dem ersten Bauschritt, damit das SDK
   geprüft ist, bevor zwanzig Minuten übersetzt wird.
3. `MIN_SDK` selbst ist mindestens 27: Wer die Grenze senkt, um einen roten
   Lauf grün zu machen, landet hier.

`--selbsttest` prüft die Prüfung an ausgedachten Abläufen.
"""
import pathlib
import re
import sys

WURZEL = pathlib.Path(__file__).resolve().parent.parent
PFLICHT_MINDESTENS = 27
BAUT = re.compile(r"xcodegen generate|xcodebuild|scripts/test\.sh|scripts/run\.sh")


def min_sdk(text):
    treffer = re.search(r'MIN_SDK="\$\{MIN_SDK:-(\d+)\}"', text)
    return int(treffer.group(1)) if treffer else None


def auftraege(text):
    """Teilt einen Ablauf in (Name, Text) je Auftrag unter `jobs:`."""
    teile = text.split("\njobs:\n", 1)
    if len(teile) < 2:
        return []
    stuecke = re.split(r"\n(?=  [A-Za-z0-9_-]+:\s*$)", "\n" + teile[1], flags=re.M)
    ergebnis = []
    for stueck in stuecke:
        kopf = re.match(r"\n?  ([A-Za-z0-9_-]+):", stueck)
        if kopf:
            ergebnis.append((kopf.group(1), stueck))
    return ergebnis


def ohne_kommentare(text):
    return "\n".join(z for z in text.splitlines() if not z.lstrip().startswith("#"))


def pruefe(abläufe, grenze):
    fehler = []
    if grenze is None or grenze < PFLICHT_MINDESTENS:
        fehler.append(f"scripts/xcode-waehlen.sh: MIN_SDK ist {grenze}, Apple verlangt {PFLICHT_MINDESTENS} oder mehr.")
        grenze = PFLICHT_MINDESTENS
    for name, text in abläufe:
        for auftrag, inhalt in auftraege(text):
            inhalt = ohne_kommentare(inhalt)
            bau = BAUT.search(inhalt)
            if not bau:
                continue
            bild = re.search(r"runs-on:\s*(\S+)", inhalt)
            bild = bild.group(1) if bild else "(keins)"
            nummer = re.fullmatch(r"xcode-(\d+)", bild)
            if not nummer or int(nummer.group(1)) < grenze:
                fehler.append(f"{name} › {auftrag}: runs-on {bild}, verlangt ist xcode-{grenze} oder neuer.")
            wahl = inhalt.find("scripts/xcode-waehlen.sh")
            if wahl < 0 or wahl > bau.start():
                fehler.append(f"{name} › {auftrag}: scripts/xcode-waehlen.sh fehlt vor dem ersten Bauschritt.")
    return fehler


def selbsttest():
    gut = "on: push\njobs:\n  a:\n    runs-on: xcode-27\n    steps:\n      - run: scripts/xcode-waehlen.sh\n      - run: xcodegen generate\n  b:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"
    alt = gut.replace("xcode-27", "macos-15")
    ohne = gut.replace("      - run: scripts/xcode-waehlen.sh\n", "")
    spaet = "on: push\njobs:\n  a:\n    runs-on: xcode-27\n    steps:\n      - run: xcodebuild archive\n      - run: scripts/xcode-waehlen.sh\n"
    kommentar = gut.replace("      - run: scripts/xcode-waehlen.sh\n", "      # scripts/xcode-waehlen.sh\n")
    faelle = [
        ("gültiger Ablauf", [("gut", gut)], 27, 0),
        ("altes Bild", [("alt", alt)], 27, 1),
        ("Auswahl fehlt", [("ohne", ohne)], 27, 1),
        ("Auswahl nach dem Bau", [("spaet", spaet)], 27, 1),
        ("Auswahl nur im Kommentar", [("kommentar", kommentar)], 27, 1),
        ("Grenze gesenkt", [("gut", gut)], 26, 1),
    ]
    falsch = 0
    for titel, abl, grenze, erwartet in faelle:
        n = len(pruefe(abl, grenze))
        if n != erwartet:
            falsch += 1
            print(f"Selbsttest „{titel}“: {n} Fehler, erwartet {erwartet}")
    if falsch:
        sys.exit(1)
    print(f"Selbsttest: {len(faelle)} Fälle richtig.")


def main():
    if "--selbsttest" in sys.argv:
        selbsttest()
        return
    grenze = min_sdk((WURZEL / "scripts/xcode-waehlen.sh").read_text(encoding="utf-8"))
    abläufe = [(p.name, p.read_text(encoding="utf-8")) for p in sorted((WURZEL / ".github/workflows").glob("*.yml"))]
    fehler = pruefe(abläufe, grenze)
    for f in fehler:
        print(f"::error::{f}")
    if fehler:
        sys.exit(1)
    gezaehlt = sum(1 for _, t in abläufe for _, i in auftraege(t) if BAUT.search(ohne_kommentare(i)))
    print(f"Xcode: {gezaehlt} Aufträge bauen die App, alle auf xcode-{grenze}+ mit SDK-Prüfung.")


if __name__ == "__main__":
    main()

# Eigene Kopie der Wetterdaten

Was `scripts/wetter-holen.py` braucht, um die Gradtag-Tabellen für App und
Website zu bauen, ohne dass der Deutsche Wetterdienst oder GeoNames erreichbar
sein müssen (Konzept 1.10, Abschnitt 4.9; `docs/01-architektur.md`, ADR-007).

| Datei | Inhalt | Quelle |
|---|---|---|
| `dwd/gradtage_JJJJMM.csv` | Monatsgradtage je Station, roh, wie geliefert (Latin-1) | DWD Climate Data Center, `derived_germany/techn/monthly/heating_degreedays/hdd_3807/recent`, CC BY 4.0 |
| `stationen.csv` | Kennung; Name; Höhe in m | DWD, Stationsliste der Klima-Monatswerte, CC BY 4.0 |
| `plz-mittelpunkte.csv` | Postleitzahl; Breite; Länge (Mittel der Orte darin) | GeoNames `export/zip/DE.zip`, CC BY 4.0 |
| `auslegung.csv` | Kennung; Wert für sehr kalte Tage in °C; Tage mit Messwert. Kältestes Zweitagesmittel, 9. Ereignis 1995–2012, Ereignisse mindestens 5 Tage auseinander, mindestens 90 % der Tage gemessen. Eigene Ableitung, **kein amtlicher Normwert** (0.186.0, Wechsel-Paket) | DWD, Tageswerte `daily/kl/historical` (TMK), CC BY 4.0; gebaut mit `scripts/auslegung-holen.py` |

Gepflegt wird die Kopie nur vom Ablauf `wetter.yml`, nie von Hand. Ausnahme:
`auslegung.csv` beschreibt einen abgeschlossenen Zeitraum (1995–2012) und
ändert sich nicht; sie wird einmal gebaut (`scripts/auslegung-holen.py`, rund
zehn Minuten, lädt 523 Tageszeitreihen) und nur neu, wenn die Methode wechselt.
Gemessen am 7. Dezember 2026: 290 von 523 Stationen haben eine Reihe ab 1995;
für die übrigen nimmt die App die nächste Station mit Wert und nennt die
Entfernung. Neue Monate
kommen dazu, die letzten zwei werden nachgeholt, wenn der DWD sie verbessert.

Ohne Netz bauen: `scripts/wetter-holen.py --aus-archiv`.

Quellenangabe: Deutscher Wetterdienst (DWD); GeoNames (geonames.org).

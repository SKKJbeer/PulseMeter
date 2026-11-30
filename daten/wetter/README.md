# Eigene Kopie der Wetterdaten

Was `scripts/wetter-holen.py` braucht, um die Gradtag-Tabellen für App und
Website zu bauen, ohne dass der Deutsche Wetterdienst oder GeoNames erreichbar
sein müssen (Konzept 1.10, Abschnitt 4.9; `docs/01-architektur.md`, ADR-007).

| Datei | Inhalt | Quelle |
|---|---|---|
| `dwd/gradtage_JJJJMM.csv` | Monatsgradtage je Station, roh, wie geliefert (Latin-1) | DWD Climate Data Center, `derived_germany/techn/monthly/heating_degreedays/hdd_3807/recent`, CC BY 4.0 |
| `stationen.csv` | Kennung; Name; Höhe in m | DWD, Stationsliste der Klima-Monatswerte, CC BY 4.0 |
| `plz-mittelpunkte.csv` | Postleitzahl; Breite; Länge (Mittel der Orte darin) | GeoNames `export/zip/DE.zip`, CC BY 4.0 |

Gepflegt wird die Kopie nur vom Ablauf `wetter.yml`, nie von Hand. Neue Monate
kommen dazu, die letzten zwei werden nachgeholt, wenn der DWD sie verbessert.

Ohne Netz bauen: `scripts/wetter-holen.py --aus-archiv`.

Quellenangabe: Deutscher Wetterdienst (DWD); GeoNames (geonames.org).

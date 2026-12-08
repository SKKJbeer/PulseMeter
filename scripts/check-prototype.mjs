/* Prüft den Klick-Dummy headless — die Wege, die ein Nutzer wirklich geht.
 *
 * **Warum das eine eigene Prüfung braucht.** Der Entwurf ist der produktivste
 * Fehlerfinder dieses Projekts, wurde aber nur geprüft, wenn ich daran dachte.
 * Der Fehler, der ihn ausgelöst hat, zeigt warum: Ein frisch angelegter Zähler
 * ließ sich nicht ablesen — der allererste Schritt eines neuen Nutzers —, und
 * gefunden hat es der Gründer beim Ausprobieren. Jeder Zähler im Entwurf hatte
 * zwei Jahre Historie; den Fall „noch nie abgelesen" gab es in der Erfassung
 * schlicht nicht.
 *
 * Läuft unter Linux und braucht keinen macOS-Läufer. Aufruf:
 *   node scripts/check-prototype.mjs [pfad-oder-url]
 */
import { chromium } from "playwright";

const target = process.argv[2] || "docs/prototype/index.html";
const url = target.startsWith("file:") || target.startsWith("http")
  ? target : "file://" + process.cwd() + "/" + target;

// Das Beispiel, an dem der Ablauf der Kamera geprüft wird: eine LCD-Anzeige, die das Ziffernnetz liest.
// Welche, hängt davon ab, was das Netz zuverlässig trifft (docs/kamera/README.md, Messung).
const POSITIV = { id: "landis", wert: 2426, punkt: "2.426" };

const failures = [];
const note = (ok, text) => {
  console.log((ok ? "  ok   " : "  FEHL ") + text);
  if (!ok) failures.push(text);
};

/// Eine ganze Zahl so geschrieben, wie der Entwurf sie schreibt: mit Punkt als
/// Tausendertrenner. Nur zum Vergleichen einer angezeigten Zahl mit einer
/// gerechneten — nicht zum Formatieren.
const nfLike = value => Math.round(value).toLocaleString("de-DE");

const MONATSNAMEN = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
                     "August", "September", "Oktober", "November", "Dezember"];

const browser = await chromium.launch({
  executablePath: process.env.PULSE_CHROMIUM || undefined
});

for (const scheme of ["light", "dark"]) {
  console.log(`\nErscheinungsbild: ${scheme}`);
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 }, colorScheme: scheme });
  const jsErrors = [];
  page.on("pageerror", e => jsErrors.push(e.message));
  page.on("console", m => { if (m.type() === "error") jsErrors.push(m.text()); });
  await page.goto(url);
  await page.waitForTimeout(400);
  // Wie `-pulse-reset` in der App: Prüfungen bekommen die Bewertungsfrage nie.
  // Dieser Durchlauf sichert selbst mehr als drei Ablesungen, und der
  // Schleier dahinter nähme jedem Klick danach das Ziel. Geprüft wird die
  // Frage unten auf einer eigenen Seite.
  await page.evaluate(() => { bewertungGefragt = true; });

  // Sichern und, falls der Rundgang das Blatt offen hält, mit „Fertig“
  // schließen. Die Prüfungen, die das nutzen, prüfen etwas anderes als den
  // Rundgang; der hat unten einen eigenen Abschnitt.
  const sichernUndFertig = async (warte = 400) => {
    await page.locator("#save").click();
    await page.waitForTimeout(warte);
    const offen = await page.evaluate(() =>
      document.getElementById("sheet-capture").classList.contains("on")
      && document.getElementById("cap-back").textContent === "Fertig");
    if (offen) {
      await page.locator("#cap-back").click();
      await page.waitForTimeout(250);
    }
  };

  // --- Hauptflüsse erreichbar
  // `:visible`, seit der Entwurf zwei Rahmen kennt: Schmal führt die
  // Tab-Leiste zum Ziel, breit die Seitenleiste, und beide tragen dieselben
  // `data-pane`-Kennungen. Ohne den Zusatz griff `.first()` nach der
  // Reihenfolge im Dokument und damit auf die gerade **ausgeblendete** Leiste
  // — der Klick lief in eine Zeitüberschreitung von 30 Sekunden.
  for (const [sel, label] of [['[data-pane="history"]:visible', "Verlauf"],
                              ['[data-mode="table"]', "Tabelle"],
                              ['[data-pane="meters"]:visible', "Zähler"],
                              ['[data-pane="home"]:visible', "Übersicht"]]) {
    const l = page.locator(sel).first();
    note(await l.count() > 0, `${label} erreichbar`);
    if (await l.count()) { await l.click(); await page.waitForTimeout(200); }
  }

  // --- Der Weg eines neuen Nutzers: Zähler anlegen, ersten Stand eintragen
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator("#add-meter").click();
  await page.waitForTimeout(200);
  await page.locator("#ed-name").fill("Prüfzähler");
  await page.locator("#ed-save").click();
  await page.waitForTimeout(350);

  const neu = await page.evaluate(() => {
    const m = METERS.find(x => x.name === "Prüfzähler");
    if (!m) return null;
    const r = m.registers[0];
    return { id: m.id, hatStellen: r.int !== undefined && r.frac !== undefined };
  });
  note(!!neu, "Zähler lässt sich anlegen");
  note(!!neu && neu.hatStellen, "Das neue Zählwerk kennt seine Stellen");

  // --- Eine Zählerzeile geht überall auf, wo sie wie eine Zeile aussieht
  //
  // Nicht in die Mitte geklickt, sondern kurz vor den rechten Rand: In der App
  // war genau diese Fläche tot, weil der Knopf dort nichts zeichnete, und ein
  // Nutzer hat es beim dritten Tippversuch gemerkt (0.72.2). Der Entwurf hat es
  // richtig gemacht — ein echter Knopf über der ganzen Zeile —, und diese
  // Prüfung hält ihn dabei. Regel 2 gilt in beide Richtungen.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  const zeile = page.locator("[data-meter]").first();
  const kasten = await zeile.boundingBox();
  note(!!kasten && kasten.height >= 44,
       `Zählerzeile ist mindestens 44 Punkt hoch (${kasten ? Math.round(kasten.height) : 0})`);
  if (kasten) {
    await page.mouse.click(kasten.x + kasten.width * 0.85, kasten.y + kasten.height / 2);
    await page.waitForTimeout(300);
  }
  note(await page.locator("#ed-name").isVisible().catch(() => false),
       "Ein Klick neben den Namen öffnet den Zähler");
  // Über die eigene Funktion des Entwurfs schließen, nicht über einen Knopf:
  // `.first()` einer Sammelauswahl traf schon den Schließen-Knopf eines
  // anderen Blatts, und das offene Blatt fing danach jeden Klick ab.
  await page.evaluate(() => closeSheets());
  await page.waitForTimeout(250);

  // --- Eine erfasste Ablesung ändern und löschen
  //
  // Vom Nutzer verlangt: „ich benötige noch eine Option dass man historische
  // Zählerstände ändern und löschen kann." Wer sich vertippt, verschiebt beide
  // angrenzenden Zeiträume — und sah den falschen Wert bis 0.75.0 für immer.
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);
  // Zurück ins Diagramm: Ein früherer Abschnitt hat auf „Alle Zahlen"
  // umgeschaltet, und dort gibt es die Zeile „Alle Ablesungen" nicht.
  await page.locator('[data-mode="chart"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-open="readings"]').first().click();
  await page.waitForTimeout(300);
  const bestand = await page.evaluate(() => {
    const reg = METERS.find(m => m.id === histMeter).registers[0];
    return { anzahl: reg.readings.length, idx: reg.readings.length - 2 };
  });
  await page.locator(`[data-reading="${bestand.idx}"]`).click();
  await page.waitForTimeout(300);
  const imEditor = await page.evaluate(() => ({
    titel: document.getElementById("cap-title").textContent,
    ziffern: digits,
    loeschbar: !document.getElementById("cap-delete").hidden
  }));
  note(imEditor.titel === "Ablesung ändern" && imEditor.ziffern.length > 0,
       `Eine Zeile öffnet die Ablesung mit ihrem Wert („${imEditor.titel}“)`);
  note(imEditor.loeschbar, "Und bietet an, sie zu löschen");

  // Eine Ziffer ändern und sichern: Der Bestand wird nicht länger, und die
  // Reihe bleibt sortiert — sonst rechnete jeder Abschnitt danach falsch.
  await page.locator('[data-key="back"]').click();
  await page.locator('[data-key="9"]').click();
  await page.waitForTimeout(120);
  await page.locator("#save").click();
  await page.waitForTimeout(350);
  const nachAendern = await page.evaluate(() => {
    const reg = METERS.find(m => m.id === histMeter).registers[0];
    const serial = r => r.y * 10000 + r.m * 100 + r.d;
    return {
      anzahl: reg.readings.length,
      sortiert: reg.readings.every((r, i, a) => i === 0 || serial(a[i - 1]) <= serial(r))
    };
  });
  note(nachAendern.anzahl === bestand.anzahl,
       "Ändern legt keine zweite Ablesung an");
  note(nachAendern.sortiert, "Und die Reihe bleibt nach dem Tag geordnet");

  page.once("dialog", d => d.accept());
  await page.locator('[data-open="readings"]').first().click();
  await page.waitForTimeout(300);
  await page.locator(`[data-reading="${bestand.idx}"]`).click();
  await page.waitForTimeout(300);
  await page.locator("#cap-delete").click();
  await page.waitForTimeout(350);
  const nachLoeschen = await page.evaluate(() =>
    METERS.find(m => m.id === histMeter).registers[0].readings.length);
  note(nachLoeschen === bestand.anzahl - 1,
       `Löschen nimmt genau eine Ablesung weg (${bestand.anzahl} → ${nachLoeschen})`);

  // --- Eine Änderung erreicht auch die Ansicht, in der sie nicht passiert ist
  //
  // Vom Gerät verlangt: „stelle sicher dass die Zahlen und Grafiken sich auch
  // immer aktualisieren wenn neue Zähler eingaben kamen. egal ob einer aus der
  // historie gelöscht oder geändert wurde oder ein ganz neuer zählerstand hinzu
  // kommt."
  //
  // Der Entwurf hat das von jeher getan — er zeichnet nach jeder Änderung alles
  // neu. Die App tat es bis 0.78.0 nicht: Jeder Schirm lud nur für sich, und
  // eine im Verlauf gelöschte Ablesung erreichte die Übersichtskarte nie. Die
  // Prüfung steht trotzdem hier, und zwar deswegen: Was keine Prüfung festhält,
  // läuft irgendwann auseinander, und dann ist der Entwurf keine Vorlage mehr
  // (Regel 2).
  const ziel = await page.evaluate(() => {
    const m = activeMeters().find(x => x.registers.length === 1
                                    && x.registers[0].readings.length > 2);
    if (!m) return null;
    const rs = m.registers[0].readings;
    return { id: m.id, frac: m.frac, letzter: rs[rs.length - 1].value,
             anzahl: rs.length };
  });
  if (!ziel) {
    note(false, "Kein einfacher Zähler für die Aktualisierungsprüfung gefunden");
  } else {
    // Erst den Verlauf auf diesen Zähler stellen — über die Karte, wie ein
    // Nutzer es täte. Danach steht die Kopfzahl für denselben Zähler wie die
    // Karte, und beide müssen sich gemeinsam bewegen.
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator(`[data-history="${ziel.id}"]`).click();
    await page.waitForTimeout(350);
    const vorher = await page.evaluate(id => ({
      kopf: document.getElementById("chart-total").textContent.trim(),
      karte: (() => {
        const el = document.querySelector(`[data-history="${id}"] .value`);
        return el ? el.textContent.trim() : "";
      })()
    }), ziel.id);

    // Ein neuer Stand, deutlich über dem letzten — auf der Übersicht
    // eingetragen, also nicht im Verlauf.
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator(`[data-capture="${ziel.id}"]`).click();
    await page.waitForTimeout(300);
    const ziffern = String(Math.round((ziel.letzter + 250) * 10 ** ziel.frac));
    for (const z of ziffern) await page.locator(`#keys [data-key="${z}"]`).first().click();
    await page.waitForTimeout(150);
    await sichernUndFertig();

    const nachher = await page.evaluate(id => ({
      anzahl: METERS.find(m => m.id === id).registers[0].readings.length,
      karte: (() => {
        const el = document.querySelector(`[data-history="${id}"] .value`);
        return el ? el.textContent.trim() : "";
      })()
    }), ziel.id);
    note(nachher.anzahl === ziel.anzahl + 1,
         `Der neue Stand ist erfasst (${ziel.anzahl} → ${nachher.anzahl})`);
    note(nachher.karte !== vorher.karte && nachher.karte !== "",
         `Die Übersichtskarte zeigt ihn sofort (${vorher.karte} → ${nachher.karte})`);

    await page.locator('[data-pane="history"]:visible').first().click();
    await page.waitForTimeout(350);
    const kopfNachher = await page.evaluate(() =>
      document.getElementById("chart-total").textContent.trim());
    note(kopfNachher !== vorher.kopf && kopfNachher !== "",
         `Und der Verlauf ebenso, ohne dass dort etwas angetippt wurde (${vorher.kopf} → ${kopfNachher})`);

    // Und rückwärts: Der Stand wird im Verlauf gelöscht, und die Karte auf der
    // Übersicht muss zurückgehen. Das ist der Weg, der in der App gefehlt hat.
    page.once("dialog", d => d.accept());
    await page.locator('[data-mode="chart"]').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-open="readings"]').first().click();
    await page.waitForTimeout(300);
    await page.locator(`[data-reading="${nachher.anzahl - 1}"]`).click();
    await page.waitForTimeout(300);
    await page.locator("#cap-delete").click();
    await page.waitForTimeout(400);
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(300);
    const zurueck = await page.evaluate(id => ({
      anzahl: METERS.find(m => m.id === id).registers[0].readings.length,
      karte: document.querySelector(`[data-history="${id}"] .value`)?.textContent.trim() ?? ""
    }), ziel.id);
    note(zurueck.anzahl === ziel.anzahl,
         "Der gelöschte Stand ist wieder fort");
    note(zurueck.karte === vorher.karte,
         `Und die Übersichtskarte steht wieder auf ${vorher.karte} (${zurueck.karte})`);
  }

  // --- Unter dem Jahr steht, woher es kommt
  //
  // Vom Gerät verlangt: „die Funktion bei Jahren unten ist nicht verständlich.
  // ich habe ja alle Informationen oben die mich auf Jahresbasis eigentlich
  // interessieren." An die Stelle des Jahresvergleichs treten die zwölf Monate.
  //
  // **Diese Prüfung schließt die Lücke, durch die 0.80.0 gefallen ist.** Bis
  // dahin blendete der Entwurf den Block im Jahresmaßstab aus — es gab dort
  // nichts zu prüfen, und deshalb konnte in der App fünf Versionen lang
  // „Jahresvergleich" über einem halben Jahr stehen.
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-mode="chart"]').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-scale="year"]').first().click();
  await page.waitForTimeout(400);

  const jahresmonate = await page.evaluate(() => {
    const m = METERS.find(x => x.id === histMeter);
    const monate = [];
    for (let i = 1; i <= 12; i++) {
      const c = meterMonthConsumption(m, TODAY.y, i);
      monate.push(c && c.value !== null ? c.value : null);
    }
    const gemessen = monate.filter(v => v !== null);
    const sortiert = gemessen.slice().sort((a, b) => b - a).slice(0, 3);
    return {
      label: document.getElementById("cmp-label").textContent.trim(),
      sichtbar: document.getElementById("compare-block").style.display !== "none",
      treiber: document.getElementById("cmp-treiber")?.textContent.replace(/\s+/g, " ").trim() ?? "",
      balken: document.querySelectorAll("#compare svg rect").length,
      summe: gemessen.reduce((a, b) => a + b, 0),
      anteil: Math.round(sortiert.reduce((a, b) => a + b, 0) / gemessen.reduce((a, b) => a + b, 0) * 100),
      kopf: document.getElementById("chart-total").textContent.trim(),
      jahr: TODAY.y
    };
  });

  note(jahresmonate.sichtbar && jahresmonate.label === `Woher ${jahresmonate.jahr} kommt`,
       `Unter dem Jahr steht, woher es kommt („${jahresmonate.label}")`);
  note(jahresmonate.balken >= 12,
       `Zwölf Monate stehen als Balken da (${jahresmonate.balken} Flächen mit Vorjahr)`);

  // **Die Summe der Monate ist die Zahl über dem Diagramm.** Beide beschreiben
  // dasselbe Jahr — weichen sie ab, beschreibt eine von beiden etwas anderes,
  // und genau das ist die wiederkehrende Fehlerklasse dieses Projekts.
  // **Als Zahl vergleichen, nicht als Zeichenkette.** Der erste Anlauf verglich
  // Text und meldete „86 gegen ≈ 86,0 m³" als Fehler: Beim Wegwerfen der
  // Nicht-Ziffern wird aus „86,0" die 860. Die Zahlen stimmten, der Vergleich
  // nicht — und eine Prüfung, die auf Formatierung anschlägt, wird weggeklickt.
  const kopfZahl = parseFloat(jahresmonate.kopf
    .replace(/[^0-9,.]/g, "").replace(/\./g, "").replace(",", "."));
  note(Math.abs(kopfZahl - jahresmonate.summe) < 0.6,
       `Die Monate summieren sich auf die Kopfzahl (${jahresmonate.summe.toFixed(1)} gegen ${jahresmonate.kopf})`);

  note(jahresmonate.treiber.includes(`${jahresmonate.anteil} %`),
       `Der Satz nennt den gerechneten Anteil (${jahresmonate.anteil} %): „${jahresmonate.treiber}"`);

  // Ein angebrochenes Jahr darf nicht „des Jahres" sagen — es sind Prozent von
  // dem, was bisher gemessen ist.
  note(jahresmonate.treiber.includes("vom bisher Gemessenen"),
       "Und er nennt den Bezug, weil das Jahr noch läuft");

  // Der alte Jahresvergleich ist fort.
  note(!jahresmonate.label.includes("Jahre davor"),
       "Der Jahresvergleich steht dort nicht mehr");

  await page.locator('[data-scale="month"]').first().click();
  await page.waitForTimeout(300);

  // --- Die große Zahl über dem Diagramm folgt dem angetippten Monat
  //
  // Vom Gerät gemeldet: Wer einen Balken antippt, will oben sehen, was in dem
  // Monat zusammenkam. Vorher blieb dort die Jahressumme stehen.
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);
  const kopfOhne = await page.evaluate(() => {
    selMonth = null; renderChart();
    return { zahl: document.getElementById("chart-total").textContent,
             marke: document.getElementById("chart-label").textContent };
  });
  note(/1\. Januar/.test(kopfOhne.marke),
       `Ohne Auswahl steht die Summe des Jahres oben („${kopfOhne.marke}“)`);

  const kopfMaerz = await page.evaluate(() => {
    selMonth = 2; renderChart();
    return { zahl: document.getElementById("chart-total").textContent,
             marke: document.getElementById("chart-label").textContent };
  });
  note(/^März 2026/.test(kopfMaerz.marke),
       `Ein angetippter Monat steht oben („${kopfMaerz.marke}“)`);
  note(kopfMaerz.zahl !== kopfOhne.zahl && /\d/.test(kopfMaerz.zahl),
       `Und seine Zahl steht daneben („${kopfMaerz.zahl}“)`);

  // Der laufende Monat ist angebrochen — dann gehört dazu, aus wie vielen
  // Tagen die Zahl stammt. Ohne das verspricht „August" einen ganzen Monat.
  const kopfLaufend = await page.evaluate(() => {
    selMonth = TODAY.m - 1; renderChart();
    return { zahl: document.getElementById("chart-total").textContent,
             marke: document.getElementById("chart-label").textContent };
  });
  note(/ · aus \d+ von \d+ Tagen$/.test(kopfLaufend.marke),
       `Der angebrochene Monat sagt seine Tage („${kopfLaufend.marke}“)`);

  const kopfLeer = await page.evaluate(() => {
    selMonth = 10; renderChart();
    return { zahl: document.getElementById("chart-total").textContent,
             marke: document.getElementById("chart-label").textContent };
  });
  note(kopfLeer.zahl === "—" && /keine Ablesung$/.test(kopfLeer.marke),
       `Ein Monat ohne Ablesung zeigt keine Null („${kopfLeer.zahl}“)`);

  // --- Ein abgeschlossener Monat sagt, woher seine Zahl kommt
  //
  // Vom Gründer am 13. Oktober gemeldet: Über dem September stand „aus 21 von
  // 30 Tagen", als wäre der Monat noch offen, und die Vergleichskarte hieß
  // „10.–1. September". Wer nicht am Ersten abliest, bekommt den Monatsrand
  // anteilig aus der nächsten Ablesung — das muss dastehen, mit Datum.
  const abgeschlossen = await page.evaluate(() => {
    const m = METERS.find(x => x.id === histMeter);
    const reg = m.registers[0];
    const sicherung = reg.readings;
    reg.readings = [
      { y: 2026, m: 6, d: 10, value: 100, origin: "manual" },
      { y: 2026, m: 7, d: 12, value: 132, origin: "manual" },
      { y: 2026, m: 8, d: 3, value: 150, origin: "manual" }
    ];
    const lies = i => { selMonth = i; renderChart(); renderCompare(m, reg, i);
      return { zahl: document.getElementById("chart-total").textContent,
               marke: document.getElementById("chart-label").textContent,
               titel: document.querySelector("#compare .cmp-title").textContent }; };
    const juni = lies(5), juli = lies(6);
    reg.readings = sicherung;
    const gas = METERS.find(x => x.id === "gas");
    histMeter = "gas"; selMonth = 4; renderChart();
    const mai = document.getElementById("chart-label").textContent;
    histMeter = m.id; selMonth = null; renderChart();
    return { juni, juli, mai, gasDa: !!gas };
  });
  note(abgeschlossen.juni.marke === "Juni 2026 · erst ab 10. Juni abgelesen · Monatsende anteilig aus der Ablesung am 12. Juli",
       `Ein spät begonnener Monat nennt Anfang und anteiliges Ende („${abgeschlossen.juni.marke}“)`);
  note(abgeschlossen.juni.zahl.startsWith("≈ ") && !/von \d+ Tagen/.test(abgeschlossen.juni.marke),
       "Er ist als gerechnet gekennzeichnet, aber nicht als angebrochen");
  note(abgeschlossen.juni.titel === "10.–30. Juni",
       `Die Vergleichskarte endet am Monatsletzten, nicht am Ersten danach („${abgeschlossen.juni.titel}“)`);
  note(abgeschlossen.juli.marke === "Juli 2026 · Monatsanfang und -ende anteilig aus den Ablesungen am 10. Juni und 3. August",
       `Beide Ränder anteilig stehen in einer Zeile („${abgeschlossen.juli.marke}“)`);
  note(!abgeschlossen.gasDa
       || abgeschlossen.mai === "Mai 2026 · nur bis 28. Mai abgelesen, der Rest kommt mit der nächsten Ablesung",
       `Fehlt die Ablesung nach dem Monat, steht das da („${abgeschlossen.mai}“)`);

  await page.evaluate(() => { selMonth = null; renderChart(); });
  await page.waitForTimeout(150);

  // --- Die Jahresansicht zeigt das laufende Jahr, keine Summe über alle Jahre
  //
  // Vom Gerät gemeldet: „auf Jahresbasis macht es keinen Sinn über alle Jahre
  // die Summe. damit fängt ja keiner was an." Verbrauch vergleicht man Jahr
  // gegen Jahr — dafür stehen die Balken nebeneinander.
  await page.locator('[data-scale="year"]').first().click();
  await page.waitForTimeout(300);
  const jahr = await page.evaluate(() => ({
    zahl: document.getElementById("chart-total").textContent,
    marke: document.getElementById("chart-label").textContent,
    gemessen: yearToDate(METERS.find(m => m.id === histMeter).registers[0]).value
  }));
  note(/^2026/.test(jahr.marke) && !/zusammen|bis/.test(jahr.marke),
       `Die Jahresansicht nennt das laufende Jahr („${jahr.marke}“)`);
  note(/ · aus \d+ von \d+ Tagen$/.test(jahr.marke),
       "Und sagt, aus wie vielen Tagen die Zahl stammt");
  note(jahr.zahl.includes(nfLike(jahr.gemessen)),
       `Die Zahl ist das Gemessene, nicht die Erwartung („${jahr.zahl}“)`);
  await page.locator('[data-scale="month"]').first().click();
  await page.waitForTimeout(250);

  // --- Von der Übersichtskarte in den Verlauf desselben Zählers
  //
  // Vom Gerät gemeldet: Auf der Übersicht passierte beim Antippen einer Karte
  // nichts, außer man traf „Stand eintragen". Geprüft wird die Zahl selbst,
  // nicht der Winkel daneben — sie ist das, was jemand ansieht, wenn er mehr
  // wissen will (Produktprinzip 4).
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(250);
  const zweiter = await page.evaluate(() => activeMeters()[1]?.id ?? null);
  if (zweiter) {
    await page.locator(`[data-history="${zweiter}"] .value`).first().click();
    await page.waitForTimeout(350);
    const angekommen = await page.evaluate(() => ({
      pane: document.getElementById("pane-history")?.classList.contains("on"),
      meter: histMeter,
      monat: selMonth
    }));
    note(angekommen.pane === true, "Ein Klick auf die Zahl führt in den Verlauf");
    note(angekommen.meter === zweiter,
         "Und zwar zum Zähler dieser Karte, nicht zum ersten der Liste");
    note(angekommen.monat === null,
         "Ohne einen Monat, der noch vom vorigen Zähler stammt");
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
  }

  if (neu) {
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(250);
    await page.locator(`[data-capture="${neu.id}"]`).first().click();
    await page.waitForTimeout(250);

    // --- Kamera: Sucher → Vorschlag → Übernehmen (0.135.0, seit 0.138.0 mit rechnendem Ziffernnetz)
    //
    // Hier, beim Zähler ohne Vorgänger, weil dort die strengere Regel gilt: ohne
    // Bereich, an dem sich eine Seriennummer verraten könnte, schlägt die Kamera
    // nur Zahlen mit Einheit, Komma oder führender Null vor. Eine Zahl, die der Nutzer
    // selbst gerahmt hat (Ziffernnetz), darf auch ohne Merkmal vorgeschlagen werden.
    note(await page.locator("#foto-open").isVisible(), "Im Ziffernblock steht „Mit Kamera ablesen“");
    await page.locator("#foto-open").click();
    await page.waitForTimeout(150);
    note(await page.locator("#foto-panel").isVisible()
         && (await page.locator(".foto-thumb").count()) >= 8,
         "Ein Klick öffnet die Beispielzähler im Ziffernblock, ohne ein zweites Blatt");
    // Das Ablesen rechnet: sechs Bilder durchs Netz. Gewartet wird, bis der Text nicht mehr „Ich suche“ sagt.
    const waehle = async (id) => {
      const i = await page.evaluate((x) => FOTOS.findIndex(f => f.id === x), id);
      await page.locator(`[data-foto="${i}"]`).click();
      await page.waitForFunction(() => !/^Ich suche/.test(document.getElementById("foto-result").innerText.trim()), null, { timeout: 60000 });
      return { text: (await page.locator("#foto-result").innerText()).trim(), knopf: await page.locator("#foto-nimm").count() };
    };
    const ohneVorschlag = {};
    for (const [id, name] of [["siemens", "Rollenzähler ohne Einheit"], ["datum", "Display mit Datum"], ["leer", "leeres Display"]]) {
      ohneVorschlag[name] = await waehle(id);
    }
    for (const [name, r] of Object.entries(ohneVorschlag)) {
      note(r.knopf === 0 && /keinen Zählerstand/.test(r.text),
           `${name}: kein Vorschlag, und das Foto sagt es („${r.text.slice(0, 42)}…“)`);
    }
    const vorschlag = (await waehle(POSITIV.id)).text;
    note(new RegExp("Ich lese\\s+" + POSITIV.punkt.replace(".", "\\.")).test(vorschlag),
         `Das Ziffernnetz liest im Rahmen ${POSITIV.punkt} („${vorschlag.slice(0, 60)}…“)`);
    note((await page.locator("#foto-nimm").count()) === 1 && (await page.evaluate(() => digits)) === "",
         "Vorgeschlagen ist noch nichts eingetragen: Erst „Übernehmen“ schreibt in den Ziffernblock");
    await page.locator("#foto-nimm").click();
    await page.waitForTimeout(150);
    const uebernommen = await page.evaluate(() => ({
      wert: currentValue(),
      hinweis: !document.getElementById("foto-hinweis").hidden,
      offen: !document.getElementById("foto-panel").hidden,
      gesperrt: document.getElementById("save").disabled
    }));
    note(uebernommen.wert === POSITIV.wert && !uebernommen.offen && !uebernommen.gesperrt,
         `Übernehmen trägt ${POSITIV.punkt} ein und lässt den Stand wie jeden anderen sichern`);
    note(uebernommen.hinweis, "Darunter steht, dass die Zahl von der Kamera ist");
    await page.locator('[data-key="5"]').first().click();
    note(await page.locator("#foto-hinweis").isHidden(),
         "Wer eine Ziffer ändert, hat selbst abgelesen: Der Hinweis verschwindet");
    await page.evaluate(() => { digits = ""; drawCounter(); judge(); });

    for (const k of ["1", "2", "3"]) await page.locator(`[data-key="${k}"]`).first().click();
    await page.waitForTimeout(200);

    const zustand = await page.evaluate(() => ({
      gesperrt: document.getElementById("save").disabled,
      urteil: document.getElementById("verdict").innerText.trim()
    }));
    note(!zustand.gesperrt, "Erster Stand lässt sich sichern");
    note(/[Ee]rste Ablesung/.test(zustand.urteil),
         `Ohne Vorgänger sagt die Prüfung das auch („${zustand.urteil}“)`);

    if (!zustand.gesperrt) {
      await sichernUndFertig(350);
      const n = await page.evaluate(() =>
        METERS.find(x => x.name === "Prüfzähler").registers[0].readings.length);
      note(n === 1, "Der erste Stand ist gespeichert");
    }
  }

  // --- Kamera Stufe 2: Ein Display wechselt zwischen Einspeisung (2.8.0) und Bezug (1.8.0).
  // Ein Kamerabesuch liest beide: Die Einspeisung wird gemerkt und steht im zweiten Schritt schon da.
  {
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-capture="strom"]').first().click();
    await page.waitForTimeout(250);
    await page.locator("#foto-open").click();
    note(await page.locator('[data-foto="wechsel"]').count() === 1, "Am Zähler mit zwei Zahlen gibt es das wechselnde Display");
    const soll = await page.evaluate(() => METERS.find(m => m.id === "strom").registers.map(r => wechselWert(r)));
    await page.locator('[data-foto="wechsel"]').click();
    await page.waitForFunction(() => document.getElementById("foto-nimm")
      || /keinen Zählerstand/.test(document.getElementById("foto-result").innerText), null, { timeout: 90000 });
    const ergebnis = (await page.locator("#foto-result").innerText()).trim();
    note((await page.locator("#foto-nimm").count()) === 1 && /^Ich lese/.test(ergebnis),
         `Vorgeschlagen wird der Bezug, auch wenn zuerst die Einspeisung dastand („${ergebnis.replace(/\s+/g, " ").slice(0, 70)}…“)`);
    note(/Auch gelesen: „Einspeisung“/.test(ergebnis), "Die Einspeisung, die zuerst im Display stand, ist gemerkt");
    if (await page.locator("#foto-nimm").count()) {
      await page.locator("#foto-nimm").click();
      await page.waitForTimeout(150);
      note(await page.evaluate(() => currentValue()) === soll[0], `Übernommen ist der Bezug (${soll[0]})`);
      await page.locator("#save").click();
      await page.waitForTimeout(400);
      const zwei = await page.evaluate(() => ({ i: capIndex, wert: currentValue(), hinweis: !document.getElementById("foto-hinweis").hidden }));
      note(zwei.i === 1 && zwei.wert === soll[1] && zwei.hinweis,
           `Im zweiten Schritt steht die Einspeisung schon da, als Kamerawert zum Bestätigen (${zwei.wert})`);
    }
    // „Zurück“ geht im zweiten Schritt erst zum ersten.
    for (let n = 0; n < 3 && await page.locator("#sheet-capture.on").count(); n++) {
      await page.locator("#cap-back").click();
      await page.waitForTimeout(250);
    }
    // Aufräumen: Der Bezug ist gesichert, die Prüfungen danach rechnen mit dem alten Stand.
    await page.evaluate((soll) => {
      for (const r of METERS.find(m => m.id === "strom").registers) {
        const l = r.readings[r.readings.length - 1];
        if (soll.includes(l.value) && l.origin === "camera") r.readings.pop();
      }
      renderAll();
    }, soll);
  }

  // --- Kamera bei einem Zähler mit Vorgänger: Der Bereich entscheidet
  {
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-capture="strom"]').first().click();
    await page.waitForTimeout(250);
    await page.locator("#foto-open").click();
    const weit = (await (async () => { const i = await page.evaluate((x) => FOTOS.findIndex(f => f.id === x), POSITIV.id);
      await page.locator(`[data-foto="${i}"]`).click();
      await page.waitForFunction(() => !/^Ich suche/.test(document.getElementById("foto-result").innerText.trim()), null, { timeout: 60000 });
      return (await page.locator("#foto-result").innerText()).trim(); })());
    note((await page.locator("#foto-nimm").count()) === 0 && /weit weg vom letzten Stand von 49\.157/.test(weit),
         `${POSITIV.punkt} kWh bei einem Zähler auf 49.157: kein Vorschlag, und der Grund steht da („${weit.slice(0, 50)}…“)`);
    await page.locator("#cap-back").click();
    await page.waitForTimeout(250);

    if (neu) {
      // Der Prüfzähler hat jetzt einen Stand (123); der gelesene Stand liegt im Bereich.
      await page.locator(`[data-capture="${neu.id}"]`).first().click();
      await page.waitForTimeout(250);
      await page.locator("#foto-open").click();
      const j = await page.evaluate((x) => FOTOS.findIndex(f => f.id === x), POSITIV.id);
      await page.locator(`[data-foto="${j}"]`).click();
      await page.waitForFunction(() => !/^Ich suche/.test(document.getElementById("foto-result").innerText.trim()), null, { timeout: 60000 });
      note((await page.locator("#foto-nimm").count()) === 1,
           "Mit Vorgänger und passendem Bereich kommt der Vorschlag auch hier");
      await page.locator("#foto-nimm").click();
      await page.waitForTimeout(100);
      await page.locator("#save").click();
      await page.waitForTimeout(350);
      const herkunft = await page.evaluate(() => {
        const r = METERS.find(x => x.name === "Prüfzähler").registers[0].readings;
        return { n: r.length, origin: r[r.length - 1].origin, wert: r[r.length - 1].value };
      });
      note(herkunft.origin === "camera" && herkunft.wert === POSITIV.wert,
           `Gesichert wird mit Herkunft „Kamera“, nicht „manuell“ (${herkunft.origin}, ${herkunft.wert})`);
      if (await page.locator("#sheet-capture.on").count()) await page.locator("#cap-back").click();
      await page.waitForTimeout(250);
      // Aufräumen: Zwei Stände am selben Tag lassen dem Prüfzähler keinen
      // Ausblick, und die Prüfung weiter unten verlangt einen auf jeder Karte.
      await page.evaluate(() => {
        METERS.find(x => x.name === "Prüfzähler").registers[0].readings.pop();
        renderAll();
      });
    }
  }

  // --- Kamera ist ein Kauf (0.139.0): ungekauft führt der Knopf aufs Kaufblatt, gekauft in den Sucher
  //
  // Der Gründer am 24. Oktober: „kamera soll auch 2€ kosten", und sie gehört ins Bündel. Gesperrt ist
  // nur der Weg über die Kamera; wer tippt, tippt wie immer. Und wer aus dem Ziffernblock zum Kaufblatt
  // geht, kommt dorthin zurück, mit dem, was er eingetippt hat.
  {
    // Der Schalter für den Kaufzustand steht auf dem Zähler-Schirm.
    await page.locator('[data-pane="meters"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-pro="0"]').first().click();
    await page.waitForTimeout(150);
    await page.locator('[data-pane="home"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-capture="strom"]').first().click();
    await page.waitForTimeout(250);
    await page.locator('[data-key="7"]').first().click();
    note(await page.locator('#foto-open[data-gesperrt="1"]').count() === 1,
         "Ohne Kauf trägt der Knopf „Mit Kamera ablesen“ ein Schloss");
    await page.locator("#foto-open").click();
    await page.waitForTimeout(200);
    const kaufblatt = await page.evaluate(() => ({
      offen: document.getElementById("sheet-pro").classList.contains("on"),
      titel: document.getElementById("pro-title").textContent,
      preis: document.getElementById("pro-buy") ? document.getElementById("pro-buy").textContent : "",
      buendel: document.getElementById("pro-body").innerText,
      teile: [...document.querySelectorAll("#pro-bundle li")].map(li => li.textContent),
      sucher: !document.getElementById("foto-panel").hidden
    }));
    note(kaufblatt.offen && kaufblatt.titel === "Mit Kamera ablesen" && /1,99/.test(kaufblatt.preis),
         `Ohne Kauf öffnet der Knopf das Kaufblatt der Kamera (${kaufblatt.titel}, ${kaufblatt.preis.trim()})`);
    note(!kaufblatt.sucher, "Ohne Kauf öffnet sich kein Sucher");
    // Seit 1.8 ohne „Alle sechs zusammen“ im Satz darunter: Die sechs stehen
    // als Liste im Knopf, ein zweites Mal gezählt sagte es nichts Neues.
    // Seit 1.9 sieben Teile (mit „Wärmepumpe“) und 7,99 €; seit 1.10 acht
    // (mit „Heizung im Blick“), der Preis des Bündels bleibt.
    note(kaufblatt.teile.length === 8 && kaufblatt.teile.includes("Mit Kamera ablesen")
         && kaufblatt.teile.includes("Wärmepumpe") && kaufblatt.teile.includes("Heizung im Blick")
         && /7,99/.test(kaufblatt.buendel),
         `Das Kaufblatt nennt das Bündel mit Kamera, Wärmepumpe und Heizung im Blick, acht Teile (${kaufblatt.teile.length})`);
    // „Fertig" führt zurück in den Ziffernblock, die eingetippte Ziffer steht noch da.
    await page.locator("#sheet-pro [data-close]").first().click();
    await page.waitForTimeout(200);
    const zurueck = await page.evaluate(() => ({
      capture: document.getElementById("sheet-capture").classList.contains("on"), digits }));
    note(zurueck.capture && zurueck.digits === "7",
         `„Fertig“ führt zurück in den Ziffernblock, die Eingabe bleibt (${zurueck.digits})`);
    await page.locator("#foto-open").click();
    await page.waitForTimeout(200);
    await page.locator("#pro-buy").click();
    await page.waitForTimeout(250);
    const gekauft = await page.evaluate(() => ({
      capture: document.getElementById("sheet-capture").classList.contains("on"),
      gesperrt: document.getElementById("foto-open").dataset.gesperrt,
      eigene: OWNED.has("camera"), digits }));
    note(gekauft.eigene && gekauft.capture && gekauft.gesperrt === "0" && gekauft.digits === "7",
         "Nach dem Kauf steht der Ziffernblock wieder da, das Schloss ist weg, die Eingabe bleibt");
    await page.locator("#foto-open").click();
    await page.waitForTimeout(200);
    note(await page.locator("#foto-panel").isVisible(), "Gekauft öffnet der Knopf den Sucher");
    await page.locator("#cap-back").click();
    await page.waitForTimeout(250);
    await page.locator('[data-pane="meters"]:visible').first().click();
    await page.waitForTimeout(200);
    await page.locator('[data-pro="1"]').first().click();
    await page.waitForTimeout(150);
  }

  // --- Zwei Zählwerke in einem Vorgang
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  const zweiId = await page.evaluate(() =>
    (METERS.find(m => m.registers.length > 1) || {}).id || null);
  if (zweiId) {
    const vorher = await page.evaluate(id =>
      METERS.find(m => m.id === id).registers.map(r => r.readings.length), zweiId);
    await page.locator(`[data-capture="${zweiId}"]`).first().click();
    await page.waitForTimeout(250);
    note((await page.locator("#save").textContent()) === "Weiter",
         "Beim ersten von zwei Zählwerken steht „Weiter“");
    await page.locator("#prefill").click();
    const ersteEingabe = await page.evaluate(() => digits);
    await page.locator("#save").click();
    await page.waitForTimeout(250);
    // „Sichern“ am Anfang, auch im Rundgang: Dort heißt der Knopf „Sichern,
    // weiter mit Gas“, und das sichert genauso.
    note(/^Sichern/.test(await page.locator("#save").textContent()),
         "Beim letzten Zählwerk steht „Sichern“");

    // Prinzip 4 — keine Sackgasse: Wer sich beim ersten Zählwerk vertippt hat,
    // muss zurück können, ohne den ganzen Vorgang zu verlieren.
    note((await page.locator("#cap-back").textContent()) === "Zurück",
         "Beim zweiten Zählwerk führt ein Weg zurück");
    note(await page.locator("#cap-cancel").isVisible(),
         "Abbrechen bleibt daneben erreichbar");
    await page.locator("#cap-back").click();
    await page.waitForTimeout(250);
    const zurueck = await page.evaluate(() => ({
      eingabe: digits,
      knopf: document.getElementById("save").textContent,
      schritt: document.getElementById("cap-meta").innerText
    }));
    note(zurueck.knopf === "Weiter" && /1 von 2/.test(zurueck.schritt),
         "Zurück landet wieder beim ersten Zählwerk");
    note(zurueck.eingabe === ersteEingabe,
         `Der eingetippte Wert steht wieder da (${zurueck.eingabe})`);
    await page.locator("#save").click();
    await page.waitForTimeout(250);
    await page.locator("#prefill").click();
    await sichernUndFertig();
    const nachher = await page.evaluate(id =>
      METERS.find(m => m.id === id).registers.map(r => r.readings.length), zweiId);
    note(nachher.every((n, i) => n === vorher[i] + 1),
         `Beide Zählwerke erfasst (${vorher} → ${nachher})`);
  }

  // --- Der laufende Monat: was voraussichtlich zusammenkommt
  //
  // Der Wunsch dahinter: „ich will sehen, wie viel man wahrscheinlich im
  // laufenden Monat verbrauchen wird." Geprüft wird nicht nur, dass eine Zahl
  // dasteht, sondern dass sie **gekennzeichnet** ist und ihre Grundlage nennt —
  // Produktprinzip 7. Eine Hochrechnung ohne ≈ wäre schlimmer als keine.
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(300);
  await page.locator('[data-mode="chart"]').first().click();
  await page.waitForTimeout(300);
  const prognose = await page.evaluate(`(() => {
    const leiste = document.getElementById("chart-forecast");
    const m = METERS.find(x => x.id === histMeter);
    const f = monthForecast(m, TODAY.y, TODAY.m);
    const gemessen = meterConsumption(m, { y: TODAY.y, m: TODAY.m, d: 1 }, TODAY);
    const voll = leiste.querySelector(".fc-voll");
    const spur = leiste.querySelector(".fc-spur");
    return {
      sichtbar: leiste.style.display !== "none" && leiste.innerText.trim().length > 0,
      text: leiste.innerText.trim(),
      links: (leiste.querySelector(".fc-ist") || {}).textContent || "",
      rechts: (leiste.querySelector(".fc-soll") || {}).textContent || "",
      erwartet: f ? f.value : null,
      gemessen: gemessen ? gemessen.value : null,
      anteil: voll && spur
        ? voll.getBoundingClientRect().width / spur.getBoundingClientRect().width : null
    };
  })()`);
  note(prognose.sichtbar, `Der laufende Monat sagt, was voraussichtlich zusammenkommt`);
  // „gemessen", oder „bisher, anteilig", wenn der Monatserste zwischen zwei
  // Ablesungen liegt (seit 0.133.1) — dann trägt die Zahl auch ein ≈.
  note((/gemessen/.test(prognose.links) || /^≈ .* bisher, anteilig$/.test(prognose.links.trim()))
       && /erwartet/.test(prognose.rechts),
       `Beide Zahlen sind benannt („${prognose.links.trim()}" / „${prognose.rechts.trim()}")`);
  note(/≈/.test(prognose.rechts),
       `Die erwartete Zahl trägt ein ≈ — sie ist gerechnet, nicht gemessen`);
  note(/von \d+ Tagen/.test(prognose.text),
       `Und sie nennt, auf wie vielen Tagen sie steht`);
  note(/Vorjahres|Tagesschnitt/.test(prognose.text),
       "Die Grundlage der Hochrechnung steht dabei");
  note(prognose.erwartet !== null && prognose.gemessen !== null
       && prognose.erwartet >= prognose.gemessen,
       `Die Erwartung liegt nicht unter dem Gemessenen `
       + `(${Math.round(prognose.erwartet)} zu ${Math.round(prognose.gemessen)})`);

  // **Die Tabelle sagt dasselbe wie das Diagramm.** Bis 0.116.9 stand in
  // „Alle Zahlen" beim laufenden Monat ein Strich, während das Diagramm
  // daneben die Erwartung zeigte. Der Gründer fragte darauf, ob es beim
  // Wasser gar keine Hochrechnung gebe. Geprüft wird hier, dass die Zahl in
  // der Tabelle dieselbe ist wie in der Leiste unter dem Diagramm.
  await page.locator('[data-mode="table"]').first().click();
  await page.waitForTimeout(300);
  const tabelle = await page.evaluate(`(() => {
    const zelle = document.querySelector("#table td.now small.erw");
    return zelle ? zelle.textContent.trim() : "";
  })()`);
  const zahlAus = t => (t.match(/≈\s*([\d.,]+)/) || [])[1] || "";
  note(tabelle !== "" && /erwartet/.test(tabelle),
       `„Alle Zahlen" nennt beim laufenden Monat die Erwartung („${tabelle}")`);
  note(zahlAus(tabelle) !== "" && zahlAus(tabelle) === zahlAus(prognose.rechts),
       `Tabelle und Diagramm nennen dieselbe Erwartung (${zahlAus(tabelle)} und ${zahlAus(prognose.rechts)})`);
  await page.locator('[data-mode="chart"]').first().click();
  await page.waitForTimeout(200);

  // **Die Leiste zeigt dasselbe Verhältnis, das die Zahlen nennen.**
  //
  // Eine Leiste, die halb voll aussieht, während daneben ein Zehntel steht,
  // wäre schlimmer als gar keine — man glaubt dem Bild, nicht der Zahl.
  const sollAnteil = prognose.gemessen / prognose.erwartet;
  note(prognose.anteil !== null && Math.abs(prognose.anteil - sollAnteil) < 0.03,
       `Der volle Teil der Leiste passt zum Verhältnis der Zahlen `
       + `(${(prognose.anteil * 100).toFixed(0)} % zu ${(sollAnteil * 100).toFixed(0)} %)`);

  // **Immer ein Ausblick, auch ohne Ablesung im Monat.** Bis 0.129.0 fehlte
  // er dann, und beim Gas (zuletzt am 28. Mai abgelesen) stand im August gar
  // nichts. Geprüft wird: jede Karte nennt „Erwartet für <Jahr>" mit ≈, und
  // der Gas-Verlauf zeigt die Erwartung samt dem Tag, aus dem sie stammt.
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  const ausblick = await page.evaluate(`(() => ({
    // Der Lauf hat oben selbst einen Zähler angelegt; ohne zweite Ablesung
    // gibt es für ihn zu Recht noch keine Zahl, nur den Hinweis.
    zaehler: METERS.filter(m => m.registers.some(r => r.readings.length >= 2)).length,
    einzeln: METERS.filter(m => m.registers.some(r => r.readings.length === 1)
                             && m.registers.every(r => r.readings.length < 2)).length,
    hinweise: [...document.querySelectorAll("div[data-ausblick]")]
      .filter(d => /ab der zweiten Ablesung/.test(d.textContent)).length,
    jahr: TODAY.y,
    karten: [...document.querySelectorAll("button[data-ausblick]")].map(b => b.textContent.trim()),
    zeile: (document.querySelector("button[data-ausblick]")?.parentElement?.innerText || ""),
    gas: (METERS.find(m => m.name === "Gas") || {}).id
  }))()`);
  note(ausblick.karten.length === ausblick.zaehler && ausblick.karten.every(t => /≈\s*[\d.,]+/.test(t)),
       `Jede Karte nennt einen Jahresausblick mit ≈ (${ausblick.karten.length} von ${ausblick.zaehler})`);
  note(ausblick.hinweise === ausblick.einzeln,
       `Mit nur einer Ablesung steht, ab wann es eine Zahl gibt (${ausblick.hinweise} von ${ausblick.einzeln})`);
  note(ausblick.zeile.includes(`Erwartet für ${ausblick.jahr}`),
       `Die Zeile heißt „Erwartet für ${ausblick.jahr}"`);
  if (ausblick.gas) {
    await page.locator(`[data-history="${ausblick.gas}"]`).first().click();
    await page.waitForTimeout(350);
    await page.locator('[data-mode="chart"]').first().click();
    await page.waitForTimeout(200);
    const gasLeiste = await page.evaluate(`document.getElementById("chart-forecast").innerText.trim()`);
    note(/noch nicht abgelesen/.test(gasLeiste) && /≈/.test(gasLeiste) && /28\. Mai/.test(gasLeiste),
         `Gas ohne Ablesung im Monat zeigt trotzdem die Erwartung und woher („${gasLeiste.replace(/\s+/g, " ").slice(0, 90)}")`);
    // **Das Jahresende auch im Monatsbild** (0.131.0), mit der Zahl der
    // Tage oder dem Tag der letzten Ablesung als Grundlage. Antippen stellt
    // auf das Jahr um.
    const jahrZeile = await page.evaluate(`(() => {
      const b = document.querySelector("#chart-forecast [data-verlauf-jahr]");
      return b ? { text: b.innerText.replace(/\\s+/g, " ").trim(), label: b.getAttribute("aria-label") } : null;
    })()`);
    note(!!jahrZeile && new RegExp(`Erwartet für ${ausblick.jahr} ≈ [\\d.,]+`).test(jahrZeile.text),
         `Im Monatsbild steht, wo das Jahr endet („${jahrZeile ? jahrZeile.text.slice(0, 70) : "fehlt"}")`);
    note(!!jahrZeile && /Tag|Verbrauch bis/.test(jahrZeile.text) && /ungefähr/.test(jahrZeile.label),
         "Die Jahreszeile nennt ihre Grundlage und sagt ihre Zahl als „ungefähr“ an");
    if (jahrZeile) {
      await page.locator("#chart-forecast [data-verlauf-jahr]").click();
      await page.waitForTimeout(250);
      const umgestellt = await page.evaluate(`({
        skala: histScale,
        gewaehlt: document.querySelector('#scale button[aria-selected="true"]')?.dataset.scale,
        zeile: !!document.querySelector("#chart-forecast [data-verlauf-jahr]")
      })`);
      note(umgestellt.skala === "year" && umgestellt.gewaehlt === "year" && !umgestellt.zeile,
           "Antippen der Jahreszeile stellt auf das Jahr um, und der Umschalter zeigt es");
      await page.locator('[data-scale="month"]').first().click();
      await page.waitForTimeout(200);
    }
  } else {
    note(false, "Kein Gaszähler im Entwurf für die Ausblicksprüfung");
  }
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(200);

  // **Im Diagramm selbst steht keine Ziffer.** Drei Anläufe, die Zahl an den
  // Balken zu hängen, sind an der Breite gescheitert: Ein Monatsbalken ist elf
  // Punkte breit, die Zahl dreißig. Sie hat dort nichts verloren.
  const imBild = await page.evaluate(`(() => {
    return [...document.querySelectorAll("#chart svg text")]
      .map(t => t.textContent.trim())
      .filter(t => /[0-9≈]/.test(t));
  })()`);
  note(imBild.length === 0,
       `Keine Zahl schwebt im Diagramm${imBild.length ? ` (gefunden: ${imBild.join(", ")})` : ""}`);

  // **Voll heißt gemessen, schraffiert heißt nicht gemessen.**
  //
  // Zwei Anläufe waren falsch, und der zweite ist der lehrreiche: blass im Ton
  // des Zählers las sich als „dasselbe, nur schwächer" — grau war schlimmer,
  // denn Grau heißt in diesem Bild schon „Vorjahr", und die Hochrechnung stand
  // ununterscheidbar neben den Vorjahresbalken.
  const toene = await page.evaluate(`(() => {
    const rects = [...document.querySelectorAll("#chart svg rect")]
      .map(r => ({ fill: r.getAttribute("fill"), op: r.getAttribute("opacity") }))
      .filter(r => r.fill && r.fill !== "transparent");
    return {
      schraffiert: rects.filter(r => /#hatch/.test(r.fill)).length,
      grau: rects.filter(r => /--ink-3/.test(r.fill)).length,
      farbig: rects.filter(r => /--(amber|green|blue|orange|red|teal)/.test(r.fill)).length,
      vorjahr: rects.filter(r => /--hairline-2/.test(r.fill)).length
    };
  })()`);
  note(toene.schraffiert === 1,
       `Die Erwartung ist schraffiert, nicht eingefärbt (${toene.schraffiert} Fläche)`);
  note(toene.grau === 0,
       `Und sie ist nicht grau — grau heißt hier Vorjahr (${toene.vorjahr} solche Balken)`);
  note(toene.farbig > 0, `Das Gemessene behält die Farbe des Zählers (${toene.farbig} Balken)`);

  const legende = await page.evaluate(`document.getElementById("lg-hatch").textContent`);
  note(/erwartet|geschätzt/.test(legende), `Die Legende benennt die Schraffur („${legende}")`);

  // --- Acht Monate gegen zwei Tage sind kein Prozentwert
  //
  // Auf dem Gerät des Gründers stand „≈ +8.657 % gegenüber Vorjahr": 1.532 kWh
  // aus acht Monaten 2026 gegen ≈ 18 kWh aus zwei Tagen 2025 — seiner ersten
  // Ablesung überhaupt. Beide Zahlen stimmen; die Zahl dazwischen ist die
  // wiederkehrende Fehlerklasse dieses Projekts.
  //
  // Der Fall steckt nicht in den Beispieldaten, also wird er hier gebaut: ein
  // Zähler, dessen Vorjahr nur zwei Tage des Ausschnitts abdeckt.
  const knapp = await page.evaluate(`(() => {
    const m = METERS.find(x => x.id === histMeter);
    const reg = m.registers[0];
    const sicherung = reg.readings.slice();
    // Zwei Ablesungen im Juli 2025, dann ein Jahr Pause, dann laufend 2026.
    const neu = [
      { y: 2025, m: 7, d: 20, value: 1000, origin: "manual" },
      { y: 2025, m: 7, d: 22, value: 1018, origin: "manual" }
    ];
    let stand = 1018;
    for (let mo = 1; mo <= 8; mo++) {
      stand += 190;
      neu.push({ y: 2026, m: mo, d: 1, value: stand, origin: "manual" });
    }
    reg.readings = neu;
    return { sicherung: sicherung.length };
  })()`);
  note(knapp.sicherung > 0, "Beispieldaten für den Grenzfall vorübergehend ersetzt");

  await page.locator('[data-scale="month"]').first().click();
  await page.waitForTimeout(300);
  await page.locator('[data-month="6"]').first().click();   // Juli
  await page.waitForTimeout(400);

  const grenzfall = await page.evaluate(`(() => {
    const c = document.getElementById("compare");
    return {
      kopf: (c.querySelector(".cmp-delta") || {}).textContent || "",
      zeilen: [...c.querySelectorAll(".cmp-row")].map(r => r.innerText.split("\\n").join(" "))
    };
  })()`);
  note(!/%/.test(grenzfall.kopf),
       `Kein Prozentwert aus acht Monaten gegen zwei Tage („${grenzfall.kopf.trim()}")`);
  note(/zu wenig Vorjahr/i.test(grenzfall.kopf),
       "Und es steht da, woran es liegt — nicht nur ein leerer Platz");
  note(grenzfall.zeilen.some(z => /von \d+ Tagen/.test(z)),
       `Die knappe Zeile sagt, wie viele Tage sie meint („${(grenzfall.zeilen.find(z => /von \d+ Tagen/.test(z)) || "—").trim()}")`);

  await page.evaluate(`(() => { location.reload(); })()`);
  await page.waitForTimeout(600);
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(300);

  // **Auch in der Jahresansicht steht die Leiste** — vom Gerät verlangt: „immer
  // den Ist darstellen und den Forecast." Sie spricht dort vom Jahr, nicht von
  // einem Monat; stünde dort ein Monatsname, wäre die Zahl daneben falsch
  // beschriftet.
  await page.locator('[data-scale="year"]').first().click();
  await page.waitForTimeout(300);
  const jahresLeiste = await page.evaluate(() => {
    const el = document.getElementById("chart-forecast");
    return { sichtbar: el.style.display !== "none", text: el.innerText.replace(/\s+/g, " ").trim() };
  });
  note(jahresLeiste.sichtbar, "Die Jahresansicht zeigt Ist und Erwartung als Leiste");
  note(/gemessen/.test(jahresLeiste.text) && /erwartet/.test(jahresLeiste.text),
       `Beide Zahlen sind benannt („${jahresLeiste.text.slice(0, 60)}…“)`);
  note(/2026 · \d+ von \d+ Tagen/.test(jahresLeiste.text)
       && !MONATSNAMEN.some(n => jahresLeiste.text.includes(n)),
       "Und sie spricht vom Jahr, nicht von einem Monat");
  await page.locator('[data-scale="month"]').first().click();
  await page.waitForTimeout(250);

  // --- 1.10 „Heizung im Blick“: Wetter zu den Heizmonaten
  //
  // Konzept docs/konzepte/1.10-wetter-heizmonate.md. Die Zahlen sind echte
  // DWD-Werte: Berlin-Tempelhof Januar 2026 671,6 Gradtage, Januar 2025 524,7.
  {
    const rechnung = await page.evaluate(() => {
      const jan26 = [{ y: 2026, m: 1, d: 1 }, { y: 2026, m: 2, d: 1 }];
      const jan25 = [{ y: 2025, m: 1, d: 1 }, { y: 2025, m: 2, d: 1 }];
      return {
        jan: gradtage("00433", ...jan26),
        teil: gradtage("00433", { y: 2026, m: 1, d: 16 }, { y: 2026, m: 2, d: 16 }),
        feb: wetterMonat("00433", 2026, 2),
        fehlt: gradtage("00433", { y: 2026, m: 7, d: 15 }, { y: 2026, m: 8, d: 15 }),
        kaelter: wetterKaelter("00433", ...jan26, ...jan25),
        // Das Beispiel aus dem Konzept: 2.550 kWh mit 300 kWh Sockel → 2.058.
        konzept: wetterBereinigt(2550, ...jan26, ...jan25, { jeTag: 300 / 31, annahme: false }, "00433"),
        sommer: wetterBereinigt(200, { y: 2025, m: 6, d: 1 }, { y: 2025, m: 7, d: 1 },
                                { y: 2025, m: 7, d: 1 }, { y: 2025, m: 8, d: 1 }, { jeTag: 5, annahme: false }, "00433").zustand,
        wasser: wetterZaehler(METERS.find(x => x.id === "wasser")),
        strom: wetterZaehler(METERS.find(x => x.id === "strom")),
        gas: wetterZaehler(METERS.find(x => x.id === "gas")),
      };
    });
    note(Math.abs(rechnung.jan - 671.6) < 1e-9, `Ein ganzer Monat, halboffen, ist der Monatswert (${rechnung.jan})`);
    note(Math.abs(rechnung.teil - (671.6 * 16 / 31 + rechnung.feb * 15 / 28)) < 1e-9,
         "Über eine Monatsgrenze wird nach Tagen geteilt, wie in `DegreeDayTable.sum`");
    note(rechnung.fehlt === null, "Ein fehlender Monat gibt keine Zahl, nicht null Gradtage");
    note(Math.round(rechnung.kaelter * 100) === 28, `Januar 2026 war 28 % kälter als 2025 (${Math.round(rechnung.kaelter * 100)})`);
    note(rechnung.konzept.zustand === "ok" && Math.round(rechnung.konzept.wert) === 2058,
         `Das Beispiel aus dem Konzept ergibt 2.058 kWh, wie der Test in PulseCore (${Math.round(rechnung.konzept.wert)})`);
    note(rechnung.sommer === "warm", "Juni gegen Juli wird nicht bereinigt");
    note(!rechnung.wasser && !rechnung.strom && rechnung.gas, "Nur Heizungszähler bekommen Wetter");

    await page.locator('[data-pick="gas"]').first().click();
    await page.locator('[data-scale="month"]').first().click();
    await page.locator('[data-month="0"]').first().click();
    await page.waitForTimeout(300);
    note(await page.locator("#compare [data-wetter-ort]").count() === 1,
         "Ohne Ort steht im Monatsvergleich „Wetter dazunehmen“");
    await page.locator("#compare [data-wetter-ort]").click();
    await page.waitForTimeout(300);
    await page.fill("#wetter-plz", "10115");
    await page.waitForTimeout(150);
    const wahl = await page.evaluate(() => ({
      radios: document.querySelectorAll('input[name="wetter-st"]').length,
      text: (document.getElementById("wetter-wahl") || {}).textContent || "",
    }));
    note(wahl.radios === 0 && /Berlin-Tempelhof/.test(wahl.text),
         `Keine Wahl: Zu 10115 steht die nächste Station, wie in der App („${wahl.text.trim().replace(/\s+/g, " ")}“)`);
    await page.click("#wetter-save");
    await page.waitForTimeout(400);
    const mitOrt = await page.evaluate(() => ({
      zeile: (document.querySelector("#compare [data-wetter-zeile]") || {}).textContent || "",
      bereinigt: (document.querySelector("#compare [data-wetter-bereinigt]") || {}).textContent || "",
    }));
    note(/28 % kälter als 2025/.test(mitOrt.zeile), `Die Zeile sagt, wie kalt es war („${mitOrt.zeile}“)`);
    note(/^Bei gleichem Wetter: \d+ % (weniger|mehr)/.test(mitOrt.bereinigt),
         `Mit dem Kauf die Zahl bei gleichem Wetter, immer so beschriftet („${mitOrt.bereinigt}“)`);
    const ohneKauf = await page.evaluate(() => {
      const vorher = OWNED; OWNED = new Set(); renderAll();
      const r = {
        zeile: (document.querySelector("#compare [data-wetter-zeile]") || {}).textContent || "",
        bereinigt: !!document.querySelector("#compare [data-wetter-bereinigt]"),
        kauf: (document.querySelector('#compare [data-unlock="heatingInsight"]') || {}).textContent || "",
      };
      OWNED = vorher; renderAll();
      return r;
    });
    note(/kälter/.test(ohneKauf.zeile) && !ohneKauf.bereinigt && /1,99/.test(ohneKauf.kauf),
         "Ohne Kauf bleibt die Zeile frei, die bereinigte Zahl führt aufs Kaufblatt");
    // Resilienz: Fällt die nächste Station aus, springt die zweite ein, für
    // beide Jahre zugleich; fehlt ein Monat, sagt die Zeile warum.
    const ersatz = await page.evaluate(() => {
      const t = WETTER.stationen["00433"], vorher = t.werte.slice();
      t.werte[24] = null;   // Januar 2026 bei Tempelhof
      renderAll();
      const zeile = (document.querySelector("#compare [data-wetter-zeile]") || {}).textContent || "";
      const quelle = (document.querySelector("#compare .wetter-quelle") || {}).textContent || "";
      t.werte = vorher; renderAll();
      return { zeile, quelle };
    });
    note(/als 2025/.test(ersatz.zeile) && /Berlin-Dahlem/.test(ersatz.quelle),
         `Ohne Wert bei Tempelhof rechnet die nächste Station (${ersatz.quelle})`);
    const luecken = await page.evaluate(() => {
      const heute = { ...TODAY };
      const r = {};
      Object.assign(TODAY, { y: 2026, m: 8, d: 4 }); r.unterwegs = wetterLuecke({ y: 2026, m: 8 });
      Object.assign(TODAY, { y: 2026, m: 9, d: 9 }); r.noch = wetterLuecke({ y: 2026, m: 8 });
      Object.assign(TODAY, { y: 2026, m: 9, d: 10 }); r.spaet = wetterLuecke({ y: 2026, m: 8 });
      r.da = wetterLuecke({ y: 2026, m: 7 });
      Object.assign(TODAY, heute);
      return r;
    });
    note(luecken.unterwegs === "Das Wetter für August kommt Anfang September."
         && luecken.noch === luecken.unterwegs,
         `Bis zum 9. des Folgemonats: unterwegs („${luecken.unterwegs}“)`);
    note(luecken.spaet === "Wetter liegt bis Juli 2026 vor, für August noch nicht.",
         `Ab dem 10.: wie weit das Wetter reicht, kein Termin in der Vergangenheit („${luecken.spaet}“)`);
    note(luecken.da === null, "Ein Monat in der Tabelle ist keine Lücke");
    await page.evaluate(() => { WETTER_ORT = null; renderAll(); });
  }

  // --- Datum und Uhrzeit: zwei Ablesungen an einem Tag, rückwirkend eintragen
  //
  // Der Wunsch dahinter: morgens und abends ablesen und beides behalten. Geprüft
  // wird deshalb nicht der Eingabeknopf, sondern was danach in der Reihe steht —
  // die Reihenfolge entscheidet über jeden gerechneten Verbrauch.
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  const zeitId = await page.evaluate(() =>
    (METERS.find(m => m.registers.length === 1 && m.registers[0].readings.length > 2) || {}).id || null);
  if (zeitId) {
    // **Einen Tag vor der letzten vorhandenen Ablesung**, nicht einfach
    // „gestern": Läge das Datum nach der letzten, stünde der Eintrag zu Recht
    // hinten, und die Prüfung würde nichts prüfen.
    const stand = await page.evaluate(id => {
      const rs = METERS.find(m => m.id === id).registers[0].readings;
      const letzte = rs[rs.length - 1];
      const tag = new Date(Date.UTC(letzte.y, letzte.m - 1, letzte.d - 1));
      return {
        anzahl: rs.length,
        davor: tag.toISOString().slice(0, 10),
        letzterTag: letzte.y * 10000 + letzte.m * 100 + letzte.d
      };
    }, zeitId);
    const vorher = stand.anzahl;
    await page.locator(`[data-capture="${zeitId}"]`).first().click();
    await page.waitForTimeout(250);
    note(await page.locator("#cap-date").isVisible() && await page.locator("#cap-time").isVisible(),
         "Datum und Uhrzeit stehen unter dem Sichern-Knopf");
    await page.locator("#cap-date").fill(stand.davor);
    await page.locator("#cap-time").fill("07:00");
    await page.locator("#prefill").click();
    await sichernUndFertig();
    const reihe = await page.evaluate(id => {
      const rs = METERS.find(m => m.id === id).registers[0].readings;
      const tage = rs.map(r => r.y * 10000 + r.m * 100 + r.d);
      return {
        anzahl: rs.length,
        sortiert: tage.every((t, i) => i === 0 || tage[i - 1] <= t),
        mitZeit: rs.filter(r => r.t != null).length,
        letzter: tage[tage.length - 1]
      };
    }, zeitId);
    note(reihe.anzahl === vorher + 1, `Die nachgetragene Ablesung ist gespeichert (${reihe.anzahl})`);
    note(reihe.sortiert, "Die Reihe bleibt nach Tagen geordnet — sonst rechnet jeder Abschnitt danach falsch");
    note(reihe.mitZeit === 1, `Genau die neue Ablesung trägt eine Uhrzeit (${reihe.mitZeit})`);
    note(reihe.letzter === stand.letzterTag,
         "Ein nachgetragener Eintrag hängt nicht hinten an, sondern rückt an seinen Platz");

    // Und die Uhrzeit steht auch da, wo jemand sie sucht. Der Verlauf steht an
    // dieser Stelle in der Tabellenansicht; „Alle Ablesungen" hängt am Diagramm.
    await page.locator('[data-pane="history"]:visible').first().click();
    await page.waitForTimeout(250);
    await page.locator(`#picker [data-pick="${zeitId}"]`).first().click();
    await page.waitForTimeout(250);
    await page.locator('[data-mode="chart"]').first().click();
    await page.waitForTimeout(300);
    await page.locator('[data-open="readings"]').first().click();
    await page.waitForTimeout(300);
    const liste = await page.evaluate(() => document.getElementById("readings").innerText);
    note(/07:00 Uhr/.test(liste), "Die Uhrzeit steht in der Liste der Ablesungen");
    await page.locator("#sheet-readings [data-close]").first().click();
    await page.waitForTimeout(250);
  }

  // --- Export: Ein Zähler mit zwei Zahlen darf keine davon verlieren
  const csv = await page.evaluate(() => {
    const m = METERS.find(x => x.registers.length > 1);
    if (!m) return null;
    histMeter = m.id;
    return { id: m.id, text: buildCsv("readings") };
  });
  if (csv) {
    const zeilen = csv.text.split("\n");
    const namen = new Set(zeilen.slice(1).map(z => z.split(";")[1]).filter(Boolean));
    note(zeilen[0].includes("Bezeichnung"),
         "Der Export benennt, welche Zahl in der Zeile steht");
    note(namen.size >= 2,
         `Beide Zählwerke stehen im Export (${[...namen].join(", ")})`);
    note(!zeilen.slice(1).some(z => z && z.split(";")[1] === ""),
         "Keine Zeile ohne Bezeichnung — ein leeres Feld wäre eine Frage");
    note(!csv.text.includes("Zählwerk"),
         "Das Wort aus der Wortliste steht auch im Export nicht");
  }

  // --- Die Grenze zwischen Kostenlos und Pro
  //
  // Geprüft wird nicht, dass etwas gesperrt ist, sondern dass die Sperre
  // **erklärt** und weiterführt: ein Knopf, der in eine Sackgasse läuft, wäre
  // schlimmer als gar keine Grenze (Produktprinzip 4).
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);

  const grenze = await page.evaluate(() => ({
    hinweis: document.getElementById("limit-note").textContent.trim(),
    zaehler: METERS.length
  }));
  note(grenze.zaehler > 2 && /Kostenlos sind 2 Zähler/.test(grenze.hinweis),
       `Die Grenze steht da, bevor jemand dagegenläuft („${grenze.hinweis}“)`);

  await page.locator("#add-meter").click();
  await page.waitForTimeout(300);
  const kaufseite = await page.evaluate(() => ({
    offen: document.getElementById("sheet-pro").classList.contains("on"),
    text: document.getElementById("pro-body").innerText,
    erste: (document.querySelector("#pro-body .rl") || {}).innerText || ""
  }));
  note(kaufseite.offen, "Die Grenze führt zum Kaufblatt statt ins Leere");
  // Seit 0.40.0 ein Blatt je Funktion statt einer Liste: Wer am dritten Zähler
  // hängt, bekommt den dritten Zähler angeboten — mit Preis, nicht mit Regal.
  note(/Kostenlos sind zwei/.test(kaufseite.text),
       "Das Kaufblatt zeigt die eine Sache, an der es hakte");
  note(/Freischalten · 1,99/.test(kaufseite.text),
       "Und den Preis dazu, bevor jemand tippt");
  note(/Alles freischalten/.test(kaufseite.text) && /7,99/.test(kaufseite.text),
       "Das Bündel steht darunter, nicht als Regal davor");
  // Seit 0.92.0 stehen dort Stichpunkte statt eines Absatzes — geprüft wird
  // deshalb die Sache, nicht der Wortlaut: Der freie Export ist Produktprinzip
  // 5, und der Abgleich gehört genannt, weil ihn sonst niemand bemerkt.
  const frei = kaufseite.text.replace(/\s+/g, " ");
  note(/Export/.test(frei) && /kostenlos/.test(frei),
       "Die Kaufseite sagt, was kostenlos bleibt");
  note(/iCloud/.test(frei),
       "Und nennt den Abgleich, den sonst niemand bemerkt");

  // Nichts versprechen, was es noch nicht gibt: Foto-Belege und
  // Siri-Kurzbefehle sind aus 1.0 gestrichen (docs/07-v1-plan.md).
  const zuviel = ["Foto", "Beleg", "Siri", "Kurzbefehl"].filter(w => kaufseite.text.includes(w));
  note(zuviel.length === 0,
       `Die Kaufseite verspricht nichts aus 1.1${zuviel.length ? ": " + zuviel.join(", ") : ""}`);

  // Der Bericht ist nie gesperrt — ungekauft trägt er ein Wasserzeichen.
  // Diese Prüfung hält fest, dass er sich öffnen lässt und dass der Schriftzug
  // dabei wirklich auf dem Papier liegt, nicht nur im Kopf des Entwicklers.
  // Gezielt das offene Blatt schließen, nicht irgendeines: `[data-close]`
  // trifft auch die Knöpfe der verdeckten Blätter, und ein Klick darauf landet
  // im Nichts.
  await page.locator("#sheet-pro [data-close]").first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);
  // **Ein kostenloser Nutzer sieht, dass es Kosten gibt — und was sie kosten.**
  //
  // Der Umschalter „Menge / Kosten" erscheint erst mit Tarifen, und Tarife
  // gibt es erst mit dem Kauf. Ohne diese Zeile hätte jemand ohne Kauf nie
  // erfahren, dass die App Beträge kann.
  //
  // Der Schalter für den Kaufzustand steht im Zähler-Schirm; von einem anderen
  // Tab aus ist er da, aber nicht sichtbar — und ein Klick darauf wartet
  // dreißig Sekunden ins Leere.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);
  const sperre = await page.evaluate(() => {
    const box = document.getElementById("cost-lock");
    return { sichtbar: box && box.style.display !== "none",
             text: box ? box.innerText.replace(/\s+/g, " ") : "" };
  });
  note(sperre.sichtbar, "Ohne Kauf steht im Verlauf, dass es Kosten gibt");
  note(/1,99/.test(sperre.text), `Und was sie kosten: ${sperre.text.slice(0, 60)}`);

  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="1"]').first().click();
  await page.waitForTimeout(250);
  const nachKauf = await page.evaluate(() => {
    const box = document.getElementById("cost-lock");
    return box ? box.style.display === "none" : false;
  });
  note(nachKauf, "Nach dem Kauf verschwindet sie — kein Banner, das bleibt");

  // **Den Zustand zurückstellen.** Die Prüfungen danach rechnen mit einem
  // Nutzer ohne Kauf — Bündel, Wasserzeichen, Preise. Ein Block, der den
  // Kaufzustand verstellt zurücklässt, macht die nächsten drei rot und
  // sieht dann aus wie drei neue Fehler.
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);

  // --- Ohne Kauf steht auf der Übersicht kein einziger Betrag
  //
  // **Der Fehler, den diese Prüfung gefangen hätte.** Bis 0.104.0 hing die
  // Kostenanzeige daran, *ob ein Preis hinterlegt ist* — nicht daran, ob
  // jemand ihn freigeschaltet hat. Alle Beispielzähler haben einen Preis.
  // Also standen Kosten, Abschlagsvorschau und Einspeisevergütung auch ohne
  // Kauf auf der Karte, während im Verlauf daneben die Sperre mit dem Preis
  // stand. In der App war es dieselbe Zeile mit denselben Folgen: Der Knopf
  // „Beispieldaten anlegen" legte Tarife an und schenkte damit „Kosten und
  // Preise". Gefunden hat es ein Audit, keine Prüfung.
  //
  // Geprüft wird der sichtbare Text, nicht die Funktion dahinter: Ein Betrag
  // ist ein Betrag, egal welcher Rechenweg ihn erzeugt hat.
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(250);
  const ohneKauf = await page.evaluate(() =>
    document.getElementById("pane-home").innerText);
  const betraege = (ohneKauf.match(/\d[\d.]*,?\d*\s*€/g) || []);
  note(betraege.length === 0,
       betraege.length === 0
         ? "Ohne Kauf steht auf der Übersicht kein Betrag"
         : `Ohne Kauf stehen Beträge auf der Übersicht: ${betraege.join(", ")}`);
  note(!/Guthaben|Nachzahlung/.test(ohneKauf),
       "Und keine Abschlagsvorschau");
  note(!/vergütet/.test(ohneKauf),
       "Und keine Einspeisevergütung — die Menge bleibt, der Betrag geht");

  // Die Gegenprobe: Mit Kauf ist alles wieder da. Ohne sie prüfte das obige
  // nur, dass die Übersicht leer ist — und das wäre sie auch, wenn die
  // Kostenrechnung ganz kaputt wäre.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="1"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(250);
  const mitKauf = await page.evaluate(() =>
    document.getElementById("pane-home").innerText);
  note(/€/.test(mitKauf) && /Guthaben|Nachzahlung/.test(mitKauf),
       "Nach dem Kauf stehen Beträge und Abschlagsvorschau wieder da");

  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);

  // Das Einkaufssymbol an der Zeile zur Übersicht. Vom Gründer verlangt: Ohne
  // Zeichen liest sie sich wie eine weitere Einstellung.
  const symbol = await page.evaluate(() =>
    !!document.querySelector("#store-row svg circle"));
  note(symbol, "Die Zeile zur Übersicht trägt ein Einkaufssymbol");

  // **Die Zeile sagt in ganzen Worten, was sie tut.** Sie hieß „Was
  // PulseMeter noch kann" — eine Umschreibung, die alles Mögliche meinen kann,
  // und über ihr stand als Überschrift „FREISCHALTEN". Vom Gründer benannt:
  // „nenne das ‚Alle Funktionen freischalten'." Die Überschrift ist damit weg;
  // zweimal dasselbe ist nicht doppelt so deutlich, sondern nur doppelt.
  const beschriftung = await page.evaluate(() => {
    const zeile = document.querySelector("#store-row .rl");
    const klein = zeile?.querySelector("small");
    return {
      titel: (zeile?.firstChild?.textContent || "").trim(),
      ueberschrift: [...document.querySelectorAll('[data-pane="meters"] .section-label')]
        .map(x => x.textContent.trim().toLowerCase()),
      stand: (klein?.textContent || "").trim(),
    };
  });
  note(beschriftung.titel === "Alle Funktionen freischalten",
       `Die Zeile heißt „Alle Funktionen freischalten" (steht: „${beschriftung.titel}")`);
  note(!beschriftung.ueberschrift.includes("freischalten"),
       "Über der Zeile steht das Wort nicht noch einmal als Überschrift");
  note(beschriftung.stand.length > 0,
       "An der Zeile steht, wie viel schon freigeschaltet ist");

  // **Die Kaufübersicht ist erreichbar, ohne an eine Grenze zu stoßen.**
  //
  // Bis 0.92.0 öffnete sich die Kaufseite ausschließlich vor einer Sperre. Wer
  // wissen wollte, was die App überhaupt kann, fand nirgends eine Antwort.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(250);
  await page.locator("#store-row").first().click();
  await page.waitForTimeout(300);
  const laden = await page.evaluate(() => ({
    offen: document.getElementById("sheet-store").classList.contains("on"),
    karten: [...document.querySelectorAll("#store-body [data-karte]")].map(x => x.dataset.karte),
    // **Die Zahl kommt aus dem Modell, nicht aus dieser Datei.** Sie stand
    // hier als 4 und musste beim fünften Kauf von Hand nachgezogen werden —
    // die Prüfung schlug an, aber sie prüfte den Zähler statt die Sache.
    // + 1: das Wechsel-Paket, ein Extra außerhalb des Bündels (0.186.0).
    erwartet: PRODUCTS.length + 1,
    punkte: document.querySelectorAll("#store-body ul.includes li").length,
    absatz: document.getElementById("store-body").innerText.split("\n")
              .filter(z => z.trim().length > 120).length,
    text: document.getElementById("store-body").innerText
  }));
  note(laden.offen, "Die Kaufübersicht öffnet sich über eine eigene Zeile");
  note(laden.karten.length === laden.erwartet,
       `Alle ${laden.erwartet} Einzelkäufe stehen darin: ${laden.karten.join(", ")}`);
  note(/Alles freischalten/.test(laden.text) && /7,99/.test(laden.text),
       "Das Bündel steht oben, mit Preis");
  // 0,99 + 6 × 1,99 + 4,99 = 17,92 € einzeln, 7,99 € zusammen (seit 1.10).
  note(/Alle acht zusammen — 9,93/.test(laden.text) && /Wärmepumpe/.test(laden.text) && /Heizung im Blick/.test(laden.text),
       "Die Übersicht nennt die Wärmepumpe und rechnet: alle acht zusammen, 9,93 € günstiger (seit 1.10 mit „Heizung im Blick“)");
  note(laden.punkte >= 14,
       `Stichpunkte statt Absätze: ${laden.punkte} Zeilen`);
  // Vom Gründer verlangt: „nicht so viel Fließtext". Eine Zeile über 120
  // Zeichen ist ein Absatz, und davon darf hier keiner stehen.
  note(laden.absatz === 0, `Kein Fließtext in der Übersicht (${laden.absatz} lange Zeilen)`);
  note(/iCloud/.test(laden.text), "Der kostenlose Abgleich wird genannt");
  await page.locator("#sheet-store [data-close]").first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);

  // **Der Bericht steht an genau einer Stelle.** Bis 0.92.0 lag er im Menü
  // *und* in der Zeile darunter — der Gründer: „das mit dem Bericht ist glaub
  // doppelt". Das Menü trägt jetzt Tabellen, der Bericht seine eigene Zeile.
  await page.locator('[data-open="download"]').first().click();
  await page.waitForTimeout(300);
  const auswahl = await page.evaluate(() =>
    [...document.querySelectorAll("#sheet-download .rowbtn .rl")]
      .map(x => x.childNodes[0].textContent.trim()));
  note(auswahl.length === 2 && auswahl.every(x => /CSV/.test(x)),
       `Hinter „Tabellen" stehen zwei Tabellen: ${auswahl.join(", ")}`);
  note(!auswahl.some(x => /PDF|Bericht/.test(x)),
       "Der Bericht steht nicht doppelt — er hat seine eigene Zeile");
  await page.locator("#sheet-download [data-close]").first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-open="report"]').first().click();
  await page.waitForTimeout(250);
  await page.locator("#makereport").click();
  await page.waitForTimeout(350);
  const bericht = await page.evaluate(() => ({
    offen: document.getElementById("sheet-report").classList.contains("on"),
    wasserzeichen: document.getElementById("doc").innerHTML.includes("Zählora · Vorschau"),
    inhalt: document.getElementById("doc").innerText.length
  }));
  note(bericht.offen, "Der Bericht lässt sich auch ungekauft öffnen");
  note(bericht.wasserzeichen, "Und trägt dann ein Wasserzeichen");
  note(bericht.inhalt > 200,
       `Der Inhalt bleibt lesbar (${bericht.inhalt} Zeichen) — sonst wäre es eine Sperre mit Umweg`);
  await page.locator("#sheet-report [data-close]").first().click();
  await page.waitForTimeout(300);
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator("#add-meter").click();
  await page.waitForTimeout(300);

  // Und der Kauf hebt sie auf.
  await page.locator("#pro-buy").click();
  await page.waitForTimeout(350);
  await page.locator("#add-meter").click();
  await page.waitForTimeout(300);
  note(await page.locator("#sheet-editor").evaluate(el => el.classList.contains("on")),
       "Nach dem Kauf öffnet derselbe Knopf wieder das Formular");
  await page.locator("#sheet-editor [data-close]").first().click();
  await page.waitForTimeout(250);

  // --- Die Hochrechnung und ihre Grundlage
  //
  // **Warum das hier geprüft wird und nicht nur in PulseCore.** Regel 2 sagt,
  // dass Entwurf und Rechenkern dieselbe Rechnung machen. Die Referenzprofile
  // stehen an zwei Stellen — hier und in `SeasonalProfile.swift` —, und zwei
  // Fassungen laufen auseinander. Geprüft werden deshalb die Zahlen, die aus
  // den veröffentlichten Quellen folgen und die ein Tippfehler zerstören
  // würde.
  const profile = await page.evaluate(() => ({
    summen: [PROFILES.heating, PROFILES.household, PROFILES.solar]
      .map(p => p.reduce((a, b) => a + b, 0)),
    heizJanuarZuJuli: PROFILES.heating[0] / PROFILES.heating[6],
    stromJanuarZuJuli: PROFILES.household[0] / PROFILES.household[6],
    solarJuniZuDezember: PROFILES.solar[5] / PROFILES.solar[11],
    winterquartal: profileShare(PROFILES.heating, { y: 2026, m: 1, d: 1 }, { y: 2026, m: 4, d: 1 })
  }));
  note(profile.summen.every(s => Math.abs(s - 1) < 1e-9),
       "Jedes Referenzprofil summiert sich auf ein Jahr");
  note(profile.heizJanuarZuJuli > 5 && profile.heizJanuarZuJuli < 7,
       `Heizen: Januar zu Juli wie ${profile.heizJanuarZuJuli.toFixed(1)} zu 1`);
  note(profile.stromJanuarZuJuli > 1.2 && profile.stromJanuarZuJuli < 1.6,
       `Haushaltsstrom: Januar zu Juli wie ${profile.stromJanuarZuJuli.toFixed(2)} zu 1`);
  note(profile.solarJuniZuDezember > 6,
       `Photovoltaik läuft gegenläufig (Juni zu Dezember ${profile.solarJuniZuDezember.toFixed(1)} zu 1)`);
  note(profile.winterquartal > 0.40 && profile.winterquartal < 0.46,
       `Januar bis März tragen ${(profile.winterquartal * 100).toFixed(1)} % des Heizjahres`);

  // Und die Grundlage steht auf dem Schirm, nicht nur im Code.
  //
  // **Erst freischalten.** Die Abschlagszeile mit dem Erklärknopf ist seit
  // 0.104.0 Teil von „Kosten und Preise"; ohne den Kauf steht sie nicht da,
  // und der Klick lief dreißig Sekunden ins Leere. Der Zustand wird danach
  // wieder zurückgestellt.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="1"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-explain]').first().click();
  await page.waitForTimeout(300);
  const erklaerung = await page.evaluate(() =>
    document.getElementById("ex-body").innerText);
  note(/Hochrechnung aufs Jahr/.test(erklaerung), "Die Erklärung nennt die Hochrechnung");

  // **Die sichtbaren Zeilen müssen die Summe ergeben.**
  //
  // Vom Gründer am 3. September auf einem Bildschirmfoto gefunden: 947,68 €
  // Arbeitspreis plus 154,80 € Grundpreis, darunter „Erwartete Kosten
  // 911,88 €". Die 190,60 € Differenz waren die Einspeisevergütung, die
  // `projectedCost` abzieht und die auf dem Schirm nirgends stand.
  //
  // Ein Schirm, der „Wie diese Zahl entsteht" heißt und einen Schritt
  // verschweigt, ist Produktprinzip 7 in sein Gegenteil verkehrt. Diese
  // Prüfung rechnet deshalb nach, was dasteht — und nur, was dasteht.
  const rechnung = await page.evaluate(() => {
    const zahl = t => {
      const m = t.replace(/\s/g, "").match(/(−|-)?([\d.]+,\d\d)/);
      if (!m) return null;
      return (m[1] ? -1 : 1) * Number(m[2].replace(/\./g, "").replace(",", "."));
    };
    const zeilen = [...document.querySelectorAll("#ex-body .calc-row")].map(r => ({
      text: r.querySelector(".k").textContent.trim(),
      wert: zahl(r.querySelector(".v").textContent),
      summe: r.classList.contains("total"),
    }));
    return zeilen;
  });
  const bisSumme = [];
  let summenzeile = null;
  for (const z of rechnung) {
    if (z.summe) { summenzeile = z; break; }
    if (z.wert !== null) bisSumme.push(z);
  }
  const addiert = bisSumme.reduce((a, z) => a + z.wert, 0);
  note(summenzeile !== null && Math.abs(addiert - summenzeile.wert) < 0.02,
       `Die Posten ergeben die Summe (${addiert.toFixed(2)} = ${summenzeile ? summenzeile.wert.toFixed(2) : "?"})`);
  note(/Einspeiseverg/.test(erklaerung),
       "Die abgezogene Einspeisevergütung steht als eigene Zeile da");
  note(/nach dem Verlauf|typischen Jahresverlauf|Tagesschnitt/.test(erklaerung),
       "Und sie sagt, worauf die Zahl beruht");
  await page.locator("#sheet-explain [data-close]").first().click();
  await page.waitForTimeout(200);
  // Zustand zurückstellen, aus demselben Grund wie oben.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);

  // --- Kosten für Monat, Quartal und Jahr auf der Übersichtskarte
  //
  // Vom Gründer am 3. September verlangt: Wer die Preise gekauft hat, soll sie
  // in der Übersicht für alle drei Zeiträume sehen.
  //
  // **Die letzte Prüfung ist die eigentliche.** Drei Beträge nebeneinander
  // sehen auch dann richtig aus, wenn die Quartalsgrenze um einen Monat
  // danebenliegt — man müsste sie nachrechnen, um es zu merken. Dass Monat im
  // Quartal und Quartal im Jahr enthalten ist, merkt die Prüfung dagegen
  // sofort.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="1"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(250);

  const abschnitte = await page.evaluate(() => {
    const karte = document.querySelector(".card-spans");
    if (!karte) return null;
    const zahl = t => Number(t.replace(/[^\d,]/g, "").replace(",", "."));
    return [...karte.querySelectorAll(":scope > div")].map(d => ({
      label: d.querySelector(".sp-l").textContent.trim(),
      text: d.querySelector(".sp-v").textContent.trim(),
      wert: zahl(d.querySelector(".sp-v").textContent),
    }));
  });

  note(abschnitte !== null && abschnitte.length === 3,
       `Die Karte zeigt drei Zeiträume (${abschnitte ? abschnitte.length : 0})`);
  // **Der Block braucht eine Überschrift.** „August · 2,83 €" allein sagt
  // nicht, dass das Geld ist — das verriet nur das Währungszeichen, und wer
  // die App hört, bekam „August, 2,83 €" ohne Zusammenhang. Der
  // Oberflächentest der App hat es gefangen, weil er eine Beschriftung
  // erwartete, die mit „Kosten" anfängt.
  const ueberschrift = await page.evaluate(() => {
    const k = document.querySelector(".card-spans");
    return k ? (k.previousElementSibling?.classList.contains("spans-cap")
                ? k.previousElementSibling.textContent.trim()
                : k.querySelector(".spans-cap")?.textContent.trim() || null) : null;
  });
  note(ueberschrift === "Kosten",
       `Über den drei Zeiträumen steht „Kosten" (steht: „${ueberschrift}")`);
  if (abschnitte && abschnitte.length === 3) {
    const [monat, quartal, jahr] = abschnitte;
    note(monat.label === "August",
         `Der Monat heißt beim Namen: „${monat.label}"`);
    note(quartal.label === "3. Quartal",
         `Der 4. August liegt im dritten Quartal (steht: „${quartal.label}")`);
    note(/^(2026|seit |bis )/.test(jahr.label),
         `Das Jahr nennt seinen Ausschnitt: „${jahr.label}"`);
    note(abschnitte.every(a => /€/.test(a.text)),
         "Jeder der drei Beträge trägt sein Währungszeichen");
    // **Echt größer, nicht „höchstens".**
    //
    // Hier stand `<=`, und die Gegenprobe hat die Prüfung widerlegt statt den
    // Code: Mit einer um einen Monat verschobenen Quartalsgrenze fing das
    // Quartal im August an, war damit gleich dem Monat — und `2.83 <= 2.83`
    // ging durch. Eine Prüfung, die man nicht hat fallen sehen, ist keine.
    //
    // Streng gilt hier, weil der 4. August der **zweite** Monat des dritten
    // Quartals ist: Der Juli liegt vollständig darin und ist nicht leer.
    note(monat.wert < quartal.wert,
         `Das Quartal enthält mehr als seinen laufenden Monat (${monat.wert} < ${quartal.wert})`);
    note(quartal.wert < jahr.wert,
         `Das Jahr enthält mehr als sein laufendes Quartal (${quartal.wert} < ${jahr.wert})`);
  }

  // **Und ohne den Kauf steht dort kein einziger Betrag.** Dieselbe Lehre wie
  // 0.104.0: Damals hing die Kostenanzeige daran, ob Tarife vorliegen, nicht
  // daran, ob jemand sie gekauft hat — und der Knopf „Beispieldaten anlegen"
  // legt Tarife an. Eine neue Kostenzeile ist genau die Stelle, an der dieser
  // Fehler ein zweites Mal entsteht.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-pro="0"]').first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(250);
  const spannenOhneKauf = await page.evaluate(() =>
    document.querySelectorAll(".card-spans").length);
  note(spannenOhneKauf === 0,
       `Ohne den Kauf keine Kostenzeiträume auf der Übersicht (${spannenOhneKauf})`);

  // --- Keine Taste, die nichts tut
  //
  // Auf dem Ziffernblock stand ein Kamerasymbol als Platzhalter für
  // Belegfotos. Die sind für 1.0 gestrichen; ein angekündigter Knopf ohne
  // Wirkung ist eine Sackgasse, und für jemanden, der die Tasten nur hört,
  // eine besonders ärgerliche.
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator("[data-capture]").first().click();
  await page.waitForTimeout(250);
  const tasten = await page.evaluate(() => ({
    tot: document.querySelectorAll('#keys [data-key="photo"]').length,
    ziffern: document.querySelectorAll('#keys [data-key]').length
  }));
  note(tasten.tot === 0, "Keine Taste auf dem Ziffernblock, die nichts tut");

  // --- Die Zahl läuft von rechts ein
  //
  // Seit 0.46.0 steht dort eine Zahl statt sechs Walzen. Geprüft wird, was
  // beim Tippen wirklich dasteht: Tausenderpunkte an der richtigen Stelle,
  // zwei rote Nachkommastellen, und die noch nicht getippten Stellen blass
  // statt gar nicht. Eine Zahl, die um eine Stelle verrutscht, ist der
  // teuerste Fehler, den diese Ansicht machen kann.
  for (const z of "4131274") await page.locator(`#keys [data-key="${z}"]`).first().click();
  await page.waitForTimeout(200);
  const stand = await page.evaluate(() => document.querySelector("#counter .num").textContent.trim());
  // Die führende Null steht blass **da** und fehlt nicht: Man soll sehen, wie
  // viele Stellen das Gerät hat. Sie zählt deshalb im Text mit.
  note(stand === "041.312,74", `Der Stand liest sich als ${stand}`);
  const blass = await page.evaluate(() =>
    document.querySelectorAll("#counter .num .leer").length);
  note(blass === 1, `Eine noch offene Stelle steht blass da (${blass})`);
  const rot = await page.evaluate(() =>
    document.querySelector("#counter .num .dec")?.textContent.trim());
  note(rot === ",74", `Die Nachkommastellen stehen rot: ${rot}`);

  // Löschen bringt die blassen Stellen zurück — und den blinkenden Strich.
  for (let i = 0; i < 7; i++) await page.locator('#keys [data-key="back"]').first().click();
  await page.waitForTimeout(200);
  const leer = await page.evaluate(() => ({
    blass: document.querySelectorAll("#counter .num .leer").length,
    strich: document.querySelectorAll("#counter .num .caret").length
  }));
  // Acht Stellen und der Tausenderpunkt, der ohne Zahl ebenfalls blass bleibt.
  note(leer.blass === 9, `Leer steht alles blass (${leer.blass} Zeichen)`);
  note(leer.strich === 1, "Der Strich zeigt, wo die nächste Ziffer landet");
  for (const z of "4131274") await page.locator(`#keys [data-key="${z}"]`).first().click();
  await page.waitForTimeout(150);
  note(tasten.ziffern === 11,
       `Zehn Ziffern und das Löschen stehen weiter (${tasten.ziffern} Tasten)`);
  await page.locator("#cap-back").click();
  await page.waitForTimeout(250);

  // --- Import aus einer Tabelle (0.133.0)
  //
  // Dieselben Tabellen wie in `TableImportTests`: Was der Rechenkern daraus
  // macht, muss der Entwurf auch daraus machen (Regel 2).
  const ti = await page.evaluate(`(() => {
    const r = t => { const d = TI.analyse(t); return d ? TI.series(d) : null; };
    const breit = r("Datum;Strom;Gas;Wasser\\n01.01.2025;12.345,6;4.567,890;123,456\\n01.02.2025;12.601,2;4.689,120;126,001\\n03.03.2025;12.850,0;4.790,005;129,370\\n");
    const tab = r("Datum\\tZählerstand\\n3.1.25\\t1234,5\\n2.2.25\\t1301\\n");
    const en = r("Date,Electricity (kWh)\\n2025-01-03,1234.5\\n2025-02-03,\\"1,301.25\\"\\n");
    const ht = r("Datum;Strom HT;Strom NT\\n01.01.2025;1000;500\\n01.02.2025;1100;560\\n");
    const rollen = TI.analyse("Datum;Zählerstand;Verbrauch;Kosten in €\\n01.01.2025;1000;;\\n01.02.2025;1120;120;38,40\\n").columns.map(c => c.role).join(",");
    const rueck = r("Datum;Strom\\n01.01.2025;1000\\n01.02.2025;1100\\n01.03.2025;110\\n01.04.2025;1290\\n").series[0];
    const n = x => (TI.parseNumber(x, true) || {}).value;
    const reg = { readings: [{ y: 2025, m: 1, d: 1, value: 49000 }, { y: 2025, m: 6, d: 1, value: 50000 }] };
    const passt = TI.merge(r("Datum;Strom\\n01.03.2025;12000\\n01.04.2025;49500\\n01.08.2025;50300\\n").series[0], reg);
    return {
      breit: breit.series.map(s => s.meterName + "/" + s.kind + "/" + s.unit).join(" "),
      breitWerte: breit.series[0].entries.map(e => e.value).join(","),
      tab: tab.series[0].entries.map(e => e.d + "." + e.m + "." + e.y + "=" + e.value).join(" "),
      en: en.series[0].entries.map(e => e.value).join(","),
      ht: ht.series.map(s => s.meterName + "/" + s.registerLabel).join(" "),
      rollen,
      rueck: rueck.entries.map(e => e.value).join(",") + "|" + rueck.issues.map(i => i.kind).join(","),
      zahlen: ["12.345,6", "12.345", "12,345", "1234.5", "1.234,5 m³"].map(n).join(" "),
      passt: passt.neu.map(x => x.value).join(",") + "|" + passt.unpassend
    };
  })()`);
  note(ti.breit === "Strom/electricity/kWh Gas/gas/m³ Wasser/water/m³" && ti.breitWerte === "12345.6,12601.2,12850",
       `Import: eine Spalte je Zähler, deutsch geschrieben (${ti.breit})`);
  note(ti.tab === "3.1.2025=1234.5 2.2.2025=1301", `Import: aus Numbers kopierte Zellen mit Tabulator (${ti.tab})`);
  note(ti.en === "1234.5,1301.25", "Import: englische CSV mit Komma als Trennzeichen");
  note(ti.ht === "Strom/HT Strom/NT", "Import: HT und NT werden zwei Zählwerke eines Zählers");
  note(ti.rollen === "date,reading,ignored,ignored", `Import: Verbrauch und Kosten werden nicht als Stand gelesen (${ti.rollen})`);
  note(ti.rueck === "1000,1100,1290|decreasing", `Import: ein Stand, der zurückgeht, bleibt draußen, ohne Fehlalarm (${ti.rueck})`);
  note(ti.zahlen === "12345.6 12345 12.345 1234.5 1234.5", `Import: Zahlen deutsch und englisch (${ti.zahlen})`);
  note(ti.passt === "49500,50300|1", `Import: Ein Stand, der nicht zwischen die vorhandenen passt, wird nicht übernommen (${ti.passt})`);

  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  const zaehlerVorher = await page.evaluate(() => METERS.length);
  const hatteKauf = await page.evaluate(() => OWNED.has("additionalMeters"));
  // Erst ohne den Kauf „Mehr Zähler“: Dann legt der Import keine Zähler über
  // die Grenze an, sagt das aber und führt zur Freischaltung.
  await page.evaluate(() => { OWNED.delete("additionalMeters"); OWNED.delete("everything"); });
  await page.locator("#imp-open").click();
  await page.waitForTimeout(350);
  note(await page.evaluate(() => document.getElementById("sheet-import").classList.contains("on")),
       "Import: Der Zähler-Tab öffnet das Blatt zum Einlesen");
  await page.locator("[data-imp-beispiel]").click();
  await page.waitForTimeout(350);
  const impGrenze = await page.evaluate(() => ({
    ziele: [...document.querySelectorAll(".imp-ziel")].map(x => x.value),
    hinweis: !!document.querySelector("[data-imp-paywall]")
  }));
  note(impGrenze.ziele.every(z => z === "skip") && impGrenze.hinweis,
       `Import: Über der Zählergrenze wird nichts still angelegt, und der Weg zur Freischaltung steht da (${impGrenze.ziele.join(",")})`);
  await page.evaluate(() => { OWNED.add("additionalMeters"); IMP.targets = {}; impRechne(); });
  await page.waitForTimeout(200);
  const vorschau = await page.evaluate(() => ({
    summe: document.querySelector("[data-imp-summe]")?.textContent.trim() || "",
    knopf: document.getElementById("imp-go")?.textContent.trim() || "",
    ziele: [...document.querySelectorAll(".imp-ziel")].map(x => x.value),
    ueber: (() => { const b = document.querySelector("#sheet-import .sheet-body"); return b.scrollWidth - b.clientWidth; })()
  }));
  note(/^3 Zähler · 15 Stände · 03\.01\.2025 bis 03\.05\.2025$/.test(vorschau.summe),
       `Import: Die Vorschau sagt, was erkannt ist („${vorschau.summe}“)`);
  note(vorschau.ziele.length === 3 && vorschau.ziele.every(z => z === "new"),
       "Import: Gleicher Name, aber unpassende Stände: Es wird ein neuer Zähler, nicht der vorhandene");
  note(vorschau.knopf === "15 Stände einlesen", `Import: Der Knopf nennt die Zahl („${vorschau.knopf}“)`);
  note(vorschau.ueber <= 1, `Import: Das Blatt läuft nicht seitlich über (${vorschau.ueber} px)`);
  await page.locator("#imp-go").click();
  await page.waitForTimeout(300);
  const nachher = await page.evaluate(() => ({
    zaehler: METERS.length,
    fertig: document.querySelector("[data-imp-fertig]")?.textContent.replace(/\s+/g, " ").trim() || "",
    herkunft: METERS[METERS.length - 1].registers[0].readings.every(r => r.origin === "imported")
  }));
  note(nachher.zaehler === zaehlerVorher + 3 && /15 Stände eingelesen/.test(nachher.fertig) && nachher.herkunft,
       `Import: Drei neue Zähler, jeder Stand als „eingelesen“ vermerkt („${nachher.fertig}“)`);
  await page.locator("[data-imp-undo]").click();
  await page.waitForTimeout(300);
  note(await page.evaluate(() => METERS.length) === zaehlerVorher, "Import: Rückgängig nimmt die neuen Zähler wieder heraus");
  if (!hatteKauf) await page.evaluate(() => OWNED.delete("additionalMeters"));
  await page.locator("#sheet-import [data-close]").first().click();
  await page.waitForTimeout(250);
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);

  // --- Darstellung
  const overflow = await page.evaluate(() =>
    document.documentElement.scrollWidth > document.documentElement.clientWidth);
  note(!overflow, "Kein horizontaler Überlauf");

  // --- Der breite Rahmen
  //
  // Seit 0.112.0 hat die App zwei Oberflächen: schmal die Tab-Leiste, breit
  // die Seitenleiste und die Karten im Raster. Nach Regel 2 zieht der Entwurf
  // das nach — und ein nachgezogenes Layout, das niemand prüft, ist keins.
  //
  // Erst hier, nach den Prüfungen oben: Der schmale Rahmen bleibt der
  // Normalfall und behält seine eigene Überlaufprüfung.
  await page.setViewportSize({ width: 1280, height: 1000 });
  await page.locator("#familie").click();
  await page.waitForTimeout(300);

  const breit = await page.evaluate(() => {
    const sichtbar = el => !!el && el.getClientRects().length > 0;
    const karten = [...document.querySelectorAll("#cards > *")];
    return {
      seitenleiste: sichtbar(document.getElementById("sidebar")),
      tableiste: sichtbar(document.getElementById("tabs")),
      ziele: [...document.querySelectorAll("#sidebar button")].map(b => b.textContent.trim()),
      // Spalten über die linken Kanten gezählt: Wie viele Karten wirklich
      // nebeneinanderstehen, sagt keine CSS-Angabe, sondern die Anordnung.
      spalten: new Set(karten.map(k => Math.round(k.getBoundingClientRect().left))).size,
      karten: karten.length
    };
  });
  note(breit.seitenleiste, "Breit steht die Seitenleiste");
  note(!breit.tableiste, "Breit ist die Tab-Leiste fort");
  note(breit.ziele.join("|") === "Übersicht|Verlauf|Zähler",
       `Die Seitenleiste führt alle drei Ziele (${breit.ziele.join(", ") || "keins"})`);
  note(breit.spalten >= 2,
       `Die Karten stehen nebeneinander (${breit.spalten} Spalten für ${breit.karten} Karten)`);

  // Der Wechsel muss auch über die Seitenleiste gehen, nicht nur über die
  // Leiste, die gerade nicht da ist.
  await page.locator('#sidebar [data-pane="history"]').click();
  await page.waitForTimeout(250);
  const gewechselt = await page.evaluate(() => ({
    offen: document.querySelector(".pane.on")?.id,
    markiert: document.querySelector('#sidebar button[aria-selected="true"]')?.dataset.pane
  }));
  note(gewechselt.offen === "pane-history",
       `Die Seitenleiste wechselt den Schirm (offen: ${gewechselt.offen})`);
  note(gewechselt.markiert === "history",
       `Die Seitenleiste markiert, wo man ist (markiert: ${gewechselt.markiert})`);

  // ---------------------------------------------------------- Bühne und Leiste
  //
  // **Diese Prüfungen gibt es, weil es die Aufteilung vorher nicht gab.** Bis
  // 1.1 waren `Verlauf` und `Zähler` auch auf dem Tablet eine einzige Spalte
  // quer über die ganze Breite: Der Inhalt endete im oberen Drittel, und eine
  // Zeile aus zwei Wörtern hatte ihren Pfeil tausend Punkte weiter rechts.
  //
  // Geprüft wird die Zusage, nicht das Maß: Steht die Leiste **neben** der
  // Bühne und beginnt sie rechts von deren Mitte? Eine Angabe im Stilblatt
  // sagt darüber nichts — zwei Spalten, von denen eine umbricht, sind eine.
  for (const [pane, name] of [["pane-history", "Verlauf"], ["pane-meters", "Zähler"]]) {
    await page.locator(`#sidebar [data-pane="${pane.replace("pane-", "")}"]`).click();
    await page.waitForTimeout(250);
    const lage = await page.evaluate(id => {
      const wurzel = document.getElementById(id);
      const b = wurzel.querySelector(".buehne"), l = wurzel.querySelector(".leiste");
      if (!b || !l) return null;
      const rb = b.getBoundingClientRect(), rl = l.getBoundingClientRect();
      return {
        nebeneinander: rl.left >= rb.right - 1,
        // Gleiche Oberkante: Untereinander stünde die Leiste tiefer.
        gleicheHoehe: Math.abs(rl.top - rb.top) < 2,
        leisteBreit: Math.round(rl.width),
        buehneBreit: Math.round(rb.width)
      };
    }, pane);
    note(!!lage && lage.nebeneinander && lage.gleicheHoehe,
         `${name}: Die Leiste steht neben der Bühne `
         + (lage ? `(Bühne ${lage.buehneBreit}, Leiste ${lage.leisteBreit})` : "(nicht gefunden)"));
    note(!!lage && lage.leisteBreit >= 340 && lage.leisteBreit <= 380,
         `${name}: Die Leiste hält ihre Breite `
         + (lage ? `(${lage.leisteBreit} statt 360)` : "(nicht gefunden)"));
  }

  // Der Umschalter über den Spalten ist gekappt: Zwei Felder über die ganze
  // Tabletbreite sind keine Wahl mehr, sondern eine Wand.
  await page.locator('#sidebar [data-pane="history"]').click();
  await page.waitForTimeout(250);
  const umschalter = await page.evaluate(() => {
    const m = document.getElementById("mode");
    const b = document.querySelector("#pane-history .buehne");
    return { mode: Math.round(m.getBoundingClientRect().width),
             buehne: Math.round(b.getBoundingClientRect().width) };
  });
  note(Math.abs(umschalter.mode - umschalter.buehne) < 3,
       `Der Umschalter steht über der Bühne und nicht über beidem `
       + `(${umschalter.mode} zu ${umschalter.buehne})`);

  // Und die andere Hälfte derselben Zusage: Wird das Fenster zu schmal für
  // eine Bühne von 440 Punkten, fällt die Leiste darunter statt sich zu
  // quetschen. Ein iPad im Hochformat gibt der Detailspalte rund 710 Punkte —
  // dort ist eine Spalte die richtige Antwort und keine Ausnahme.
  await page.setViewportSize({ width: 900, height: 1000 });
  await page.waitForTimeout(300);
  const schmalBreit = await page.evaluate(() => {
    const w = document.getElementById("pane-history");
    const b = w.querySelector(".buehne"), l = w.querySelector(".leiste");
    const rb = b.getBoundingClientRect(), rl = l.getBoundingClientRect();
    return { untereinander: rl.top >= rb.bottom - 1,
             schirm: Math.round(document.querySelector(".screen").getBoundingClientRect().width) };
  });
  note(schmalBreit.untereinander,
       `Zu schmal für zwei Spalten: Die Leiste rückt darunter `
       + `(Bildschirmfläche ${schmalBreit.schirm})`);
  await page.setViewportSize({ width: 1280, height: 1000 });
  await page.waitForTimeout(300);

  // ------------------------------------------------ Tipp von außen, 1.3
  //
  // Eine Erinnerung oder das Feld am Sperrbildschirm führt in den
  // Ziffernblock, und zwar über dem Schirm, der gerade offen ist. Begonnen
  // wird deshalb im Verlauf, und der muss danach noch offen sein.
  //
  // Der erwartete Zähler wird hier **unabhängig** bestimmt, aus `isDue` und
  // `daysSinceReading` und nicht aus `springe`. Eine Prüfung, die die Wahl mit
  // derselben Funktion nachrechnet, die sie prüft, prüft nichts.
  await page.locator('#sidebar [data-pane="history"]').click();
  await page.waitForTimeout(200);
  const vonAussen = await page.evaluate(() => {
    const faellig = activeMeters().filter(isDue)
      .sort((a, b) => (daysSinceReading(b) ?? Infinity) - (daysSinceReading(a) ?? Infinity));
    const erwartet = (faellig[0] || activeMeters()[0]).name;
    springe(null);
    return {
      erwartet,
      offen: document.getElementById("sheet-capture").classList.contains("on"),
      titel: document.getElementById("cap-title").textContent,
      schirm: document.querySelector(".pane.on")?.id
    };
  });
  note(vonAussen.offen && vonAussen.titel === vonAussen.erwartet,
       `Das Feld am Sperrbildschirm öffnet den Ziffernblock des Zählers, der am längsten wartet `
       + `(öffnet ${vonAussen.titel || "nichts"}, erwartet ${vonAussen.erwartet})`);
  note(vonAussen.schirm === "pane-history",
       `Der Ziffernblock geht über dem offenen Schirm auf, ohne ihn zu wechseln (offen: ${vonAussen.schirm})`);
  await page.evaluate(() => closeSheets());
  await page.waitForTimeout(150);

  // Die Erinnerung trägt ihren Zähler mit: genau der öffnet sich, auch wenn
  // ein anderer länger wartet.
  await page.locator('#sidebar [data-pane="meters"]').click();
  await page.waitForTimeout(200);
  const erinnerung = await page.evaluate(() => {
    const knopf = [...document.querySelectorAll('#sprung-erinnerung [data-springe]')].pop();
    return knopf ? { id: knopf.dataset.springe, name: knopf.textContent.trim() } : null;
  });
  if (erinnerung) {
    await page.locator(`#sprung-erinnerung [data-springe="${erinnerung.id}"]`).click();
    await page.waitForTimeout(250);
  }
  const angekommen = await page.evaluate(() => document.getElementById("cap-title").textContent);
  note(!!erinnerung && angekommen === erinnerung.name,
       `Eine Erinnerung öffnet genau ihren Zähler (öffnet ${angekommen || "nichts"}, erwartet ${erinnerung?.name})`);
  await page.evaluate(() => closeSheets());
  await page.waitForTimeout(150);

  // Die Umschalter im Hochformat des Tablets: zu schmal für zwei Spalten, zu
  // breit für die Maße des Telefons. Festes Maß wie `WideLayout.controlWidth`.
  await page.setViewportSize({ width: 1000, height: 1000 });
  await page.locator('#sidebar [data-pane="history"]').click();
  await page.waitForTimeout(300);
  const hochformat = await page.evaluate(() => ({
    schirm: Math.round(document.querySelector(".screen").getBoundingClientRect().width),
    mode: Math.round(document.getElementById("mode").getBoundingClientRect().width)
  }));
  note(hochformat.schirm < 640 || hochformat.schirm >= 818 || hochformat.mode <= 481,
       `Im Hochformat des Tablets hält der Umschalter 480 Punkte `
       + `(${hochformat.mode} bei ${hochformat.schirm} Bildschirmfläche)`);
  await page.setViewportSize({ width: 1280, height: 1000 });
  await page.waitForTimeout(300);

  // Kein leerer Kasten, wo nichts zu sagen ist. `.note` hat Hintergrund und
  // Innenabstand; ohne Text stand unter dem Knopf ein graues Feld.
  await page.locator('#sidebar [data-pane="meters"]').click();
  await page.waitForTimeout(250);
  const leererKasten = await page.evaluate(() => {
    const n = document.getElementById("limit-note");
    return !!n && n.textContent.trim() === "" && n.getClientRects().length > 0;
  });
  note(!leererKasten, "Kein leerer Hinweiskasten unter dem Knopf");

  const overflowBreit = await page.evaluate(() =>
    document.documentElement.scrollWidth > document.documentElement.clientWidth);
  note(!overflowBreit, "Kein horizontaler Überlauf im breiten Rahmen");

  note(jsErrors.length === 0, `Keine JS-Fehler${jsErrors.length ? ": " + jsErrors.join("; ") : ""}`);

  await page.close();
}

// --- Die Tabelle nennt ihre Einheit im Kopf
//
// Bis 0.118.0 stand sie nur als Satz unter der Tabelle, in der App gar nicht.
{
  console.log("\nEinheit in der Tabelle");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  await page.goto(url);
  await page.waitForTimeout(300);
  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-mode="table"]').first().click();
  await page.waitForTimeout(250);
  const kopf = await page.evaluate(() => {
    const e = document.querySelector("#table th small.einheit");
    return { text: e ? e.textContent.trim() : "", gross: e ? getComputedStyle(e).textTransform : "",
             satz: document.getElementById("tablenote").textContent };
  });
  note(/^in (kWh|m³)/.test(kopf.text), `Der Tabellenkopf nennt die Einheit („${kopf.text}“)`);
  note(kopf.gross === "none", "Die Einheit steht nicht in Versalien");
  note(!/Alle Werte in/.test(kopf.satz), "Kein Satz unter der Tabelle, der die Einheit nachreicht");
  await page.close();
}

// --- Rundgang: nach dem Sichern der nächste fällige Zähler
//
// Auf einer frischen Seite mit drei fälligen Zählern, damit der Weg durch
// alle drei, das Überspringen und das Ende zu sehen sind. Fällig gemacht wird
// über die Daten, nicht über einen Schalter: Der Rundgang soll dieselbe
// Fälligkeit sehen wie die Karte.
{
  console.log("\nRundgang");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  const fehler = [];
  page.on("pageerror", e => fehler.push(e.message));
  await page.goto(url);
  await page.waitForTimeout(300);
  await page.evaluate(() => { bewertungGefragt = true; });
  const reihe = await page.evaluate(() => {
    // Wasser und Wallbox fällig machen: die letzte Ablesung entfernen, bis
    // die vorletzte älter ist als der Rhythmus.
    for (const name of ["Wasser", "Wallbox"]) {
      const m = METERS.find(x => x.name === name);
      for (const r of m.registers) {
        while (r.readings.length > 1 && daysSinceReading(m) < m.interval) r.readings.pop();
      }
    }
    renderAll();
    return activeMeters().filter(isDue).map(m => m.name);
  });
  note(JSON.stringify(reihe) === JSON.stringify(["Wasser", "Gas", "Wallbox"]),
       `Drei Zähler sind fällig (${reihe.join(", ")})`);

  const lage = () => page.evaluate(() => ({
    offen: document.getElementById("sheet-capture").classList.contains("on"),
    titel: document.getElementById("cap-title").textContent,
    knopf: document.getElementById("save").textContent,
    zurueck: document.getElementById("cap-back").textContent,
    skip: !document.getElementById("cap-skip").hidden,
    kopf: document.getElementById("cap-meta").innerText
  }));
  const tippe = async () => {
    await page.locator("#prefill").click();
    await page.locator('#keys [data-key="1"]').first().click();
    await page.waitForTimeout(120);
  };

  // Angefangen bei Wasser: danach Gas, dann Wallbox, in der Reihenfolge der
  // Übersicht.
  const wasser = await page.evaluate(() => METERS.find(m => m.name === "Wasser").id);
  await page.locator(`[data-capture="${wasser}"]`).first().click();
  await page.waitForTimeout(250);
  let l = await lage();
  note(l.knopf === "Sichern, weiter mit Gas", `Der Knopf sagt, wohin er führt („${l.knopf}“)`);
  note(l.skip, "Überspringen steht da, solange noch ein Zähler kommt");
  note(l.zurueck === "Abbrechen", "Vor der ersten Ablesung heißt der Ausweg „Abbrechen“");
  const vorher = await page.evaluate(() => METERS.find(m => m.name === "Wasser").registers[0].readings.length);
  await tippe();
  await page.locator("#save").click();
  await page.waitForTimeout(300);
  l = await lage();
  note(l.offen && l.titel === "Gas", `Nach dem Sichern bleibt das Blatt offen, mit Gas („${l.titel}“)`);
  note(/Wasser gesichert/.test(l.kopf), "Oben steht, was eben gesichert wurde");
  note(l.zurueck === "Fertig", "Danach heißt der Ausweg „Fertig“");
  note(l.knopf === "Sichern, weiter mit Wallbox", `Und der Knopf nennt den nächsten („${l.knopf}“)`);
  const nachher = await page.evaluate(() => METERS.find(m => m.name === "Wasser").registers[0].readings.length);
  note(nachher === vorher + 1, "Wasser ist wirklich gesichert");

  // Gas überspringen: keine Ablesung für Gas, weiter mit der Wallbox.
  const gasVorher = await page.evaluate(() => METERS.find(m => m.name === "Gas").registers[0].readings.length);
  await page.locator("#cap-skip").click();
  await page.waitForTimeout(300);
  l = await lage();
  const gasNachher = await page.evaluate(() => METERS.find(m => m.name === "Gas").registers[0].readings.length);
  note(l.titel === "Wallbox" && gasNachher === gasVorher, "Überspringen sichert nichts und geht zur Wallbox");
  note(l.knopf === "Sichern" && !l.skip, "Beim letzten Zähler steht wieder „Sichern“, ohne Überspringen");
  note(/Wasser gesichert/.test(l.kopf), "Und oben weiter das zuletzt Gesicherte, nicht das Übersprungene");

  await tippe();
  await page.locator("#save").click();
  await page.waitForTimeout(300);
  l = await lage();
  note(!l.offen, "Nach dem letzten fälligen Zähler schließt das Blatt");

  // Ohne weiteren fälligen Zähler verhält sich alles wie vor dem Rundgang.
  const strom = await page.evaluate(() => METERS.find(m => m.name === "Strom").id);
  await page.locator(`[data-capture="${strom}"]`).first().click();
  await page.waitForTimeout(250);
  await page.locator("#prefill").click();
  await page.locator("#save").click();
  await page.waitForTimeout(250);
  l = await lage();
  note(l.knopf === "Sichern, weiter mit Gas", `Gas ist noch fällig, also geht es von Strom zu Gas („${l.knopf}“)`);
  await page.locator("#cap-back").click();
  await page.waitForTimeout(150);
  await page.locator("#cap-back").click();
  await page.waitForTimeout(200);
  note(!(await lage()).offen, "„Abbrechen“ vor der ersten Ablesung schließt, ohne etwas zu sichern");

  // Eine Ablesung ändern ist kein Rundgang.
  await page.evaluate(() => { histMeter = METERS.find(m => m.name === "Wasser").id; openReadingEdit(0); });
  await page.waitForTimeout(200);
  l = await lage();
  note(l.knopf === "Sichern" && !l.skip, "Beim Ändern einer Ablesung gibt es keinen Rundgang");
  note(fehler.length === 0, `Keine JS-Fehler im Rundgang (${fehler.join(" | ")})`);
  await page.close();
}

// --- 1.7: Neuer Preis ab einem Tag, Gas und Heizöl in kWh
//
// Der Weg, den Uwe am 14. Oktober beschrieben hat: Der Anbieter erhöht, man
// trägt den neuen Preis mit dem Tag ein, und die Kosten davor bleiben, wie sie
// waren. Bis 1.6 änderte das Feld den einen Preis und damit das ganze Jahr.
{
  console.log("\n1.7: Preis ab einem Tag, Gas und Heizöl in kWh");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  const fehler = [];
  page.on("pageerror", e => fehler.push(e.message));
  await page.goto(url);
  await page.waitForTimeout(300);
  await page.evaluate(() => { bewertungGefragt = true; });

  // Ohne den Kauf keine kWh: Zustandszahl und Brennwert gehören zu „Kosten und Preise“.
  // Der Entwurf startet mit allem gekauft, deshalb erst einmal ohne.
  await page.evaluate(() => { OWNED = new Set(); renderAll(); });
  note(await page.locator('[data-kwh]').count() === 0, "Ohne „Kosten und Preise“ steht keine kWh-Zahl auf den Karten");
  await page.evaluate(() => { OWNED.add("costsAndTariffs"); OWNED.add("additionalMeters"); renderAll(); });
  const gasKarte = await page.evaluate(() => {
    const m = METERS.find(x => x.id === "gas");
    const ytd = meterYearToDate(m);
    const erwartet = ytd.value * m.zZahl * m.brennwert;
    const zeichen = ytd.exact ? "" : "≈ ";
    const el = [...document.querySelectorAll("[data-kwh]")].map(e => e.textContent.trim());
    return { el, erwartet: zeichen + Math.round(erwartet).toLocaleString("de-DE") };
  });
  note(gasKarte.el.length === 1 && gasKarte.el[0] === `${gasKarte.erwartet} kWh`,
       `Gas zeigt neben den m³ die kWh, gerechnet mit Zustandszahl und Brennwert („${gasKarte.el.join(" | ")}“, erwartet ${gasKarte.erwartet})`);

  const zeitraum = { from: { y: 2026, m: 1, d: 1 }, to: { y: 2026, m: 5, d: 28 } };
  const vorher = await page.evaluate(z => ({
    ganz: costFor(METERS.find(x => x.id === "gas"), z),
    bisMaerz: costFor(METERS.find(x => x.id === "gas"), { from: z.from, to: { y: 2026, m: 3, d: 1 } })
  }), zeitraum);

  // Über die Oberfläche: Zähler öffnen, „Neuer Preis ab …“, Tag und Preis, sichern.
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-meter="gas"]').click();
  await page.waitForTimeout(250);
  note(await page.locator("#ed-newprice").count() === 1, "Im Zähler steht der Knopf „Neuer Preis ab …“");
  await page.locator("#ed-newprice").click();
  await page.waitForTimeout(250);
  const blatt = await page.evaluate(() => ({
    offen: document.getElementById("sheet-newprice").classList.contains("on"),
    preis: document.getElementById("np-price")?.value,
    z: document.getElementById("np-z")?.value,
    tag: document.getElementById("np-date")?.value
  }));
  note(blatt.offen && blatt.preis === "0,112" && blatt.z === "0,9563" && blatt.tag === "2026-08-04",
       `Das Blatt ist mit dem bisherigen Preis vorbelegt, Vorschlag heute (${JSON.stringify(blatt)})`);
  await page.locator("#np-date").fill("2026-03-01");
  await page.waitForTimeout(100);
  const hinweis = (await page.locator("#np-hinweis").textContent()).trim();
  note(/^Kosten ab dem 1\. März werden mit dem neuen Preis neu berechnet\.$/.test(hinweis),
       `Rückdatiert sagt das Blatt, dass Kosten neu berechnet werden („${hinweis}“)`);
  await page.locator("#np-price").fill("0,15");
  await page.locator("#np-save").click();
  await page.waitForTimeout(300);
  const nachher = await page.evaluate(z => {
    const m = METERS.find(x => x.id === "gas");
    const reg = m.registers[0];
    // Nachgerechnet ohne `tariffSegments`: zwei Abschnitte, jeder mit seinem Preis.
    const teil = (a, b, preis) => {
      const c = consumption(reg, a, b);
      return c.value * m.zZahl * m.brennwert * preis + 14.20 * 12 / 365 * between(a, b);
    };
    const maerz = { y: 2026, m: 3, d: 1 };
    return {
      zeilen: [...document.querySelectorAll("[data-preis-zeile] .rl")].map(e => e.firstChild.textContent.trim()),
      editorOffen: document.getElementById("sheet-editor").classList.contains("on"),
      ganz: costFor(m, z),
      vonHand: teil(z.from, maerz, 0.112) + teil(maerz, z.to, 0.15),
      bisMaerz: costFor(m, { from: z.from, to: maerz }),
      heute: m.price,
      titel: document.querySelector("#editor-body .section-label:nth-of-type(3)")?.textContent
    };
  }, zeitraum);
  note(nachher.editorOffen && nachher.zeilen.length === 2
       && nachher.zeilen[0] === "seit 1. März" && nachher.zeilen[1] === "bis 28. Februar",
       `Der Preisverlauf zeigt zwei Zeilen, neueste oben (${nachher.zeilen.join(" | ")})`);
  note(Math.abs(nachher.bisMaerz - vorher.bisMaerz) < 1e-9,
       `Die Kosten vor dem neuen Preis bleiben, wie sie waren (${nachher.bisMaerz.toFixed(2)} €)`);
  note(Math.abs(nachher.ganz - nachher.vonHand) < 1e-6 && nachher.ganz > vorher.ganz,
       `Über die Grenze: alter Abschnitt zum alten, neuer zum neuen Preis, Grundpreis tagesgenau (${nachher.ganz.toFixed(2)} € = ${nachher.vonHand.toFixed(2)} €)`);
  note(nachher.heute === 0.15, "Der Preis von heute ist der neue");

  // Ein Tag vor dem Beginn des jüngsten Preises wird abgewiesen.
  await page.locator("#ed-newprice").click();
  await page.waitForTimeout(200);
  note(await page.locator("#np-date").inputValue() === "2026-08-04", "Der Vorschlag bleibt heute, weil das nach dem jüngsten Preis liegt");
  await page.locator("#np-date").fill("2026-02-01");
  await page.locator("#np-save").click();
  await page.waitForTimeout(200);
  const abgewiesen = await page.evaluate(() => ({
    offen: document.getElementById("sheet-newprice").classList.contains("on"),
    text: document.getElementById("np-hinweis").textContent.trim(),
    anzahl: tariffsOf(METERS.find(x => x.id === "gas")).length
  }));
  note(abgewiesen.offen && abgewiesen.anzahl === 2 && /muss nach dem 1\. März beginnen/.test(abgewiesen.text),
       `Ein Tag vor dem jetzigen Preis wird abgewiesen („${abgewiesen.text}“)`);

  // Ein Tag in der Zukunft: die angekündigte Erhöhung zum 1. Januar.
  await page.locator("#np-date").fill("2027-01-01");
  await page.waitForTimeout(100);
  const zukunft = (await page.locator("#np-hinweis").textContent()).trim();
  note(zukunft === "Bis zum 31. Dezember gilt der bisherige Preis.", `Zukunft: Der Hinweis nennt, bis wann der alte gilt („${zukunft}“)`);
  await page.locator("#np-price").fill("0,17");
  await page.locator("#np-save").click();
  await page.waitForTimeout(300);
  const drei = await page.evaluate(() => ({
    zeilen: [...document.querySelectorAll("[data-preis-zeile] .rl")].map(e => e.firstChild.textContent.trim()),
    heute: METERS.find(x => x.id === "gas").price,
    loeschen: document.querySelectorAll("[data-tarif-del]").length,
    titel: [...document.querySelectorAll("#editor-body .section-label")].map(e => e.textContent.trim()),
    feld: document.getElementById("ed-price").value
  }));
  note(drei.zeilen.join(" | ") === "ab 1. Januar 2027 | 1. März bis 31. Dezember | bis 28. Februar",
       `Ein Preis in der Zukunft steht oben mit „ab“ (${drei.zeilen.join(" | ")})`);
  note(drei.heute === 0.15, "Bis dahin rechnet die App mit dem Preis von heute");
  note(drei.loeschen === 1, "Nur der jüngste Preis lässt sich löschen");
  note(drei.titel.includes("Preise ab 1. Januar 2027") && drei.feld === "0,17",
       `Die Felder im Zähler gehören dem jüngsten Preis und sagen das (${drei.titel.join(" | ")})`);

  // Die Erklärung der Kosten nennt den Wechsel.
  await page.locator("#sheet-editor [data-close]").first().click();
  await page.waitForTimeout(150);
  await page.evaluate(() => openExplain("gas"));
  await page.waitForTimeout(150);
  const erkl = await page.evaluate(() => ({
    wechsel: document.querySelector("[data-preiswechsel]")?.textContent.replace(/\s+/g, " ").trim() || "",
    zeilen: [...document.querySelectorAll("#ex-body .calc-row .k")].map(e => e.firstChild.textContent.trim())
  }));
  note(erkl.wechsel === "Ab 1. März 0,150 € statt 0,112 € je kWh. Ab 1. Januar 2027 0,170 € statt 0,150 € je kWh. Die Hochrechnung reicht bis zum 31. Dezember.",
       `Die Kostenerklärung nennt die Preiswechsel („${erkl.wechsel}“)`);
  note(erkl.zeilen.includes("Arbeitspreis bis 28. Februar") && erkl.zeilen.includes("Arbeitspreis ab 1. März"),
       `Je Preis eine Zeile in der Erklärung (${erkl.zeilen.join(" | ")})`);
  const summe = await page.evaluate(() => {
    const m = METERS.find(x => x.id === "gas");
    const teile = projectedParts(m, forecast(m.registers[0], m));
    const menge = teile.reduce((a, p) => a + p.billed, 0);
    const ganz = billedUnits(m, forecast(m.registers[0], m).value);
    return { menge, ganz };
  });
  note(Math.abs(summe.menge - summe.ganz) < 1e-6,
       `Die Hochrechnung verteilt sich ohne Rest auf die Abschnitte (${summe.menge.toFixed(1)} kWh)`);
  await page.evaluate(() => closeSheets());

  // Löschen des jüngsten öffnet den vorigen wieder.
  await page.locator('[data-meter="gas"]').click();
  await page.waitForTimeout(200);
  await page.locator("[data-tarif-del]").click();
  await page.waitForTimeout(250);
  const geloescht = await page.evaluate(() => [...document.querySelectorAll("[data-preis-zeile] .rl")].map(e => e.firstChild.textContent.trim()));
  note(geloescht.join(" | ") === "seit 1. März | bis 28. Februar",
       `Löschen des jüngsten Preises: Der vorige gilt wieder offen (${geloescht.join(" | ")})`);
  await page.locator("#sheet-editor [data-close]").first().click();
  await page.waitForTimeout(150);

  // Doppeltarif: Der neue Preis bekommt beide Arbeitspreise.
  await page.locator('[data-meter="waermepumpe"]').click();
  await page.waitForTimeout(200);
  await page.locator("#ed-newprice").click();
  await page.waitForTimeout(200);
  const doppel = await page.evaluate(() => ({
    ht: document.getElementById("np-reg-wp-ht")?.value, nt: document.getElementById("np-reg-wp-nt")?.value,
    einfach: !!document.getElementById("np-price")
  }));
  note(doppel.ht === "0,31" && doppel.nt === "0,21" && !doppel.einfach,
       `Doppeltarif: Beide Arbeitspreise stehen im Blatt (${JSON.stringify(doppel)})`);
  await page.locator("#np-date").fill("2026-06-01");
  await page.locator("#np-reg-wp-nt").fill("0,24");
  await page.locator("#np-save").click();
  await page.waitForTimeout(250);
  const wp = await page.evaluate(() => {
    const m = METERS.find(x => x.id === "waermepumpe");
    const nt = m.registers[1];
    const c = consumption(nt, { y: 2026, m: 6, d: 1 }, { y: 2026, m: 8, d: 1 });
    const ht = consumption(m.registers[0], { y: 2026, m: 6, d: 1 }, { y: 2026, m: 8, d: 1 });
    const kosten = costFor(m, { from: { y: 2026, m: 6, d: 1 }, to: { y: 2026, m: 8, d: 1 } });
    return { kosten, vonHand: ht.value * 0.31 + c.value * 0.24 + 8.90 * 12 / 365 * 61, ntHeute: nt.price };
  });
  note(Math.abs(wp.kosten - wp.vonHand) < 1e-6 && wp.ntHeute === 0.24,
       `Doppeltarif: Nach dem Wechsel rechnet jedes Zählwerk mit seinem neuen Preis (${wp.kosten.toFixed(2)} €)`);
  await page.locator("#sheet-editor [data-close]").first().click();
  await page.waitForTimeout(150);

  // Heizöl: Liter mit kWh daneben, gekennzeichnet als Schätzung.
  await page.locator("#add-meter").click();
  await page.waitForTimeout(200);
  await page.locator("#ed-name").fill("Heizöl");
  await page.locator("#ed-kind").selectOption("heatingOil");
  await page.waitForTimeout(150);
  const hw = await page.evaluate(() => ({
    wert: document.getElementById("ed-hw")?.value, name: document.getElementById("ed-name").value
  }));
  note(hw.wert === "10" && hw.name === "Heizöl",
       `Bei Heizöl steht der Heizwert im Zähler, vorbelegt mit 10, der Name bleibt (${JSON.stringify(hw)})`);
  await page.locator("#ed-kind").selectOption("gas");
  await page.waitForTimeout(150);
  note(await page.locator("#ed-z").count() === 1, "Wer einen neuen Zähler auf Gas stellt, bekommt Zustandszahl und Brennwert");
  await page.locator("#ed-kind").selectOption("heatingOil");
  await page.waitForTimeout(150);
  await page.locator("#ed-save").click();
  await page.waitForTimeout(250);
  const oel = await page.evaluate(() => {
    const m = METERS.find(x => x.name === "Heizöl");
    if (!m) return null;
    const r = m.registers[0];
    r.readings.push({ y: 2026, m: 1, d: 2, value: 12000 }, { y: 2026, m: 7, d: 1, value: 13450 });
    renderAll();
    const karte = [...document.querySelectorAll("article.card")].find(a => a.textContent.includes("Heizöl"));
    return { heizwert: m.heizwert, kwh: karte?.querySelector("[data-kwh]")?.textContent.trim() };
  });
  note(oel && oel.heizwert === 10 && oel.kwh === "≈ 14.500 kWh",
       `Heizöl zeigt neben den Litern die kWh mit ≈, 10 kWh je Liter (${JSON.stringify(oel)})`);
  const oelKosten = await page.evaluate(() => {
    const m = METERS.find(x => x.name === "Heizöl");
    tariffsOf(m)[0].price = 1.05; syncCurrentTariff(m);
    return costFor(m, { from: { y: 2026, m: 1, d: 2 }, to: { y: 2026, m: 7, d: 1 } });
  });
  note(Math.abs(oelKosten - 1450 * 1.05) < 1e-6,
       `Heizöl wird weiter in Litern abgerechnet, der Heizwert ändert keinen Betrag (${oelKosten.toFixed(2)} €)`);

  note(fehler.length === 0, `Keine JS-Fehler in 1.7 (${fehler.join(" | ")})`);
  await page.close();
}

// --- 1.9, Teil C: Ein Wärmepumpenzähler rechnet mit dem Heizprofil
//
// Bis 0.160.0 lief jeder Stromzähler mit H0. Bei einer Wärmepumpe lag die
// Jahreszahl im Januar dadurch rund 60 % zu hoch. Derselbe Fall wie
// `ForecastEngineTests.testAHeatPumpMeterProjectsTheYearByTheHeatingProfile`.
{
  console.log("\n1.9: Wärmepumpenzähler mit Heizprofil");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  const fehler = [];
  page.on("pageerror", e => fehler.push(e.message));
  await page.goto(url);
  await page.waitForTimeout(300);
  await page.evaluate(() => { bewertungGefragt = true; });

  const rechnung = await page.evaluate(() => {
    const reg = { id: "wp-test", unit: "kWh", int: 6, frac: 2, readings: [
      { y: 2026, m: 1, d: 1, value: 10000, origin: "manual" },
      { y: 2026, m: 2, d: 1, value: 11500, origin: "manual" }] };
    const m = { id: "wp-test-m", kind: "electricity", registers: [reg] };
    const h0 = forecast(reg, m);
    m.measuresHeatPump = true;
    const wp = forecast(reg, m);
    return { h0: h0 && h0.value, wp: wp && wp.value,
             heizprofil: referenceProfile(m, reg) === PROFILES.heating,
             gasBleibt: referenceProfile({ kind: "gas", measuresHeatPump: true }, {}) === PROFILES.heating,
             einspeisung: referenceProfile(m, { feedIn: true }) === PROFILES.solar };
  });
  note(rechnung.heizprofil && rechnung.gasBleibt && rechnung.einspeisung,
       "Mit „Misst eine Wärmepumpe“ wählt Strom das Heizprofil, Einspeisung bleibt bei der Sonne");
  note(rechnung.h0 > rechnung.wp * 1.4,
       `Ohne Schalter liegt die Jahreszahl aus einem Januar weit höher (H0 ${Math.round(rechnung.h0)}, Heizprofil ${Math.round(rechnung.wp)} kWh)`);

  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-meter="gas"]').click();
  await page.waitForTimeout(250);
  note(await page.locator("#ed-wp").count() === 0, "Beim Gaszähler steht kein Schalter für die Wärmepumpe");
  await page.evaluate(() => closeSheets());
  await page.waitForTimeout(200);
  await page.locator('[data-meter="wallbox"]').click();
  await page.waitForTimeout(250);
  note(await page.locator("#ed-wp").count() === 0, "Bei der Wallbox auch nicht");
  await page.evaluate(() => closeSheets());
  await page.waitForTimeout(200);
  await page.locator('[data-meter="strom"]').click();
  await page.waitForTimeout(250);
  note(await page.locator("#ed-wp").count() === 1, "Beim Stromzähler steht „Misst eine Wärmepumpe“");
  await page.locator('label[for="ed-wp"]').click();
  await page.locator("#ed-save").click();
  await page.waitForTimeout(250);
  const gesichert = await page.evaluate(() => METERS.find(m => m.id === "strom").measuresHeatPump === true);
  note(gesichert, "Der Schalter wird mit dem Zähler gesichert");

  note(fehler.length === 0, `Keine JS-Fehler in 1.9 C (${fehler.join(" | ")})`);
  await page.close();
}

// --- 1.9: Heizung gewechselt, vorher und nachher
//
// Der Wechsel verbindet Gas und den Zähler der Wärmepumpe. Verglichen wird
// nur, was danach voll gemessen ist, gegen dieselben Monate ein Jahr früher
// (wiederkehrende Fehlerklasse, CLAUDE.md). Gegenstück in PulseCore:
// `HeatingComparisonTests`.
{
  console.log("\n1.9: Heizung gewechselt, vorher und nachher");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  const fehler = [];
  page.on("pageerror", e => fehler.push(e.message));
  await page.goto(url);
  await page.waitForTimeout(300);
  await page.evaluate(() => { bewertungGefragt = true; });

  // Ohne den Kauf: Knopf mit Preis, und er führt aufs Kaufblatt.
  await page.evaluate(() => { OWNED = new Set(["costsAndTariffs", "additionalMeters"]); renderAll(); });
  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  await page.locator('[data-meter="gas"]').click();
  await page.waitForTimeout(250);
  const knopf = await page.evaluate(() => {
    const b = document.getElementById("hwx-open");
    return b ? b.textContent.replace(/\s+/g, " ").trim() : "";
  });
  note(/Heizung gewechselt am …/.test(knopf) && /4,99/.test(knopf),
       `Am Gaszähler steht „Heizung gewechselt am …“ mit Preis („${knopf.slice(0, 60)}“)`);
  await page.locator("#hwx-open").click();
  await page.waitForTimeout(250);
  const kauf = await page.evaluate(() => ({
    offen: document.getElementById("sheet-pro").classList.contains("on"),
    titel: (document.getElementById("pro-title") || {}).textContent || ""
  }));
  note(kauf.offen && /Wärmepumpe/.test(kauf.titel), `Ohne Kauf führt er aufs Kaufblatt „Wärmepumpe“ (${kauf.titel})`);
  await page.evaluate(() => closeSheets());

  // Mit dem Kauf: Wechsel über die Oberfläche anlegen, neuer Zähler.
  await page.evaluate(() => { OWNED.add("heatPump"); renderAll(); });
  const vorherZaehler = await page.evaluate(() => METERS.length);
  await page.locator('[data-meter="gas"]').click();
  await page.waitForTimeout(250);
  await page.locator("#hwx-open").click();
  await page.waitForTimeout(250);
  const blatt = await page.evaluate(() => {
    const zeilen = [...document.querySelectorAll('input[name="hwx-neu"]')];
    return {
      offen: document.getElementById("sheet-hwx").classList.contains("on"),
      stromGesperrt: zeilen.find(z => z.value === "strom").disabled,
      neuGewaehlt: zeilen.find(z => z.value === "").checked,
      eff: document.getElementById("hwx-eff").value
    };
  });
  note(blatt.offen && blatt.neuGewaehlt && blatt.eff === "90",
       `Das Blatt fragt nach Tag, Zähler und Wirkungsgrad, vorbelegt mit 90 % (${blatt.eff})`);
  note(blatt.stromGesperrt, "Der Hausstromzähler mit Ablesungen von vor dem Wechsel lässt sich nicht wählen");
  await page.locator("#hwx-tag").fill("2026-07-21");
  await page.locator("#hwx-save").click();
  await page.waitForTimeout(250);
  const angelegt = await page.evaluate(() => {
    const ch = HEATING_CHANGES[0];
    const neu = METERS.find(m => m.id === ch.newMeterID);
    return { n: HEATING_CHANGES.length, zaehler: METERS.length, wp: neu.measuresHeatPump,
             gasFaellig: isDue(METERS.find(m => m.id === "gas")) };
  });
  note(angelegt.n === 1 && angelegt.zaehler === vorherZaehler + 1 && angelegt.wp,
       "Sichern legt den Wechsel und den Zähler „Heizstrom“ an, mit „Misst eine Wärmepumpe“");
  note(!angelegt.gasFaellig, "Der Gaszähler wird nach dem Wechsel nicht mehr als fällig gemeldet");
  await page.locator('[data-pane="home"]:visible').first().click();
  await page.waitForTimeout(200);
  const leer = await page.locator("[data-hw-karte]").textContent();
  note(/Ab 1\. September steht hier der Vergleich/.test(leer),
       "Ohne vollen Monat steht keine Zahl, sondern ab wann es eine gibt");

  // Löschen: Wechsel weg, Zähler bleiben.
  await page.evaluate(() => { hwBlatt = { altID: "gas", changeID: HEATING_CHANGES[0].id }; hwLoeschen(); });
  const geloescht = await page.evaluate(() => ({ n: HEATING_CHANGES.length, zaehler: METERS.length,
    gasFaellig: METERS.find(m => m.id === "gas").endedOn === undefined }));
  note(geloescht.n === 0 && geloescht.zaehler === vorherZaehler + 1 && geloescht.gasFaellig,
       "Den Wechsel zu löschen lässt beide Zähler stehen");

  // 1.10: Wetter auf der Vorher-Nachher-Karte, mit Ersatzstation wie im Verlauf.
  const hwW = await page.evaluate(() => {
    setHeizungsBeispiel("10m");
    const v = heatingComparison(HEATING_CHANGES.find(c => c.id === "hw-beispiel"));
    const vorherOrt = WETTER_ORT, vorherBesitz = OWNED;
    const r = { ohne: hwWetterSatz(v), satz: WETTER_SATZ };
    WETTER_ORT = { plz: "10115", station: "00433" };
    OWNED = new Set(["heatPump"]); r.frei = hwWetterSatz(v);
    OWNED = new Set(["heatPump", "heatingInsight"]); r.kauf = hwWetterSatz(v);
    WETTER_ORT = { plz: "80331", station: "03379" };
    const t = WETTER.stationen["03379"], werte = t.werte.slice();
    t.werte = t.werte.map(() => null); r.ersatz = hwWetterSatz(v); t.werte = werte;
    WETTER_ORT = vorherOrt; OWNED = vorherBesitz;
    setHeizungsBeispiel("");
    return r;
  });
  note(hwW.ohne === hwW.satz, "Ohne Ort bleibt auf der Vorher-Nachher-Karte der Satz aus 1.9");
  note(/^Nach dem Wechsel war es (\d+ % (kälter|wärmer) als|etwa so kalt wie) vorher\. Mit „Heizung im Blick“/.test(hwW.frei),
       `Mit Ort sagt die Karte, wie kalt es war („${hwW.frei}“)`);
  note(/Bei gleichem Wetter hätte die Wärmepumpe (≈ )?[\d.]+ kWh Strom gebraucht statt [\d.]+ kWh\./.test(hwW.kauf),
       `Mit dem Kauf: Strom bei gleichem Wetter („${hwW.kauf}“)`);
  note(/^Nach dem Wechsel war es (\d+ % (kälter|wärmer) als|etwa so kalt wie) vorher\./.test(hwW.ersatz),
       `Ohne Werte bei München-Stadt rechnet die nächste Station („${hwW.ersatz.slice(0, 50)}“)`);


  // Derselbe Ausschnitt auf beiden Seiten, und er wächst mit.
  const ausschnitt = await page.evaluate(() => {
    const aus = {};
    for (const w of ["4m", "10m"]) {
      setHeizungsBeispiel(w);
      const v = heatingComparison(HEATING_CHANGES.find(c => c.id === "hw-beispiel"));
      const gleich = monateZwischen(v.vorFrom, v.vorTo) === monateZwischen(v.start, v.ende)
        && v.vorFrom.m === v.start.m && v.vorTo.m === v.ende.m && v.vorFrom.y === v.start.y - 1;
      // Die Gegenprobe: das ganze Vorjahr statt desselben Ausschnitts —
      // genau der Fehler, den der Vergleich nicht machen darf.
      const ganzesJahr = consumption(METERS.find(m => m.id === "gas").registers[0],
        { y: v.start.y - 1, m: 1, d: 1 }, { y: v.start.y, m: 1, d: 1 });
      aus[w] = { text: hwAusschnitt(v), gleich, monate: v.monate, menge: v.altMenge,
                 ganz: ganzesJahr ? ganzesJahr.value : 0,
                 diff: document.querySelector("[data-hw-diff]") ? document.querySelector("[data-hw-diff]").textContent : "",
                 erwartet: moneyRound(Math.abs(v.neuKosten - v.altKosten)),
                 grund: v.neuKosten - kostenOhneSperre(v.neu, { from: v.start, to: v.ende }) === 0
                   && v.neuKosten > v.neuKwh * 0.27 };
    }
    return aus;
  });
  note(ausschnitt["4m"].text === "April bis Juli" && ausschnitt["10m"].text === "Oktober bis Juli",
       `Der Ausschnitt heißt, was er ist, und wächst (${ausschnitt["4m"].text} → ${ausschnitt["10m"].text})`);
  note(ausschnitt["4m"].gleich && ausschnitt["10m"].gleich,
       "Vorher und nachher beschreiben dieselben Monate, ein Jahr versetzt");
  note(ausschnitt["10m"].menge < ausschnitt["10m"].ganz,
       `Vorher zählt nur der Ausschnitt, nicht das ganze Jahr (${Math.round(ausschnitt["10m"].menge)} statt ${Math.round(ausschnitt["10m"].ganz)} m³)`);
  note(ausschnitt["10m"].diff === ausschnitt["10m"].erwartet,
       `Die große Zahl ist der Unterschied in Euro (${ausschnitt["10m"].diff})`);
  note(ausschnitt["10m"].grund, "Der Grundpreis zählt mit");

  // Ohne „Kosten und Preise“ keine Beträge, aber kWh.
  const ohneKosten = await page.evaluate(() => {
    OWNED.delete("costsAndTariffs"); renderAll();
    const t = document.querySelector("[data-hw-karte]").textContent;
    OWNED.add("costsAndTariffs"); renderAll();
    return t;
  });
  note(!/€/.test(ohneKosten) && /kWh Strom/.test(ohneKosten),
       "Ohne „Kosten und Preise“ zeigt die Karte kWh statt Euro");

  // Die Ansicht dahinter: Wirkungsgrad als Annahme, Satz zum Wetter, Teilen.
  await page.locator("[data-hw]").click();
  await page.waitForTimeout(250);
  const ansicht = await page.locator("#hwv-body").textContent();
  note(/Gas × 90 %/.test(ansicht) && /Das Wetter ist nicht herausgerechnet/.test(ansicht),
       "Die Ansicht nennt den Wirkungsgrad als Annahme und sagt, dass das Wetter fehlt");
  await page.locator("#hwv-teilen").click();
  await page.waitForTimeout(300);
  const bild = await page.evaluate(() => {
    const img = document.getElementById("hwb-bild");
    return { da: !!img && img.naturalWidth === 1080 && img.naturalHeight === 1350,
             link: [...document.querySelectorAll("#hwb-body a")].every(a => a.href.startsWith("data:image/png")) };
  });
  note(bild.da && bild.link, "Als Bild teilen erzeugt ein Bild auf dem Gerät, 1080 × 1350, ohne Link nach außen");

  note(fehler.length === 0, `Keine JS-Fehler in 1.9 (${fehler.join(" | ")})`);
  await page.close();
}

// --- Bewertungsfrage: einmal, nach der dritten gesicherten Ablesung
//
// Auf einer frischen Seite, weil der Durchlauf oben schon Ablesungen sichert
// und der Zähler dann nicht bei null stünde. Gesichert wird über denselben
// Weg wie der Knopf, `commitReadings`, mit einem Wert knapp über dem letzten.
{
  console.log("\nBewertungsfrage");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  await page.goto(url);
  await page.waitForTimeout(300);
  const sichere = () => page.evaluate(() => {
    const m = METERS.find(x => x.registers.length === 1);
    const r = m.registers[0];
    capMeter = m;
    capEntered = { [r.id]: r.readings[r.readings.length - 1].value + 1 };
    commitReadings();
  });
  const offen = () => page.evaluate(() => document.getElementById("bewertung").classList.contains("on"));
  for (let i = 1; i <= 2; i++) {
    await sichere();
    await page.waitForTimeout(1700);
    note(!(await offen()), `Nach der ${i}. Ablesung keine Frage`);
  }
  await sichere();
  note(!(await offen()), "Nach der 3. Ablesung nicht sofort, erst wenn der Ziffernblock zu ist");
  await page.waitForTimeout(1700);
  note(await offen(), "Nach der 3. Ablesung fragt die App nach einer Bewertung");
  await page.locator("#bewertung-zu").click();
  note(!(await offen()), "„Nicht jetzt“ schließt die Frage");
  await sichere();
  await page.waitForTimeout(1700);
  note(!(await offen()), "Nach der 4. Ablesung kommt sie nicht wieder");
  await page.close();
}

// --- 1.8 „Einfacher“: kürzere Übersicht, Verlauf mit zwei Reihen oben,
// Kaufblatt ohne Dopplung, iCloud-Zeile. Konzept: docs/konzepte/1.8-einfacher.md
{
  console.log("\n1.8: Einfacher");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  await page.goto(url);
  await page.waitForTimeout(300);
  const ueb = await page.evaluate(() => ({
    status: document.getElementById("status").innerText.trim(),
    schilder: document.querySelectorAll("#cards .due-pill").length,
    erklaerzeilen: document.querySelectorAll("#cards .card-basis").length,
    striche: [...document.querySelectorAll("#cards .sp-v")].filter(e => e.textContent.trim() === "–").length,
    gasKosten: (() => {
      const karte = [...document.querySelectorAll("#cards .card")]
        .find(k => k.querySelector(".card-name").textContent === "Gas");
      const z = karte && karte.querySelector("[data-kosten-einzeln]");
      return z ? z.innerText.replace(/\s+/g, " ").trim() : "";
    })(),
    faelligZeile: [...document.querySelectorAll("#cards .card.flagged .sub")].map(e => e.textContent.trim()),
  }));
  note(/^([^.]+ ist fällig|[^.]+ sind fällig|Alles im Rahmen)\.$/.test(ueb.status),
       `Die Statuszeile ist ein kurzer Satz („${ueb.status}“)`);
  note(ueb.schilder === 0, `Kein Schild „Fällig“ mehr auf den Karten (${ueb.schilder})`);
  note(ueb.faelligZeile.length > 0 && ueb.faelligZeile.every(t => /^Seit \d+ Tagen fällig$|^Noch nie abgelesen$/.test(t)),
       `Auf der fälligen Karte steht weiter, seit wann („${ueb.faelligZeile.join(" / ")}“)`);
  note(ueb.erklaerzeilen === 0, `Keine Erklärzeile „Hochgerechnet …“ auf den Karten (${ueb.erklaerzeilen})`);
  note(ueb.striche === 0, `Kein Kostenabschnitt mit Strich (${ueb.striche})`);
  note(/^Kosten bis .+ €$/.test(ueb.gasKosten),
       `Beim überfälligen Gas bleibt eine Kostenzeile bis zur letzten Ablesung („${ueb.gasKosten}“)`);
  // Ein Zähler ohne Ablesung im laufenden Jahr bleibt fällig, und der Satz
  // nennt ihn — „Alles im Rahmen“ wäre beim ersten Öffnen gelogen.
  const zwei = await page.evaluate(() => faelligSatz(["Gas", "Wasser"]) + " | " + faelligSatz(["Gas", "Wasser", "Strom"]));
  note(zwei === "Gas und Wasser sind fällig. | Gas, Wasser und Strom sind fällig.",
       `Mehrere fällige Zähler in einem Satz („${zwei}“)`);

  await page.locator('[data-pane="history"]:visible').first().click();
  await page.waitForTimeout(250);
  const verlauf = await page.evaluate(() => {
    const karte = document.querySelector("#view-chart .chart-card");
    const mode = document.getElementById("mode");
    const vorDemDiagramm = [...document.querySelectorAll("#pane-history .segmented")]
      .filter(e => e.offsetParent !== null && e.getBoundingClientRect().top < karte.getBoundingClientRect().top);
    return { reihen: vorDemDiagramm.map(e => e.id), unter: mode.previousElementSibling === karte,
             satz: /Tippe einen/.test(document.getElementById("pane-history").innerText) };
  });
  note(verlauf.reihen.length === 1 && verlauf.reihen[0] === "scale",
       `Über dem Diagramm nur der Zeitraum, neben der Zählerwahl (${verlauf.reihen.join(", ")})`);
  note(verlauf.unter, "„Diagramm / Alle Zahlen“ steht unter dem Diagramm");
  note(!verlauf.satz, "Kein Satz, der erklärt, wohin ein Tipp führt");
  await page.locator('[data-mode="table"]').first().click();
  await page.waitForTimeout(250);
  const tabelle = await page.evaluate(() => ({
    sichtbar: document.getElementById("mode").offsetParent !== null,
    oben: document.getElementById("view-table").firstElementChild === document.getElementById("mode"),
  }));
  note(tabelle.sichtbar && tabelle.oben, "In der Tabelle steht der Umschalter über ihr, zurück geht es mit einem Tipp");
  await page.locator('[data-mode="chart"]').first().click();
  await page.waitForTimeout(200);

  const kauf = await page.evaluate(() => {
    OWNED = new Set();
    openPaywall("reminders");
    return document.getElementById("pro-body").innerText;
  });
  const alle = (kauf.match(/Alle (sechs|sieben|fünf|\d+)/g) || []).length;
  note(alle <= 1, `Das Kaufblatt sagt „Alle … zusammen“ höchstens einmal (${alle}×)`);
  note(/günstiger als einzeln/.test(kauf), "Die Ersparnis steht weiter da");
  await page.evaluate(() => { OWNED = new Set(["everything"]); closeSheets(); });

  await page.locator('[data-pane="meters"]:visible').first().click();
  await page.waitForTimeout(200);
  const icloud = await page.evaluate(() => {
    const e = document.getElementById("icloud-zeile");
    return e && e.offsetParent !== null ? e.textContent.trim().replace(/\s+/g, " ") : "";
  });
  note(/^(Mit iCloud abgeglichen: .+|iCloud ist .+)$/.test(icloud), `Im Zähler-Tab steht, ob iCloud abgleicht („${icloud}“)`);
  await page.close();
}

// --- „Neu in Zählora …“ nach einem Update (0.180.0): einmal, ein Tipp, und weg.
// Die Regel prüft auch ReleaseNotesTests in PulseCore, den Text check-neuigkeiten.py.
{
  console.log("\nNeu in Zählora");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  await page.goto(url);
  await page.waitForTimeout(300);
  note(!(await page.evaluate(() => document.getElementById("sheet-neu").classList.contains("on"))),
       "Beim gewöhnlichen Öffnen des Entwurfs steht kein Blatt im Weg");
  await page.click("#update-start");
  await page.waitForTimeout(400);
  const blatt = await page.evaluate(() => ({
    offen: document.getElementById("sheet-neu").classList.contains("on"),
    fassung: document.getElementById("neu-fassung").textContent,
    titel: document.getElementById("neu-titel").textContent,
    punkte: [...document.querySelectorAll("#neu-punkte li")].map(li => li.textContent),
    knopf: document.getElementById("neu-weiter").getBoundingClientRect().height,
    soll: NEUIGKEITEN,
  }));
  note(blatt.offen, "Nach einem Update geht das Blatt auf");
  note(blatt.fassung === `Neu in Zählora ${blatt.soll.fassung}` && blatt.titel === blatt.soll.titel,
       `Kopf und Überschrift aus der Fassung („${blatt.fassung}“, „${blatt.titel}“)`);
  note(blatt.punkte.length >= 1 && blatt.punkte.length <= 3 && blatt.punkte.join("|") === blatt.soll.punkte.join("|"),
       `Ein bis drei Punkte, dieselben wie in der Datei (${blatt.punkte.length})`);
  note(blatt.knopf >= 44, `„Weiter“ ist groß genug zum Treffen (${Math.round(blatt.knopf)} pt)`);
  await page.click("#neu-weiter");
  await page.waitForTimeout(400);
  note(!(await page.evaluate(() => document.getElementById("sheet-neu").classList.contains("on"))),
       "Ein Tipp auf „Weiter“, und das Blatt ist weg");
  await page.click("#update-start");
  await page.waitForTimeout(400);
  note(!(await page.evaluate(() => document.getElementById("sheet-neu").classList.contains("on"))),
       "Beim nächsten Start nach demselben Update kommt es nicht wieder");
  // Daneben tippen zählt wie „Weiter“, und eine Neuinstallation sieht nichts.
  const regel = await page.evaluate(() => {
    NEU_GESEHEN = "1.8";
    const zeigt = neuigkeitenBeimStart(true);
    document.getElementById("scrim").click();
    const danach = neuigkeitenBeimStart(true);
    NEU_GESEHEN = null;
    const neu = neuigkeitenBeimStart(false);
    const gemerkt = NEU_GESEHEN;
    const zweiter = neuigkeitenBeimStart(true);
    return { zeigt, danach, neu, gemerkt, zweiter };
  });
  note(regel.zeigt && !regel.danach, "Daneben tippen zählt wie „Weiter“");
  note(!regel.neu && regel.gemerkt !== null && !regel.zweiter,
       "Nach einer Neuinstallation kommt es nicht, auch nicht beim zweiten Start");
  await page.close();
}

// --- 0.186.0 Wechsel-Paket: Einstieg bei Gas, Kauf, drei Fragen, Ergebnis mit
// „geschätzt“, Angebot prüfen, Mappe. Rechnet mit echten DWD-Werten (Regel 2).
{
  console.log("\n0.186.0: Wechsel-Paket");
  const page = await browser.newPage({ viewport: { width: 440, height: 1300 } });
  const fehler = [];
  page.on("pageerror", e => fehler.push(e.message));
  await page.goto(url);
  await page.waitForTimeout(300);
  const zeile = await page.evaluate(() => {
    OWNED = new Set(); WETTER_ORT = { plz: "10115", station: "00433" };
    histMeter = "strom"; renderAll();
    const beiStrom = document.getElementById("wp-row-box").style.display !== "none";
    histMeter = "gas"; renderAll();
    return { beiStrom, beiGas: document.getElementById("wp-row-box").style.display !== "none",
             preis: document.getElementById("wp-badge").textContent };
  });
  note(!zeile.beiStrom && zeile.beiGas, "Die Zeile steht bei Gas, nicht bei Strom");
  note(/4,99/.test(zeile.preis), `Ungekauft mit Preis („${zeile.preis}“)`);

  const kauf = await page.evaluate(() => {
    openWechselPaket();
    const hinweis = document.querySelector("#wp-body [data-wp-hinweis]")?.textContent || "";
    document.querySelector('#wp-body [data-wp="fragen"]').click();
    const blatt = document.getElementById("sheet-pro").classList.contains("on");
    const buendel = !!document.getElementById("pro-bundle");
    document.getElementById("pro-buy").click();
    return { hinweis, blatt, buendel, zurueck: document.getElementById("sheet-wp").classList.contains("on"),
             blick: owns("heatingInsight"), alles: (() => { const v = OWNED; OWNED = new Set(["everything"]); const r = owns("switchPackage"); OWNED = v; return r; })() };
  });
  note(/unverbindliche Schätzungen/.test(kauf.hinweis) && /keine rechtsverbindliche Auskunft/.test(kauf.hinweis)
       && /allein der Fachbetrieb fest/.test(kauf.hinweis) && /keine Gewähr/.test(kauf.hinweis),
       "Vorn steht farbig: unverbindlich, keine rechtsverbindliche Auskunft, der Fachbetrieb legt fest, keine Gewähr");
  note(kauf.blatt && !kauf.buendel, "„Verstanden, los geht’s“ führt aufs Kaufblatt, ohne das Bündel anzubieten");
  note(kauf.zurueck, "Nach dem Kauf geht es im Paket weiter");
  note(kauf.blick && !kauf.alles, "Das Paket bringt „Heizung im Blick“ mit und ist nicht im Bündel");

  const erg = await page.evaluate(() => {
    document.querySelector('#wp-body [data-wp="fragen"]').click();
    const fragen = document.querySelectorAll("#wp-body .wp-frage").length;
    document.querySelector('#wp-body [data-wp-feld="alter"][data-wp-wert="younger15"]').click();
    document.querySelector('#wp-body [data-wp="ergebnis"]').click();
    const r = wpRechnen();
    return { fragen, satz: document.querySelector("#wp-body [data-wp-satz]")?.textContent || "",
             sicher: document.querySelector("#wp-body [data-wp-sicher]")?.textContent.replace(/\s+/g, " ").trim() || "",
             kosten: document.querySelector("#wp-body [data-wp-kosten]")?.textContent.replace(/\s+/g, " ").trim() || "",
             lo: r.lo, hi: r.hi, n: r.s && r.s.n, r2: r.s && r.s.r2, theta: r.theta, tab: r.tabelle,
             vorn: [...document.querySelectorAll("#wp-body > .card")].map(c => c.textContent).join(" ") };
  });
  note(erg.fragen === 3, `Drei Fragen (${erg.fragen})`);
  note(/^Geschätzt braucht dein Haus an sehr kalten Tagen etwa [\d,]+ bis [\d,]+ kW Heizleistung\.$/.test(erg.satz),
       `Ergebnis als ein Satz mit „Geschätzt“ („${erg.satz}“)`);
  note(erg.lo >= 3 && erg.hi <= 30 && erg.hi > erg.lo,
       `Spanne plausibel für ein Haus mit Gasheizung: ${erg.lo} bis ${erg.hi} kW aus ${erg.n} Zeiträumen, R² ${erg.r2 && erg.r2.toFixed(2)}, sehr kalt ${erg.theta} °C`);
  note(erg.tab[0] <= erg.hi * 1.6 && erg.tab[1] >= erg.lo * 0.6,
       `Gegenprobe Tabellenmethode liegt in der Nähe (${erg.tab[0]} bis ${erg.tab[1]} kW)`);
  note(/Ziemlich verlässlich|Noch unsicher|Eher zu niedrig/.test(erg.sicher), `Verlässlichkeit als Wort („${erg.sicher.slice(0, 40)}“)`);
  note(/geschätzt [\d.]+ bis [\d.]+ € im Jahr/.test(erg.kosten), `Stromkosten in Euro, geschätzt („${erg.kosten.slice(0, 80)}“)`);
  note(!/Bestimmtheitsmaß|Nutzungsgrad|Norm-Außentemperatur|Heizsignatur|Gradtag/.test(erg.vorn),
       "Vorn kein Fachwort; die stehen erst unter „Für Fachleute“");

  const ofen = await page.evaluate(() => { WP.ofen = true; const r = wpRechnen(); WP.ofen = false; return r.wort; });
  note(ofen === "Eher zu niedrig", `Mit Kaminofen: „${ofen}“`);

  const angebot = await page.evaluate(() => {
    document.querySelector('#wp-body [data-wp="angebot"]').click();
    const r = wpRechnen();
    const f = document.querySelector('#wp-body [data-wp-angebot="kw"]');
    f.value = String(Math.round(r.hi * 1.6)); f.dispatchEvent(new Event("input", { bubbles: true }));
    const zuGross = [...document.querySelectorAll("#wp-befunde [data-wp-befund]")].map(x => x.textContent.replace(/\s+/g, " ").trim());
    f.value = String(r.lo).replace(".", ","); f.dispatchEvent(new Event("input", { bubbles: true }));
    const passt = [...document.querySelectorAll("#wp-befunde [data-wp-befund]")].map(x => x.dataset.wpBefund);
    return { zuGross, passt, fuss: document.getElementById("wp-befunde").textContent };
  });
  note(angebot.zuGross.length === 1 && /^Frag nach/.test(angebot.zuGross[0]) && /„Aus meinem Verbrauch geschätzt/.test(angebot.zuGross[0]),
       `Zu große Wärmepumpe: „Frag nach“ mit fertiger Frage („${(angebot.zuGross[0] || "").slice(0, 70)}“)`);
  note(angebot.passt.join() === "passt", "Im Bereich: „Passt“");
  note(/Berechnen und festlegen muss das der Fachbetrieb/.test(angebot.fuss), "Unter der Prüfung: Ob ein Angebot gut ist, sagt Zählora nicht");

  const mappe = await page.evaluate(() => {
    document.getElementById("wp-title").textContent = "";
    WP.schritt = "mappe"; wpZeichnen();
    return document.querySelector("#wp-body [data-wp-papier]")?.textContent.replace(/\s+/g, " ") || "";
  });
  note(/keine Heizlastberechnung nach DIN EN 12831/.test(mappe) && /ohne Gewähr/.test(mappe) && /Fragen an Sie/.test(mappe),
       "Mappe: Hinweis in voller Länge und die Fragen");
  note(!/@|Telefon:|Straße/.test(mappe), "Mappe ohne Name, E-Mail oder Telefon");

  const laden = await page.evaluate(() => { openStore(); return !!document.querySelector('#store-body [data-karte="switchPackage"]'); });
  note(laden, "In der Kaufübersicht unter „Extra, nicht im Bündel“");
  note(!fehler.length, `Keine JavaScript-Fehler${fehler.length ? ": " + fehler.join("; ") : ""}`);
  await page.close();
}

await browser.close();
console.log(failures.length
  ? `\n${failures.length} Prüfung(en) gefallen.`
  : "\nAlle Prüfungen des Entwurfs sind durchgelaufen.");
process.exit(failures.length ? 1 : 0);

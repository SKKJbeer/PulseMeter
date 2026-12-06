#!/usr/bin/env node
/* Erzeugt das gemeinsame Zeichen für App, Website und Klick-Dummy.
 * Aufruf: node scripts/icon.mjs
 */
import { chromium } from "playwright";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";

const appIcons = "Assets.xcassets/AppIcon.appiconset";
const website = "docs/website";
const prototype = "docs/prototype/index.html";

const dark = "#1B1917";
const amber = "#E0A040";
const amberLight = "#C77A0E";

// Der Blitz ist ausgespart. So bleibt er in der getönten Fassung transparent.
function mark(color) {
  return `<defs>
    <mask id="verbrauchsblitz" maskUnits="userSpaceOnUse" x="0" y="0" width="112" height="112">
      <path fill="#fff" d="M0 0H112V112H0Z"/>
      <path fill="#000" d="M74 19L42 57H57L40 95L78 46H62Z"/>
    </mask>
  </defs>
  <g fill="${color}" mask="url(#verbrauchsblitz)">
    <path d="M36 25H92Q97 25 97 30V42H31V30Q31 25 36 25Z"/>
    <path d="M13 48H95Q100 48 100 53V64Q100 68 95 68H13Q9 68 9 64V53Q9 48 13 48Z"/>
    <path d="M18 74H83V85Q83 90 78 90H23Q18 90 18 85Z"/>
  </g>`;
}

function tile(background, color, radius) {
  return `<rect width="112" height="112" rx="${radius}" fill="${background}"/>
  <g transform="translate(5.6 5.6) scale(.9)">${mark(color)}</g>`;
}

function svg(content) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 112 112">
  ${content}
</svg>\n`;
}

// Die Kopfzeile bleibt auch in der Offline-Vorschau ohne externe Datei nutzbar.
for (const name of readdirSync(website).filter(name => name.endsWith(".html"))) {
  const file = `${website}/${name}`;
  const source = readFileSync(file, "utf8");
  const headerMark = /<svg class="marken-zeichen"[^>]*>[\s\S]*?<\/svg>/;
  if (!headerMark.test(source)) continue;
  writeFileSync(file, source.replace(headerMark, () =>
    `<svg class="marken-zeichen" viewBox="0 0 112 112" aria-hidden="true" focusable="false">${mark("currentColor")}</svg>`
  ));
}
writeFileSync(`${website}/favicon.svg`, svg(tile(dark, amber, 26)));

const prototypeSource = readFileSync(prototype, "utf8");
const prototypeMark = /<svg class="mark"[^>]*>[\s\S]*?<\/svg>/;
if (!prototypeMark.test(prototypeSource)) {
  throw new Error("App-Symbol im Klick-Dummy fehlt.");
}
writeFileSync(prototype, prototypeSource.replace(prototypeMark, () =>
  `<svg class="mark" viewBox="0 0 112 112" width="52" height="52" aria-hidden="true">
    ${tile(dark, amber, 26)}
  </svg>`
));

const browser = await chromium.launch({ executablePath: process.env.PULSE_CHROMIUM || undefined });
try {
  const page = await browser.newPage({ deviceScaleFactor: 1 });
  async function render(size, background, color, radius = 0) {
    await page.setViewportSize({ width: size, height: size });
    await page.setContent(`<!doctype html><meta charset="utf-8"><style>
      html, body { margin: 0; width: 100%; height: 100%; }
      svg { display: block; width: 100%; height: 100%; }
    </style>${svg(tile(background, color, radius))}`);
    return page.screenshot({ omitBackground: radius > 0 });
  }

  // iOS maskiert die Ecken selbst und nutzt Helligkeit für die Systemtönung.
  for (const [file, background, color] of [
    ["icon-1024.png", dark, amber],
    ["icon-1024-dark.png", "#100F0D", amber],
    ["icon-1024-tinted.png", "#000000", "#FFFFFF"]
  ]) {
    writeFileSync(`${appIcons}/${file}`, await render(1024, background, color));
  }
  writeFileSync(`${website}/apple-touch-icon.png`, await render(180, dark, amber));
  writeFileSync(`${website}/icon-512.png`, await render(512, dark, amber, 26));

  // Eine ICO-Datei kann das gerenderte PNG direkt aufnehmen.
  const favicon = await render(48, dark, amber, 26);
  const header = Buffer.alloc(22);
  header.writeUInt16LE(1, 2);
  header.writeUInt16LE(1, 4);
  header[6] = 48;
  header[7] = 48;
  header.writeUInt16LE(1, 10);
  header.writeUInt16LE(32, 12);
  header.writeUInt32LE(favicon.length, 14);
  header.writeUInt32LE(header.length, 18);
  writeFileSync(`${website}/favicon.ico`, Buffer.concat([header, favicon]));
} finally {
  await browser.close();
}

#!/usr/bin/env node
// Quita del build web las 6 fuentes variables de Lucide (LucideVariable-w100..
// w600.ttf, 3,3 MB; ~1,5 MB comprimidas) que `lucide_icons_flutter` declara en
// su pubspec y la app no usa: la app solo dibuja `LucideIcons.*` (familia
// estática `Lucide`, ya reducida por el tree-shaking). Flutter web descarga al
// arrancar todo lo que figura en FontManifest.json, así que sin este paso cada
// primera visita paga esas fuentes.
//
// Uso (tras `flutter build web`):  node scripts/trim-web-fonts.js [build/web]
// Es seguro repetirlo: si ya no hay nada que quitar, no hace nada.
'use strict';

const fs = require('node:fs');
const path = require('node:path');

const webDir = path.resolve(process.argv[2] || 'build/web');
const manifestPath = path.join(webDir, 'assets', 'FontManifest.json');
if (!fs.existsSync(manifestPath)) {
  console.error(`No existe ${manifestPath}: ejecuta antes "flutter build web".`);
  process.exit(1);
}

// «Lucide100» … «Lucide600»: la familia estática se llama solo «Lucide».
const unused = /^packages\/lucide_icons_flutter\/Lucide\d+$/;
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
let removedBytes = 0;
const kept = manifest.filter((entry) => {
  if (!unused.test(entry.family)) return true;
  for (const font of entry.fonts) {
    const file = path.join(webDir, 'assets', font.asset);
    if (fs.existsSync(file)) {
      removedBytes += fs.statSync(file).size;
      fs.rmSync(file);
    }
  }
  return false;
});

if (kept.length !== manifest.length) {
  fs.writeFileSync(manifestPath, JSON.stringify(kept));
}
console.log(
  `Fuentes variables de Lucide quitadas: ${manifest.length - kept.length} familias, ` +
    `${(removedBytes / 1024 / 1024).toFixed(1)} MB.`,
);

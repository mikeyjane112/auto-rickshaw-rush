// Render PNG exports from the SVG sources in ../sprites/.
// On-demand only: PNGs are NOT committed to the repo (the
// GitHub snapshot push carries UTF-8 text files only), so
// regenerate them locally whenever a raster is needed.
//
//   cd assets/tools
//   npm install   (once — installs @resvg/resvg-js)
//   npm run render
//
// Writes ../sprites/png/<name>.png — vehicles 480px wide,
// pickups/icons 256px, backgrounds 1200px, road tile 480px.
import { Resvg } from '@resvg/resvg-js';
import { readdirSync, readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const srcDir = join(root, 'sprites');
const outDir = join(srcDir, 'png');

function widthFor(name) {
  if (name.startsWith('bg-')) return 1200;
  if (name === 'road-tile') return 480;
  if (['coin', 'shield', 'magnet'].includes(name)) return 256;
  if (name.startsWith('icon-')) return 256;
  return 480; // vehicles, obstacles, banner
}

mkdirSync(outDir, { recursive: true });
for (const file of readdirSync(srcDir).filter((f) => f.endsWith('.svg')).sort()) {
  const name = file.replace(/\.svg$/, '');
  const svg = readFileSync(join(srcDir, file));
  const resvg = new Resvg(svg, { fitTo: { mode: 'width', value: widthFor(name) } });
  const out = join(outDir, `${name}.png`);
  writeFileSync(out, resvg.render().asPng());
  console.log('ok', out);
}

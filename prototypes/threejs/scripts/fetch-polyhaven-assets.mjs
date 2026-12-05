import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';

const root = path.resolve('public/assets/polyhaven');
const userAgent = 'GOOD-AND-EVIL-Game/0.1 (asset pipeline)';
const headers = { 'User-Agent': userAgent };
const timeout = 120_000;

async function json(url) {
  const response = await fetch(url, { headers, signal: AbortSignal.timeout(timeout) });
  if (!response.ok) throw new Error(`Poly Haven API ${response.status}: ${url}`);
  return response.json();
}
async function save(url, target, maxBytes = 80 * 1024 * 1024) {
  const response = await fetch(url, { headers, signal: AbortSignal.timeout(timeout) });
  if (!response.ok) throw new Error(`Asset download ${response.status}: ${url}`);
  const buffer = Buffer.from(await response.arrayBuffer());
  if (!buffer.length || buffer.length > maxBytes) throw new Error(`Asset size outside budget (${buffer.length} bytes): ${target}`);
  await mkdir(path.dirname(target), { recursive: true });
  await writeFile(target, buffer);
  return buffer.length;
}
function safeRelative(value) {
  let normalized = String(value).split(String.fromCharCode(92)).join('/');
  while (normalized.startsWith('/')) normalized = normalized.slice(1);
  const clean = path.posix.normalize(normalized);
  if (!clean || clean === '.' || clean.startsWith('../') || clean.includes('/../')) throw new Error(`Unsafe asset path: ${value}`);
  return clean;
}
function basenameFromUrl(url, fallback) {
  const name = path.posix.basename(new URL(url).pathname);
  return name && name !== '/' ? name : fallback;
}
async function model(id, resolution = '2k') {
  const files = await json(`https://api.polyhaven.com/files/${id}`);
  const levels = files.gltf || {};
  const selected = levels[resolution] || levels['1k'] || levels['4k'];
  const main = selected?.gltf;
  if (!main?.url) throw new Error(`No GLTF download for ${id}`);
  const folder = path.join(root, id);
  const mainName = basenameFromUrl(main.url, `${id}.gltf`);
  const total = await save(main.url, path.join(folder, mainName), 80 * 1024 * 1024);
  const dependencies = Object.entries(main.include || {});
  for (const [relative, file] of dependencies) {
    if (!file?.url) continue;
    const rel = safeRelative(relative);
    await save(file.url, path.join(folder, rel), 30 * 1024 * 1024);
  }
  const info = await json(`https://api.polyhaven.com/info/${id}`);
  await writeFile(path.join(folder, 'asset-credit.json'), JSON.stringify({
    provider: 'Poly Haven', id, name: info.name, author: info.authors,
    license: 'CC0 1.0', source: `https://polyhaven.com/a/${id}`,
    resolution, rootFile: mainName, triangleCount: info.polycount || null
  }, null, 2));
  console.log(`Downloaded model ${id}: root ${total} bytes, ${dependencies.length} dependencies`);
  return { url: `${id}/${mainName}`, source: `https://polyhaven.com/a/${id}` };
}
function findDownload(node) {
  if (!node || typeof node !== 'object') return null;
  if (typeof node.url === 'string') return node;
  for (const value of Object.values(node)) {
    const found = findDownload(value);
    if (found) return found;
  }
  return null;
}
function textureMapFile(files, mapName, resolution) {
  const aliases = {
    diff: ['diff', 'diffuse', 'albedo', 'basecolor', 'basecolour'],
    nor_gl: ['nor_gl', 'normal', 'normalgl'],
    rough: ['rough', 'roughness'],
    ao: ['ao', 'ambientocclusion']
  }[mapName] || [mapName];
  const wanted = new Set(aliases.map(value => value.toLowerCase().replace(/[^a-z0-9]/g, '')));
  const entries = Object.entries(files).filter(([key]) =>
    wanted.has(key.toLowerCase().replace(/[^a-z0-9]/g, ''))
  );
  for (const [, map] of entries) {
    const sized = map?.[resolution] || map?.['1k'] || map?.['4k'] || map;
    const file = findDownload(sized);
    if (file) return file;
  }
  return null;
}
async function texture(id, resolution = '2k') {
  const files = await json(`https://api.polyhaven.com/files/${id}`);
  const folder = path.join(root, id);
  const selected = {};
  for (const mapName of ['diff', 'nor_gl', 'rough', 'ao']) {
    const file = textureMapFile(files, mapName, resolution);
    if (!file?.url) continue;
    const extension = path.extname(new URL(file.url).pathname) || '.jpg';
    const target = `${mapName}${extension}`;
    selected[mapName] = target;
    await save(file.url, path.join(folder, target), 20 * 1024 * 1024);
  }
  if (!selected.diff || !selected.nor_gl || !selected.rough) {
    throw new Error(`Incomplete PBR texture set for ${id}: ${JSON.stringify(selected)}`);
  }
  const info = await json(`https://api.polyhaven.com/info/${id}`);
  await writeFile(path.join(folder, 'asset-credit.json'), JSON.stringify({
    provider: 'Poly Haven', id, name: info.name, author: info.authors,
    license: 'CC0 1.0', source: `https://polyhaven.com/a/${id}`,
    resolution, maps: selected
  }, null, 2));
  console.log(`Downloaded PBR texture ${id}: ${Object.keys(selected).join(', ')}`);
  return { folder: id, maps: selected, source: `https://polyhaven.com/a/${id}` };
}
async function hdri(id, resolution = '1k') {
  const files = await json(`https://api.polyhaven.com/files/${id}`);
  const hdr = files.hdri?.[resolution]?.hdr;
  if (!hdr?.url) throw new Error(`No ${resolution} HDR file for ${id}`);
  await save(hdr.url, path.join(root, `${id}_${resolution}.hdr`), 15 * 1024 * 1024);
  const info = await json(`https://api.polyhaven.com/info/${id}`);
  await writeFile(path.join(root, `${id}-credit.json`), JSON.stringify({
    provider: 'Poly Haven', id, name: info.name, author: info.authors,
    license: 'CC0 1.0', source: `https://polyhaven.com/a/${id}`, resolution
  }, null, 2));
  console.log(`Downloaded HDRI ${id} ${resolution}`);
  return `${id}_${resolution}.hdr`;
}

await mkdir(root, { recursive: true });
const models = {};
const textures = {};
for (const id of ['street_lamp_01', 'modular_urban_apartments_facade']) {
  models[id] = await model(id, '2k');
}
for (const id of ['asphalt_02', 'concrete_floor_01', 'plastered_wall_03']) {
  textures[id] = await texture(id, '2k');
}
const environment = await hdri('sunset_jhbcentral', '1k');
await writeFile(path.join(root, 'manifest.json'), JSON.stringify({
  provider: 'Poly Haven', license: 'CC0 1.0', models, textures, environment
}, null, 2));

// Licensed, rigged everyday character for the player and ambient pedestrians.
const characterPath = path.resolve('public/assets/player-casual-man.glb');
await save('https://models.vinish.dev/people/casual-man.glb', characterPath, 4 * 1024 * 1024);
await writeFile(path.resolve('public/assets/player-casual-man-credit.txt'),
  '"Casual Man" by vinish.dev — https://vinish.dev/free-3d-models/ — CC BY 4.0.');

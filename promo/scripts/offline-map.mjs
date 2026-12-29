// Films the downloaded map of a county: node scripts/offline-map.mjs FOLDER
// FOLDER holds nairobi.pmtiles, from the release maps-1. It needs Flutter and ffmpeg.
// Writes public/shots/county/<n>.jpg and adds the clip to src/shots.json.
import { execFileSync } from 'node:child_process'
import { copyFileSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const promo = fileURLToPath(new URL('..', import.meta.url)), app = path.join(promo, '../app')
const test = path.join(app, 'test/offline_map_film_test.dart'), raw = path.join(promo, 'out/county')
rmSync(raw, { recursive: true, force: true })
mkdirSync(raw, { recursive: true })
copyFileSync(path.join(promo, 'scripts/offline_map_film.dart'), test)
try {
  execFileSync('flutter', ['test', test], { cwd: app, stdio: 'inherit', env: { ...process.env, OUT: raw, MAPS: path.resolve(process.argv[2]) } })
} finally {
  rmSync(test)
}
const to = path.join(promo, 'public/shots/county')
rmSync(to, { recursive: true, force: true })
mkdirSync(to, { recursive: true })
execFileSync('ffmpeg', ['-v', 'error', '-start_number', '0', '-i', path.join(raw, '%d.png'), '-start_number', '0', '-q:v', '2', path.join(to, '%d.jpg')])
const listFile = path.join(promo, 'src/shots.json')
const list = JSON.parse(readFileSync(listFile, 'utf8'))
const frames = readdirSync(to).length
list.county = { frames: Array.from({ length: frames }, (_, i) => i), marks: { drag: { at: 1, x: 120, y: 420, w: 0, h: 0 } } }
writeFileSync(listFile, JSON.stringify(list) + '\n')
console.log(`county: ${frames} frames`)

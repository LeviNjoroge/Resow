// Writes the captions as a separate file, out/resow-tutorial.srt, with the same times as the film.
import { build } from 'esbuild'
import { mkdirSync, writeFileSync } from 'node:fs'

const made = await build({ entryPoints: ['src/timing.ts'], bundle: true, write: false, format: 'esm', loader: { '.json': 'json' } })
const { SCENES, FPS, lines } = await import(`data:text/javascript;base64,${Buffer.from(made.outputFiles[0].text).toString('base64')}`)
const time = (frame) => {
  const ms = Math.round(frame / FPS * 1000), two = (n) => String(Math.floor(n)).padStart(2, '0')
  return `${two(ms / 3600000)}:${two(ms / 60000 % 60)}:${two(ms / 1000 % 60)},${String(ms % 1000).padStart(3, '0')}`
}
const all = SCENES.flatMap((s) => lines(s, 44))
mkdirSync('out', { recursive: true })
writeFileSync('out/resow-tutorial.srt', all.map((l, i) => `${i + 1}\n${time(l.from)} --> ${time(l.to)}\n${l.text}\n`).join('\n'))
console.log(`${all.length} captions`)

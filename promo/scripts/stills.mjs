// Pictures from the film, half size: node scripts/stills.mjs [-c | -p] FRAME FRAME ... or "all" for a few from every scene.
// -c is the film with captions, and -p the film for a phone.
import { bundle } from '@remotion/bundler'
import { openBrowser, renderStill, selectComposition } from '@remotion/renderer'
import { rmSync } from 'node:fs'
import path from 'node:path'

const asked = process.argv.slice(2), id = { '-c': 'Captioned', '-p': 'Phone' }[asked[0]] ?? 'Tutorial'
if (id !== 'Tutorial') asked.shift()
const serveUrl = await bundle({ entryPoint: path.resolve('src/index.ts') })
const browserExecutable = process.env.BROWSER_PATH ?? null
const puppeteerInstance = await openBrowser('chrome', { browserExecutable })
const composition = await selectComposition({ serveUrl, id, puppeteerInstance })
const frames = asked[0] === 'all' ? Array.from({ length: Math.ceil(composition.durationInFrames / 45) }, (_, i) => i * 45 + 8) : asked.map(Number)
rmSync('out/stills', { recursive: true, force: true })
for (const frame of frames)
  await renderStill({ serveUrl, composition, frame, puppeteerInstance, scale: 0.5, imageFormat: 'jpeg', output: path.resolve(`out/stills/${String(frame).padStart(4, '0')}.jpg`) })
console.log(`${frames.length} stills of ${composition.durationInFrames} frames`)
await puppeteerInstance.close({ silent: true })
process.exit()

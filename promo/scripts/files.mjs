// Brings in what belongs to other folders, so that nothing is copied by hand: the logo and the font.
import { copyFile, mkdir } from 'node:fs/promises'
const root = new URL('../../', import.meta.url), to = new URL('../public/', import.meta.url)
await mkdir(to, { recursive: true })
for (const from of ['brand/resow-logo.svg', 'brand/resow-logo-on-dark.svg', 'brand/resow-mark.svg', 'brand/resow-mark-on-dark.svg', 'app/assets/fonts/Inter.ttf'])
  await copyFile(new URL(from, root), new URL(from.split('/').pop(), to))

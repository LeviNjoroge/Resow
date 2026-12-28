// Serves the built web app the way the real host does: node scripts/serve.mjs FOLDER PORT
import { createServer } from 'node:http'
import { createReadStream, existsSync, statSync } from 'node:fs'
import path from 'node:path'

const types = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json',
  '.svg': 'image/svg+xml', '.png': 'image/png', '.ttf': 'font/ttf', '.woff2': 'font/woff2',
}
export const serve = (folder, port) => new Promise((ready) => {
  const root = path.resolve(folder)
  const server = createServer((ask, answer) => {
    let file = path.join(root, decodeURIComponent(ask.url.split('?')[0]))
    if (!file.startsWith(root)) return answer.writeHead(403).end()
    if (!existsSync(file) || statSync(file).isDirectory()) file = path.join(root, 'index.html')
    answer.writeHead(200, {
      'content-type': types[path.extname(file)] ?? 'application/octet-stream', 'cache-control': 'no-cache',
      'cross-origin-opener-policy': 'same-origin', 'cross-origin-embedder-policy': 'require-corp', 'referrer-policy': 'strict-origin',
    })
    createReadStream(file).pipe(answer)
  }).listen(port, '127.0.0.1', () => ready(server))
})
if (import.meta.filename === process.argv[1]) await serve(process.argv[2], +process.argv[3])

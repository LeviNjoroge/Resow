// Films the real app, with invented people, one frame at a time. The page's clock stands still between frames, so
// every movement is recorded at a true 30 frames a second however slow the computer is.
//
//   node scripts/capture.mjs            everything
//   node scripts/capture.mjs app|site   one part
//
// Needs the trial build of the app in ../app/build/web (see README.md) and Playwright with its Chromium.
// Nothing is sent to Resow's server: that build has an address that leads nowhere, and calls to it are answered here.
// Writes public/shots/<clip>/<n>.jpg and src/shots.json.
import { createRequire } from 'node:module'
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { serve } from './serve.mjs'

const { chromium } = createRequire(process.env.PLAYWRIGHT ?? import.meta.url)('playwright')
const shots = new URL('../public/shots/', import.meta.url)
const listFile = new URL('../src/shots.json', import.meta.url)
const part = process.argv[2]
const list = existsSync(listFile) ? JSON.parse(readFileSync(listFile, 'utf8')) : {}
const PORT = 8141, APP = `http://localhost:${PORT}/`
const SITE = process.env.SITE ?? 'https://resow.lensor.tech/'
const FRAME = 1000 / 30
const real = (ms) => new Promise((done) => setTimeout(done, ms))

const server = await serve(fileURLToPath(new URL('../../app/build/web', import.meta.url)), PORT)
const proxy = process.env.HTTPS_PROXY && { server: process.env.HTTPS_PROXY, bypass: 'localhost,127.0.0.1' }
const browser = await chromium.launch({ proxy })
const phone = {
  viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true, colorScheme: 'light',
  locale: 'en-KE', timezoneId: 'Africa/Nairobi', permissions: ['geolocation', 'notifications'],
  geolocation: { latitude: -1.29648, longitude: 36.79627, accuracy: 8 },
}

/** Keeps the frames of one clip, each different picture once. */
function clip(name) {
  const folder = new URL(`${name}/`, shots)
  rmSync(folder, { recursive: true, force: true })
  mkdirSync(folder, { recursive: true })
  const info = { frames: [], marks: {} }
  let last, kept = -1
  return {
    info,
    async frame(page) {
      const picture = await page.screenshot({ type: 'jpeg', quality: 93 })
      if (!last || !picture.equals(last)) writeFileSync(new URL(`${++kept}.jpg`, folder), picture)
      last = picture
      info.frames.push(kept)
    },
    done() {
      list[name] = info
      writeFileSync(listFile, JSON.stringify(list) + '\n')
      console.log(`${name}: ${info.frames.length} frames, ${kept + 1} pictures`)
    },
  }
}

async function film(page) {
  const wait = async (ms) => { // lets the app's own time pass, in step with real work such as the database
    for (let t = 0; t < ms; t += FRAME) { await page.clock.runFor(FRAME); await real(6) }
    await real(60)
  }
  const find = (name, box) => box
    ? page.getByRole('textbox', { name }).last()
    : page.locator('flt-semantics').filter({ hasText: name }).or(page.getByRole('button', { name })).or(page.getByRole('checkbox', { name })).last()
  const words = (name) => name instanceof RegExp ? name : new RegExp(`^${name}$`)
  const box = async (name, isBox) => {
    const b = await find(words(name), isBox).boundingBox({ timeout: 8000 })
    return [b.x, b.y, b.width, b.height].map((v) => Math.round(v))
  }
  const tap = async (name, after = 900, isBox) => {
    await find(words(name), isBox).click({ force: true, timeout: 8000 })
    await wait(after)
  }
  let now
  const roll = async (frames) => {
    for (let i = 0; i < frames; i++) { await page.clock.runFor(FRAME); await real(45); await now.frame(page) }
  }
  return {
    wait, tap, box, find: (n) => find(words(n)), roll,
    start(name) { now = clip(name) },
    /** Notes where something is, and on which frame, for the finger and the ring in the film. */
    async mark(key, name, isBox) {
      const [x, y, w, h] = Array.isArray(name) ? name : await box(name, isBox)
      now.info.marks[key] = { at: now.info.frames.length, x, y, w, h }
    },
    async press(key, name, frames, isBox) {
      await this.mark(key, name, isBox)
      await find(words(name), isBox).click({ force: true, timeout: 8000 })
      await roll(frames)
    },
    /** Types at an even, quick pace. */
    async type(text, each = 1) {
      for (const letter of text) { await page.keyboard.type(letter); await roll(each) }
    },
    stop() { now.done() },
    async has(name) { return (await find(words(name)).count()) > 0 },
  }
}

const problems = []
process.on('uncaughtException', async (error) => { // shows what was on the screen when something was not found
  console.error(String(error).slice(0, 400))
  for (const page of browser.contexts().flatMap((c) => c.pages())) {
    await page.screenshot({ path: fileURLToPath(new URL('../out/problem.png', import.meta.url)) })
    console.error(await page.evaluate(() => [...document.querySelectorAll('flt-semantics,input,textarea')]
      .map((e) => e.getAttribute('aria-label') || (!e.querySelector('flt-semantics') ? e.innerText : '')).filter(Boolean)))
  }
  process.exit(1)
})
async function open(context) {
  const page = await context.newPage()
  page.on('pageerror', (e) => problems.push(e.message))
  return page
}

async function wake(page) {
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 })
  await real(1500)
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click())
  await real(500)
}

if (part !== 'site') {
  const context = await browser.newContext(phone)
  // A headless browser has no push service. This stands in for it, so that "Turn on" does what it does on a phone.
  await context.addInitScript(() => {
    const letters = (n) => new Uint8Array(n).fill(7).buffer
    const one = { endpoint: 'https://push.invalid/1', getKey: (k) => letters(k === 'auth' ? 16 : 65), unsubscribe: async () => true }
    let on = null
    PushManager.prototype.getSubscription = async () => on
    PushManager.prototype.subscribe = async () => (on = one)
    let allowed = 'default'
    Object.defineProperty(Notification, 'permission', { get: () => allowed })
    Notification.requestPermission = async () => (allowed = 'granted')
  })
  await context.route('http://localhost:9/**', (route) => route.fulfill({
    status: route.request().method() === 'OPTIONS' ? 200 : 204,
    headers: { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*' },
  }))
  const page = await open(context)
  await page.clock.install({ time: new Date('2027-01-09T14:30:00+03:00') })
  await page.goto(APP)
  await wake(page)
  const f = await film(page)
  const finger = await context.newCDPSession(page)
  const touch = (type, x, y) => finger.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y }] })
  /** A slow drag that rests before it lets go, so that nothing runs on by itself. */
  const drag = async (x, y, right, down, frames) => {
    await touch('touchStart', x, y)
    for (let i = 1; i <= frames; i++) {
      const k = i / frames, e = k * k * (3 - 2 * k)
      await touch('touchMove', x + right * e, y + down * e)
      await f.roll(1)
    }
    await f.roll(4)
    await touch('touchEnd')
  }
  await page.clock.pauseAt(new Date('2027-01-09T14:40:00+03:00'))
  await f.wait(500)
  await f.tap('Not now')

  await f.tap('Start')
  await f.wait(5000)
  for (let i = 0; i < 3 && await f.has('Not now'); i++) await f.tap('Not now')

  f.start('add')
  await f.roll(12)
  await f.press('studies', 'Studies', 26)
  await f.press('add', 'Add study', 22)
  await f.press('name', /Name/, 12, true)
  await real(400)
  await f.type('Anna the tailor')
  await f.roll(20)
  await f.mark('location', /^Location/)
  f.stop()

  f.start('pin')
  await f.roll(3)
  await f.press('location', /^Location/, 1)
  await f.wait(4500)
  await real(4000)
  await f.wait(300)
  await f.roll(14)
  // A slow drag of the map, then a rest.
  await f.mark('drag', [195, 380, 0, 0])
  await drag(195, 380, 46, 58, 26)
  await f.roll(14)
  await real(2500)
  await f.roll(10)
  await f.press('save', 'Add location', 24)
  await f.mark('done', /^Location/)
  await f.roll(6)
  await f.press('keep', 'Save', 26)
  f.stop()
  await f.wait(1500)

  // Saving a place asks about the map of its county. Only on Android: dev/trial.dart lets the browser ask too.
  f.start('maps')
  await f.roll(12)
  await f.press('download', 'Download', 110)
  f.stop()
  await f.wait(3500)

  await f.tap(/^Anna the tailor/)
  f.start('plan')
  await f.roll(12)
  await f.press('plan', 'Plan a visit', 24)
  await f.press('day', /17/, 14)
  await f.press('time', /^Time/, 20)
  await f.press('hour', '3:00 pm', 18)
  await f.mark('remind', /^Remind me/)
  await f.roll(14)
  await f.press('save', 'Save', 34)
  await f.press('on', 'Turn on', 40)
  f.stop()
  await f.wait(3500)
  if (await f.has('Back to Studies')) await f.tap('Back to Studies')

  await f.tap(/^Joseph Kamau/)
  f.start('study')
  await f.roll(12)
  await f.press('lesson', 'Lesson', 24)
  await f.press('field', /^Lesson/, 6, true)
  await real(400)
  await page.keyboard.press('Control+A')
  await f.roll(4)
  await f.type('9, from question 1', 2)
  await f.roll(8)
  await f.press('save', 'Save', 34)
  f.stop()
  await f.wait(3500)
  await f.tap('Back to Studies')

  await f.tap(/^Mary Wanjiru/)
  f.start('share')
  await f.roll(10)
  await f.press('menu', /More choices for/, 20)
  await f.press('over', /^Hand over/, 24)
  await f.press('friend', /^Friend/, 8, true)
  await real(400)
  await f.type('Daniel', 2)
  await f.roll(6)
  await f.press('you', /^Your name/, 8, true)
  await real(400)
  await f.type('Sarah', 2)
  await f.roll(4)
  await f.mark('down', [195, 560, 0, 0])
  await drag(195, 560, 0, -420, 18)
  await f.roll(4)
  await f.press('agreed', /agreed that I can share/, 14)
  await f.mark('make', 'Create link')
  await f.roll(10)
  f.stop() // The button is never pressed, so nothing is sent.
  await f.tap('Close')
  await f.wait(600)
  if (await f.has('Back to Studies')) await f.tap('Back to Studies')

  f.start('backup')
  await f.roll(8)
  await f.press('more', 'More', 24)
  await f.press('open', /^Back up/, 26)
  await f.press('first', /^Passphrase/, 8, true)
  await real(400)
  await f.type('seven green gates')
  await f.press('second', /^Type it again/, 8, true)
  await real(400)
  await f.type('seven green gates')
  await f.roll(8)
  await f.press('go', 'Continue', 20)
  await f.wait(3000)
  await real(12000)
  await f.wait(2000)
  await f.roll(10)
  await f.mark('save', 'Save file')
  f.stop()
  await f.tap(/^Back to More|Close/)

  // The day of the visit.
  await page.clock.setSystemTime(new Date('2027-01-17T15:40:00+03:00'))
  await page.reload()
  await wake(page)
  await f.wait(4000)
  for (let i = 0; i < 3 && await f.has('Not now'); i++) await f.tap('Not now')
  await f.tap('Studies')
  await f.tap(/^Anna the tailor/)
  f.start('log')
  await f.roll(12)
  await f.press('log', 'Log visit', 24)
  await f.press('talked', /What you talked about/, 8, true)
  await real(400)
  await f.type('Her son starts school on Monday.')
  await f.roll(8)
  await f.press('next', /For next time/, 8, true)
  await real(400)
  await f.type('Ask how his first day went.')
  await f.roll(10)
  await f.press('items', /^Left or shown/, 22)
  await f.press('title', /^Add a title/, 6, true)
  await real(400)
  await f.type('Tract about families', 1)
  await f.press('add', 'Add', 14)
  await f.press('back', 'Back', 22)
  await f.press('save', 'Save', 40)
  f.stop()
  await context.close()
}

if (part !== 'app') {
  const context = await browser.newContext({
    ...phone,
    userAgent: 'Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Mobile Safari/537.36',
    reducedMotion: 'reduce',
  })
  const page = await open(context)
  const still = async (name, marks) => {
    await page.evaluate(() => document.fonts.ready)
    await real(900)
    const one = clip(name)
    await one.frame(page)
    for (const [key, place] of Object.entries(marks)) {
      const b = await place.boundingBox()
      one.info.marks[key] = { at: 0, x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.width), h: Math.round(b.height) }
    }
    one.done()
  }
  await page.goto(SITE)
  await still('site', { install: page.locator('.hero a.button.big') })
  await page.locator('.hero a.button.big').click()
  await page.waitForURL(/install/)
  await still('site-android', { download: page.locator('#android a.button').first(), other: page.locator('nav.devices a').nth(1) })
  await page.locator('nav.devices a').nth(1).click()
  await still('site-other', { open: page.locator('#iphone a.button').first() })
  await context.close()
}

console.log('problems', problems)
await browser.close()
server.close()

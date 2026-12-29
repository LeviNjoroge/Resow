import React from 'react'
import { AbsoluteFill, Img, interpolate, staticFile, useCurrentFrame } from 'remotion'
import { C, clamp, type Drag, FONT, inOut, type Look, type Mark, mark, move, out, Phone, type Play, Rise, shade, type Touch, Up } from './kit'
import { cue, type Key, scene } from './timing'

/* ================= 1 and 2: the notebook, then the name ================= */

/** Handwriting nobody can read: loops like joined letters, one stroke for each word of a line. */
const scribble = (row: number) => {
  const words: string[] = []
  let x = 0, n = row * 7 + 3
  const next = () => (n = (n * 73 + 41) % 101) / 101
  const width = [430, 370, 440, 300, 410, 210][row]
  while (x < width) {
    const letters = 2 + Math.floor(next() * 5)
    let d = `M${x} 0`, w = 0
    for (let i = 0; i < letters; i++) {
      const tall = next() > 0.76, h = tall ? 42 + next() * 8 : 17 + next() * 6, step = 15 + next() * 4
      // Up to the top of the loop, over it, and down to the line again.
      d += ` c${step * 0.75} 0 ${step * 1.05} ${-h * 0.9} ${step * 0.5} ${-h} c${-step * 0.5} ${tall ? 2 : 0} ${-step * 0.42} ${h} ${step * 0.5} ${h}`
      w += step
    }
    if (x + w > 452) break
    words.push(`${d} q6 0 11 -6`)
    x += w + 32
  }
  return words
}
const ROWS = [0, 1, 2, 3, 4, 5].map(scribble)

export const Notebook: React.FC<{ at: number; fade: number; left?: number; top?: number; scale?: number }> = ({ at, fade, left = 1130, top = 190, scale }) => {
  const f = useCurrentFrame()
  const p = move(f, at, 30)
  return (
    <div style={{ position: 'absolute', left, top, width: 580, height: 700, opacity: Math.min(1, p * 1.6), transform: `translateY(${(1 - p) * 160}px) rotate(${4 - p * 1.5}deg)${scale ? ` scale(${scale})` : ''}` }}>
      <div style={{ position: 'absolute', inset: 0, borderRadius: 22, background: C.surface, boxShadow: `${shade(50, 90, 0.28)}, ${shade(10, 24, 0.12)}` }} />
      {[0, 1, 2, 3, 4, 5, 6, 7, 8].map((i) => (
        <React.Fragment key={i}>
          <div style={{ position: 'absolute', left: 62 + i * 54, top: -16, width: 10, height: 44, borderRadius: 9, background: C.sprout }} />
          <div style={{ position: 'absolute', left: 58 + i * 54, top: 22, width: 18, height: 18, borderRadius: 9, background: C.tint }} />
        </React.Fragment>
      ))}
      <svg style={{ position: 'absolute', left: 64, top: 100 }} width="460" height="560" overflow="visible">
        {ROWS.map((words, row) => words.map((d, i) => {
          const drawn = move(f, at + 16 + row * 9 + i * 3, 12, 0, 1, inOut)
          const gone = move(f, fade + row * 7 + i * 4, 26, 0, 1, inOut)
          return <path key={`${row}-${i}`} d={d} transform={`translate(0 ${80 + row * 88 - gone * 14})`} fill="none" stroke={C.ink} strokeWidth="3.6" strokeLinecap="round" strokeLinejoin="round" pathLength={1} strokeDasharray={`${drawn} 1.2`} opacity={drawn > 0 ? 0.82 * (1 - gone) : 0} />
        }))}
        {ROWS.map((_, row) => <line key={row} x1="0" x2="452" y1={82 + row * 88} y2={82 + row * 88} stroke={C.line} strokeWidth="2.5" />)}
      </svg>
    </div>
  )
}

export const Opening: React.FC = () => {
  const f = useCurrentFrame()
  const brand = scene('brand'), end = brand.from + brand.length
  const book = cue('hook', 'taking'), evening = cue('hook', 'evening')
  const dark = move(f, evening - 10, 40, 0, 1, inOut)
  // The dusk sinks away behind the hill, and the name is there in the light.
  const sink = move(f, brand.from - 12, 34, 0, 1, inOut)
  const people = cue('brand', 'people')
  const lift = move(f, cue('brand', 'free') - 14, 26, 0, 1, inOut)
  const facts: [string, number][] = [['Free', cue('brand', 'free')], ['No account', cue('brand', 'no')], ['Notes stay on your device', cue('brand', 'notes')]]
  const leave = end - 9
  return (
    <AbsoluteFill>
      {f >= brand.from - 14 && (
        <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', opacity: move(f, leave, 9, 1, 0) }}>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', transform: `translateY(${-40 - lift * 80}px)` }}>
            {/* The mark grows out of its mound, then the name follows. */}
            <div style={{ position: 'relative', width: 808, height: 256 }}>
              <div style={{ position: 'absolute', inset: 0, overflow: 'hidden', width: 256, clipPath: `inset(${move(f, brand.from + 2, 30, 100, 0, inOut)}% 0 0 0)` }}>
                <Img src={staticFile('resow-logo.svg')} style={{ width: 808, height: 256, maxWidth: 'none' }} />
              </div>
              <div style={{ position: 'absolute', left: 256, top: 0, width: 552, height: 256, overflow: 'hidden', opacity: move(f, brand.from + 18, 20), transform: `translateX(${move(f, brand.from + 18, 24, -24, 0)}px)` }}>
                <Img src={staticFile('resow-logo.svg')} style={{ position: 'absolute', left: -256, width: 808, height: 256, maxWidth: 'none' }} />
              </div>
            </div>
            <Rise text="Remember the people you visit" at={cue('brand', 'remember') - 4} size={78} weight={600} gap={Math.max(3, Math.round((people - cue('brand', 'remember')) / 4))} style={{ marginTop: 24 }} />
          </div>
          <div style={{ position: 'absolute', top: 742, display: 'flex', gap: 24 }}>
            {facts.map(([words, at]) => (
              <Up key={words} at={at - 3}>
                <div style={{ fontFamily: FONT, fontWeight: 600, fontSize: 40, color: C.accent, background: C.surface, borderRadius: 99, padding: '18px 38px', whiteSpace: 'nowrap', boxShadow: shade(14, 34, 0.12) }}>{words}</div>
              </Up>
            ))}
          </div>
        </AbsoluteFill>
      )}
      {f < brand.from + 24 && (
        <AbsoluteFill style={{ transform: `translateY(${sink * 1360}px)` }}>
          {/* Above the edge, and seen only as it goes down. */}
          <svg style={{ position: 'absolute', left: -200, top: -248, width: 2520, height: 250 }} viewBox="0 0 1440 140" preserveAspectRatio="none"><path fill={C.deep} d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
          <AbsoluteFill style={{ background: C.ground }} />
          <svg style={{ position: 'absolute', left: -200, bottom: -2, width: 2520, height: 250 }} viewBox="0 0 1440 140" preserveAspectRatio="none"><path fill={C.tint} d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
          <AbsoluteFill style={{ opacity: dark, background: C.deep }} />
          <div style={{ position: 'absolute', left: 130, top: 0, width: 920, height: 1080, display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
            <Rise text="A good talk at the door" at={6} until={book - 9} size={124} />
            <Rise text="A notebook feels awkward" at={book + 2} until={evening - 12} size={124} />
            <Rise text="By evening, the details slip away" at={evening - 2} size={124} gap={7} color={C.onDark} />
          </div>
          <Notebook at={book} fade={cue('hook', 'details') - 20} />
        </AbsoluteFill>
      )}
    </AbsoluteFill>
  )
}

/* ================= 3 to 10: the steps, on one phone ================= */

const LEFT = 130
export const STEPS: [Key, string, string][] = [
  ['get', 'Get Resow', ''],
  ['add', 'Add someone', 'Only a name is needed.'],
  ['pin', 'Save the place', 'So you can find it again.'],
  ['maps', 'Keep the map', ''],
  ['plan', 'Plan a visit', ''],
  ['log', 'Log the visit', 'Say goodbye first. Write it down after.'],
  ['study', 'Keep the lesson', 'Pick up where you stopped.'],
  ['share', 'Let a friend visit', ''],
  ['backup', 'Make a backup', ''],
]

export const Card: React.FC<{ children: React.ReactNode; style?: React.CSSProperties }> = ({ children, style }) => (
  <div style={{ fontFamily: FONT, background: C.surface, borderRadius: 30, boxShadow: `${shade(22, 50, 0.16)}, ${shade(3, 10, 0.07)}`, ...style }}>{children}</div>
)

export const Notice: React.FC<{ when: string; line: string; width?: number }> = ({ when, line, width = 800 }) => (
  <Card style={{ width, padding: '26px 32px', display: 'flex', gap: 26, alignItems: 'center' }}>
    <div style={{ width: 84, height: 84, borderRadius: 22, background: C.tint, flex: 'none', display: 'grid', placeItems: 'center' }}><Img src={staticFile('resow-mark.svg')} style={{ width: 62, height: 62 }} /></div>
    <div style={{ flex: 1 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 27, fontWeight: 500, color: C.soft }}><span>Resow</span><span>{when}</span></div>
      <div style={{ fontSize: 36, fontWeight: 600, letterSpacing: '-0.012em', color: C.ink, marginTop: 4 }}>You have a visit planned</div>
      <div style={{ fontSize: 32, fontWeight: 500, color: C.soft, marginTop: 2 }}>{line}</div>
    </div>
  </Card>
)

/** The short lines that join the headline as they are said. */
export const FACTS: Partial<Record<Key, [text: string, at: number][]>> = {
  get: [['Android: download the app', cue('get', 'android') - 3], ['Other devices: use the web app', cue('get', 'other') - 3]],
  maps: [['On Android', cue('maps', 'android') - 3], ['See it without internet', cue('maps', 'even') - 3]],
  share: [['Ask the person first', cue('share', 'ask') - 3], ['What you share is encrypted', cue('share', 'encrypted') - 3], ['The link works once', cue('share', 'works') - 3]],
  backup: [['Choose a passphrase', cue('backup', 'choose') - 3], ['Keep it safe. We can’t reset it.', cue('backup', 'keep') - 3]],
}
export const NOTICES = [
  { when: 'Saturday, 3:00 pm', line: 'Tomorrow, 3:00 pm', at: cue('plan', 'day', 1) - 6 },
  { when: 'Sunday, 2:00 pm', line: 'Today, 3:00 pm', at: cue('plan', 'hour') - 6 },
]

const Fact: React.FC<{ children: string }> = ({ children }) => (
  <div style={{ fontFamily: FONT, fontSize: 46, fontWeight: 600, letterSpacing: '-0.012em', color: C.accent, whiteSpace: 'nowrap' }}>{children}</div>
)

/** The address, typed as it is said. */
export const Address: React.FC<{ style?: React.CSSProperties }> = ({ style }) => {
  const f = useCurrentFrame()
  const typed = 'resow.lensor.tech', from = cue('get', 'resow.lensor.tech')
  const n = Math.round(interpolate(f, [from, from + 44], [0, typed.length], clamp))
  return (
    <Card style={{ width: 780, borderRadius: 99, padding: '30px 48px', fontSize: 58, fontWeight: 600, letterSpacing: '-0.012em', color: C.ink, whiteSpace: 'nowrap', height: 130, boxSizing: 'border-box', ...style }}>
      {typed.slice(0, n)}<span style={{ display: 'inline-block', width: 4, height: 56, marginLeft: 5, verticalAlign: '-9px', background: C.accent, opacity: n < typed.length || Math.floor(f / 16) % 2 ? 1 : 0 }} />
    </Card>
  )
}

/** What stands under the headline, for the steps that show more than one line there. */
const Beside: React.FC<{ name: Key; until: number }> = ({ name, until }) => (
  <>
    {name === 'get' && (
      <>
        <Up at={scene('get').from + 8} until={until}><Address /></Up>
        <div style={{ height: 52 }} />
      </>
    )}
    {name === 'plan' && NOTICES.map(({ at, ...notice }, i) => (
      <React.Fragment key={at}>
        {i > 0 && <div style={{ height: 26 }} />}
        <Up at={at} until={until}><Notice {...notice} /></Up>
      </React.Fragment>
    ))}
    {FACTS[name]?.map(([text, at], i) => (
      <React.Fragment key={text}>
        {i > 0 && <div style={{ height: 24 }} />}
        <Up at={at} until={until}><Fact>{text}</Fact></Up>
      </React.Fragment>
    ))}
  </>
)

const centreOf = (clip: string, name: string) => { const m = mark(clip, name); return { x: m.x + m.w / 2, y: m.y + m.h / 2 } }
const starts = (key: Key) => scene(key).from - 4

/** What happens on the phone: its screens, the taps and the rings. The wide and the upright film share it. */
export function story() {
  const m = (clip: string, name: string) => mark(clip, name).at

  /* When each tap lands: [clip, mark, frame of the film]. The finger follows the voice. */
  const taps: Record<string, [string, number][]> = {
    add: [['studies', cue('add', 'studies') - 4], ['add', cue('add', 'add', 1) + 8], ['name', cue('add', 'type') - 6]],
    pin: [['location', cue('pin', 'location') + 2], ['save', cue('pin', 'save') - 10], ['keep', cue('pin', 'save') + 20]],
    maps: [['download', cue('maps', 'download') - 2]],
    plan: [['plan', cue('plan', 'plan') + 8], ['day', cue('plan', 'day') - 7], ['time', cue('plan', 'time') - 8], ['hour', cue('plan', 'time') + 12], ['save', cue('plan', 'turn') + 2], ['on', cue('plan', 'turn') + 36]],
    log: [['log', cue('log', 'log') + 4], ['talked', cue('log', 'write') - 4], ['next', cue('log', 'start') - 12], ['items', cue('log', 'add') - 12], ['title', cue('log', 'add') + 4], ['add', cue('log', 'left') - 4], ['back', cue('log', 'showed') + 3], ['save', cue('log', 'it') - 17]],
    study: [['lesson', cue('study', 'write') - 18], ['field', cue('study', 'lesson') - 8], ['save', cue('study', 'know') - 8]],
    share: [['menu', cue('share', 'friend') - 18], ['over', cue('share', 'visit') - 14], ['friend', cue('share', 'visit') + 10], ['you', cue('share', 'ask') - 14], ['down', cue('share', 'ask') + 9], ['agreed', cue('share', 'first') + 14]],
    backup: [['more', cue('backup', 'open') - 6], ['open', cue('backup', 'back') + 2], ['first', cue('backup', 'choose') - 1], ['second', cue('backup', 'passphrase') + 16], ['go', cue('backup', 'passphrase') + 49]],
  }
  const clocks: Record<string, string> = { add: '2:40', pin: '2:41', maps: '2:41', plan: '2:42', log: '3:40', study: '4:05', share: '4:20', backup: '4:30' }
  const film = (clip: Key): Play => ({
    clip, at: starts(clip), clock: clocks[clip],
    beats: [[starts(clip), 0], ...taps[clip].map(([name, at]): [number, number] => [at, m(clip, name)])],
  })

  const drag = { from: cue('pin', 'move') - 2, to: Math.min(cue('pin', 'move') + 52, cue('pin', 'save') - 14) }
  const pin = film('pin')
  pin.beats!.splice(2, 0, [drag.from - 1, m('pin', 'drag') - 1], [drag.from, m('pin', 'drag')])
  pin.map = [m('pin', 'location') + 1, m('pin', 'save') + 6]

  // The downloaded map, moved by a finger.
  const county: Play = { clip: 'county', at: cue('maps', 'county') + 14, clock: '2:41', beats: [[cue('maps', 'county') + 14, 0], [cue('maps', 'even') - 8, 1]], map: [0, 999] }

  const site: Play[] = [
    { clip: 'site', at: scene('get').from - 20, clock: '9:10' },
    { clip: 'site-android', at: cue('get', 'install') + 8, clock: '9:10' },
    { clip: 'site-other', at: cue('get', 'other') + 12, clock: '9:10' },
  ]
  const plays = [...site, film('add'), pin, film('maps'), county, film('plan'), film('log'), film('study'), film('share'), film('backup')]

  const touches: Touch[] = [
    { at: cue('get', 'install') + 4, ...centreOf('site', 'install') },
    { at: cue('get', 'other') + 8, ...centreOf('site-android', 'other') },
    ...Object.entries(taps).flatMap(([clip, list]) => list.filter(([name]) => name !== 'down').map(([name, at]) => ({ at, ...centreOf(clip, name), ...(name === 'agreed' && { x: 35, y: mark(clip, name).y + 26 }) }))), // The tick box is at the left of its row.
  ]
  const ring = (clip: string, name: string, at: number, until: number, grow = 6): Mark => {
    const { x, y, w, h } = mark(clip, name)
    return { at, until, x: x - grow, y: y - grow, w: w + grow * 2, h: h + grow * 2 }
  }
  const rings: Mark[] = [
    ring('site-android', 'download', cue('get', 'download') - 4, cue('get', 'other') - 6),
    ring('site-other', 'open', cue('get', 'web') - 2, scene('add').from - 12),
    // The next visit and what to start with, on the person's page.
    { at: cue('log', 'waiting') - 4, until: scene('study').from - 12, x: 10, y: 182, w: 282, h: 68 },
    ring('share', 'make', cue('share', 'make') - 2, cue('share', 'encrypted') + 30),
  ]

  return { plays, touches, rings, drags: [
    { ...drag, at: [mark('pin', 'drag').x, mark('pin', 'drag').y], by: [46, 58] },
    { from: cue('maps', 'even') - 8, to: cue('maps', 'even') + 37, at: [mark('county', 'drag').x, mark('county', 'drag').y], by: [60, 110] },
  ] as Drag[] }
}

export const Steps: React.FC = () => {
  const f = useCurrentFrame()
  /* How close the phone is, and which part of the screen it shows. */
  const looks: Look[] = [
    { at: 0, zoom: 1.07, y: 422 },
    { at: cue('get', 'install') - 34, zoom: 1.4, y: 330 },
    { at: scene('add').from - 14, zoom: 1.07, y: 422 },
    { at: cue('add', 'type') - 14, zoom: 1.5, y: 180 },
    { at: cue('pin', 'map') - 6, zoom: 1.1, y: 422 },
    { at: scene('maps').from - 10, zoom: 1.3, y: 700 },
    { at: cue('maps', 'county') + 4, zoom: 1.2, y: 340 },
    { at: scene('plan').from - 10, zoom: 1.3, y: 240 },
    { at: cue('plan', 'turn') - 34, zoom: 1.3, y: 700 },
    { at: cue('plan', 'hear') + 4, zoom: 1.4, y: 240 },
    { at: scene('log').from - 14, zoom: 1.4, y: 240 },
    { at: cue('log', 'next') + 10, zoom: 1.4, y: 300 },
    { at: cue('log', 'it') - 12, zoom: 1.4, y: 240 },
    { at: scene('study').from - 14, zoom: 1.4, y: 200 },
    { at: scene('share').from - 14, zoom: 1.1, y: 422 },
    { at: cue('share', 'visit') + 30, zoom: 1.4, y: 640 },
    { at: scene('backup').from - 14, zoom: 1.07, y: 422 },
    { at: cue('backup', 'choose') - 14, zoom: 1.4, y: 240 },
  ]

  const from = scene('get').from
  const enter = move(f, from - 4, 34)
  return (
    <AbsoluteFill>
      {STEPS.map(([key, title, line], i) => {
        const s = scene(key), until = s.from + s.length - 9
        if (f < s.from - 2 || f > until + 10) return null
        return (
          <div key={key} style={{ position: 'absolute', left: LEFT, top: 0, width: 900, height: 1010, display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
            <Up at={s.from} until={until} by={14} style={{ fontFamily: FONT, fontWeight: 600, fontSize: 38, color: C.accent, marginBottom: 14 }}>Step {i + 1}</Up>
            <Rise text={title} at={s.from + 3} until={until} size={118} />
            {line && <Up at={s.from + 16} until={until} style={{ fontFamily: FONT, fontWeight: 500, fontSize: 48, lineHeight: 1.3, letterSpacing: '-0.01em', color: C.soft, marginTop: 34 }}>{line}</Up>}
            {!line && <div style={{ height: 52 }} />}
            <Beside name={key} until={until} />
          </div>
        )
      })}
      <div style={{ position: 'absolute', inset: 0, opacity: Math.min(1, enter * 1.5), transform: `translateY(${(1 - enter) * 320}px)` }}>
        <Phone {...story()} looks={looks} centre={1420} />
      </div>
    </AbsoluteFill>
  )
}

/* ================= 11: the name and the address ================= */

export const Closing: React.FC = () => {
  const f = useCurrentFrame()
  const s = scene('cta')
  // The deep green rises like the hill, and covers the phone.
  const up = move(f, s.from - 2, 30, 0, 1, inOut)
  const eased = Array.from({ length: 9 }, (_, i) => { const x = i / 8, k = x * x * (3 - 2 * x); return `rgba(27,52,28,${k.toFixed(3)}) ${Math.round(x * 100)}%` }).join(',')
  return (
    <AbsoluteFill>
      <div style={{ position: 'absolute', left: 0, right: 0, top: (1 - up) * 1330 - 250, height: 1330 }}>
        <svg style={{ position: 'absolute', left: -200, top: 0, width: 2520, height: 252 }} viewBox="0 0 1440 140" preserveAspectRatio="none"><path fill={C.accent} d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
        <div style={{ position: 'absolute', left: 0, right: 0, top: 250, bottom: 0, background: `linear-gradient(180deg, ${eased}), ${C.accent}` }} />
      </div>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', transform: 'translateY(-30px)' }}>
          <Up at={s.from + 12}><Img src={staticFile('resow-logo-on-dark.svg')} style={{ width: 720, height: 228 }} /></Up>
          <Rise text="Remember the people you visit" at={cue('cta', 'remember') - 3} size={76} weight={600} color={C.onDark} gap={5} style={{ marginTop: 20 }} />
          <Up at={cue('cta', 'start') - 3} style={{ marginTop: 74 }}>
            <div style={{ fontFamily: FONT, fontWeight: 600, fontSize: 66, letterSpacing: '-0.012em', whiteSpace: 'nowrap', color: C.accent, background: C.ground, borderRadius: 99, padding: '30px 64px' }}>resow.lensor.tech</div>
          </Up>
        </div>
        <Up at={cue('cta', 'remember') + 24} style={{ position: 'absolute', bottom: 74 }}>
          <div style={{ fontFamily: FONT, fontWeight: 500, fontSize: 34, color: C.softOnDark }}>Resow is independent and unofficial. The people shown are invented.</div>
        </Up>
      </AbsoluteFill>
    </AbsoluteFill>
  )
}

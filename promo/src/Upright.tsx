// The film for a phone held upright, 1080 by 1920. It shares the voice, screens, taps and times of the wide film.
// Only the layout is its own.
import React from 'react'
import { AbsoluteFill, Img, staticFile, useCurrentFrame } from 'remotion'
import { C, FONT, glance, inOut, type Look, move, Phone, Rise, shade, Up } from './kit'
import { Address, FACTS, Notebook, Notice, NOTICES, STEPS, story } from './scenes'
import { Sound } from './Tutorial'
import { cue, type Key, type Line, lines, scene, SCENES } from './timing'

// Reels, TikTok, Shorts and WhatsApp put their own buttons over the top 220 pixels, the bottom 340, and the right-hand 120
// in the lower half. No word and no tap goes there.
const LEFT = 72
/** The front hill. The phone stands behind it, and the captions stand on it. */
const CREST = 1396
export const VIEW = { from: 500, to: 1440 }

/** A hill whose highest point is at `top`. It goes on to the bottom of the picture and further. */
const Hill: React.FC<{ top: number; color: string; left?: number; width?: number; rise?: number }> = ({ top, color, left = -200, width = 1640, rise = 92 }) => (
  <svg style={{ position: 'absolute', left, top, width, height: 2400 }} viewBox={`0 0 1440 ${(2400 / rise) * 92}`} preserveAspectRatio="none">
    <path fill={color} d={`M0 92C260 20 560 -4 860 11c240 12 430 50 580 95V${(2400 / rise) * 92}H0Z`} />
  </svg>
)
const FAR = 1470
const Far: React.FC = () => <Hill top={FAR} color={C.tint} rise={150} left={-140 - useCurrentFrame() * 0.04} />

const words = { fontFamily: FONT, letterSpacing: '-0.012em' } as const

/* ================= the notebook, then the name ================= */

const Opening: React.FC = () => {
  const f = useCurrentFrame()
  const brand = scene('brand'), leave = brand.from + brand.length - 9
  const book = cue('hook', 'taking'), evening = cue('hook', 'evening')
  const dusk = move(f, evening - 10, 40, 0, 1, inOut)
  const sink = move(f, brand.from - 12, 34, 0, 1, inOut)
  const people = cue('brand', 'people')
  const facts: [string, number][] = [['Free', cue('brand', 'free')], ['No account', cue('brand', 'no')], ['Notes stay on your device', cue('brand', 'notes')]]
  const lift = move(f, cue('brand', 'free') - 16, 28, 0, 1, inOut)
  return (
    <AbsoluteFill>
      {f >= brand.from - 14 && (
        <AbsoluteFill style={{ opacity: move(f, leave, 9, 1, 0) }}>
          <div style={{ position: 'absolute', left: 0, right: 0, top: 640 - lift * 190, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
            <div style={{ position: 'relative', width: 808, height: 256 }}>
              <div style={{ position: 'absolute', left: 0, top: 0, width: 256, height: 256, overflow: 'hidden', clipPath: `inset(${move(f, brand.from + 2, 30, 100, 0, inOut)}% 0 0 0)` }}>
                <Img src={staticFile('resow-logo.svg')} style={{ width: 808, height: 256, maxWidth: 'none' }} />
              </div>
              <div style={{ position: 'absolute', left: 256, top: 0, width: 552, height: 256, overflow: 'hidden', opacity: move(f, brand.from + 18, 20), transform: `translateX(${move(f, brand.from + 18, 24, -24, 0)}px)` }}>
                <Img src={staticFile('resow-logo.svg')} style={{ position: 'absolute', left: -256, width: 808, height: 256, maxWidth: 'none' }} />
              </div>
            </div>
            <Rise text="Remember the people you visit" at={cue('brand', 'remember') - 4} size={92} weight={600} gap={Math.max(3, Math.round((people - cue('brand', 'remember')) / 4))} style={{ marginTop: 28, width: 900, textAlign: 'center', textWrap: 'balance' }} />
          </div>
          <div style={{ position: 'absolute', left: 0, right: 0, top: 1036, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 28 }}>
            {facts.map(([text, at]) => (
              <Up key={text} at={at - 3}>
                <div style={{ ...words, fontWeight: 600, fontSize: 50, color: C.accent, background: C.surface, borderRadius: 99, padding: '22px 48px', whiteSpace: 'nowrap', boxShadow: shade(14, 34, 0.12) }}>{text}</div>
              </Up>
            ))}
          </div>
        </AbsoluteFill>
      )}
      {f < brand.from + 24 && (
        <AbsoluteFill style={{ transform: `translateY(${sink * 2200}px)` }}>
          <Hill top={-150} color={C.deep} rise={150} />
          {/* In full dark there is nothing light behind, or its edge would show as a thin line. */}
          {dusk < 1 && <><AbsoluteFill style={{ background: C.ground }} /><Far /></>}
          <AbsoluteFill style={{ opacity: dusk, background: C.deep }} />
          {/* The first words are there from the first frame: it is the picture that apps show before the film plays. */}
          <div style={{ position: 'absolute', left: LEFT, top: 560, width: 900 }}>
            <Rise text="A good talk at the door" at={-40} until={book - 9} size={176} />
          </div>
          <div style={{ position: 'absolute', left: LEFT, top: 244, width: 936 }}>
            <Rise text="A notebook feels awkward" at={book + 2} until={evening - 12} size={132} />
            <Rise text="By evening, the details slip away" at={evening - 2} size={132} gap={7} color={C.onDark} style={{ textWrap: 'balance' }} />
          </div>
          <Notebook at={book} fade={cue('hook', 'details') - 20} left={250} top={800} scale={1.08} />
        </AbsoluteFill>
      )}
    </AbsoluteFill>
  )
}

/* ================= the steps ================= */

/* How close the phone is, and which part of the screen it shows. It goes where the finger goes next. */
export const LOOKS: Look[] = [
  { at: 0, zoom: 2.1, y: 0, from: 540 },
  { at: cue('get', 'install') + 10, zoom: 2.1, y: 360, from: 560 },
  { at: scene('add').from - 14, zoom: 2, y: 0, length: 26 },
  { at: cue('add', 'studies') - 28, zoom: 1.95, y: 800, length: 26 },
  { at: cue('add', 'add', 1) + 11, zoom: 2.25, y: 0 },
  { at: scene('pin').from - 12, zoom: 1.9, y: 480 },
  { at: cue('pin', 'location') + 8, zoom: 1.85, y: 530 },
  { at: cue('pin', 'save') + 23, zoom: 2.1, y: 0 },
  { at: scene('maps').from - 14, zoom: 1.95, y: 800, from: 636, length: 26 },
  { at: cue('maps', 'county') + 6, zoom: 1.75, y: 575, from: 636 },
  { at: scene('plan').from - 12, zoom: 2.1, y: 0 },
  { at: cue('plan', 'plan') + 14, zoom: 1.95, y: 470 },
  { at: cue('plan', 'time') + 16, zoom: 2, y: 800 },
  { at: cue('plan', 'turn') + 44, zoom: 1.95, y: 0, from: 852 },
  { at: scene('log').from - 14, zoom: 2.2, y: 0 },
  { at: cue('log', 'log') + 12, zoom: 2.2, y: 278 },
  { at: cue('log', 'start') + 8, zoom: 1.9, y: 526 },
  { at: cue('log', 'add') - 9, zoom: 2.1, y: 100, length: 24 },
  { at: cue('log', 'showed') + 4, zoom: 1.9, y: 640, length: 16 },
  { at: cue('log', 'it') - 12, zoom: 2.2, y: 0, length: 28 },
  { at: scene('study').from - 14, zoom: 2.1, y: 284 },
  { at: cue('study', 'next') - 10, zoom: 2, y: 576 },
  { at: cue('study', 'know') - 5, zoom: 2.1, y: 240, length: 28 },
  { at: scene('share').from - 14, zoom: 2.1, y: 0 },
  { at: cue('share', 'friend') - 15, zoom: 2.05, y: 800, length: 26 },
  { at: cue('share', 'what') - 6, zoom: 2.12, y: 800, from: 636 },
  { at: scene('backup').from - 14, zoom: 1.95, y: 800 },
  { at: cue('backup', 'open') - 2, zoom: 2.1, y: 0, length: 32 },
  { at: cue('backup', 'back') + 6, zoom: 2.2, y: 320, from: 560 },
  { at: cue('backup', 'passphrase') + 56, zoom: 2.1, y: 0, from: 560 },
]

const eased = (rgb: string) => Array.from({ length: 9 }, (_, i) => { const x = i / 8, k = x * x * (3 - 2 * x); return `rgba(${rgb},${k.toFixed(3)}) ${Math.round(x * 100)}%` }).join(',')

const Steps: React.FC = () => {
  const f = useCurrentFrame()
  const enter = move(f, scene('get').from - 4, 34)
  const { from } = glance(LOOKS, VIEW, f)
  return (
    <AbsoluteFill>
      <div style={{ position: 'absolute', inset: 0, opacity: Math.min(1, enter * 1.5), transform: `translateY(${(1 - enter) * 320}px)` }}>
        <Phone {...story()} looks={LOOKS} centre={540} view={VIEW} />
      </div>
      {/* The words have their own ground. The phone goes under it. */}
      <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: from - 34, background: C.ground }} />
      <div style={{ position: 'absolute', left: 0, right: 0, top: from - 34, height: 32, background: `linear-gradient(0deg, ${eased('249,251,249')})` }} />
      {STEPS.map(([key, title, line], i) => {
        const s = scene(key), until = s.from + s.length - 9
        if (f < s.from - 2 || f > until + 10) return null
        return (
          <div key={key} style={{ position: 'absolute', left: LEFT, top: 226, width: 936 }}>
            <Up at={s.from} until={until} by={14} style={{ ...words, fontWeight: 600, fontSize: 44, lineHeight: '52px', color: C.accent }}>Step {i + 1}</Up>
            <Rise text={title} at={s.from + 3} until={until} size={112} style={{ whiteSpace: 'nowrap' }} />
            <div style={{ position: 'absolute', left: 0, top: 180 }}>
              {line && <Up at={s.from + 16} until={until} style={{ ...words, fontWeight: 500, fontSize: 48, lineHeight: '62px', color: C.soft, whiteSpace: 'nowrap' }}>{line}</Up>}
              {key === 'get' && <Up at={s.from + 8} until={cue('get', 'on') - 6}><Address style={{ width: 760, height: 112, padding: '20px 44px' }} /></Up>}
              {key === 'plan' && NOTICES.map(({ at, ...notice }) => <Up key={at} at={at} until={until} style={{ marginBottom: 14, zoom: 1.17 }}><Notice {...notice} /></Up>)}
            </div>
            <div style={{ position: 'absolute', left: 0, top: 180 }}>
              {FACTS[key]?.map(([text, at]) => (
                <Up key={text} at={at} until={until} by={18} style={{ ...words, fontWeight: 600, fontSize: 50, lineHeight: '64px', color: C.accent, whiteSpace: 'nowrap' }}>{text}</Up>
              ))}
            </div>
          </div>
        )
      })}
    </AbsoluteFill>
  )
}

/* ================= the captions, on the front hill ================= */

const plain = (text: string) => text.toLowerCase().replace(/’/g, "'").replace(/[^a-z' ]/g, '').split(' ')
/** True when a short line under the headline says the same at the same time. */
const shown = (key: Key, text: string) => {
  const there = plain((FACTS[key] ?? []).map(([fact]) => fact).join(' '))
  return plain(text).every((word) => ['on', 'and', 'because'].includes(word) || there.includes(word))
}
/** The first two scenes and the last have their words in large letters already. */
const CAPTIONS: Line[] = SCENES.filter((s) => !['hook', 'brand', 'cta'].includes(s.key))
  .flatMap((s) => lines(s, 58, 40).filter((line) => !shown(s.key, line.text)))

/** A long caption goes to its second line after a comma, where both parts fit. */
const parts = (text: string) => {
  const cuts = text.length > 40 ? [...text.matchAll(/, /g)].map((m) => [text.slice(0, m.index + 1), text.slice(m.index + 2)]) : []
  const longest = (cut: string[]) => Math.max(...cut.map((part) => part.length))
  return cuts.filter((cut) => longest(cut) <= 33).sort((a, b) => longest(a) - longest(b))[0] ?? [text]
}

const Front: React.FC = () => {
  const f = useCurrentFrame()
  const up = move(f, scene('get').from - 6, 34, 0, 1, inOut)
  const down = move(f, scene('cta').from, 26, 0, 1, inOut)
  const line = CAPTIONS.find((l) => f >= l.from - 1 && f < l.to)
  return (
    <AbsoluteFill style={{ transform: `translateY(${(1 - up) * 560 + down * 640}px)` }}>
      <Hill top={CREST} color={C.accent} rise={64} />
      <Hill top={1650} color="#234125" left={-620} width={2300} rise={130} />
      <Hill top={1772} color={C.deep} left={-160} width={2000} rise={120} />
      {line && (
        <div style={{ ...words, position: 'absolute', left: LEFT, top: 1450, width: 876, fontWeight: 600, fontSize: 50, lineHeight: '62px', textWrap: 'balance', color: C.onDark, opacity: Math.min(move(f, line.from - 1, 5), move(f, line.to - 4, 4, 1, 0)) }}>{parts(line.text).map((part) => <div key={part}>{part}</div>)}</div>
      )}
    </AbsoluteFill>
  )
}

/* ================= the name and the address ================= */

const Closing: React.FC = () => {
  const f = useCurrentFrame()
  const s = scene('cta')
  // The front hill rises, and covers the phone.
  const up = move(f, s.from - 2, 32, 0, 1, inOut)
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, top: CREST - up * (CREST + 80) }}>
      <Hill top={0} color={C.accent} rise={64} />
      <div style={{ position: 'absolute', left: 0, right: 0, top: 80, height: 1920, background: `linear-gradient(180deg, ${eased('27,52,28')})` }} />
    </div>
  )
}

const Name: React.FC = () => {
  const s = scene('cta')
  return (
    <AbsoluteFill>
      <div style={{ position: 'absolute', left: 0, right: 0, top: 500, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <Up at={s.from + 12}><Img src={staticFile('resow-logo-on-dark.svg')} style={{ width: 808, height: 256 }} /></Up>
        <Rise text="Remember the people you visit" at={cue('cta', 'remember') - 3} size={92} weight={600} color={C.onDark} gap={5} style={{ marginTop: 28, width: 900, textAlign: 'center', textWrap: 'balance' }} />
        <Up at={cue('cta', 'start') - 3} style={{ marginTop: 84 }}>
          <div style={{ ...words, fontWeight: 600, fontSize: 76, whiteSpace: 'nowrap', color: C.accent, background: C.ground, borderRadius: 99, padding: '34px 68px' }}>resow.lensor.tech</div>
        </Up>
      </div>
      <Up at={cue('cta', 'remember') + 24} style={{ position: 'absolute', left: 120, top: 1450, width: 840 }}>
        <div style={{ fontFamily: FONT, fontWeight: 500, fontSize: 40, lineHeight: '56px', textAlign: 'center', color: C.softOnDark }}>Resow is independent and unofficial.<br />The people shown are invented.</div>
      </Up>
    </AbsoluteFill>
  )
}

export const Upright: React.FC = () => {
  const f = useCurrentFrame()
  const brand = scene('brand'), start = scene('get').from, end = scene('cta').from
  return (
    <AbsoluteFill style={{ background: C.ground }}>
      <Far />
      {f < brand.from + brand.length && <Opening />}
      {f >= start - 6 && f < end + 40 && <Steps />}
      {f >= end - 2 && <Closing />}
      {f >= start - 6 && f < end + 40 && <Front />}
      {f >= end - 2 && <Name />}
      <Sound />
    </AbsoluteFill>
  )
}

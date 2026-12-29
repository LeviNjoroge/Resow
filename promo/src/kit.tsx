import React from 'react'
import { AbsoluteFill, cancelRender, continueRender, delayRender, Easing, Img, interpolate, staticFile, useCurrentFrame } from 'remotion'
import type { Line } from './timing'
import shots from './shots.json'

/* ---------- Resow's own colours, from design-system/project/tokens.json ---------- */
export const C = {
  ground: '#F9FBF9', surface: '#FFFFFF', tint: '#EAF1EA', line: '#E0E4E0', ink: '#181E17', soft: '#565D55',
  accent: '#294C2A', sprout: '#90BB90', onDark: '#F4F8F4', softOnDark: '#C4D8C4', deep: '#1B341C',
}
export const FONT = 'Inter, sans-serif'
/** Shadows are green, never grey. */
export const shade = (y: number, blur: number, o: number) => `0 ${y}px ${blur}px rgba(27,52,28,${o})`

const waiting = delayRender('font')
new FontFace('Inter', `url(${staticFile('Inter.ttf')})`, { weight: '100 900' }).load()
  .then((font) => { document.fonts.add(font); continueRender(waiting) }, cancelRender)

/* ---------- movement ---------- */
export const out = Easing.bezier(0.22, 1, 0.36, 1)
export const inOut = Easing.bezier(0.6, 0, 0.3, 1)
export const clamp = { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' } as const
export const move = (f: number, at: number, length = 18, from = 0, to = 1, easing = out) =>
  interpolate(f, [at, at + length], [from, to], { ...clamp, easing })

/* ---------- words ---------- */
/** Words rise into place one after another, then leave together. */
export const Rise: React.FC<{ text: string; at: number; until?: number; size?: number; color?: string; weight?: number; gap?: number; style?: React.CSSProperties }> = ({
  text, at, until, size = 108, color = C.ink, weight = 700, gap = 3, style,
}) => {
  const f = useCurrentFrame()
  if (f < at - 1 || (until != null && f > until + 9)) return null
  return (
    <div style={{ fontFamily: FONT, fontSize: size, fontWeight: weight, letterSpacing: '-0.022em', lineHeight: 1.08, color, opacity: until == null ? 1 : move(f, until, 9, 1, 0), ...style }}>
      {text.split(' ').map((word, i) => {
        const p = move(f, at + i * gap, 18)
        return (
          <React.Fragment key={i}>
            {i > 0 && ' '}
            <span style={{ display: 'inline-block', opacity: p, transform: `translateY(${(1 - p) * size * 0.32}px)` }}>{word}</span>
          </React.Fragment>
        )
      })}
    </div>
  )
}

/** One block that rises and fades as a whole. */
export const Up: React.FC<{ at: number; until?: number; by?: number; children: React.ReactNode; style?: React.CSSProperties }> = ({ at, until, by = 28, children, style }) => {
  // It keeps its place while it is not seen, so nothing else moves when it comes.
  const f = useCurrentFrame()
  const p = move(f, at, 20)
  return <div style={{ opacity: Math.min(p, until == null ? 1 : move(f, until, 9, 1, 0)), transform: `translateY(${(1 - p) * by}px)`, ...style }}>{children}</div>
}

/* ---------- the phone ---------- */
type Clip = { frames: number[]; marks: Record<string, { at: number; x: number; y: number; w: number; h: number }> }
export const SHOTS = shots as unknown as Record<string, Clip>
export const mark = (clip: string, name: string) => {
  const m = SHOTS[clip]?.marks[name]
  if (!m) throw new Error(`No mark "${name}" in the clip "${clip}"`)
  return m
}

/** One clip on the phone. `beats` ties frames of the film to frames of the clip: it plays from each and rests before the next. */
export type Play = { clip: string; at: number; beats?: [film: number, clip: number][]; clock: string; map?: [from: number, to: number] }
/** `y` is the height on the screen that stands in the middle. `from` moves the top of the view, and `length` is how long the move takes. */
export type Look = { at: number; zoom: number; y: number; from?: number; length?: number }
/** The part of the picture that the phone may fill, from top to bottom. */
export type View = { from: number; to: number }
export type Touch = { at: number; x: number; y: number }
export type Drag = { from: number; to: number; at: [number, number]; by: [number, number] }
export type Mark = { at: number; until: number; x: number; y: number; w: number; h: number }

export const W = 390, H = 844, BAR = 38, EDGE = 11
const FULL = H + BAR + EDGE * 2

function clipFrame(play: Play, f: number) {
  const beats = play.beats ?? [[play.at, 0]]
  const last = SHOTS[play.clip].frames.length - 1
  let i = 0
  while (i + 1 < beats.length && f >= beats[i + 1][0]) i++
  const [film, start] = beats[i], next = beats[i + 1]
  const end = next ? next[1] - 1 : last
  // At its own speed, or a little faster when the words leave less time.
  const speed = next ? Math.max(1, (end - start) / Math.max(1, next[0] - film)) : 1
  return Math.max(0, Math.min(end, Math.round(start + Math.max(0, f - film) * speed), last))
}

const Shot: React.FC<{ play: Play; f: number }> = ({ play, f }) => {
  const n = clipFrame(play, f)
  const src = staticFile(`shots/${play.clip}/${SHOTS[play.clip].frames[n]}.jpg`)
  const onMap = play.map && n >= play.map[0] && n < play.map[1]
  return (
    <>
      {/* Behind the clock: the top line of the picture, stretched, so that a dimmed screen is dimmed there too. */}
      <div style={{ position: 'absolute', left: 0, top: 0, width: W, height: BAR + 1, overflow: 'hidden', background: C.ground }}>
        {!onMap && <Img src={src} style={{ position: 'absolute', left: 0, top: 0, width: W, height: H * BAR * 2 }} />}
      </div>
      <Img src={src} style={{ position: 'absolute', left: 0, top: BAR, width: W, height: H }} />
    </>
  )
}

const Clock: React.FC<{ time: string }> = ({ time }) => (
  <div style={{ position: 'absolute', inset: '0 0 auto', height: BAR, display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '4px 24px 0', fontFamily: FONT, fontWeight: 600, fontSize: 14, color: C.ink }}>
    <span>{time}</span>
    <svg width="25" height="13" viewBox="0 0 25 13"><rect x="0.75" y="0.75" width="20.5" height="11.5" rx="3.5" fill="none" stroke={C.ink} strokeWidth="1.5" /><rect x="3" y="3" width="13" height="7" rx="1.5" fill={C.ink} /><rect x="22.5" y="4.5" width="2" height="4" rx="1" fill={C.ink} /></svg>
  </div>
)

const Finger: React.FC<Touch & { f: number }> = ({ x, y, at, f }) => {
  const t = f - at
  if (t < -9 || t > 20) return null
  const shown = Math.min(move(t, -9, 6), move(t, 3, 8, 1, 0))
  const press = interpolate(t, [-6, 0, 7], [1.25, 0.85, 1], clamp)
  return (
    <div style={{ position: 'absolute', left: x - 23, top: BAR + y - 23, width: 46, height: 46 }}>
      <div style={{ position: 'absolute', inset: 0, borderRadius: 99, border: `2.5px solid ${C.sprout}`, transform: `scale(${move(t, 0, 20, 0.6, 1.9)})`, opacity: t < 0 ? 0 : move(t, 0, 20, 0.9, 0) }} />
      <div style={{ position: 'absolute', inset: 0, borderRadius: 99, background: 'rgba(41,76,42,.42)', boxShadow: 'inset 0 0 0 2.5px rgba(255,255,255,.9)', transform: `scale(${press})`, opacity: shown }} />
    </div>
  )
}

/** Where the phone is looked at on one frame. */
export function glance(looks: Look[], view: View, f: number) {
  let { zoom, y } = looks[0], from = looks[0].from ?? view.from
  for (const look of looks.slice(1)) {
    const p = move(f, look.at, look.length ?? 34, 0, 1, inOut)
    zoom += (look.zoom - zoom) * p
    y += (look.y - y) * p
    from += ((look.from ?? view.from) - from) * p
  }
  return { zoom, y, from }
}

/** The one phone of the film. It stays where it is while its screens change, and comes closer to what is being said. */
export const Phone: React.FC<{ plays: Play[]; looks: Look[]; touches: Touch[]; rings: Mark[]; drags: Drag[]; centre: number; view?: View }> = ({ plays, looks, touches, rings, drags, centre, view = { from: 44, to: 1036 } }) => {
  const f = useCurrentFrame()
  const { zoom, y, from } = glance(looks, view, f)
  const tall = FULL * zoom, middle = (from + view.to) / 2
  const wanted = middle - (EDGE + BAR + y) * zoom
  const top = tall <= view.to - from ? middle - tall / 2 : Math.min(from, Math.max(view.to - tall, wanted))
  let now = 0
  while (now + 1 < plays.length && f >= plays[now + 1].at) now++
  const mixing = now > 0 && f < plays[now].at + 10
  return (
    <div style={{ position: 'absolute', left: centre - (W / 2 + EDGE) * zoom, top, width: W + EDGE * 2, height: FULL, transform: `scale(${zoom})`, transformOrigin: '0 0' }}>
      <div style={{ position: 'absolute', inset: 0, borderRadius: 50, background: '#121912', boxShadow: `${shade(40, 80, 0.26)}, ${shade(8, 24, 0.16)}` }} />
      <div style={{ position: 'absolute', left: EDGE, top: EDGE, width: W, height: H + BAR, borderRadius: 40, overflow: 'hidden', background: C.ground }}>
        {mixing && <Shot play={plays[now - 1]} f={f} />}
        <div style={{ position: 'absolute', inset: 0, opacity: mixing ? move(f, plays[now].at, 10) : 1 }}><Shot play={plays[now]} f={f} /></div>
        <Clock time={plays[now].clock} />
        {rings.map((r, i) => {
          const o = Math.min(move(f, r.at, 10), move(f, r.until, 9, 1, 0))
          return o <= 0 ? null : <div key={i} style={{ position: 'absolute', left: r.x, top: BAR + r.y, width: r.w, height: r.h, borderRadius: Math.min(r.h / 2, 16), boxShadow: `0 0 0 3px ${C.accent}, 0 0 0 9px rgba(144,187,144,.5)`, opacity: o, transform: `scale(${move(f, r.at, 14, 1.06, 1)})` }} />
        })}
        {touches.map((t, i) => <Finger key={i} {...t} f={f} />)}
        {drags.map((drag) => ({ ...drag, done: move(f, drag.from, drag.to - drag.from, 0, 1, Easing.bezier(0.4, 0, 0.6, 1)) })).map((drag) => f > drag.from - 10 && f < drag.to + 12 && (
          <div key={drag.from} style={{ position: 'absolute', left: drag.at[0] + drag.by[0] * drag.done - 23, top: BAR + drag.at[1] + drag.by[1] * drag.done - 23, width: 46, height: 46, borderRadius: 99, background: 'rgba(41,76,42,.42)', boxShadow: 'inset 0 0 0 2.5px rgba(255,255,255,.9)', opacity: Math.min(move(f, drag.from - 9, 8), move(f, drag.to + 2, 9, 1, 0)) }} />
        ))}
      </div>
    </div>
  )
}

/* ---------- captions ---------- */
export const Captions: React.FC<{ list: Line[]; centred: (f: number) => boolean; dark: (f: number) => boolean }> = ({ list, centred, dark }) => {
  const f = useCurrentFrame()
  const line = list.find((l) => f >= l.from && f < l.to)
  if (!line) return null
  return (
    <AbsoluteFill style={{ justifyContent: 'flex-end', alignItems: centred(f) ? 'center' : 'flex-start', padding: '0 0 64px 124px', paddingLeft: centred(f) ? 0 : 124 }}>
      <div style={{ fontFamily: FONT, fontWeight: 600, fontSize: 36, lineHeight: 1.3, maxWidth: 860, color: dark(f) ? C.ink : '#fff', background: dark(f) ? '#fff' : C.deep, padding: '12px 24px', borderRadius: 16 }}>{line.text}</div>
    </AbsoluteFill>
  )
}

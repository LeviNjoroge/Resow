// When everything happens. It all follows the voice, so new words need no new numbers.
import vo from './vo.json'

export const FPS = 30
export type Key = 'hook' | 'brand' | 'get' | 'add' | 'pin' | 'maps' | 'plan' | 'log' | 'study' | 'share' | 'backup' | 'cta'
type Spoken = { key: Key; text: string; seconds: number; words: { w: string; t: number; d: number }[] }
export const VO = vo as Spoken[]

/** Seconds of quiet before and after the words of a scene. */
const before = (key: Key) => (key === 'hook' ? 0.6 : key === 'brand' ? 0.5 : 0.3)
const after = (key: Key) => (key === 'cta' ? 2.8 : key === 'plan' ? 1 : key === 'pin' ? 0.8 : key === 'backup' ? 0.6 : 0.4)
const spoken = (v: Spoken) => v.words[v.words.length - 1].t + v.words[v.words.length - 1].d

export type Scene = Spoken & { from: number; length: number; voiceAt: number }
let at = 0
export const SCENES: Scene[] = VO.map((v) => {
  const length = Math.round((before(v.key) + spoken(v) + after(v.key)) * FPS)
  const scene = { ...v, from: at, length, voiceAt: at + Math.round(before(v.key) * FPS) }
  at += length
  return scene
})
export const TOTAL = at
export const scene = (key: Key) => SCENES.find((s) => s.key === key)!

/** The frame at which a word is spoken, counted from the start of the film. `nth` picks a repeated word. */
export function cue(key: Key, word: string, nth = 0) {
  const s = scene(key)
  const hits = s.words.filter((w) => w.w.toLowerCase().replace(/[.,?!]+$/, '') === word.toLowerCase())
  if (!hits[nth]) throw new Error(`The scene "${key}" does not say "${word}" ${nth + 1} time(s). Change the cue in src/ too.`)
  return s.voiceAt + Math.round(hits[nth].t * FPS)
}
export const voiceEnd = scene('cta').voiceAt + spoken(scene('cta')) * FPS

/* ---------- captions ---------- */
export type Line = { text: string; from: number; to: number }
/** One caption for each sentence. One longer than `most` letters is cut near its middle, after a comma if there is one: `comma` is how many letters further from the middle that may be. */
export function lines(s: Scene, most: number, comma = 16): Line[] {
  type Words = Spoken['words']
  const long = (words: Words) => words.map((w) => w.w).join(' ').length
  const cut = (words: Words): Words[] => {
    if (long(words) <= most) return [words]
    const cost = (i: number) => Math.abs(long(words.slice(0, i)) - long(words.slice(i))) - (words[i - 1].w.endsWith(',') ? comma : 0)
    const best = words.map((_, i) => i).slice(1).reduce((a, b) => (cost(b) < cost(a) ? b : a))
    return [...cut(words.slice(0, best)), ...cut(words.slice(best))]
  }
  const sentences: Words[] = [[]]
  for (const word of s.words) {
    sentences[sentences.length - 1].push(word)
    if (/[.?!]$/.test(word.w) && word !== s.words[s.words.length - 1]) sentences.push([])
  }
  const all = sentences.flatMap(cut)
  return all.map((words, i) => {
    const last = words[words.length - 1], next = all[i + 1]?.[0], end = last.t + last.d
    return {
      text: words.map((w) => w.w).join(' '),
      from: s.voiceAt + words[0].t * FPS,
      to: s.voiceAt + (next && next.t - end < 0.3 ? next.t : end + 0.3) * FPS,
    }
  })
}

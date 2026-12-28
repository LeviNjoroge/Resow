// Original backing music, made here from nothing but sines: a slow felt piano in 3/4 over a soft pad.
// No drums. 66 beats a minute, in D. node scripts/music.mjs, writes public/music.wav.
import { mkdirSync, writeFileSync } from 'node:fs'

const RATE = 44100, SECONDS = 116, N = RATE * SECONDS
const left = new Float32Array(N), right = new Float32Array(N)
const beat = 60 / 66, bar = beat * 3
const hz = (note) => 440 * 2 ** ((note - 69) / 12)

let seed = 11
const chance = () => (seed = (Math.imul(seed, 1103515245) + 12345) >>> 0) / 4294967296

function add(at, sound, gain, pan = 0) {
  const from = Math.max(0, Math.round(at * RATE))
  const l = gain * Math.cos((pan + 1) * Math.PI / 4), r = gain * Math.sin((pan + 1) * Math.PI / 4)
  for (let i = 0; i < sound.length && from + i < N; i++) { left[from + i] += sound[i] * l; right[from + i] += sound[i] * r }
}

/** A soft hammer: a few partials, the high ones gone first. */
function piano(note, seconds) {
  const n = Math.floor(RATE * seconds), out = new Float32Array(n), f = hz(note)
  const partials = [[1, 1, 1.5], [2.001, 0.34, 2.6], [3.004, 0.12, 4], [4.01, 0.05, 6]]
  for (let i = 0; i < n; i++) {
    const t = i / RATE
    let v = 0
    for (const [k, loud, fade] of partials) v += loud * Math.sin(2 * Math.PI * f * k * t) * Math.exp(-t * fade)
    out[i] = v * (1 - Math.exp(-t * 130)) * Math.min(1, (n - i) / (RATE * 0.25))
  }
  return out
}

function pad(notes, seconds) {
  const n = Math.floor(RATE * seconds), out = new Float32Array(n)
  for (const note of notes) for (const cents of [-5, 4]) {
    const f = hz(note + cents / 100), start = chance() * 6
    for (let i = 0; i < n; i++) out[i] += Math.sin(2 * Math.PI * f * (i / RATE) + start) / notes.length
  }
  const rise = 1.6 * RATE
  for (let i = 0; i < n; i++) {
    const a = Math.min(1, i / rise), b = Math.min(1, (n - i) / rise)
    out[i] *= a * a * (3 - 2 * a) * b * b * (3 - 2 * b)
  }
  return out
}

// D, Bm, G, A sus: low note, chord for the pad, and the notes the piano walks through.
const chords = [
  { low: 38, pad: [57, 62, 66], walk: [62, 66, 69, 74, 69, 66] },
  { low: 35, pad: [54, 59, 62], walk: [59, 62, 66, 71, 66, 62] },
  { low: 43, pad: [55, 59, 62], walk: [59, 62, 67, 71, 67, 62] },
  { low: 45, pad: [52, 57, 62], walk: [57, 62, 64, 69, 64, 61] },
]
// A small tune above, now and then: [bar within eight, beat, note].
const tune = [[1, 0, 78], [1, 2, 76], [2, 0, 74], [3, 1, 71], [4, 0, 74], [5, 0, 73], [5, 2, 71], [6, 0, 69], [7, 1, 74]]

const bars = Math.ceil(SECONDS / bar)
for (let b = 0; b < bars; b++) {
  const at = b * bar, chord = chords[b % 4]
  add(at - 0.4, pad(chord.pad, bar + 2.2), 0.13, 0)
  add(at, piano(chord.low, bar * 1.2), 0.3, 0)
  chord.walk.forEach((note, i) => {
    if (b === 0 && i < 2) return
    add(at + i * beat / 2 + chance() * 0.018, piano(note, 2.6), (i === 0 ? 0.2 : 0.14) + chance() * 0.03, i % 2 ? 0.35 : -0.3)
  })
  if (b >= 4) for (const [when, on, note] of tune) {
    if (when === b % 8 && Math.floor(b / 8) % 2 === 0) add(at + on * beat, piano(note, 3.4), 0.17, 0.1)
  }
}

// A little room: four echoes, each softer than the one before.
for (const [ms, loud] of [[37, 0.18], [71, 0.14], [113, 0.1], [191, 0.07]]) {
  const d = Math.round(ms / 1000 * RATE)
  for (let i = N - 1; i >= d; i--) { left[i] += right[i - d] * loud; right[i] += left[i - d] * loud }
}

let peak = 0
for (let i = 0; i < N; i++) peak = Math.max(peak, Math.abs(left[i]), Math.abs(right[i]))
const file = Buffer.alloc(44 + N * 4)
file.write('RIFF', 0); file.writeUInt32LE(36 + N * 4, 4); file.write('WAVEfmt ', 8); file.writeUInt32LE(16, 16)
file.writeUInt16LE(1, 20); file.writeUInt16LE(2, 22); file.writeUInt32LE(RATE, 24); file.writeUInt32LE(RATE * 4, 28)
file.writeUInt16LE(4, 32); file.writeUInt16LE(16, 34); file.write('data', 36); file.writeUInt32LE(N * 4, 40)
for (let i = 0; i < N; i++) {
  file.writeInt16LE(Math.round(left[i] / peak * 0.8 * 32767), 44 + i * 4)
  file.writeInt16LE(Math.round(right[i] / peak * 0.8 * 32767), 46 + i * 4)
}
const to = new URL('../public/', import.meta.url)
mkdirSync(to, { recursive: true })
writeFileSync(new URL('music.wav', to), file)
console.log(`music: ${SECONDS} s`)

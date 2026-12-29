import React from 'react'
import { AbsoluteFill, Audio, interpolate, Sequence, staticFile, useCurrentFrame } from 'remotion'
import { C, Captions, clamp } from './kit'
import { Closing, Opening, Steps } from './scenes'
import { cue, lines, scene, SCENES, TOTAL, voiceEnd } from './timing'

/** A soft hill along the bottom, as on the website. */
const Hill: React.FC = () => {
  const f = useCurrentFrame()
  return (
    <svg style={{ position: 'absolute', left: -200 - f * 0.05, bottom: -2, width: 2520, height: 250 }} viewBox="0 0 1440 140" preserveAspectRatio="none">
      <path fill={C.tint} d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" />
    </svg>
  )
}

/** The music, soft under the voice and a little fuller before and after it, and the voice. */
export const Sound: React.FC = () => {
  const music = (n: number) => interpolate(n, [0, 12, SCENES[0].voiceAt - 4, SCENES[0].voiceAt + 14, voiceEnd, voiceEnd + 30, TOTAL - 45, TOTAL - 1], [0, 0.3, 0.3, 0.1, 0.1, 0.34, 0.34, 0], clamp)
  return (
    <>
      <Audio src={staticFile('music.wav')} volume={music} />
      {SCENES.map((s) => (
        <Sequence key={s.key} from={s.voiceAt} name={`voice: ${s.key}`}>
          <Audio src={staticFile(`vo/${s.key}.mp3`)} />
        </Sequence>
      ))}
    </>
  )
}

export const Tutorial: React.FC<{ captions: boolean }> = ({ captions }) => {
  const f = useCurrentFrame()
  const { from, length } = scene('hook')
  const dusk = cue('hook', 'evening')
  const end = scene('cta').from
  return (
    <AbsoluteFill style={{ background: C.ground }}>
      <Hill />
      {f < scene('brand').from + scene('brand').length && <Opening />}
      {f >= scene('get').from - 6 && f < end + 30 && <Steps />}
      {f >= end - 2 && <Closing />}
      {captions && (
        <Captions
          list={SCENES.filter((s) => s.key !== 'brand' && s.key !== 'cta').flatMap((s) => lines(s, 44))}
          centred={(n) => n < from + length}
          dark={(n) => n > dusk && n < from + length}
        />
      )}
      <Sound />
    </AbsoluteFill>
  )
}

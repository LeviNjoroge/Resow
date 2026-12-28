import React from 'react'
import { Composition } from 'remotion'
import { FPS, TOTAL } from './timing'
import { Tutorial } from './Tutorial'

export const Root: React.FC = () => (
  <>
    <Composition id="Tutorial" component={Tutorial} durationInFrames={TOTAL} fps={FPS} width={1920} height={1080} defaultProps={{ captions: false }} />
    <Composition id="Captioned" component={Tutorial} durationInFrames={TOTAL} fps={FPS} width={1920} height={1080} defaultProps={{ captions: true }} />
  </>
)

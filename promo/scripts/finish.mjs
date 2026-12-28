// Sets the loudness to -16 LUFS and makes a smaller copy for sending: node scripts/finish.mjs [RAW NAME]
// Needs ffmpeg. The picture of the full film is copied as it is.
import { spawnSync } from 'node:child_process'
import { statSync } from 'node:fs'

const [raw = 'out/resow-tutorial-raw.mp4', name = 'out/resow-tutorial'] = process.argv.slice(2)
const ffmpeg = (...rest) => {
  const run = spawnSync('ffmpeg', ['-hide_banner', '-y', '-i', raw, ...rest], { encoding: 'utf8' })
  if (run.status) throw new Error(run.stderr)
  return run.stderr
}
const goal = 'loudnorm=I=-16:TP=-1.5:LRA=11'
const heard = JSON.parse(ffmpeg('-af', `${goal}:print_format=json`, '-f', 'null', '-').match(/\{[^{}]*\}\s*$/)[0])
const sound = `${goal}:measured_I=${heard.input_i}:measured_TP=${heard.input_tp}:measured_LRA=${heard.input_lra}:measured_thresh=${heard.input_thresh}:offset=${heard.target_offset}:linear=true,aresample=48000`
ffmpeg('-c:v', 'copy', '-af', sound, '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', `${name}.mp4`)
ffmpeg('-c:v', 'libx264', '-preset', 'slow', '-crf', '23', '-maxrate', '1600k', '-bufsize', '3200k', '-pix_fmt', 'yuv420p', '-af', sound, '-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart', `${name}-small.mp4`)
for (const file of [`${name}.mp4`, `${name}-small.mp4`]) console.log(file, (statSync(file).size / 1e6).toFixed(1), 'MB')

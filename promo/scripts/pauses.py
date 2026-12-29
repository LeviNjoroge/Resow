# Gives the listener time between sentences: python scripts/pauses.py
# Run it once after scripts/voice.py. A second run changes nothing. It needs ffmpeg.
#
# Every pause between sentences in public/vo becomes PAUSE seconds, and src/vo.json moves with it.
# Commas stay as they are. The recording is kept untouched in recording/.
import array, hashlib, json, re, shutil, subprocess, sys
from pathlib import Path

PAUSE = 0.85    # from the end of one sentence to the start of the next
FADE = 0.005    # on both sides of the cut, so that nothing clicks
HZ = 24000
PROMO = Path(__file__).resolve().parent.parent
VO, TIMES, KEPT = PROMO / 'public' / 'vo', PROMO / 'src' / 'vo.json', PROMO / 'recording'
DONE = KEPT / 'done.json'


def ffmpeg(*rest, **more):
    run = subprocess.run(['ffmpeg', '-hide_banner', '-nostdin' if 'input' not in more else '-y', *rest], capture_output=True, **more)
    if run.returncode:
        sys.exit(run.stderr.decode())
    return run


def silences(file):
    said = ffmpeg('-i', str(file), '-af', 'silencedetect=n=-45dB:d=0.12', '-f', 'null', '-').stderr.decode()
    starts = [float(t) for t in re.findall(r'silence_start: (-?[\d.]+)', said)]
    return list(zip(starts, (float(t) for t in re.findall(r'silence_end: ([\d.]+)', said))))


def fingerprint(scenes, folder):
    return {s['key']: hashlib.sha256((folder / f'{s["key"]}.mp3').read_bytes()).hexdigest() for s in scenes}


scenes = json.loads(TIMES.read_text(encoding='utf-8'))
now = fingerprint(scenes, VO)
if DONE.exists():
    same = [key for key, mark in json.loads(DONE.read_text()).items() if now.get(key) == mark]
    if len(same) == len(now):
        sys.exit('The pauses are already in this recording. Nothing was changed.')
    if same:
        sys.exit(f'Only some scenes are a new recording. Record all of them again. Still old: {same}')

made, total = {}, 0
for s in scenes:
    file, words = VO / f'{s["key"]}.mp3', s['words']
    pcm = array.array('h', ffmpeg('-i', str(file), '-f', 's16le', '-ac', '1', '-ar', str(HZ), '-').stdout)
    if abs(len(pcm) / HZ - s['seconds']) > 0.1:
        sys.exit(f'{s["key"]}: the sound is {len(pcm) / HZ:.2f} s, but vo.json says {s["seconds"]}')
    quiet, out, at, moved, fade = silences(file), array.array('h'), 0, 0, round(FADE * HZ)
    for i, word in enumerate(words):
        before = words[i - 1] if i else None
        start = word['t']
        if before and re.search(r'[.?!]$', before['w']):
            # Times before this word have moved already, and this one has not.
            end = before['t'] + before['d'] - moved / HZ
            add = round((PAUSE - (start - end)) * HZ)
            if add > 0:
                real = [q for q in quiet if q[0] < start and q[1] > end]
                if len(real) != 1:
                    sys.exit(f'{s["key"]}: no single silence between "{before["w"]}" and "{word["w"]}": {real}')
                cut = round(sum(real[0]) / 2 * HZ)
                for n in range(fade):
                    pcm[cut - 1 - n] = round(pcm[cut - 1 - n] * n / fade)
                    pcm[cut + n] = round(pcm[cut + n] * n / fade)
                out += pcm[at:cut] + array.array('h', bytes(2 * add))
                at, moved = cut, moved + add
        word['t'] = round(start + moved / HZ, 3)
    out += pcm[at:]
    s['seconds'] = round(s['seconds'] + moved / HZ, 3)
    total += moved / HZ
    made[s['key']] = out.tobytes()
    print(f'{s["key"]:8} {moved / HZ:.2f} s more, {s["seconds"]:.2f} s')

# Nothing is written before every scene has gone well.
shutil.rmtree(KEPT, ignore_errors=True)
shutil.copytree(VO, KEPT / 'vo')
shutil.copy(TIMES, KEPT / 'vo.json')
for key, sound in made.items():
    ffmpeg('-f', 's16le', '-ac', '1', '-ar', str(HZ), '-i', '-', '-c:a', 'libmp3lame', '-b:a', '160k', str(VO / f'{key}.mp3'), input=sound)
TIMES.write_text(json.dumps(scenes, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
DONE.write_text(json.dumps(fingerprint(scenes, VO)))
print(f'{total:.1f} s more in all')

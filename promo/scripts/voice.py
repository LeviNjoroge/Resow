# Voice-over with a Microsoft neural voice. Another one: python scripts/voice.py en-GB-OliverNeural
# Writes public/vo/<scene>.mp3, and the time of every word to src/vo.json.
#
# Behind a proxy it uses HTTPS_PROXY, and SSL_CERT_FILE if the proxy has its own certificates.
import asyncio, json, os, sys
from pathlib import Path

if os.environ.get('SSL_CERT_FILE'):
    import certifi
    certifi.where = lambda: os.environ['SSL_CERT_FILE']
import aiohttp
import edge_tts

VOICE = sys.argv[1] if len(sys.argv) > 1 else 'en-US-AvaMultilingualNeural'
RATE = '-8%'
PROMO = Path(__file__).resolve().parent.parent
OUT = PROMO / 'public' / 'vo'


def spoken(text, say):
    """What the voice reads, and which written word each letter of it belongs to."""
    out, owner = '', []
    for i, word in enumerate(text.split()):
        bare = word.strip('.,?!')
        read = word.replace(bare, say.get(bare, bare)) if bare else word
        if out:
            out += ' '
            owner.append(i)
        out += read
        owner += [i] * len(read)
    return out, owner


async def read(key, text, say):
    line, owner = spoken(text, say)
    written = text.split()
    audio, times, at = bytearray(), {}, 0
    voice = edge_tts.Communicate(line, VOICE, rate=RATE, boundary='WordBoundary', proxy=os.environ.get('HTTPS_PROXY'))
    async for part in voice.stream():
        if part['type'] == 'audio':
            audio += part['data']
        elif part['type'] == 'WordBoundary':
            found = line.find(part['text'], at)
            if found < 0:
                sys.exit(f'{key}: "{part["text"]}" is not in the script')
            at = found + len(part['text'])
            start, end = part['offset'] / 1e7, (part['offset'] + part['duration']) / 1e7
            word = owner[found]
            times[word] = (times[word][0] if word in times else start, end)
    if sorted(times) != list(range(len(written))):
        sys.exit(f'{key}: some words have no time: {sorted(set(range(len(written))) - set(times))}')
    (OUT / f'{key}.mp3').write_bytes(audio)
    seconds = len(audio) * 8 / 48000
    print(f'{key:8} {seconds:5.2f} s, {len(written)} words', flush=True)
    words = [{'w': written[i], 't': round(t, 3), 'd': round(end - t, 3)} for i, (t, end) in sorted(times.items())]
    return {'key': key, 'text': text, 'seconds': round(seconds, 3), 'words': words}


async def patiently(key, text, say):
    """The service sometimes drops a connection. A scene is always recorded whole."""
    for wait in (5, 15, 30, 0):
        try:
            return await asyncio.wait_for(read(key, text, say), 45)
        except (edge_tts.exceptions.EdgeTTSException, aiohttp.ClientError, asyncio.TimeoutError) as problem:
            if not wait:
                raise
            print(f'{key}: {type(problem).__name__}, trying again in {wait} s', flush=True)
            await asyncio.sleep(wait)


async def main():
    script = json.loads((PROMO / 'scripts' / 'script.json').read_text(encoding='utf-8'))
    OUT.mkdir(parents=True, exist_ok=True)
    done = [await patiently(key, text, script['say']) for key, text in script['scenes']]
    (PROMO / 'src' / 'vo.json').write_text(json.dumps(done, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    print(f'{sum(s["seconds"] for s in done):.1f} s in all')


asyncio.run(main())

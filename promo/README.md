# The Resow tutorial video

A film of just under two minutes, 1920 by 1080, 30 frames a second. It is made in code with
[Remotion](https://www.remotion.dev). The phone shows the real app with invented people, and everything on
screen follows the words of the voice.

The film itself is not kept here. The steps below make it in `out/`.

## Make it again

You need Node 22 or later, Python 3, ffmpeg and Flutter. Run all of this in `promo/`, unless it says otherwise.

1. Install what it needs.

   ```
   npm install
   pip install edge-tts
   npm install --no-save playwright
   npx playwright install chromium
   ```

2. Build the trial app, in `app/`. It has invented people, and its server address leads nowhere, so nothing is shared.
   Take the public push key from `app/tool/cloudflare_build.sh`.

   ```
   dart run tool/build_web.dart -t dev/trial.dart --dart-define=SUPABASE_URL=http://localhost:9 --dart-define=SUPABASE_PUBLISHABLE_KEY=none --dart-define=PUSH_PUBLIC_KEY=THE_PUBLIC_KEY
   ```

3. Make the parts.

   ```
   npm run prepare-files          copies the logo and the font
   npm run music                  the music
   node scripts/capture.mjs       films the app and the website, about 4 minutes
   node scripts/offline-map.mjs FOLDER   films the downloaded map, about 1 minute
   ```

   `FOLDER` holds `nairobi.pmtiles`, from the release `maps-1`. Only the Android app can download maps, and a browser
   cannot film that. So `dev/trial.dart` lets the browser show the question, and the map itself is drawn by the app's
   own code in a test, with no internet.

   The voice is in Git already, in `public/vo/`. It is only recorded again when the words change.

4. Look at it, then make the film.

   ```
   npm run studio                 play it in the browser
   npm run stills -- all          pictures from every scene, in out/stills
   npm run render
   npm run finish                 sets the loudness, and makes a small copy
   npm run captions               out/resow-tutorial.srt
   ```

`Captioned` is the same film with the words on screen:

```
npx remotion render src/index.ts Captioned out/captioned-raw.mp4 --codec h264 --crf 16 --color-space bt709
node scripts/finish.mjs out/captioned-raw.mp4 out/resow-tutorial-captioned
```

For the website, a lighter copy, its captions and the picture shown before it plays:

```
ffmpeg -i out/resow-tutorial.mp4 -c:v libx264 -preset slow -crf 26 -tune animation -pix_fmt yuv420p -c:a aac -b:a 96k -ac 1 -movflags +faststart ../website/films/tutorial.mp4
(echo WEBVTT; echo; sed 's/\([0-9][0-9]:[0-9][0-9]\),\([0-9]\{3\}\)/\1.\2/g' out/resow-tutorial.srt) > ../website/films/captions.vtt
ffmpeg -ss 67 -i out/resow-tutorial.mp4 -frames:v 1 ../website/films/tutorial.png
```


## The film for a phone

`Phone` is the same film for a phone held upright, 1080 by 1920, with the words on screen. It is made for WhatsApp,
Reels, TikTok and Shorts.

```
npm run stills -- -p all
npm run render-phone
node scripts/finish.mjs out/phone-raw.mp4 out/resow-tutorial-phone
```

Send `resow-tutorial-phone-small.mp4` on WhatsApp.

The voice, music, screens, taps and times are those of the wide film. Only the layout is its own, in `src/Upright.tsx`:

- `LOOKS` says how close the phone is and which part of the screen it shows. After a change of words or taps, check in
  the stills that every tap can be seen.
- Keep words and taps out of the top 220 pixels, the bottom 340, and the right-hand 120 in the lower half. The apps put
  their own buttons there.
- The captions stand on the front hill. A caption is left out when the same words are already under the headline.

## Change the words

1. Change the sentence in `scripts/script.json`.
2. Run `npm run voice`. It records every scene and gives the listener time between sentences. The scenes, taps and
   captions move to fit. The voice service is free and sometimes refuses for a while. Then try again later.
3. Look at the stills, then render, finish and make the captions again.

Some pictures wait for a certain word. If that word is gone, Remotion stops and names it. Change the `cue` in
`src/scenes.tsx` to a word that is still there.

`say` in `script.json` tells the voice how to say a word, such as Resow. The captions keep the normal spelling.
The large words on screen are in `src/scenes.tsx`.

Every sentence must be true of the released app. Check it in the app before you change it.

## What is where

| File | What it does |
| --- | --- |
| `scripts/script.json` | The words |
| `scripts/voice.py` | The voice: Ava, American, en-US-AvaMultilingualNeural |
| `scripts/pauses.py` | The pauses between sentences |
| `scripts/music.mjs` | The music, made in code |
| `scripts/capture.mjs` | Films the app and the website |
| `scripts/offline-map.mjs`, `offline_map_film.dart` | Films the downloaded map |
| `src/timing.ts` | When each scene and caption comes |
| `src/scenes.tsx` | The scenes, and what happens on the phone in both films |
| `src/Upright.tsx` | The layout of the film for a phone |
| `src/kit.tsx` | The phone, the moving words and the colours |

## Other settings

- `PLAYWRIGHT`: a file next to the `node_modules` folder that has Playwright, if it is not installed here.
- `BROWSER_PATH`: a Chrome for the stills. For the film, add `--browser-executable`.
- `HTTPS_PROXY` and `SSL_CERT_FILE`: only behind a proxy.

The map is from OpenStreetMap. Its credit must stay in the picture.

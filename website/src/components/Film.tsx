import { files, poster } from '../lib/films';

/**
 * Works without the script, with the browser's own controls. With it, our button starts the film. Nothing of the film is
 * fetched until somebody plays it. An iPhone plays it on the whole screen, because it isn't told to play it in the page.
 */
export const Film = () => (
  <div className="film" data-in="">
    <img src={poster.src} srcSet={poster.set} sizes="(min-width: 70rem) 67rem, 100vw" width={1920} height={1080}
      alt="A still from the video: a phone showing Resow, where a visit is being logged." loading="lazy" decoding="async" />
    <video controls preload="none" src={files.tutorial} aria-label="How Resow works">
      <track kind="captions" src={files.captions} srcLang="en" label="English" />
    </video>
    <button className="play" type="button" aria-label="Play the video">
      <svg viewBox="0 0 24 24" width="36" height="36" aria-hidden="true" fill="currentColor" stroke="currentColor" strokeWidth="2.5" strokeLinejoin="round"><path d="M8 5.5v13l10.5-6.5Z" /></svg>
    </button>
  </div>
);

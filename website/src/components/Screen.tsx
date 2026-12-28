import { screens } from '../lib/screens';
import { released } from './Frame';

/** One plain line that says what the pictures are. `kind` in screens/screens.json decides which. */
export const pictureNote = (names: string[]) =>
  names.every((n) => screens[n].kind === 'screenshot')
    ? 'Screenshots of Resow, with invented people.'
    : `Design drawings${released ? '' : ' of the app we’re building'}. The people are invented.`;

/** The top of any Android phone. Only a drawing: the pictures themselves have no status bar. */
const Bar = () => (
  <div className="bar" aria-hidden="true">
    <span>10:10</span>
    <svg viewBox="0 0 40 14" width="40" height="14" fill="currentColor">
      <path d="M8 13 0 4.6a11.6 11.6 0 0 1 16 0Z" />
      <rect x="22" y="2" width="15" height="10" rx="3" /><rect x="38" y="5" width="2" height="4" rx="1" />
    </svg>
  </div>
);

/**
 * Both looks are on the page and the stylesheet shows one, so they follow the visitor's choice and not the device's
 * setting. The dark one is lazy even when it is first, so nobody who stays with light downloads it.
 */
export function Screen({ name, first = false }: { name: string; first?: boolean }) {
  const s = screens[name];
  return (
    <div className="screen" data-in={first ? undefined : ''}>
      <div className="phone">
        <div className="glass">
          <Bar />
          <div className="shot">
      {(['light', 'dark'] as const).map((look) => {
        const eager = first && look === 'light';
        return (
          <picture key={look} className={look === 'light' ? 'by-day' : 'by-night'}>
            <source type="image/avif" srcSet={s[look].avif} sizes={s.sizes} />
            <img src={s[look].src} srcSet={s[look].webp} sizes={s.sizes} width={390} height={844} alt={s.alt}
              loading={eager ? 'eager' : 'lazy'} fetchPriority={eager ? 'high' : undefined} decoding="async" />
          </picture>
        );
      })}
          </div>
          <div className="pill" />
        </div>
      </div>
    </div>
  );
}

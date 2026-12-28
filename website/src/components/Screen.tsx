import { screens } from '../lib/screens';
import { released } from './Frame';

/** One plain line that says what the pictures are. `kind` in screens/screens.json decides which. */
export const pictureNote = (names: string[]) =>
  names.every((n) => screens[n].kind === 'screenshot')
    ? 'Screenshots of Resow, with invented people.'
    : `Design drawings${released ? '' : ' of the app we’re building'}. The people are invented.`;

/**
 * Both looks are on the page and the stylesheet shows one, so they follow the visitor's choice and not the device's
 * setting. The dark one is lazy even when it is first, so nobody who stays with light downloads it.
 */
export function Screen({ name, first = false }: { name: string; first?: boolean }) {
  const s = screens[name];
  return (
    <div className="screen" data-in={first ? undefined : ''}>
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
  );
}

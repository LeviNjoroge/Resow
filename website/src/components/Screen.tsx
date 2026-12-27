import { screens } from '../lib/screens';
import { released } from './Frame';

/** One plain line that says what the pictures are. `kind` in screens/screens.json decides which. */
export const pictureNote = (names: string[]) =>
  names.every((n) => screens[n].kind === 'screenshot')
    ? 'Screenshots of Resow, with invented people.'
    : `Design drawings${released ? '' : ' of the app we’re building'}. The people are invented.`;

export function Screen({ name, first = false }: { name: string; first?: boolean }) {
  const s = screens[name];
  const dark = '(prefers-color-scheme: dark)';
  return (
    <div className={first ? 'screen' : 'screen drift'}>
      <picture>
        {s.dark && <source media={dark} type="image/avif" srcSet={s.dark.avif} sizes={s.sizes} />}
        {s.dark && <source media={dark} type="image/webp" srcSet={s.dark.webp} sizes={s.sizes} />}
        <source type="image/avif" srcSet={s.light.avif} sizes={s.sizes} />
        <img src={s.light.src} srcSet={s.light.webp} sizes={s.sizes} width={390} height={844} alt={s.alt}
          loading={first ? 'eager' : 'lazy'} fetchPriority={first ? 'high' : undefined} decoding="async" />
      </picture>
    </div>
  );
}

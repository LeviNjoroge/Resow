import { screens } from '../lib/screens';

const captions: Record<string, string> = {
  drawing: 'A design drawing. The app is still being built, and the people are invented.',
  screenshot: 'A screenshot of Resow, with invented people.',
};

export function Screen({ name, caption = true, first = false }: { name: string; caption?: boolean | string; first?: boolean }) {
  const s = screens[name];
  const dark = '(prefers-color-scheme: dark)';
  const text = typeof caption === 'string' ? caption : caption ? captions[s.kind] : null;
  return (
    <figure className={first ? 'screen' : 'screen drift'}>
      <picture>
        {s.dark && <source media={dark} type="image/avif" srcSet={s.dark.avif} sizes={s.sizes} />}
        {s.dark && <source media={dark} type="image/webp" srcSet={s.dark.webp} sizes={s.sizes} />}
        <source type="image/avif" srcSet={s.light.avif} sizes={s.sizes} />
        <img src={s.light.src} srcSet={s.light.webp} sizes={s.sizes} width={390} height={844} alt={s.alt}
          loading={first ? 'eager' : 'lazy'} decoding="async" />
      </picture>
      {text && <figcaption>{text}</figcaption>}
    </figure>
  );
}

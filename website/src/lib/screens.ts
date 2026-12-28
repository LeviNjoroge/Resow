// Pictures of the app. Everything comes from the /screens folder:
//   screens/<name>.png        light
//   screens/<name>-dark.png   dark
// When real screenshots replace a drawing, keep the file name and set its `kind` to 'screenshot' in screens.json.
import { getImage } from 'astro:assets';
import type { ImageMetadata } from 'astro';
import list from '../../screens/screens.json';

const files = import.meta.glob<{ default: ImageMetadata }>('../../screens/*.png', { eager: true });
const widths = [320, 480, 640, 780];
const sizes = '(min-width: 62rem) 21rem, 19rem';

async function set(file: string) {
  const src = files[`../../screens/${file}.png`]?.default;
  if (!src) return null;
  const make = (format: 'avif' | 'webp', quality: number) => getImage({ src, widths, format, quality, width: 640 });
  const [avif, webp] = await Promise.all([make('avif', 54), make('webp', 82)]);
  return { avif: avif.srcSet.attribute, webp: webp.srcSet.attribute, src: webp.src };
}

export type Shot = {
  alt: string; kind: string; sizes: string;
  light: { avif: string; webp: string; src: string };
  dark: { avif: string; webp: string; src: string };
};

export const screens: Record<string, Shot> = {};
for (const [name, info] of Object.entries(list)) {
  const [light, dark] = await Promise.all([set(name), set(`${name}-dark`)]);
  if (!light || !dark) throw new Error(`screens/ needs ${name}.png and ${name}-dark.png`);
  screens[name] = { ...info, sizes, light, dark };
}

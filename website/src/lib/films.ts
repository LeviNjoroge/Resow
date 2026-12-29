// The tutorial video, from the /films folder. promo/ makes it.
import { getImage } from 'astro:assets';
import still from '../../films/tutorial.png';
import at from '../generated/films.json';

export const seconds = 104;
export const published = '2026-12-29';
export const files = at as { tutorial: string; captions: string };

const made = await getImage({ src: still, widths: [480, 800, 1280, 1920], format: 'webp', quality: 80, width: 1920 });
export const poster = { src: made.src, set: made.srcSet.attribute };

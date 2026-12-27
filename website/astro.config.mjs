import { defineConfig } from 'astro/config';
import react from '@astrojs/react';

export default defineConfig({
  site: 'https://resow.lensor.tech',
  // `npm run check` builds its second copy elsewhere.
  outDir: process.env.RESOW_DIST ?? './dist',
  trailingSlash: 'never',
  integrations: [react()],
  // privacy.html rather than privacy/index.html, so the address is /privacy with no redirect.
  build: { format: 'file', inlineStylesheets: 'always' },
  devToolbar: { enabled: false },
});

// Turns ../legal/*.md into pages. The words are never touched: only links between the files are pointed at their pages.
import { Marked } from 'marked';
import { pages } from './pages.mjs';

const files = import.meta.glob<string>('../../../legal/*.md', { eager: true, query: '?raw', import: 'default' });
const address = new Map(pages.filter((p) => p.kind === 'legal').map((p) => [p.file, p.path]));

const marked = new Marked({
  gfm: true,
  breaks: true, // keeps the lines of the contact address on separate lines
  walkTokens(token) {
    if (token.type === 'link' && address.has(token.href)) token.href = address.get(token.href)!;
  },
  renderer: {
    table(t) {
      const text = t.header.map((h) => h.text.replace(/"/g, '&quot;'));
      const head = t.header.map((h) => `<th role="columnheader" scope="col">${this.parser.parseInline(h.tokens)}</th>`).join('');
      const body = t.rows.map((r) => `<tr role="row">${r.map((c, i) => `<td role="cell" data-label="${text[i]}">${this.parser.parseInline(c.tokens)}</td>`).join('')}</tr>`).join('');
      return `<table class="table" role="table"><thead role="rowgroup"><tr role="row">${head}</tr></thead><tbody role="rowgroup">${body}</tbody></table>`;
    },
  },
});

export function legal(file: string): string {
  const source = files[`../../../legal/${file}`];
  if (!source) throw new Error(`legal/${file} is missing`);
  return marked.parse(source, { async: false });
}

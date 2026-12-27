import { Byline } from './Guides';

export function Legal({ html, updated, file }: { html: string; updated: string; file: string }) {
  return (
    <div className="wrap page">
      <article className="prose legal">
        <div data-legal={file} dangerouslySetInnerHTML={{ __html: html }} />
        <Byline updated={updated} by={false} />
      </article>
    </div>
  );
}

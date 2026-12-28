export function Legal({ html, file }: { html: string; file: string }) {
  return (
    <div className="wrap page">
      <article className="prose legal">
        <div data-legal={file} dangerouslySetInnerHTML={{ __html: html }} />
      </article>
    </div>
  );
}

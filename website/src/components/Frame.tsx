import type { ReactNode } from 'react';
import logo from '../../../brand/resow-logo.svg?raw';
import { byKey } from '../lib/pages.mjs';
import { release, donate } from '../site.config.mjs';

type Link = { path: string; short?: string };
const main = ['cover', 'return-visits', 'studies', 'pioneer', 'private', 'web-app', 'help'].map((k) => byKey[k] as Link);
const foot = [
  ['cover', 'return-visits', 'studies'], ['pioneer', 'private', 'web-app'],
  ['help', 'feedback', 'privacy-policy'], ['terms-of-use', 'notices', 'your-details'],
].map((list) => list.map((k) => byKey[k] as Link));

const Item = ({ to, here }: { to: Link; here: string }) => (
  <a href={to.path} aria-current={to.path === here ? 'page' : undefined}>{to.short}</a>
);

export function Header({ here }: { here: string }) {
  return (
    <header className="top">
      <div className="wrap">
        <a className="logo" href="/" aria-label="Resow, home" dangerouslySetInnerHTML={{ __html: logo.replace(/ role="img" aria-label="Resow"/, ' aria-hidden="true"') }} />
        <nav className="nav" aria-label="Main">
          {main.map((p) => <Item key={p.path} to={p} here={here} />)}
        </nav>
        <details className="menu">
          <summary>Menu</summary>
          <ul>{main.map((p) => <li key={p.path}><Item to={p} here={here} /></li>)}</ul>
        </details>
      </div>
    </header>
  );
}

export function Footer({ here }: { here: string }) {
  return (
    <footer className="foot">
      <div className="in">
        <div className="wrap">
          <nav aria-label="All pages">
            {foot.map((list, i) => (
              <ul key={i}>
                {list.map((p) => <li key={p.path}><Item to={p} here={here} /></li>)}
                {i === 2 && donate && <li><a href={donate}>Buy me a coffee</a></li>}
              </ul>
            ))}
          </nav>
          <Unofficial />
        </div>
      </div>
    </footer>
  );
}

export const Unofficial = () => (
  <p className="unofficial">
    Resow is unofficial. It is not affiliated with or endorsed by the Watch Tower Bible and Tract Society of Pennsylvania.
    The official website of Jehovah’s Witnesses is <a href="https://www.jw.org/">jw.org</a>.
  </p>
);

/** The download buttons after release, or a plain statement that there is nothing to download yet. */
export function GetResow({ children }: { children?: ReactNode }) {
  if (!release.android && !release.webApp) return <>{children}</>;
  return (
    <>
      {release.android && <a className="button" href={release.android}>Get it on Android</a>}
      {release.webApp && <a className={release.android ? 'button second' : 'button'} href={release.webApp}>Open the web app</a>}
    </>
  );
}

export const released = Boolean(release.android || release.webApp);

export function Related({ keys }: { keys: string[] }) {
  return (
    <nav className="related" aria-label="Related pages">
      <h2>Read next</h2>
      <ul className="list">
        {keys.map((k) => {
          const p = byKey[k] as { path: string; h1: string };
          return <li key={k}><a href={p.path}>{p.h1}</a></li>;
        })}
      </ul>
    </nav>
  );
}

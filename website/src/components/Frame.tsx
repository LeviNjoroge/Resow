import logo from '../../../brand/resow-logo.svg?raw';
import { byKey } from '../lib/pages.mjs';
import { androidLink, release, donate } from '../site.config.mjs';

type Link = { path: string; short?: string };
const foot = [
  ['install', 'feedback'], ['privacy-policy', 'terms-of-use'], ['your-details', 'notices'],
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
          <Item to={byKey.feedback as Link} here={here} />
          <a className="button small" href="/install" aria-current={here === '/install' ? 'page' : undefined}>Install</a>
        </nav>
      </div>
    </header>
  );
}

export function Footer({ here }: { here: string }) {
  return (
    <footer className="foot">
      <div className="wrap">
        <nav aria-label="All pages">
          {foot.map((list, i) => (
            <ul key={i}>
              {list.map((p) => <li key={p.path}><Item to={p} here={here} /></li>)}
              {i === 0 && donate && <li><a href={donate}>Buy me a coffee</a></li>}
            </ul>
          ))}
        </nav>
        <p className="unofficial">
          Resow is unofficial. It is not affiliated with or endorsed by the Watch Tower Bible and Tract Society of Pennsylvania.
          The official website of Jehovah’s Witnesses is <a href="https://www.jw.org/">jw.org</a>.
        </p>
        <p className="made">Developed by <a href="https://linkedin.com/in/LeviNjorogeJr" rel="author">Levi Njoroge Jr.</a></p>
      </div>
    </footer>
  );
}

const longDate = (iso: string) =>
  new Date(iso + 'T00:00:00Z').toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' });

export const Byline = ({ updated }: { updated: string }) => (
  <p className="byline">Last updated <time dateTime={updated}>{longDate(updated)}</time>.</p>
);

/** What is out: nothing, one of the two, or both. Every sentence about release comes from here. */
export const released = Boolean(androidLink || release.webApp);
export const notOut = !released ? 'Resow isn’t out yet.'
  : !androidLink ? 'The Android app isn’t out yet.'
  : !release.webApp ? 'The web app for iPhone and computers isn’t out yet.' : null;

/**
 * The install buttons. A button is shown only for what can really be installed today. The iPhone one goes to the steps,
 * because on an iPhone people must add Resow to the Home Screen before they save anyone. So does the Android one while
 * Resow is a file and not in Google Play, because Android asks a question first.
 */
export const InstallButtons = () => (
  <div className="install-buttons">
    {androidLink && <a className="button big" href={release.android ?? '/install#android'}>Install on Android</a>}
    {release.webApp && <a className={androidLink ? 'button big second' : 'button big'} href="/install#iphone">Install on iPhone</a>}
  </div>
);

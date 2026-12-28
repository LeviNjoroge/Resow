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

/** Only public/site.js can work this, so the stylesheet keeps its place empty until the script has run. */
const Look = () => (
  <button className="look" type="button" role="switch" aria-checked="false" aria-label="Dark mode">
    <svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path className="moon" d="M20 14.2A8.3 8.3 0 1 1 9.8 4a6.6 6.6 0 0 0 10.2 10.2Z" />
      <path className="sun" d="M12 8a4 4 0 1 1 0 8 4 4 0 0 1 0-8ZM12 2.5v1.8M12 19.7v1.8M2.5 12h1.8M19.7 12h1.8M5.3 5.3l1.25 1.25M17.45 17.45l1.25 1.25M5.3 18.7l1.25-1.25M17.45 6.55l1.25-1.25" />
    </svg>
    <span className="moon">Dark</span><span className="sun">Light</span>
  </button>
);

export function Header({ here, look }: { here: string; look: boolean }) {
  return (
    <header className="top">
      <div className="wrap">
        <a className="logo" href="/" aria-label="Resow, home" dangerouslySetInnerHTML={{ __html: logo.replace(/ role="img" aria-label="Resow"/, ' aria-hidden="true"') }} />
        <nav className="nav" aria-label="Main">
          <Item to={byKey.feedback as Link} here={here} />
          {look && <Look />}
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

/** One button for everybody. public/site.js adds the visitor's device to the address; without it, /install shows all three. */
export const InstallButton = () => (
  <>
    <p className="install-button"><a className="button big" href="/install">{released ? 'Install' : 'How to install it'}</a></p>
    <p className="under">
      For Android, iPhone and computers.{notOut && ` ${notOut}`}{!androidLink && release.webApp && ' The web app is.'}
    </p>
  </>
);

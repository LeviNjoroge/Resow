import { Byline, notOut, released } from '../components/Frame';
import { byKey } from '../lib/pages.mjs';
import { apkPath, release, waitlist, waitlistOpen } from '../site.config.mjs';

const OpenApp = () => release.webApp
  ? <a className="button" href={release.webApp}>Open the web app</a>
  : <>The link will be here.</>;

/** While Resow isn't in Google Play: the file, what Android asks, and how to keep your notes when you update. */
const Download = () => (
  <section className="option">
    <h3>Download the app</h3>
    {release.apk ? (
      <>
        <p>It protects your notes best.</p>
        <p className="act"><a className="button" href={apkPath!}>Download for Android</a></p>
        <p className="hint">Version {release.apk.version}, {Math.ceil(release.apk.bytes / 1e6)} MB. For Android 7 or later. Download it only from this page.</p>
        <ol>
          <li>Open the file. If Android asks, tap <strong>Settings</strong> and turn on <strong>Allow from this source</strong>.</li>
          <li>Tap <strong>Install</strong>, then <strong>Open</strong>. If Android offers to scan it, let it.</li>
        </ol>
        <p>
          To update, download it here again and install it over the old one. <mark>Don’t uninstall Resow first,</mark> because that
          removes your notes.
        </p>
      </>
    ) : <p>The file isn’t ready yet. You’ll find it here.</p>}
  </section>
);

/** A plain HTML form. The field called "website" is a trap for spam robots, hidden from people. */
const Play = () => (
  <section className="option" id="waitlist">
    <h3>Google Play</h3>
    {release.android ? (
      <>
        <p>It protects your notes best, and it updates itself.</p>
        <p className="act"><a className="button" href={release.android}>Install from Google Play</a></p>
      </>
    ) : waitlistOpen ? (
      <>
        <p>Coming soon. Join the waitlist, and we’ll write when it’s there.</p>
        <form className="join" method="post" action={waitlist.endpoint!} acceptCharset="utf-8">
          <div className="field">
            <label htmlFor="email">Your email</label>
            <input id="email" name="email" type="email" maxLength={254} required autoComplete="email" aria-describedby="email-hint" />
          </div>
          <div className="trap" aria-hidden="true">
            <label htmlFor="website">Leave this empty</label>
            <input id="website" name="website" type="text" tabIndex={-1} autoComplete="off" />
          </div>
          <button className="button" type="submit">Join the waitlist</button>
        </form>
        <p className="hint" id="email-hint">
          Google asks for testers first, so we may invite you to be one. We use your email only to tell you when Resow is on Google
          Play or needs testers, then delete it. <a href="/privacy">Privacy policy</a>
        </p>
      </>
    ) : <p>Coming soon.</p>}
  </section>
);

const Web = () => (
  <section className="option">
    <h3>Use the web app</h3>
    <p>{release.webApp && !release.android && !release.apk ? 'Ready today. ' : ''}Nothing to download, but the Android app protects your notes better.</p>
    <p className="act"><OpenApp /></p>
    <p>To keep it on your phone, open it in Chrome, tap the three dots, <strong>Install and create shortcut</strong>, then <strong>Install</strong>.</p>
  </section>
);

export function Install() {
  const p = byKey.install as { h1: string; updated: string };
  // What works today comes first.
  const android = release.android ? [Play, Web] : release.apk ? [Download, Play, Web] : [Web, Play, Download];
  return (
    <div className="wrap page">
      <div className="prose">
        <h1>{p.h1}</h1>
        <p>{released ? 'It’s free, with no account.' : 'There is nothing to install today.'}{notOut && ` ${notOut}`}</p>
        {/* Without the script these are links to three sections. With it they show one at a time, the visitor's own first. */}
        <nav className="devices" aria-label="Your device">
          <a href="#android">Android</a>
          <a href="#iphone">iPhone</a>
          <a href="#computer">Computer</a>
        </nav>

        <section className="panel" id="android">
          <h2>Android</h2>
          {android.map((Option, i) => <Option key={i} />)}
        </section>

        <section className="panel" id="iphone">
          <h2>iPhone or iPad</h2>
          <p>Do this before you save anything. Notes made in Safari don’t move to the Home Screen.</p>
          <ol>
            <li>Open Resow in <strong>Safari</strong>.<br /><OpenApp /></li>
            <li>Tap <strong>Share</strong>. It may be in the page menu, beside the address.</li>
            <li>Tap <strong>Add to Home Screen</strong>, then <strong>Add</strong>. If you don’t see it, tap <strong>View More</strong>.</li>
            <li>Open Resow from its <strong>new icon</strong>.</li>
          </ol>
          <p>Reminders work only from that icon, on iOS 16.4 or later.</p>
        </section>

        <section className="panel" id="computer">
          <h2>Computer</h2>
          <ol>
            <li>Open Resow in <strong>Chrome</strong>, <strong>Edge</strong> or <strong>Safari</strong>.<br /><OpenApp /></li>
            <li>
              Add it as an app:
              <ul>
                <li><strong>Chrome:</strong> three dots, <strong>Cast, save, and share</strong>, <strong>Install page as app</strong>.</li>
                <li><strong>Edge:</strong> three dots, <strong>More tools</strong>, <strong>Apps</strong>, <strong>Install this site as an app</strong>.</li>
                <li><strong>Safari:</strong> <strong>File</strong>, <strong>Add to Dock</strong>. It needs macOS Sonoma or later.</li>
              </ul>
            </li>
          </ol>
        </section>

        <section id="web-app" data-in="">
          <h2>If you use the web app</h2>
          <p>
            A browser protects your notes less than the Android app does, and Resow doesn’t encrypt them there. Keep your device
            locked, and don’t use a shared computer or a private window.
          </p>
          <p>
            <mark>Clearing the browser’s data can remove your notes,</mark> and we have no copy. Back up often, under <strong>More</strong>,{' '}
            <strong>Back up</strong>. A backup also carries notes to another device.
          </p>
        </section>
        <Byline updated={p.updated} />
      </div>
    </div>
  );
}

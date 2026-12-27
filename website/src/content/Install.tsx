import { Byline, notOut, released } from '../components/Frame';
import { byKey } from '../lib/pages.mjs';
import { apkPath, release } from '../site.config.mjs';

/** Step one of every web app list: a button when it is out, a plain sentence when it isn't. */
const OpenIn = ({ browser }: { browser: string }) => release.webApp
  ? <li>Open Resow in <strong>{browser}</strong>.<br /><a className="button" href={release.webApp}>Open the web app</a></li>
  : <li>Open the Resow web app in <strong>{browser}</strong>. The link will be here.</li>;

/** While Resow isn't in Google Play: the file, what Android asks, and how to keep your notes when you update. */
const FromHere = ({ apk }: { apk: { version: string; bytes: number } }) => (
  <>
    <ol>
      <li>
        On your phone, open this page in <strong>Chrome</strong> and download Resow.<br />
        <a className="button" href={apkPath!}>Download for Android</a><br />
        Version {apk.version}, {Math.ceil(apk.bytes / 1e6)} MB. It needs Android 7 or later.
      </li>
      <li>Open the file when it has downloaded. If Android says it can’t install apps from this source, tap <strong>Settings</strong>, turn on <strong>Allow from this source</strong> and go back.</li>
      <li>Tap <strong>Install</strong>, then <strong>Open</strong>. If Android offers to scan the app, let it.</li>
    </ol>
    <p>Resow isn’t in Google Play yet, so Android may warn you first. Download it only from this page.</p>
    <p>
      This app doesn’t update itself. For a newer version, come back here and install it over the one you have.
      {' '}<mark>Don’t uninstall Resow first,</mark> because that removes your notes.
    </p>
  </>
);

export function Install() {
  const p = byKey.install as { h1: string; updated: string };
  return (
    <div className="wrap page">
      <div className="prose">
        <h1>{p.h1}</h1>
        {released
          ? <p>It’s free, and you don’t need an account. Choose what you use.{notOut && <> {notOut}</>}</p>
          : <p><strong>{notOut}</strong> There is nothing to install today. When it’s ready, the buttons will be on this page, and these will be the steps.</p>}
        <ul className="jump">
          <li><a href="#android">Android</a></li>
          <li><a href="#iphone">iPhone or iPad</a></li>
          <li><a href="#computer">Computer</a></li>
        </ul>

        <h2 id="android">Android</h2>
        {release.apk && !release.android ? <FromHere apk={release.apk} /> : <ol>
          {release.android
            ? <li>Open Resow in <strong>Google Play</strong>.<br /><a className="button" href={release.android}>Install on Android</a></li>
            : <li>Open Resow in <strong>Google Play</strong>. The link will be here.</li>}
          <li>Tap <strong>Install</strong>, then <strong>Open</strong>.</li>
        </ol>}
        <p>
          {release.apk && !release.android ? 'Can’t install it?' : 'Can’t use Google Play?'} {release.webApp ? <a href={release.webApp}>Open the web app</a> : 'Open the web app'} in Chrome, tap the three dots, then <strong>Install and
          create shortcut</strong>, then <strong>Install</strong>. The Android app protects your notes better.
        </p>

        <h2 id="iphone">iPhone or iPad</h2>
        <p>Do this before you add anyone. Notes you save in Safari itself don’t move to the Home Screen.</p>
        <ol>
          <OpenIn browser="Safari" />
          <li>Tap <strong>Share</strong>. On an iPhone it may be inside the page menu, beside the address.</li>
          <li>Tap <strong>Add to Home Screen</strong>. You may need to scroll down or tap <strong>View More</strong> to see it.</li>
          <li>Leave <strong>Open as Web App</strong> on, and tap <strong>Add</strong>.</li>
          <li>Close Safari and open Resow from its <strong>new icon</strong>.</li>
        </ol>
        <p>Reminders need iOS or iPadOS 16.4 or later, and work only from that icon.</p>

        <h2 id="computer">Computer</h2>
        <ol>
          <OpenIn browser="Chrome, Edge or Safari" />
          <li>
            Add it as an app:
            <ul>
              <li><strong>Chrome:</strong> the three dots, <strong>Cast, save, and share</strong>, <strong>Install page as app</strong>.</li>
              <li><strong>Edge:</strong> the three dots, <strong>More tools</strong>, <strong>Apps</strong>, <strong>Install this site as an app</strong>.</li>
              <li><strong>Safari on a Mac:</strong> <strong>File</strong>, <strong>Add to Dock</strong>. This needs macOS Sonoma 14 or later.</li>
            </ul>
          </li>
          <li>Open Resow from its new icon.</li>
        </ol>

        <h2 id="web-app">If you use the web app</h2>
        <p>
          It keeps your notes in the browser, which protects them less than the Android app does. Resow doesn’t encrypt them there, so
          anyone who can use your unlocked device may be able to read them.
        </p>
        <ul>
          <li>Keep the device locked, and don’t use a shared computer or a private window.</li>
          <li>Back up often, under <strong>More</strong>, <strong>Back up</strong>. <mark>Clearing the browser’s data can remove your notes,</mark> and we have no copy.</li>
          <li>Notes don’t move between devices by themselves. A backup carries them across.</li>
        </ul>
        <Byline updated={p.updated} />
      </div>
    </div>
  );
}

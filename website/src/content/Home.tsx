import { Screen, pictureNote } from '../components/Screen';
import { InstallButton } from '../components/Frame';
import { donate, feedback } from '../site.config.mjs';

// `data-in` marks what public/site.js brings in as you scroll. Things that overlap share one.
export function Home() {
  return (
    <>
      <section className="hero">
        <div className="wrap">
          <div className="copy">
            <h1>Remember the people you visit</h1>
            <p className="lead">Resow is a free app that helps Jehovah’s Witnesses keep up with return visits.</p>
            <InstallButton />
          </div>
          <div className="rise"><Screen name="today" first /></div>
        </div>
        <svg className="hill" viewBox="0 0 1440 140" preserveAspectRatio="none" aria-hidden="true"><path d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
      </section>

      <div className="ground">
        <div className="wrap">
          <p className="note">{pictureNote(['today', 'log-visit', 'covering'])}</p>
          <div className="two">
            <section id="after">
              <div data-in="">
                <h2>Say goodbye first. Write it down after.</h2>
                <p>What you talked about, and when you’ll return. One screen, and you can skip any part.</p>
              </div>
              <Screen name="log-visit" />
            </section>
            <section id="cover">
              <div data-in="">
                <h2>A friend can cover while you’re away</h2>
                <p>Ask the person first, then send a private link. Your friend hands the visit back with new notes.</p>
              </div>
              <Screen name="covering" />
            </section>
          </div>
        </div>
      </div>
      <div className="fade" />

      <section className="section" id="more">
        <div className="wrap">
          <h2 data-in="">It also has</h2>
          <ul className="lines">
            <li data-in="">Reminders before each visit</li>
            <li data-in="">The lesson where a study stopped</li>
            <li data-in="">A map, even with no address</li>
            <li data-in="">Pioneer hours, if you want them</li>
            <li data-in="">Notes that open with no signal</li>
          </ul>
        </div>
      </section>

      <section className="section" id="private">
        <div className="wrap" data-in="">
          <h2>We can’t read your notes</h2>
          <div className="columns">
            <p>No account, no adverts, no tracking. Notes stay on your device, and what you share is locked before it leaves.</p>
            <p>
              The Android app encrypts them. A browser protects them less, so keep your device locked. Clearing the browser’s
              data can remove them.
            </p>
          </div>
          <p><a className="more" href="/privacy">Read the privacy policy</a></p>
        </div>
      </section>

      <section className="section" id="questions">
        <div className="wrap">
          <h2 data-in="">Questions</h2>
          <div className="columns answers">
            <div data-in="">
              <h3>Is Resow an official JW app?</h3>
              <p>No. It’s independent, and not made or approved by Jehovah’s Witnesses.</p>
            </div>
            <div data-in="">
              <h3>What does it cost?</h3>
              <p>
                Nothing.
                {donate && <> If you’d like to help, you can give through <a href={donate}>Buy Me a Coffee</a>. It unlocks nothing.</>}
              </p>
            </div>
            <div data-in="">
              <h3>What if I change my phone?</h3>
              <p>Make a backup and import it on the new one. Keep its passphrase safe, because we can’t reset it.</p>
            </div>
            <div data-in="">
              <h3>Did someone save notes about you?</h3>
              <p><a href="/your-details">Here is what you can ask for</a>.</p>
            </div>
          </div>
          <p className="aside" data-in="">
            {feedback.endpoint
              ? <>Something else? <a href="/feedback">Tell us</a>.</>
              : <><a href="/feedback">Feedback</a> opens when Resow is released.</>}
          </p>
        </div>
      </section>

      <section className="end" id="install">
        <svg className="hill" viewBox="0 0 1440 140" preserveAspectRatio="none" aria-hidden="true"><path d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
        <div className="deep">
          <div className="wrap">
            <div data-in="">
              <h2>Ready for your next visit</h2>
              <InstallButton />
            </div>
          </div>
        </div>
      </section>
    </>
  );
}

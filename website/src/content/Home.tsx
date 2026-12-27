import { Screen, pictureNote } from '../components/Screen';
import { InstallButtons, notOut, released } from '../components/Frame';
import { donate, feedback, release } from '../site.config.mjs';

const Where = () => (
  <>It will be free in Google Play for Android, and a web app for iPhone, iPad and computers.</>
);

export function Home() {
  return (
    <>
      <section className="hero">
        <div className="wrap">
          <div className="copy">
            <h1>Remember the people you visit</h1>
            <p className="lead">
              Resow is a free return visit app for Jehovah’s Witnesses. Write a few lines after you leave,
              and it tells you when to go back and where you stopped.
            </p>
            {released ? (
              <>
                <InstallButtons />
                <p className="under">
                  {notOut && <>{notOut} </>}
                  {release.webApp && <>On a computer? <a href={release.webApp}>Open the web app</a></>}
                  {!release.webApp && <a href="/install">How to install it</a>}
                </p>
              </>
            ) : (
              <div className="soon">
                <p><strong>{notOut}</strong> We’re still building what you see here. <Where /></p>
                <p><a className="more" href="/install">How you’ll install it</a></p>
              </div>
            )}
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
              <h2>Say goodbye first. Write it down after.</h2>
              <p>
                What you talked about, what to cover next time, and when you’ll return. It’s one screen, and you can skip any part.
                If nobody was home, <mark>one tap</mark> keeps the day and time.
              </p>
              <Screen name="log-visit" />
            </section>
            <section id="cover">
              <h2>A friend can cover while you’re away</h2>
              <p>
                Ask the person first, then send your friend a private link. They visit while you’re gone, and hand the person back
                with their new notes when you’re home.
              </p>
              <Screen name="covering" />
            </section>
          </div>
        </div>
      </div>
      <div className="fade" />

      <section className="section" id="more">
        <div className="wrap">
          <h2>And a few more things</h2>
          <p className="big">
            Resow reminds you the day before a visit, and again an hour before. It keeps the lesson and the exact place where each Bible
            study stopped. It puts people on a map, even where there’s no address. It counts pioneer hours, only if you want it to.
            And your notes open with no signal.
          </p>
        </div>
      </section>

      <section className="section" id="private">
        <div className="wrap">
          <h2>We can’t read your notes</h2>
          <div className="columns">
            <p>
              No account, no adverts, no tracking. Your notes stay on your phone or in your browser. When you share a person, the details
              are locked on your device before they leave it, and we have no key.
            </p>
            <p>
              On Android, Resow encrypts your notes. A browser protects them less, so on an iPhone or a computer keep the device
              locked. Clearing the browser’s data can also remove them.
            </p>
          </div>
          <p><a className="more" href="/privacy">Read the privacy policy</a></p>
        </div>
      </section>

      <section className="section" id="questions">
        <div className="wrap">
          <h2>Questions</h2>
          <div className="columns answers">
            <div>
              <h3>Is Resow an official JW app?</h3>
              <p>No. It’s an independent project, not made or approved by Jehovah’s Witnesses or any related organisation.</p>
            </div>
            <div>
              <h3>What does it cost?</h3>
              <p>
                Nothing. There are no paid features.
                {donate && <> If you’d like to help, you can give through <a href={donate}>Buy Me a Coffee</a>. It unlocks nothing.</>}
              </p>
            </div>
            <div>
              <h3>What if I lose or change my phone?</h3>
              <p>
                Make a backup under <strong>More</strong>, <strong>Back up</strong>, and import it on the new phone. It’s locked with a
                passphrase you choose. We have no copy and can’t reset the passphrase, so keep both safe.
              </p>
            </div>
            <div>
              <h3>How do I delete what I saved?</h3>
              <p>
                You can delete anyone from their own page. To delete everything, uninstall the Android app or clear the web app’s
                data. If somebody saved notes about you, <a href="/your-details">read this</a>.
              </p>
            </div>
          </div>
          <p className="aside">
            Is yours missing, or do you have an idea?{' '}
            {feedback.endpoint
              ? <a href="/feedback">Send us feedback</a>
              : <><a href="/feedback">Feedback</a> opens when Resow is released.</>}
          </p>
        </div>
      </section>

      <section className="deep" id="install">
        <div className="wrap">
          <h2>{released ? 'Put Resow on your phone' : 'Coming to your phone'}</h2>
          {released ? (
            <>
              <p>It’s free, and it opens ready to use.{notOut && <> {notOut}</>}</p>
              <InstallButtons />
              <p className="under"><a href="/install">Steps for every phone and computer</a></p>
            </>
          ) : (
            <>
              <p>{notOut} <Where /> There’s no date yet. When it’s ready, the install buttons will be right here.</p>
              <p><a className="more" href="/install">How you’ll install it</a></p>
            </>
          )}
        </div>
      </section>
    </>
  );
}

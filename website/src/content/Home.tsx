import { Screen } from '../components/Screen';
import { screens } from '../lib/screens';
import { GetResow, released } from '../components/Frame';

const notes: Record<string, string> = {
  drawing: 'Design drawings of the app we’re building. The people are invented.',
  screenshot: 'Screenshots of Resow, with invented people.',
};

export function Home() {
  return (
    <>
      <section className="hero hero-back">
        <div className="wrap">
          <div className="copy">
            <h1>The return visit app that lets a friend cover for you</h1>
            <p className="lead">
              Resow is a free return visit app for Jehovah’s Witnesses. Hand someone over while you’re away,
              and your friend’s notes come home when you do.
            </p>
            {!released && (
              <p className="status soft">
                It’s being built now, for Android and as a <a href="/web-app">web app</a> for iPhone and any browser. There is nothing to download yet.
              </p>
            )}
            <div className="actions">
              <GetResow><a className="button" href="/share-a-return-visit">Cover a visit</a></GetResow>
              <a className="more" href="/private-ministry-app">What stays private</a>
            </div>
          </div>
          <div className="rise">
            <Screen name="covering" caption={false} first />
          </div>
        </div>
        <svg className="hill" viewBox="0 0 1440 140" preserveAspectRatio="none" aria-hidden="true"><path d="M0 140V96C260 22 560 0 860 14c240 11 430 48 580 92v34Z" /></svg>
      </section>

      <div className="ground">
        <div className="wrap"><p className="note">{notes[screens.covering.kind]}</p></div>
        <section className="section cover">
          <div className="wrap pair">
            <div className="text">
              <h2>Daniel is away for three weeks. Grace still gets her visit.</h2>
              <ol className="steps">
                <li>
                  <h3>Daniel chooses what to share</h3>
                  <p>Her name and where she lives, perhaps her phone number and the next visit. Only what he ticks is sent, and only once he confirms that Grace agreed.</p>
                </li>
                <li>
                  <h3>Ruth visits</h3>
                  <p>Grace appears in Ruth’s list, marked “for Daniel”. Ruth can move the time to suit them both. Daniel’s phone goes quiet about it.</p>
                </li>
                <li>
                  <h3>Ruth hands Grace back</h3>
                  <p>Her new visits join Daniel’s notes with her name on them. He knows exactly where to pick up. Ruth’s copy deletes itself 14 days later.</p>
                </li>
              </ol>
              <p className="actions"><a className="more" href="/share-a-return-visit">How to share a return visit</a></p>
            </div>
            <div className="phones">
              <Screen name="accept" caption="Ruth is asked first." />
              <Screen name="hand-back" caption="Only the new visits go home." />
            </div>
          </div>
        </section>
      </div>
      <div className="fade" />

      <section className="section">
        <div className="wrap pair flip">
          <div className="text">
            <h2>Say goodbye first. Write it down after.</h2>
            <p>
              A notebook at the door can make a person feel watched. Resow is made for the walk back to the gate:
              what you talked about, what to cover next time, and when you’ll return.
            </p>
            <p>
              It’s one screen, and you can skip any part of it. If nobody was home, <mark>one tap</mark> keeps the day and time.
            </p>
            <p className="actions"><a className="more" href="/how-to-keep-track-of-return-visits">What’s worth writing down</a></p>
          </div>
          <Screen name="log-visit" caption={false} />
        </div>
      </section>

      <section className="section">
        <div className="wrap pair">
          <div className="text">
            <p className="quote">Time to resow with Mary.</p>
            <p className="after-quote">
              To resow is to sow seed again. Here it means going back to someone to carry on a Bible conversation.
            </p>
            <p>
              Resow is made to remind you the day before a visit and again an hour before, with the thread of your last
              talk beside the name. An hour after, it asks how things went. On Android this works with no internet.
            </p>
          </div>
          <Screen name="today" caption={false} />
        </div>
      </section>

      <section className="deep">
        <div className="wrap">
          <div className="wide">
            <h2>We can’t read your notes, because we never have them.</h2>
            <div className="columns">
            <p>
              There is no account, no advertising and no tracking. Your records stay on your phone or in your browser.
              If you share someone, their details are locked on your device first, and the key never reaches us.
            </p>
            <p>
              On Android your records are made to be encrypted as well. A browser protects them less well, so on iPhone it matters more that you keep
              the phone locked.
            </p>
            </div>
            <p className="actions"><a className="more" href="/private-ministry-app">What is stored, and where</a></p>
          </div>
        </div>
      </section>

      <section className="section">
        <div className="wrap pair flip">
          <div className="text">
            <h2>On an iPhone, it opens in the browser</h2>
            <p>
              Resow comes in two forms: an app for Android, and a web app for iPhone, iPad and computers. The web app needs no app store.
              You add it to your Home Screen and open it from its own icon.
            </p>
            <p>
              They aren’t equal, and you should know that first. The web app keeps your records in the browser, where Resow doesn’t encrypt
              them, and <mark>clearing the browser’s data can remove them.</mark> Keep the phone locked and back up often.
            </p>
            {released && <p className="actions"><GetResow /></p>}
            <p className="actions"><a className="more" href="/web-app">How the web app works</a></p>
          </div>
          <Screen name="install-iphone" caption={false} />
        </div>
      </section>

      <section className="section">
        <div className="wrap pair top-align">
          <div className="text">
            <h2>Useful today, even on paper</h2>
            <p>These guides don’t need the app.</p>
            <ul className="list">
              <li><a href="/how-to-keep-track-of-return-visits">How to keep track of return visits</a><p>Five things to note, and a weekly look back.</p></li>
              <li><a href="/bible-study-tracker">Keeping a Bible study on track</a><p>Where you stopped, and what was left open.</p></li>
              <li><a href="/pioneer-hours">Planning pioneer hours</a><p>A steady pace, with room for a slow week.</p></li>
            </ul>
          </div>
          <div className="text">
            <h2>Fair questions</h2>
            <div className="answers">
              <div>
                <h3>Is Resow an official JW app?</h3>
                <p>No. It’s an independent project, not made or approved by Jehovah’s Witnesses or any related organisation.</p>
              </div>
              <div>
                <h3>What does it cost?</h3>
                <p>Nothing. There are no paid features. Donations will be voluntary and unlock nothing.</p>
              </div>
              {!released && (
                <div>
                  <h3>When can I use it?</h3>
                  <p>There’s no date yet. When it’s ready, the links will be on this page.</p>
                </div>
              )}
              <div>
                <h3>Will it work on an iPhone?</h3>
                <p>Yes, as a web app you add to the Home Screen. An App Store version may come later. <a href="/web-app#iphone">How to install it</a></p>
              </div>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}

import type { ReactNode } from 'react';
import { Screen } from '../components/Screen';
import { GetResow, Related, released } from '../components/Frame';
import { byKey } from '../lib/pages.mjs';
import { feedback, site } from '../site.config.mjs';

export const longDate = (iso: string) =>
  new Date(iso + 'T00:00:00Z').toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' });

export function Byline({ updated, by = true }: { updated: string; by?: boolean }) {
  return <p className="byline">{by && `Written by ${site.author}. `}Last updated <time dateTime={updated}>{longDate(updated)}</time>.</p>;
}

function Guide({ page, related, children }: { page: string; related: string[]; children: ReactNode }) {
  const p = byKey[page] as { h1: string; updated: string };
  return (
    <div className="wrap page">
      <article className="prose">
        <h1>{p.h1}</h1>
        {children}
        <Byline updated={p.updated} />
      </article>
      <Related keys={related} />
    </div>
  );
}

const Soon = ({ children }: { children?: ReactNode }) =>
  released ? null : <p className="soft">Resow is still being built, so this describes what it is made to do. {children}</p>;

export function ReturnVisits() {
  return (
    <Guide page="return-visits" related={['cover', 'studies']}>
      <p>
        To keep track of return visits, write five short things within a few minutes of leaving each door: who, where,
        what you talked about, what to cover next, and when you’ll go back. Then look through the whole list once a week
        so nobody slips away.
      </p>
      <p>That’s the method. It works in a pocket notebook, a phone’s notes or an app. The rest of this page makes it easier to keep up.</p>

      <h2>Write after you leave, not at the door</h2>
      <p>
        Writing while someone is talking pulls your eyes away, and it can make them wonder what you’re recording. Say goodbye,
        walk on until you’re out of sight, then stop and write while the words are fresh. If you’re working with a
        partner, ask what they remember. They were probably listening for different things.
      </p>

      <h2>The five things worth noting</h2>
      <ol>
        <li><strong>Who.</strong> A name, or a kind description if you didn’t get one. “Man with the red bicycle” is enough to find him again.</li>
        <li><strong>Where.</strong> An address, or a landmark a friend could follow: “green door behind the pharmacy”.</li>
        <li><strong>What you talked about.</strong> One line. The scripture you read and, more useful still, what they said about it.</li>
        <li><strong>What comes next.</strong> The question you left open. This is the line that makes the next visit easy to start.</li>
        <li><strong>When.</strong> A real day and time, not “next week”. If they told you when they’re usually free, keep that as well.</li>
      </ol>
      <p>A finished note can be this short:</p>
      <p className="sample">
        <mark>Mary, green door behind the pharmacy. Read Psalm 37. She asked why God allows suffering. Start there.
        Saturday, 2:00 pm.</mark>
      </p>

      <h2>Leave a reason to come back</h2>
      <p>
        It’s hard to return to “we had a nice chat”. Before you leave, raise one question you haven’t answered yet and
        agree when you’ll talk about it. Write the question down word for word. It’s your opening line next time.
      </p>

      <h2>When nobody is home</h2>
      <p>
        Note the day and the time, even though nothing happened. After three tries you may see that you always call on
        Sunday afternoons. Try a weekday evening before you decide they aren’t interested.
      </p>

      <h2>Look back once a week</h2>
      <p>Ten minutes is plenty. Go through every name and ask three questions:</p>
      <ul>
        <li>Is there a day set for the next visit? If not, choose one now.</li>
        <li>Is anyone overdue? Go to them first this week.</li>
        <li>Will I be away? <a href="/share-a-return-visit">Ask a friend to cover</a> rather than leaving a long gap.</li>
      </ul>

      <h2>Keep notes you’d be happy for them to read</h2>
      <p>
        These are real people, and they may ask what you wrote. Leave out health, money and family troubles
        unless you need them to be kind next time. Keep the notebook closed or the phone locked. If someone asks you
        not to call again, respect it, and delete what you wrote about them.
      </p>

      <h2>How Resow is made to help</h2>
      <Soon />
      <p>
        The visit screen asks for the same few things, and you can skip any of them. The next visit gets a reminder the
        day before and an hour before. “Not at home” takes one tap, and after three misses at similar times Resow
        suggests another time.
      </p>
      <Screen name="person" />
    </Guide>
  );
}

export function Cover() {
  return (
    <Guide page="cover" related={['return-visits', 'private']}>
      <p>
        To share a return visit, ask the person first, then give a friend four things: the name, the place, the last
        conversation and the best time to call. In Resow you’ll do that with a private link, and your friend’s new notes
        come back to you when they’re finished.
      </p>
      <p>You can do most of this without the app too, so here is the careful way to do it either way.</p>

      <h2>Ask the person first</h2>
      <p>
        What someone tells you about their life and beliefs was said to you. Before you pass on a name or an address, check that they’re
        happy with it. You can say it plainly:
      </p>
      <p className="sample"><mark>“I’m away until the 14th. Would you mind if my friend Ruth came by instead?”</mark></p>
      <p>If they’d rather wait for you, let them. Set a date for when you’re home and leave it there.</p>

      <h2>Pass on what helps, and nothing else</h2>
      <ul>
        <li>Their name, and how to find the door.</li>
        <li>What you last talked about, and the question you left open.</li>
        <li>When they’re usually free, and anything that makes a visit easier: “likes to talk on the balcony”.</li>
        <li>How long you’ll be gone, so your friend knows when it ends.</li>
      </ul>
      <p>
        Leave out what your friend doesn’t need. A photo of your whole notebook page gives away everyone else on it.
      </p>

      <h2>Agree how it ends</h2>
      <p>
        Covering goes wrong quietly. Two people call in the same week, or nobody does because each thinks the other will.
        Decide together whether your friend covers for a number of visits, a number of weeks, or until you’re back. Then make sure their
        notes reach you, and that they delete their copy.
      </p>

      <h2>How sharing is made to work in Resow</h2>
      <Soon />
      <ol>
        <li><strong>You choose the details.</strong> Tick what to send, and confirm that the person agreed. That box starts empty every time.</li>
        <li><strong>You send a link.</strong> Use any chat app. The link works once, for seven days, and you can cancel it until it’s collected.</li>
        <li><strong>Your friend accepts.</strong> They choose how long they’ll cover. On your phone the person turns grey and the reminders stop.</li>
        <li><strong>They visit.</strong> On their phone the name is marked “for Daniel”, or whatever yours is, so it’s always clear whose visit it is. They can move the time.</li>
        <li><strong>They hand back.</strong> A second link brings only the new visits home, each with their name on it. Their copy stays grey for 14 days, then deletes itself.</li>
      </ol>
      <p>
        Plans change, so you can take the person back at any time, even if your friend never hands them back. You can also hand over several people at once.
      </p>
      <Screen name="share" />

      <h2>Who can see the details on the way</h2>
      <p>
        They’re locked on your phone before they leave it. Our server passes on a package it can’t open, and erases it
        once your friend has it, or after seven days. The key travels inside the link itself.
      </p>
      <p>
        That means the link is the thing to look after. <mark>Anyone who has it before your friend does can open it,</mark> so
        send it to one person, not to a group.
      </p>
      <p><a href="/private-ministry-app">Read what Resow stores, and where</a></p>
    </Guide>
  );
}

export function Studies() {
  return (
    <Guide page="studies" related={['return-visits', 'pioneer']}>
      <p>
        A good Bible study tracker holds four things for each student: the lesson you’re on, the exact place you stopped,
        the question still open, and what to prepare for next time. Fill it in right after the study and you’ll never
        have to open with “now, where were we?”
      </p>

      <h2>What to note after each study</h2>
      <ul>
        <li><strong>The place, not just the lesson.</strong> “Lesson 8, from question 3” saves five minutes at the start of the next one.</li>
        <li><strong>What they put in their own words.</strong> If they can explain it back to you, it has gone in. If they couldn’t, start there.</li>
        <li><strong>What they asked.</strong> Write the question as they said it, and bring an answer.</li>
        <li><strong>What they plan to do.</strong> Read a chapter, invite a sister, come to a meeting. Ask about it next time.</li>
      </ul>

      <h2>Prepare from the note, not from memory</h2>
      <p>
        Read your last note the evening before. Choose one scripture for the question left open, and decide what you can
        leave out if time runs short. Two unhurried questions do more good than six rushed ones.
      </p>

      <h2>When a study slows down</h2>
      <p>
        Your notes will show it before you feel it: two moved dates, a lesson that has taken a month, shorter answers.
        Don’t read it as failure. Try a different time, a shorter study, or a week that’s simply a friendly visit. Ask what
        they’d like to look at next.
      </p>

      <h2>Track progress, not people</h2>
      <p>
        A lesson number tells you where to open the book. It doesn’t say how close someone feels to God. Keep the notes kind, short and true,
        and write nothing you wouldn’t want your student to read.
      </p>

      <h2>If you’re away</h2>
      <p>
        A study that pauses for three weeks can be hard to restart. With your student’s agreement, <a href="/share-a-return-visit">ask a friend to cover</a>,
        and pass on the exact place you stopped.
      </p>

      <h2>How Resow is made to help</h2>
      <Soon />
      <p>
        A return visit becomes a study in place, so every earlier conversation stays with it. You’ll see the current lesson
        and where you stopped, and you can note which items you used and what you covered from each. Titles are typed by you, or added as a link. Resow contains
        no publications.
      </p>
      <Screen name="study" />
    </Guide>
  );
}

export function Pioneer() {
  return (
    <Guide page="pioneer" related={['return-visits', 'studies']}>
      <p>
        Take the year’s goal, subtract what you’ve already done, and divide what’s left by the weeks you’ll really be free.
        That gives you a weekly pace you can plan around, whether you’re a regular pioneer or serving as an auxiliary for a month.
      </p>

      <h2>Where to find the current goals</h2>
      <p>
        Hour requirements have changed over the years, and older articles still show the old ones. Look them
        up on <a href="https://www.jw.org/">jw.org</a>, or ask an elder in your congregation, before you plan.
      </p>
      <p>
        <strong>We don’t list the figures here.</strong> We couldn’t confirm them on jw.org when this page was written, on 27 December 2026, and a wrong
        number could upset a whole year’s plan. They’ll be added once they’re checked, with the date.
      </p>

      <h2>Set a pace that survives a bad week</h2>
      <ol>
        <li><strong>Count the weeks you’ll have.</strong> Take out holidays, assemblies, exams and the season when you’re always unwell.</li>
        <li><strong>Divide the hours left by those weeks,</strong> not by every week on the calendar.</li>
        <li><strong>Put days to it.</strong> “Tuesday and Thursday mornings, Saturday until two” is a plan. A number alone isn’t.</li>
        <li><strong>Aim a little above.</strong> A small cushion early in the year is worth more than a sprint at the end.</li>
      </ol>

      <h2>Write down time the same day</h2>
      <p>
        Hours rebuilt from memory at the end of the month are guesses. Note the minutes when you get home, and add them up
        on one fixed day each week. If you aren’t sure whether something counts, ask rather than guess.
      </p>

      <h2>If you fall behind</h2>
      <p>
        Work the pace out again from today. Spread over the weeks that remain, the gap is often smaller than it feels.
        Then change one thing: a second morning, an evening of letters or calls, a day out with another pioneer. If illness or
        family means it won’t work, talk to the elders early.
      </p>

      <h2>Fill the hours with people</h2>
      <p>
        The time goes best when you know who you’re going to see. Before each week, choose the return visits that are due and plan the
        mornings around them. <a href="/how-to-keep-track-of-return-visits">Keeping track of return visits</a> makes this much easier.
      </p>

      <h2>How Resow is made to help</h2>
      <Soon />
      <p>
        Pioneer mode is off unless you want it. Turn it on and choose regular, auxiliary or a campaign month. Every goal can be
        edited, so it always matches what applies to you. Your hours sit with your visits in the calendar, and at the end of the month you can copy the total as text.
      </p>
      <Screen name="schedule" />
    </Guide>
  );
}

export function Private() {
  return (
    <Guide page="private" related={['cover', 'help']}>
      <p>
        A private ministry app should keep your notes on your own device and be unable to read them itself. Resow is made that way:
        there’s no account, no advertising and no tracking, and your records leave your phone only when you share or export them.
      </p>
      <p>
        This page is the short explanation. The <a href="/privacy">privacy policy</a> is the full one, and it’s the one that counts.
      </p>

      <h2>What stays with you</h2>
      <p>
        Names, places, notes, pins, photos, recordings, studies and hours are all kept on your device. We have no copy. The other
        side of that is real: if you lose the phone and have no backup, <mark>we can’t bring anything back.</mark>
      </p>

      <h2>What our server can see when you share</h2>
      <p>
        Your phone locks the details before sending them. The server holds the locked package until your friend collects it, for seven
        days at most, and then erases it.
      </p>
      <Table head={['', 'Can our server see it?']} rows={[
        ['The person’s name, place and notes', 'No. They’re inside the locked package'],
        ['The key that opens the package', 'No. It’s in the part of the link that browsers don’t send'],
        ['That a package exists, and when', 'Yes, until it’s collected, cancelled or expires'],
        ['Your network address', 'Only scrambled, for up to about a day, to stop abuse'],
      ]} />

      <h2>Android and iPhone aren’t equal here</h2>
      <p>
        On Android, records are made to be encrypted on the phone, with the key kept in the phone’s own secure storage.
      </p>
      <p>
        On iPhone, Resow is a web app, and a browser has no equal place to keep a key. Anyone who can use your unlocked phone may be able to read your notes.
        Lock the phone, and back up often, because a browser can also clear what it has saved.
      </p>

      <h2>Reminders</h2>
      <p>
        On Android, your phone makes the reminders itself. On the web app you can choose to turn them on, and our server then
        stores a delivery address and a time, never a name. Your phone looks the name up when the reminder arrives, and
        you can hide names altogether.
      </p>

      <h2>The people in your notes</h2>
      <p>
        Privacy isn’t only yours. The people you visit have a say in what’s written about them. Share someone only when they’ve
        agreed, and delete them if they ask. If someone wrote notes about <em>you</em>, <a href="/your-details">this page is for you</a>.
      </p>

      <h2>This website</h2>
      <p>
        No cookies, no analytics, no fonts or scripts from other companies. In fact it has no scripts at all.{feedback.endpoint && <> If you send <a href="/feedback">feedback</a>, we receive what you type there.</>}
      </p>
    </Guide>
  );
}

export function WebApp() {
  return (
    <Guide page="web-app" related={['help', 'private']}>
      <p>
        The Resow web app is Resow in your browser, for an iPhone, an Android phone or a computer. You open one address and add it to your
        Home Screen or Dock. There’s no app store and no account, and it’s free.
      </p>
      {released
        ? <p className="actions"><GetResow /></p>
        : <p className="soft">It’s still being built, so there is nothing to open yet. This page describes what it is made to do, and the link will be here when it’s ready.</p>}

      <h2 id="which">Which one should you use?</h2>
      <p>
        On an Android phone, choose the Android app. It protects your records better. On an iPhone or a computer, the web app is the way to
        use Resow.
      </p>
      <Table head={['', 'Android app', 'Web app']} rows={[
        ['Where records stay', 'On your phone', 'In the browser you use'],
        ['Encrypted by Resow', 'Yes', 'No. Anyone who can use your unlocked device may be able to read them'],
        ['What can remove them', 'Deleting the app, or losing the phone', 'The same, and also clearing the browser’s data'],
        ['Reminders', 'Made by your phone, with no internet', 'Sent over the internet, if you turn them on'],
        ['Opening a shared link', 'Tap it', 'Copy it, then paste it into Resow'],
      ]} />
      <p>
        Your records don’t move between devices by themselves. A <a href="/help#back-up">backup</a> carries them from one to the other.
      </p>
      <Screen name="welcome-web" />

      <h2 id="look-after">Look after your records</h2>
      <ul>
        <li><strong>Keep the device locked.</strong> The web app relies on that lock, because a browser has no safe place of its own for a key.</li>
        <li><strong>Back up often.</strong> Once a month is good, and after any week with several new people.</li>
        <li><strong>Take care when you clear browsing data.</strong> We have no copy, so <mark>your people and notes could be gone.</mark></li>
        <li><strong>Don’t use it on a shared or public computer,</strong> or in a private window.</li>
      </ul>

      <h2 id="iphone">Install it on an iPhone or iPad</h2>
      <p>Do this before you add anyone. What you save in Safari itself doesn’t carry over to the Home Screen.</p>
      <ol>
        <li>Open the web app in <strong>Safari</strong>.</li>
        <li>Tap <strong>Share</strong>. If you can’t see it, tap the page menu button beside the address first.</li>
        <li>Scroll down and tap <strong>Add to Home Screen</strong>. If <strong>Open as Web App</strong> is shown, leave it on.</li>
        <li>Tap <strong>Add</strong>.</li>
        <li>Close Safari and open Resow from its <strong>new icon</strong>. Now add your first person.</li>
      </ol>
      <p>Reminders need iOS or iPadOS 16.4 or later, and work only from the Home Screen icon.</p>

      <h2 id="android">Install it on Android with Chrome</h2>
      <p>The Android app is the better choice if you can install it. If you can’t, the web app works too.</p>
      <ol>
        <li>Open the web app in <strong>Chrome</strong>.</li>
        <li>Tap the three dots, then <strong>Install and create shortcut</strong>.</li>
        <li>Tap <strong>Install</strong>, and open Resow from its icon.</li>
      </ol>

      <h2 id="computer">Install it on a computer</h2>
      <h3>Chrome</h3>
      <p>
        Choose the three dots, then <strong>Cast, save, and share</strong>, then <strong>Install page as app</strong>. There may also be an
        install button in the address bar.
      </p>
      <h3>Edge</h3>
      <p>
        Choose the three dots, then <strong>More tools</strong>, <strong>Apps</strong> and <strong>Install this site as an app</strong>.
      </p>
      <h3>Safari on a Mac</h3>
      <p>
        You need macOS Sonoma 14 or later. In the menu bar choose <strong>File</strong>, then <strong>Add to Dock</strong>, then <strong>Add</strong>. As on
        iPhone, open Resow from the Dock before you add anyone, because it doesn’t share records with Safari.
      </p>
      <p>Browsers rename their menus from time to time. If a step looks different, search your browser’s help for “install a web app”.</p>
    </Guide>
  );
}

export function Table({ head, rows }: { head: string[]; rows: ReactNode[][] }) {
  return (
    <table className="table" role="table">
      <thead role="rowgroup"><tr role="row">{head.map((h, i) => <th key={i} role="columnheader" scope="col">{h || 'What'}</th>)}</tr></thead>
      <tbody role="rowgroup">
        {rows.map((r, i) => (
          <tr key={i} role="row">{r.map((c, j) => <td key={j} role="cell" data-label={head[j] || undefined}>{c}</td>)}</tr>
        ))}
      </tbody>
    </table>
  );
}

const questions: [string, string, ReactNode][] = [
  ['iphone', 'How do I install Resow on an iPhone?', <>
    <p>Add it to your Home Screen from Safari before you save anyone. Records saved in Safari itself don’t move across.</p>
    <ol>
      <li>Open the Resow web app in Safari and tap <strong>Share</strong>. On some iPhones it’s inside the page menu beside the address.</li>
      <li>Choose <strong>Add to Home Screen</strong>, then <strong>Add</strong>. You may need to scroll down.</li>
      <li>Open Resow from its new icon, then add the first person.</li>
    </ol>
    <p>Reminders on iPhone need iOS 16.4 or later, and only work from the Home Screen icon. The steps for Android and computers are on <a href="/web-app">the web app page</a>.</p>
  </>],
  ['back-up', 'How do I back up my records?', <>
    <p>Go to <strong>More</strong>, then <strong>Back up</strong>, choose a passphrase and save the file somewhere that isn’t only your phone.</p>
    <p>Nobody can open that file without the passphrase, and we can’t reset it. Write it down and keep it safe. A new backup once a month is a good habit.</p>
  </>],
  ['new-phone', 'How do I move to a new phone?', <>
    <p>Make a backup on the old phone, get the file to the new one, then choose <strong>Import a backup</strong> when you first open Resow.</p>
    <p>If the new phone already has records, you can add the backup to them or replace everything. Check that your people are there before you clear the old phone.</p>
  </>],
  ['share', 'How do I share a visit with a friend?', <>
    <p>Open the person, choose <strong>Share this visit</strong> from the menu, tick what to send and send the link in any chat app.</p>
    <p>You’ll be asked to confirm that the person agreed. The link works once, for seven days. <a href="/share-a-return-visit">See how covering works from start to finish</a>.</p>
  </>],
  ['open-link', 'Someone sent me a link. How do I open it?', <>
    <p>On Android, tap the link and Resow opens. If you don’t have the app yet, install it and tap the same link again.</p>
    <p>On iPhone, press and hold the link, choose <strong>Copy</strong>, open Resow from the Home Screen, go to <strong>More</strong> and tap <strong>Paste a share link</strong>.</p>
  </>],
  ['link-problem', 'The link doesn’t work. What now?', <>
    <p>Ask for a new one. A link stops working once it has been used, cancelled or is seven days old, and for privacy we don’t say which.</p>
    <p>If Resow says part of the link is missing, copy the whole message again. The last part, after the <code>#</code>, is the key.</p>
  </>],
  ['late-reminders', 'Why are my reminders late?', <>
    <p>Some Android phones hold back notifications to save battery. Look for battery settings on your phone and let Resow run without limits.</p>
    <p>The visit is always on the Today screen, whether or not the reminder arrived.</p>
  </>],
  ['forgotten', 'I forgot my PIN or passphrase', <>
    <p>We can’t reset either one, because we have no way into your records.</p>
    <p>For a forgotten app PIN, remove the app, install it again and import your last backup. For a forgotten backup passphrase, make a fresh backup now if you still have the phone.</p>
  </>],
  ['do-not-call', 'Someone asked me not to visit again', <>
    <p>Open the person and choose <strong>Do not call</strong>. That deletes your notes for good and keeps only the place, so nobody calls by mistake. If they want the place removed too, delete the person.</p>
  </>],
];

export function Help() {
  return (
    <Guide page="help" related={['private', 'cover']}>
      <p>
        Resow keeps everything on your own device, so the two things worth doing on day one are adding it to your Home Screen, if you use an iPhone,
        and making a backup. Every answer below stands on its own.
      </p>
      <Soon>The words on a button may change a little before release.</Soon>
      <ul className="toc">
        {questions.map(([id, q]) => <li key={id}><a href={`#${id}`}>{q}</a></li>)}
      </ul>
      {questions.map(([id, q, a]) => <section key={id}><h2 id={id}>{q}</h2>{a}{id === 'iphone' && <Screen name="install-iphone" />}</section>)}
      <h2 id="contact">How do I reach you?</h2>
      <p>
        {feedback.endpoint ? <>Send an idea, a question or a problem from the <a href="/feedback">feedback page</a>.</> : <>The <a href="/feedback">feedback page</a> opens when Resow is released.</>} For
        anything about your personal details, use the contact address in the <a href="/privacy">privacy policy</a>.
      </p>
    </Guide>
  );
}

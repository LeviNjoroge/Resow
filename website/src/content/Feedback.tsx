import { Byline } from './Guides';
import { byKey } from '../lib/pages.mjs';
import { feedback } from '../site.config.mjs';

const kinds = [['idea', 'Idea'], ['problem', 'Problem'], ['question', 'Question'], ['other', 'Other']];

/** A plain HTML form: no script. The field called "website" is a trap for spam robots, hidden from people. */
const Form = () => (
  <form className="form" method="post" action={feedback.endpoint!} acceptCharset="utf-8">
    <fieldset>
      <legend>What is it?</legend>
      <div className="choices">
        {kinds.map(([value, label]) => (
          <label key={value}><input type="radio" name="kind" value={value} required />{label}</label>
        ))}
      </div>
    </fieldset>
    <div className="field">
      <p id="private-note">Please don’t include names, addresses or notes about people you visit.</p>
      <label htmlFor="message">Your message</label>
      <textarea id="message" name="message" rows={7} maxLength={2000} required aria-describedby="private-note message-hint" />
      <p className="hint" id="message-hint">Up to 2,000 characters.</p>
    </div>
    <div className="field">
      <label htmlFor="email">Your email, only if you would like a reply</label>
      <input id="email" name="email" type="email" maxLength={254} autoComplete="email" aria-describedby="email-hint" />
      <p className="hint" id="email-hint">Leave it empty if you don’t need one.</p>
    </div>
    <div className="trap" aria-hidden="true">
      <label htmlFor="website">Leave this empty</label>
      <input id="website" name="website" type="text" tabIndex={-1} autoComplete="off" />
    </div>
    <p className="actions"><button className="button" type="submit">Send feedback</button></p>
  </form>
);

export function Feedback() {
  const p = byKey.feedback as { h1: string; updated: string };
  return (
    <div className="wrap page">
      <div className="prose">
        <h1>{p.h1}</h1>
        {feedback.endpoint ? (
          <>
            <p>Send an idea, a problem or a question about Resow here. You don’t need an account, and you don’t have to say who you are.</p>
            <Form />
          </>
        ) : (
          <>
            <p>Feedback opens when Resow is released. Until then there is no form here, so nothing you write can get lost.</p>
            <p>If you’re already thinking of something, keep a note of it. Here is what will help us most.</p>
          </>
        )}

        <h2>What makes feedback useful</h2>
        <ul>
          <li><strong>For an idea,</strong> tell us the moment you needed it: “I was between two houses and couldn’t remember which lesson we’d reached.”</li>
          <li><strong>For a problem,</strong> say what you tapped, what you expected and what happened. Add your phone’s model if you know it.</li>
          <li><strong>For a question,</strong> look at <a href="/help">Help</a> first. The answer may be there already.</li>
        </ul>

        <h2>Leave out the people you visit</h2>
        <p>
          We never need to know who they are. Write “someone I visit”, not a name, and check that a pasted message doesn’t include an address
          or a share link.
        </p>

        <h2>What happens to your message</h2>
        <p>
          {feedback.endpoint ? 'We read it' : 'Once feedback is open, we’ll read it'}, use it to improve Resow and delete it when it has been dealt with, or after 12 months at the
          latest. Your email is only used to answer you. There are no cookies or trackers on this page, and no other company’s form.
        </p>
        <Byline updated={p.updated} by={false} />
      </div>
    </div>
  );
}

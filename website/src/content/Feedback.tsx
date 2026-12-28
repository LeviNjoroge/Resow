import { Byline } from '../components/Frame';
import { byKey } from '../lib/pages.mjs';
import { feedback } from '../site.config.mjs';

const kinds = [['idea', 'Idea'], ['problem', 'Problem'], ['question', 'Question'], ['other', 'Other']];

/** A plain HTML form. The field called "website" is a trap for spam robots, hidden from people. */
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
            <label htmlFor="message">Your message</label>
      <p id="private-note">Please don’t include names, addresses or notes about people you visit.</p>
      <textarea id="message" name="message" rows={7} maxLength={2000} required aria-describedby="private-note message-hint" />
      <p className="hint" id="message-hint">For a problem, say what you tapped and what happened. Up to 2,000 characters.</p>
    </div>
    <div className="field">
      <label htmlFor="email">Your email, if you’d like a reply</label>
      <input id="email" name="email" type="email" maxLength={254} autoComplete="email" />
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
            <p>You don’t have to say who you are.</p>
            <Form />
          </>
        ) : (
          <p>Feedback opens when Resow is released. Until then there is no form here, so nothing you write can get lost.</p>
        )}

        <h2>What happens to it</h2>
        <p>
          {feedback.endpoint ? 'We read it' : 'Once feedback is open, we’ll read it'}, and delete it when it has been dealt with, or after 12 months at the latest. Your
          email is only used to answer you.
        </p>
        <Byline updated={p.updated} />
      </div>
    </div>
  );
}

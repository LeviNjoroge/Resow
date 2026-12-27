// What happens to one feedback form. No Supabase or Deno code here, so Node can test it with fakes.
//
// Every answer is a redirect to one of three fixed pages on the website, and nothing typed is ever sent back:
//   /feedback/thanks    it was saved, and only then
//   /feedback/check     the message is empty or too long, or the email is incomplete
//   /feedback/not-sent  everything else, without saying which: wrong origin, trap filled in, too many, or a fault
// Never log the message, the email, the caller's address or an error object, which could contain them.

export type Row = { kind: string; message: string; reply_email: string | null };
export type Deps = {
  site: string; // https://resow.lensor.tech, with no slash at the end
  secret: string; // key for scrambling the caller's address
  overLimit: (keyHash: string, max: number) => Promise<boolean>; // public.hit_rate_limit
  save: (row: Row) => Promise<void>; // throws if it was not saved
  log: (words: string) => void;
};

const kinds = ['idea', 'problem', 'question', 'other'];
const maxMessage = 2000;
const maxEmail = 254;
const maxBody = 24 * 1024; // 2000 characters take up to 18 KB once a browser has encoded them
const perCaller = 5; // an hour
const perHour = 200; // from everyone, in case a caller invents addresses

/** Reads the body, but gives up as soon as it is too long, whatever Content-Length claims. */
async function read(req: Request): Promise<string | null> {
  if (!req.body) return '';
  const reader = req.body.getReader();
  const parts: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > maxBody) {
      await reader.cancel();
      return null;
    }
    parts.push(value);
  }
  return new TextDecoder().decode(await new Blob(parts as BlobPart[]).arrayBuffer());
}

async function scramble(secret: string, text: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sum = await crypto.subtle.sign('HMAC', key, enc.encode(text));
  return [...new Uint8Array(sum)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

export async function submitFeedback(req: Request, deps: Deps): Promise<Response> {
  const go = (page: string) =>
    new Response(null, { status: 303, headers: { Location: `${deps.site}/feedback/${page}`, 'Cache-Control': 'no-store' } });

  try {
    if (req.method !== 'POST') return go('not-sent');
    if (req.headers.get('origin') !== deps.site) return go('not-sent');
    if (!/^application\/x-www-form-urlencoded\b/i.test(req.headers.get('content-type') ?? '')) return go('not-sent');
    if (deps.secret.length < 32) {
      deps.log('feedback: the secret is missing or too short');
      return go('not-sent');
    }

    // Counted before the body is read, so a flood costs as little as possible.
    const caller = (req.headers.get('x-forwarded-for') ?? '').split(',')[0].trim() || 'unknown';
    if (await deps.overLimit(await scramble(deps.secret, `feedback:${caller}`), perCaller)) return go('not-sent');
    if (await deps.overLimit(await scramble(deps.secret, 'feedback:everyone'), perHour)) return go('not-sent');

    const body = await read(req);
    if (body === null) return go('not-sent');
    const form = new URLSearchParams(body);
    if (form.get('website')) return go('not-sent'); // people never see this field

    const kind = form.get('kind') ?? '';
    // A browser sends each new line as two characters but counts it as one. The other control characters are dropped.
    const message = (form.get('message') ?? '').replace(/\r\n?/g, '\n').replace(/[\0-\x08\x0b\x0c\x0e-\x1f\x7f]/g, '').trim();
    const email = (form.get('email') ?? '').trim();
    if (!kinds.includes(kind) || !message || message.length > maxMessage) return go('check');
    if (email && (email.length > maxEmail || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))) return go('check');

    await deps.save({ kind, message, reply_email: email || null });
    return go('thanks');
  } catch {
    deps.log('feedback: could not be saved');
    return go('not-sent');
  }
}

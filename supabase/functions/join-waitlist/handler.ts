// What happens to one waitlist form. No Supabase or Deno code here, so Node can test it with fakes.
//
// Every answer is a redirect to one of three fixed pages on the website, and nothing typed is ever sent back:
//   /waitlist/joined    the address is on the list, whether it was new or already there
//   /waitlist/check     the email is missing, incomplete or too long
//   /waitlist/not-sent  everything else, without saying which: wrong origin, trap filled in, too many, or a fault
// Never log the email, the caller's address or an error object, which could contain them.

export type Deps = {
  site: string; // https://resow.lensor.tech, with no slash at the end
  secret: string; // key for scrambling the caller's address
  overLimit: (keyHash: string, max: number) => Promise<boolean>; // public.hit_rate_limit
  save: (email: string) => Promise<void>; // throws if it was not saved; saving twice is not a fault
  log: (words: string) => void;
};

const maxEmail = 254;
const maxBody = 4 * 1024;
const perCaller = 10; // an hour. Many phones on one mobile network can share an address
const perHour = 500; // from everyone, in case a caller invents addresses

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

export async function joinWaitlist(req: Request, deps: Deps): Promise<Response> {
  const go = (page: string) =>
    new Response(null, { status: 303, headers: { Location: `${deps.site}/waitlist/${page}`, 'Cache-Control': 'no-store' } });

  try {
    if (req.method !== 'POST') return go('not-sent');
    if (req.headers.get('origin') !== deps.site) return go('not-sent');
    if (!/^application\/x-www-form-urlencoded\b/i.test(req.headers.get('content-type') ?? '')) return go('not-sent');
    if (deps.secret.length < 32) {
      deps.log('waitlist: the secret is missing or too short');
      return go('not-sent');
    }

    // Counted before the body is read, so a flood costs as little as possible.
    const caller = (req.headers.get('x-forwarded-for') ?? '').split(',')[0].trim() || 'unknown';
    if (await deps.overLimit(await scramble(deps.secret, `waitlist:${caller}`), perCaller)) return go('not-sent');
    if (await deps.overLimit(await scramble(deps.secret, 'waitlist:everyone'), perHour)) return go('not-sent');

    const body = await read(req);
    if (body === null) return go('not-sent');
    const form = new URLSearchParams(body);
    if (form.get('website')) return go('not-sent'); // people never see this field

    const email = (form.get('email') ?? '').trim().toLowerCase();
    // Control characters, commas, semicolons, quotes and brackets are refused too: these addresses are later
    // copied into a list, where one of them could pass for several.
    if (email.length > maxEmail || !/^[^\s@,;"<>\0-\x1f\x7f]+@[^\s@,;"<>\0-\x1f\x7f]+\.[^\s@,;"<>\0-\x1f\x7f]+$/.test(email)) {
      return go('check');
    }

    await deps.save(email);
    return go('joined');
  } catch {
    deps.log('waitlist: could not be saved');
    return go('not-sent');
  }
}

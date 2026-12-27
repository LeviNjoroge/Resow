// What the four share functions have in common. No Supabase or Deno code here, so Node can test it with fakes.
//
// The app sends JSON and gets JSON. Every refusal is one of these, and never says more:
//   400 bad_request    the app sent something it never sends
//   404 not_available  expired, cancelled, used, reserved by another phone or unknown: always the same answer
//   413 too_large      the package does not fit
//   429 too_many       too many tries this hour
//   500 failed         a fault here
// Never log a package, a hash, the caller's address or an error object, which could contain them.

export type Deps = {
  secret: string; // key for scrambling the caller's address
  overLimit: (keyHash: string, max: number) => Promise<boolean>; // public.hit_rate_limit
  log: (words: string) => void;
};

export type Limits = { name: string; perCaller: number; perHour: number; maxBody: number };

export const isHash = (value: unknown): value is string => typeof value === 'string' && /^[0-9a-f]{64}$/.test(value);
export const isId = (value: unknown): value is string =>
  typeof value === 'string' && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/.test(value);

export const answer = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
export const badRequest = () => answer(400, { error: 'bad_request' });
export const notAvailable = () => answer(404, { error: 'not_available' });

/** Reads the body, but gives up as soon as it is too long, whatever Content-Length claims. */
async function read(req: Request, max: number): Promise<string | null> {
  if (!req.body) return '';
  const reader = req.body.getReader();
  const parts: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > max) {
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

/** Checks everything that is the same each time, then hands the fields to `work`. */
export async function handle(
  req: Request,
  deps: Deps,
  { name, perCaller, perHour, maxBody }: Limits,
  work: (fields: Record<string, unknown>) => Promise<Response>,
): Promise<Response> {
  try {
    if (req.method !== 'POST') return badRequest();
    if (!/^application\/json\b/i.test(req.headers.get('content-type') ?? '')) return badRequest();
    if (deps.secret.length < 32) {
      deps.log(`${name}: the secret is missing or too short`);
      return answer(500, { error: 'failed' });
    }

    // Counted before the body is read, so a flood costs as little as possible.
    const caller = (req.headers.get('x-forwarded-for') ?? '').split(',')[0].trim() || 'unknown';
    if (await deps.overLimit(await scramble(deps.secret, `${name}:${caller}`), perCaller)) return answer(429, { error: 'too_many' });
    if (await deps.overLimit(await scramble(deps.secret, `${name}:everyone`), perHour)) return answer(429, { error: 'too_many' });

    const body = await read(req, maxBody);
    if (body === null) return answer(413, { error: 'too_large' });
    let fields: unknown;
    try {
      fields = JSON.parse(body);
    } catch {
      return badRequest();
    }
    if (typeof fields !== 'object' || fields === null || Array.isArray(fields)) return badRequest();
    return await work(fields as Record<string, unknown>);
  } catch {
    deps.log(`${name}: failed`);
    return answer(500, { error: 'failed' });
  }
}

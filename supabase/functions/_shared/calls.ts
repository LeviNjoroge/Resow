// What every function the app calls has in common. No Supabase or Deno code here, so Node can test it with fakes.
//
// The key the app sends is public, so it proves nothing. Each call is counted, and each needs the private token that
// only this browser has. Never log a token, an address, a body or an error object, which could contain them.

export type Limits = {
  secret: string; // key for scrambling the caller's address
  overLimit: (keyHash: string, max: number) => Promise<boolean>; // public.hit_rate_limit
};

const hex = (bytes: ArrayBuffer) => [...new Uint8Array(bytes)].map((b) => b.toString(16).padStart(2, '0')).join('');

export async function scramble(secret: string, text: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return hex(await crypto.subtle.sign('HMAC', key, enc.encode(text)));
}

/** What is kept of a private token: enough to recognise it, not enough to use it. */
export async function tokenHash(token: unknown): Promise<string | null> {
  if (typeof token !== 'string' || !/^[0-9a-f]{64}$/.test(token)) return null;
  return hex(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(token)));
}

/** Counts this call. True when there were too many in this hour, from this caller or from everyone together. */
export async function tooMany(req: Request, name: string, limits: Limits, perCaller: number, everyone: number): Promise<boolean> {
  if (limits.secret.length < 32) throw new Error('secret');
  const caller = (req.headers.get('x-forwarded-for') ?? '').split(',')[0].trim() || 'unknown';
  return await limits.overLimit(await scramble(limits.secret, `${name}:${caller}`), perCaller) ||
    await limits.overLimit(await scramble(limits.secret, `${name}:everyone`), everyone);
}

/** Reads a JSON object, but gives up as soon as it is too long, whatever Content-Length claims. Null when it is not one. */
export async function readObject(req: Request, maxBytes: number): Promise<Record<string, unknown> | null> {
  if (!req.body) return null;
  const reader = req.body.getReader();
  const parts: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > maxBytes) {
      await reader.cancel();
      return null;
    }
    parts.push(value);
  }
  try {
    const found = JSON.parse(await new Blob(parts as BlobPart[]).text());
    return found && typeof found === 'object' && !Array.isArray(found) ? found : null;
  } catch {
    return null;
  }
}

/** An answer with no words in it: the app has its own. */
export const answer = (status: number) => new Response(null, { status, headers: { 'Cache-Control': 'no-store' } });

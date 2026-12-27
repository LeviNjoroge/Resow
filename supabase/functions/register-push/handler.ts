// Saves, refreshes or removes the address a browser gave for reminders. No Supabase or Deno code here.
//
//   {token, endpoint, p256dh, auth}  save or refresh
//   {token, remove: true}            remove, with every waiting time
//
// 204 done. 409 this address belongs to another token, so the browser should ask for a new one.
// 400 not understood. 429 too many. 500 a fault.
import { answer, type Limits, readObject, tokenHash, tooMany } from '../_shared/calls.ts';
import { isPushAddress } from '../_shared/push_address.ts';

export type Device = { manage_hash: string; endpoint: string; p256dh: string; auth_secret: string };
export type Deps = Limits & {
  owner: (endpoint: string) => Promise<string | null>; // the manage_hash that holds this address
  removeOthers: (manageHash: string, endpoint: string | null) => Promise<void>; // this token's rows, except this address
  save: (device: Device) => Promise<void>; // by endpoint, and marks it as seen now
  log: (words: string) => void;
};

const key = /^[A-Za-z0-9_-]+$/;
const perCaller = 60; // an hour. Many people can share one address on a mobile network.
const everyone = 5000;

export async function registerPush(req: Request, deps: Deps): Promise<Response> {
  try {
    if (req.method !== 'POST') return answer(405);
    if (await tooMany(req, 'register-push', deps, perCaller, everyone)) return answer(429);
    const body = await readObject(req, 4 * 1024);
    const manage_hash = await tokenHash(body?.token);
    if (!body || !manage_hash) return answer(400);
    if (body.remove === true) {
      await deps.removeOthers(manage_hash, null);
      return answer(204);
    }
    const { endpoint, p256dh, auth } = body;
    if (!isPushAddress(endpoint)) return answer(400);
    if (typeof p256dh !== 'string' || p256dh.length !== 87 || !key.test(p256dh)) return answer(400);
    if (typeof auth !== 'string' || auth.length !== 22 || !key.test(auth)) return answer(400);
    const owner = await deps.owner(endpoint);
    if (owner !== null && owner !== manage_hash) return answer(409);
    await deps.save({ manage_hash, endpoint, p256dh, auth_secret: auth });
    await deps.removeOthers(manage_hash, endpoint);
    return answer(204);
  } catch {
    deps.log('register-push: failed');
    return answer(500);
  }
}

// Replaces the list of times for one browser. No Supabase or Deno code here.
//
//   {token, times: [{ref, at}]}  ref is a random id that means something only in that browser
//
// 204 done. 404 this browser is not registered, so it should register first. 400 not understood. 429 too many.
// 500 a fault, and the list may be half replaced: sending it again puts it right.
import { answer, type Limits, readObject, tokenHash, tooMany } from '../_shared/calls.ts';

export type Time = { client_ref: string; send_at: string };
export type Deps = Limits & {
  now: () => Date;
  device: (manageHash: string) => Promise<string | null>; // its id, and marks it as seen now
  waiting: (device: string) => Promise<string[]>; // refs
  remove: (device: string, refs: string[]) => Promise<void>;
  save: (device: string, times: Time[]) => Promise<void>; // by ref, ready to be sent
  log: (words: string) => void;
};

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const most = 200;
const farthest = 3 * 366 * 86400_000;
const perCaller = 300; // an hour. Every plan that changes sends the list again.
const everyone = 20000;

function readTimes(found: unknown, now: Date): Time[] | null {
  if (!Array.isArray(found) || found.length > most) return null;
  const times = new Map<string, Time>();
  for (const one of found) {
    const { ref, at } = one ?? {};
    if (typeof ref !== 'string' || !uuid.test(ref) || typeof at !== 'string') return null;
    if (!/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?Z$/.test(at) || Number.isNaN(Date.parse(at))) return null;
    const wait = Date.parse(at) - now.getTime();
    if (wait > farthest) return null;
    // One whose time has just passed was sent already, or is about to be.
    if (wait > 0) times.set(ref, { client_ref: ref, send_at: at });
  }
  return [...times.values()];
}

export async function syncReminders(req: Request, deps: Deps): Promise<Response> {
  try {
    if (req.method !== 'POST') return answer(405);
    if (await tooMany(req, 'sync-reminders', deps, perCaller, everyone)) return answer(429);
    const body = await readObject(req, 32 * 1024);
    const hash = await tokenHash(body?.token);
    const times = readTimes(body?.times, deps.now());
    if (!hash || !times) return answer(400);
    const device = await deps.device(hash);
    if (device === null) return answer(404);
    const keep = new Set(times.map((time) => time.client_ref));
    const gone = (await deps.waiting(device)).filter((ref) => !keep.has(ref));
    // In parts, because the refs travel in a web address.
    for (let i = 0; i < gone.length; i += 50) await deps.remove(device, gone.slice(i, i + 50));
    if (times.length) await deps.save(device, times);
    return answer(204);
  } catch {
    deps.log('sync-reminders: failed');
    return answer(500);
  }
}

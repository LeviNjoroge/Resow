// Sends the reminders that are due, then removes them. No Supabase or Deno code here.
//
// The message holds only the random ref. The browser looks up the words itself, so neither we nor the push service
// ever know who a reminder is about. One that could not be sent is tried again five minutes later, three times at
// most: take_due_reminders sees to that.
import { isPushAddress } from '../_shared/push_address.ts';

export type Due = { reminder_id: string; ref: string; device: string; push_endpoint: string; push_p256dh: string; push_auth: string };
export type Deps = {
  take: (limit: number) => Promise<Due[]>; // public.take_due_reminders
  send: (due: Due, message: string) => Promise<number>; // the status the push service gave
  removeReminder: (id: string) => Promise<void>;
  removeDevice: (id: string) => Promise<void>;
  log: (words: string) => void;
};

const batch = 100;
const batches = 5; // each minute, so that one run ends before the next begins
const together = 10;

export async function sendReminders(req: Request, deps: Deps): Promise<Response> {
  if (req.method !== 'POST') return new Response(null, { status: 405 });
  let failed = 0;

  async function one(due: Due) {
    try {
      if (!isPushAddress(due.push_endpoint)) return await deps.removeDevice(due.device);
      const status = await deps.send(due, JSON.stringify({ ref: due.ref }));
      // The browser gave this address up: reminders were turned off, or Resow was removed.
      if (status === 404 || status === 410) return await deps.removeDevice(due.device);
      if (status < 200 || status > 299) throw new Error('not sent');
      await deps.removeReminder(due.reminder_id);
    } catch {
      failed++;
    }
  }

  try {
    for (let i = 0; i < batches; i++) {
      const due = await deps.take(batch);
      const waiting = [...due];
      await Promise.all(Array.from({ length: together }, async () => {
        for (let next = waiting.pop(); next; next = waiting.pop()) await one(next);
      }));
      if (due.length < batch) break;
    }
  } catch {
    deps.log('send-reminders: could not read what is due');
    return new Response(null, { status: 500 });
  }
  if (failed) deps.log(`send-reminders: ${failed} not sent`);
  return new Response(null, { status: 204 });
}

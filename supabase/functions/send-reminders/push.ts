// One message to a push service. The web-push library does the encryption and the signature; only the sending is here.
import * as webpush from 'npm:web-push@4.0.0';
import type { Due } from './handler.ts';

export type Keys = { subject: string; publicKey: string; privateKey: string };

export async function push(due: Due, message: string, vapidDetails: Keys, call: typeof fetch = fetch): Promise<number> {
  const subscription = { endpoint: due.push_endpoint, keys: { p256dh: due.push_p256dh, auth: due.push_auth } };
  const { endpoint, headers, body } = webpush.generateRequestDetails(subscription, message, {
    vapidDetails,
    TTL: 2 * 3600, // later than that it is no use, and we have removed it too
    urgency: 'high', // or a sleeping phone may hold it back
  });
  delete headers['Content-Length']; // fetch counts for itself
  const res = await call(endpoint, { method: 'POST', headers, body, redirect: 'error', signal: AbortSignal.timeout(10_000) });
  await res.body?.cancel();
  return res.status;
}

// The keys that only our own functions use, from the database's Vault: see migrations/20261227210000_server_keys.sql.
import { call } from './deps.ts';

// deno-lint-ignore no-explicit-any
type Admin = any;

// A running function keeps what it read, so that most calls need no extra question.
const known = new Map<string, string>();

/** Empty when there is none, and then every function refuses to work. */
export async function serverKey(admin: Admin, name: string): Promise<string> {
  const found = known.get(name) ?? (await call(admin, 'server_key', { p_name: name })) ?? '';
  if (found) known.set(name, found);
  return found;
}

/** The pair that signs push messages. Made the first time, and then never again. */
export async function pushKeys(admin: Admin): Promise<{ publicKey: string; privateKey: string }> {
  const read = async () => ({
    publicKey: await serverKey(admin, 'vapid_public_key'),
    privateKey: await serverKey(admin, 'vapid_private_key'),
  });
  const found = await read();
  if (found.publicKey && found.privateKey) return found;
  const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify']);
  const raw = new Uint8Array(await crypto.subtle.exportKey('raw', pair.publicKey));
  const p_public = btoa(String.fromCharCode(...raw)).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
  const p_private = (await crypto.subtle.exportKey('jwk', pair.privateKey)).d;
  await call(admin, 'save_push_keys', { p_public, p_private });
  return await read(); // another run may have been first
}

/** Compares without telling, by how long it takes, how much was right. */
export async function sameKey(given: string | null, wanted: string): Promise<boolean> {
  if (!given || wanted.length < 32) return false;
  const digest = async (text: string) => new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text)));
  const [a, b] = await Promise.all([digest(given), digest(wanted)]);
  return a.reduce((differ, byte, i) => differ | (byte ^ b[i]), 0) === 0;
}

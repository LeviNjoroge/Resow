// The keys the functions read from Vault, with a stand-in for the database.
// Run from this folder: deno test keys.test.ts
import * as webpush from 'npm:web-push@4.0.0';
import { pushKeys, sameKey, serverKey } from '../functions/_shared/keys.ts';

const ok = (what: string, right: boolean) => {
  if (!right) throw new Error(what);
};

Deno.test('the pair is made once, kept, and fits the library', async () => {
  const vault = new Map<string, string>([['push_hash_key', 'x'.repeat(64)]]);
  let asked = 0;
  const admin = {
    rpc: (name: string, a: Record<string, string>) => {
      asked++;
      if (name === 'server_key') return Promise.resolve({ data: vault.get(a.p_name) ?? null, error: null });
      if (!vault.has('vapid_public_key')) {
        vault.set('vapid_public_key', a.p_public);
        vault.set('vapid_private_key', a.p_private);
      }
      return Promise.resolve({ data: null, error: null });
    },
  };
  ok('nothing there', (await serverKey(admin, 'cron_key')) === '');
  ok('read', (await serverKey(admin, 'push_hash_key')).length === 64);
  const keys = await pushKeys(admin);
  ok('shape', /^[\w-]{87}$/.test(keys.publicKey) && /^[\w-]{43}$/.test(keys.privateKey));
  const before = asked;
  ok('the same again', (await pushKeys(admin)).publicKey === keys.publicKey && asked === before);
  const browser = webpush.generateVAPIDKeys().publicKey;
  const made = webpush.generateRequestDetails(
    { endpoint: 'https://fcm.googleapis.com/x', keys: { p256dh: browser, auth: 'A'.repeat(22) } },
    'hi',
    { vapidDetails: { subject: 'https://resow.lensor.tech', ...keys } },
  );
  const [head, claims, signature] = made.headers.Authorization!.match(/t=([\w-]+)\.([\w-]+)\.([\w-]+)/)!.slice(1);
  const raw = (t: string) => Uint8Array.from(atob(t.replaceAll('-', '+').replaceAll('_', '/')), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey('raw', raw(keys.publicKey), { name: 'ECDSA', namedCurve: 'P-256' }, false, ['verify']);
  ok('signed with it', await crypto.subtle.verify({ name: 'ECDSA', hash: 'SHA-256' }, key, raw(signature), new TextEncoder().encode(`${head}.${claims}`)));
});

Deno.test('only the right key opens', async () => {
  const key = 'k'.repeat(64);
  ok('right', await sameKey(key, key));
  for (const wrong of [null, '', 'k'.repeat(63), 'j'.repeat(64)]) ok('wrong', !(await sameKey(wrong, key)));
  ok('no key yet', !(await sameKey('', '')));
});

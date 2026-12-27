// The message a browser gets, opened here the way RFC 8291 and RFC 8292 say, without the library that made it.
// Run from this folder: deno test --allow-env push_message.test.ts
import * as webpush from 'npm:web-push@4.0.0';
import { push } from '../functions/send-reminders/push.ts';

const utf8 = new TextEncoder();
const b64 = (bytes: Uint8Array | ArrayBuffer) =>
  btoa(String.fromCharCode(...new Uint8Array(bytes))).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
const raw = (text: string) => Uint8Array.from(atob(text.replaceAll('-', '+').replaceAll('_', '/')), (c) => c.charCodeAt(0));
const same = (what: string, found: unknown, wanted: unknown) => {
  if (found !== wanted) throw new Error(`${what}: ${found}, not ${wanted}`);
};
async function derive(salt: Uint8Array, from: Uint8Array, info: Uint8Array, length: number) {
  const key = await crypto.subtle.importKey('raw', from as BufferSource, 'HKDF', false, ['deriveBits']);
  const how = { name: 'HKDF', hash: 'SHA-256', salt: salt as BufferSource, info: info as BufferSource };
  return new Uint8Array(await crypto.subtle.deriveBits(how, key, length * 8));
}
const join = (...parts: Uint8Array[]) => new Uint8Array(parts.flatMap((part) => [...part]));

Deno.test('a browser can open the message, and it is signed with our key', async () => {
  const browser = await crypto.subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, true, ['deriveBits']);
  const browserKey = new Uint8Array(await crypto.subtle.exportKey('raw', browser.publicKey));
  const auth = crypto.getRandomValues(new Uint8Array(16));
  const vapid = webpush.generateVAPIDKeys();
  const text = JSON.stringify({ ref: crypto.randomUUID() });
  let sent!: Request;
  const status = await push(
    { reminder_id: '', ref: '', device: '', push_endpoint: 'https://fcm.googleapis.com/fcm/send/x', push_p256dh: b64(browserKey), push_auth: b64(auth) },
    text,
    { subject: 'https://resow.lensor.tech', ...vapid },
    (url, init) => {
      sent = new Request(url as string, init);
      return Promise.resolve(new Response(null, { status: 201 }));
    },
  );
  same('status', status, 201);
  same('kept for', sent.headers.get('ttl'), '7200');
  same('encoding', sent.headers.get('content-encoding'), 'aes128gcm');

  const body = new Uint8Array(await sent.arrayBuffer());
  same('hidden', new TextDecoder().decode(body).includes('ref'), false);
  const [salt, serverKey, locked] = [body.slice(0, 16), body.slice(21, 21 + body[20]), body.slice(21 + body[20])];
  const theirs = await crypto.subtle.importKey('raw', serverKey, { name: 'ECDH', namedCurve: 'P-256' }, false, []);
  const secret = new Uint8Array(await crypto.subtle.deriveBits({ name: 'ECDH', public: theirs }, browser.privateKey, 256));
  const input = await derive(auth, secret, join(utf8.encode('WebPush: info\0'), browserKey, serverKey), 32);
  const key = await derive(salt, input, utf8.encode('Content-Encoding: aes128gcm\0'), 16);
  const iv = await derive(salt, input, utf8.encode('Content-Encoding: nonce\0'), 12);
  const aes = await crypto.subtle.importKey('raw', key, 'AES-GCM', false, ['decrypt']);
  const open = new Uint8Array(await crypto.subtle.decrypt({ name: 'AES-GCM', iv }, aes, locked));
  same('text', new TextDecoder().decode(open.slice(0, open.lastIndexOf(2))), text);

  const [, jwt, k] = /^vapid t=([^,]+), k=(.+)$/.exec(sent.headers.get('authorization')!)!;
  same('our public key', k, vapid.publicKey);
  const [head, claims, sign] = jwt.split('.');
  same('for', JSON.parse(new TextDecoder().decode(raw(claims))).aud, 'https://fcm.googleapis.com');
  const verify = await crypto.subtle.importKey('raw', raw(k), { name: 'ECDSA', namedCurve: 'P-256' }, false, ['verify']);
  same('signature', await crypto.subtle.verify({ name: 'ECDSA', hash: 'SHA-256' }, verify, raw(sign), utf8.encode(`${head}.${claims}`)), true);
});

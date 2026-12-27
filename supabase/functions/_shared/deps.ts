// The live side of the share functions: the secret, the hourly count and the database functions.
import type { Deps } from './share.ts';

// deno-lint-ignore no-explicit-any
type Admin = any;

export const live = (admin: Admin): Deps => ({
  secret: Deno.env.get('SHARE_HASH_KEY') ?? '',
  log: (words) => console.error(words),
  async overLimit(p_key_hash, p_max) {
    return (await call(admin, 'hit_rate_limit', { p_key_hash, p_max })) === true;
  },
});

/** Runs a database function. The error itself is dropped: it could repeat what was sent. */
export async function call(admin: Admin, name: string, args: Record<string, unknown>) {
  const { data, error } = await admin.rpc(name, args);
  if (error) throw new Error(name);
  return data;
}

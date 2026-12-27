// Called by the web app. Before it is deployed, supabase/config.toml needs:
//   [functions.register-push]
//   verify_jwt = false
// because the app has no accounts.
import { withSupabase } from 'npm:@supabase/server@1';
import { serverKey } from '../_shared/keys.ts';
import { registerPush } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'publishable' }, async (req, ctx) => {
    const devices = () => ctx.supabaseAdmin.from('push_devices');
    return registerPush(req, {
      secret: await serverKey(ctx.supabaseAdmin, 'push_hash_key').catch(() => ''),
      log: (words) => console.error(words),
      async overLimit(p_key_hash, p_max) {
        const { data, error } = await ctx.supabaseAdmin.rpc('hit_rate_limit', { p_key_hash, p_max });
        if (error) throw new Error('rate limit');
        return data === true;
      },
      async owner(endpoint) {
        const { data, error } = await devices().select('manage_hash').eq('endpoint', endpoint).maybeSingle();
        if (error) throw new Error('read');
        return data?.manage_hash ?? null;
      },
      async removeOthers(manageHash, endpoint) {
        const mine = devices().delete().eq('manage_hash', manageHash);
        const { error } = await (endpoint === null ? mine : mine.neq('endpoint', endpoint));
        if (error) throw new Error('remove');
      },
      async save(device) {
        const row = { ...device, last_seen_at: new Date().toISOString() };
        const { error } = await devices().upsert(row, { onConflict: 'endpoint' });
        if (error) throw new Error('save');
      },
    });
  }),
};

// Called by the web app. Before it is deployed, supabase/config.toml needs:
//   [functions.sync-reminders]
//   verify_jwt = false
// and the project needs the secret PUSH_HASH_KEY, as for register-push.
import { withSupabase } from 'npm:@supabase/server@1';
import { syncReminders } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'publishable' }, (req, ctx) => {
    const reminders = () => ctx.supabaseAdmin.from('push_reminders');
    return syncReminders(req, {
      secret: Deno.env.get('PUSH_HASH_KEY') ?? '',
      now: () => new Date(),
      log: (words) => console.error(words),
      async overLimit(p_key_hash, p_max) {
        const { data, error } = await ctx.supabaseAdmin.rpc('hit_rate_limit', { p_key_hash, p_max });
        if (error) throw new Error('rate limit');
        return data === true;
      },
      async device(manageHash) {
        const { data, error } = await ctx.supabaseAdmin.from('push_devices')
          .update({ last_seen_at: new Date().toISOString() }).eq('manage_hash', manageHash).select('id').limit(1);
        if (error) throw new Error('read');
        return data[0]?.id ?? null;
      },
      async waiting(device) {
        const { data, error } = await reminders().select('client_ref').eq('device_id', device);
        if (error) throw new Error('read');
        return data.map((row: { client_ref: string }) => row.client_ref);
      },
      async remove(device, refs) {
        const { error } = await reminders().delete().eq('device_id', device).in('client_ref', refs);
        if (error) throw new Error('remove');
      },
      async save(device, times) {
        const rows = times.map((time) => ({ ...time, device_id: device, locked_until: null, attempts: 0 }));
        const { error } = await reminders().upsert(rows, { onConflict: 'device_id,client_ref' });
        if (error) throw new Error('save');
      },
    });
  }),
};

// Called by Cron only, once a minute when a reminder is due, with a key that both read from Vault: see "Schedule" in
// docs/BACKEND_SCHEMA.md. Before it is deployed, supabase/config.toml needs:
//   [functions.send-reminders]
//   verify_jwt = false
// Its first run makes the pair of keys that signs the messages. The web app is built with the public one.
import { withSupabase } from 'npm:@supabase/server@1';
import { pushKeys, sameKey, serverKey } from '../_shared/keys.ts';
import { sendReminders } from './handler.ts';
import { push } from './push.ts';

export default {
  fetch: withSupabase({ auth: 'none', cors: 'disabled' }, async (req, ctx) => {
    const cron = await serverKey(ctx.supabaseAdmin, 'cron_key').catch(() => '');
    if (!(await sameKey(req.headers.get('x-cron-key'), cron))) return new Response(null, { status: 401 });
    const keys = await pushKeys(ctx.supabaseAdmin).catch(() => null);
    if (!keys?.privateKey) {
      console.error('send-reminders: no keys');
      return new Response(null, { status: 500 });
    }
    const signed = { subject: 'https://resow.lensor.tech', ...keys };
    const remove = async (table: string, id: string) => {
      const { error } = await ctx.supabaseAdmin.from(table).delete().eq('id', id);
      if (error) throw new Error('remove');
    };
    return sendReminders(req, {
      log: (words) => console.error(words),
      async take(p_limit) {
        const { data, error } = await ctx.supabaseAdmin.rpc('take_due_reminders', { p_limit });
        if (error) throw new Error('take');
        return data;
      },
      send: (due, message) => push(due, message, signed),
      removeReminder: (id) => remove('push_reminders', id),
      removeDevice: (id) => remove('push_devices', id),
    });
  }),
};

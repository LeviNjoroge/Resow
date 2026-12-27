// Called by Cron only, once a minute, with the project's secret key: see "Schedule" in docs/BACKEND_SCHEMA.md.
// Before it is deployed, supabase/config.toml needs:
//   [functions.send-reminders]
//   verify_jwt = false
// and the project needs two secrets, VAPID_PUBLIC_KEY and VAPID_PRIVATE_KEY, made once with
//   npx web-push generate-vapid-keys
// The web app is built with the same public key. Changing them later turns reminders off for everyone.
import { withSupabase } from 'npm:@supabase/server@1';
import { sendReminders } from './handler.ts';
import { push } from './push.ts';

export default {
  fetch: withSupabase({ auth: 'secret', cors: 'disabled' }, (req, ctx) => {
    const keys = {
      subject: 'https://resow.lensor.tech',
      publicKey: Deno.env.get('VAPID_PUBLIC_KEY') ?? '',
      privateKey: Deno.env.get('VAPID_PRIVATE_KEY') ?? '',
    };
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
      send: (due, message) => push(due, message, keys),
      removeReminder: (id) => remove('push_reminders', id),
      removeDevice: (id) => remove('push_devices', id),
    });
  }),
};

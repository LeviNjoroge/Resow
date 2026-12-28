// Receives the Google Play waitlist form on the website. It is called by a plain HTML form from people who are not
// signed in, so it must be public. Before it is deployed, supabase/config.toml needs:
//   [functions.join-waitlist]
//   verify_jwt = false
import { withSupabase } from 'npm:@supabase/server@1';
import { serverKey } from '../_shared/keys.ts';
import { joinWaitlist } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'none' }, async (req, ctx) =>
    joinWaitlist(req, {
      site: 'https://resow.lensor.tech',
      // The same key as feedback. The handler puts its own prefix in front, so the two never share a count.
      secret: await serverKey(ctx.supabaseAdmin, 'feedback_hash_key').catch(() => ''),
      log: (words) => console.error(words),
      async overLimit(p_key_hash, p_max) {
        const { data, error } = await ctx.supabaseAdmin.rpc('hit_rate_limit', { p_key_hash, p_max });
        if (error) throw new Error('rate limit');
        return data === true;
      },
      async save(email) {
        // Someone already on the list stays there with their first date, and is not told apart from anyone else.
        const { error } = await ctx.supabaseAdmin.from('waitlist')
          .upsert({ email }, { onConflict: 'email', ignoreDuplicates: true });
        if (error) throw new Error('save');
      },
    })),
};

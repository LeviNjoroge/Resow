// Receives the feedback form on the website. It is called by a plain HTML form from people who are not signed in,
// so it must be public. Before it is deployed, supabase/config.toml needs:
//   [functions.submit-feedback]
//   verify_jwt = false
// and the project needs a secret named FEEDBACK_HASH_KEY: at least 32 random characters.
import { withSupabase } from 'npm:@supabase/server@1';
import { submitFeedback } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'none' }, (req, ctx) =>
    submitFeedback(req, {
      site: 'https://resow.lensor.tech',
      secret: Deno.env.get('FEEDBACK_HASH_KEY') ?? '',
      log: (words) => console.error(words),
      async overLimit(p_key_hash, p_max) {
        const { data, error } = await ctx.supabaseAdmin.rpc('hit_rate_limit', { p_key_hash, p_max });
        if (error) throw new Error('rate limit');
        return data === true;
      },
      async save(row) {
        const { error } = await ctx.supabaseAdmin.from('feedback').insert(row);
        if (error) throw new Error('save');
      },
    })),
};

// Called by the app, which has no accounts, so it must be public. It checks the project's publishable key itself. Before
// it is deployed, supabase/config.toml needs:
//   [functions.create-share]
//   verify_jwt = false
// and the project needs a secret named SHARE_HASH_KEY: at least 32 random characters.
import { withSupabase } from 'npm:@supabase/server@1';
import { live } from '../_shared/deps.ts';
import { createShare } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'publishable' }, (req, ctx) =>
    createShare(req, {
      ...live(ctx.supabaseAdmin),
      async save(row) {
        const { data, error } = await ctx.supabaseAdmin.from('shares').insert(row).select('id, expires_at').single();
        if (error) throw new Error('save');
        return data;
      },
    })),
};

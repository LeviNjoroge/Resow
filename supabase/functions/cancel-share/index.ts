// Called by the app, which has no accounts, so it must be public. It checks the project's publishable key itself. Before
// it is deployed, supabase/config.toml needs:
//   [functions.cancel-share]
//   verify_jwt = false
// and the project needs a secret named SHARE_HASH_KEY: at least 32 random characters.
import { withSupabase } from 'npm:@supabase/server@1';
import { call, live } from '../_shared/deps.ts';
import { cancelShare } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'publishable' }, (req, ctx) =>
    cancelShare(req, {
      ...live(ctx.supabaseAdmin),
      cancel: (p_id, p_manage_hash) => call(ctx.supabaseAdmin, 'cancel_share', { p_id, p_manage_hash }),
    })),
};

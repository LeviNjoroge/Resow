// Called by the app, which has no accounts, so it must be public. It checks the project's publishable key itself. Before
// it is deployed, supabase/config.toml needs:
//   [functions.confirm-share]
//   verify_jwt = false
// and the project needs a secret named SHARE_HASH_KEY: at least 32 random characters.
import { withSupabase } from 'npm:@supabase/server@1';
import { call, live } from '../_shared/deps.ts';
import { confirmShare } from './handler.ts';

export default {
  fetch: withSupabase({ auth: 'publishable' }, (req, ctx) =>
    confirmShare(req, {
      ...live(ctx.supabaseAdmin),
      confirm: (p_lookup_hash, p_claim_hash) =>
        call(ctx.supabaseAdmin, 'confirm_share', { p_lookup_hash, p_claim_hash }),
    })),
};

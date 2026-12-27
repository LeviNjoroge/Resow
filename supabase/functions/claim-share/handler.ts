// Reserves a package for one phone for ten minutes and hands it over, still locked.
import { answer, badRequest, handle, isHash, notAvailable, type Deps } from '../_shared/share.ts';

type ClaimDeps = Deps & { claim: (lookup: string, claim: string) => Promise<{ kind: string; package: string } | null> };

const limits = { name: 'claim-share', perCaller: 60, perHour: 2000, maxBody: 1000 };

export const claimShare = (req: Request, deps: ClaimDeps) =>
  handle(req, deps, limits, async ({ lookup_hash, claim_hash }) => {
    if (!isHash(lookup_hash) || !isHash(claim_hash)) return badRequest();
    const found = await deps.claim(lookup_hash, claim_hash);
    return found ? answer(200, { kind: found.kind, package: found.package }) : notAvailable();
  });

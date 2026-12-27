// The phone has saved the details, so the package is erased.
import { answer, badRequest, handle, isHash, notAvailable, type Deps } from '../_shared/share.ts';

type ConfirmDeps = Deps & { confirm: (lookup: string, claim: string) => Promise<boolean> };

const limits = { name: 'confirm-share', perCaller: 60, perHour: 2000, maxBody: 1000 };

export const confirmShare = (req: Request, deps: ConfirmDeps) =>
  handle(req, deps, limits, async ({ lookup_hash, claim_hash }) => {
    if (!isHash(lookup_hash) || !isHash(claim_hash)) return badRequest();
    return (await deps.confirm(lookup_hash, claim_hash)) ? answer(200, { done: true }) : notAvailable();
  });

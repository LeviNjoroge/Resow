// Cancels a link. Only the phone that made it has the private token.
import { answer, badRequest, handle, isHash, isId, notAvailable, type Deps } from '../_shared/share.ts';

type CancelDeps = Deps & { cancel: (id: string, manage: string) => Promise<boolean> };

const limits = { name: 'cancel-share', perCaller: 60, perHour: 2000, maxBody: 1000 };

export const cancelShare = (req: Request, deps: CancelDeps) =>
  handle(req, deps, limits, async ({ id, manage_hash }) => {
    if (!isId(id) || !isHash(manage_hash)) return badRequest();
    return (await deps.cancel(id, manage_hash)) ? answer(200, { done: true }) : notAvailable();
  });

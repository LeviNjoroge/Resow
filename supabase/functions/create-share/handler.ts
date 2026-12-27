// Stores one locked package for seven days. The key to it never comes here.
import { answer, badRequest, handle, isHash, type Deps } from '../_shared/share.ts';

export type NewShare = { lookup_hash: string; manage_hash: string; kind: string; ciphertext: string };
type CreateDeps = Deps & { save: (row: NewShare) => Promise<{ id: string; expires_at: string }> }; // throws if it was not saved

const kinds = ['share', 'handover', 'hand_back'];
const maxPackage = 1_400_000; // as in the table
const limits = { name: 'create-share', perCaller: 30, perHour: 500, maxBody: maxPackage + 1000 };

export const createShare = (req: Request, deps: CreateDeps) =>
  handle(req, deps, limits, async ({ lookup_hash, manage_hash, kind, package: ciphertext }) => {
    if (!isHash(lookup_hash) || !isHash(manage_hash)) return badRequest();
    if (typeof kind !== 'string' || !kinds.includes(kind)) return badRequest();
    if (typeof ciphertext !== 'string' || !/^[A-Za-z0-9+/]+={0,2}$/.test(ciphertext)) return badRequest();
    if (ciphertext.length > maxPackage) return answer(413, { error: 'too_large' });
    const { id, expires_at } = await deps.save({ lookup_hash, manage_hash, kind, ciphertext });
    return answer(201, { id, expires_at });
  });

# Architectural necessity and sufficiency

Use this for consequential design conflicts, suspected excess complexity or
missing guarantees. For a small choice, answer just the question that changes
the decision. Routine edits and status reports need no architectural audit.
Analysis grants no new authority; a project audit remains read-only.

## Separate the guarantee from its mechanism

Before optimising a mechanism, ask what a consumer must still observe if it
disappears. Trace the original problem through the contract, decision history,
callers and tests. Distinguish product requirements, engineering invariants
and compatibility promises from constraints of this design, experiment settings
and behaviour recorded only by tests. A test may characterise an accident;
it does not by itself establish product intent. If the origin is unknown,
preserve behaviour pending evidence from consumers or the responsible owner.

Locate who enforces each property and what would fail without that work.
Necessary complexity follows from the obligations, not necessarily from the
current design. Accidental complexity can go without losing them. A simpler
design that misses one is insufficient: keep or strengthen the protection.
For example, after a crash, “not sent” and “sent, outcome unknown” may need
different recovery actions to avoid losing or duplicating an effect.

## Preserve independent contracts during a local migration

When replacing an API or dependency, separate the requested change from
incidental architectural changes. Preserve established behaviour, ownership,
resource lifetimes, transaction boundaries, synchronization and compatibility
unless a requirement or a verified constraint makes one of them change.

Before introducing a new public type, ownership mechanism, lifecycle or
synchronization method, state:

1. the requirement it serves;
2. whether the existing mechanism or a narrow extension can serve it;
3. the exact guarantee or constraint that prevents that simpler approach;
4. the independent invariants and costs the new mechanism adds; and
5. the smallest observation that distinguishes the alternatives.

If necessity remains unproved, keep the existing mechanism in the production
recommendation and treat the alternative as a bounded experiment. This is a
check before choosing the mechanism, not a mandatory architecture-review
ceremony for routine changes, and it does not override an explicitly
authorized redesign or reject a lifecycle change required by an authoritative
contract.

## Look for a way out of the conflict

State which change helps one property and hurts another, where and when.
Use the TRIZ ideal final result as a search prompt: could the useful effect
remain without the contested operation? Try a relevant change of premise:

- **Reuse a resource.** Check language, OS, database or library guarantees.
  Consolidate duplicate journals only if the existing transaction covers all
  relevant effects and failure cases. Atomicity alone does not imply durability.
- **Separate in time.** Precompute on update or defer until first use.
  Reuse a verified result only while its inputs and assumptions remain valid.
- **Separate by owner.** Serialise independent objects locally instead of
  globally. Identify any cross-object invariant before splitting the lock.
- **Change representation or algorithm.** For the last value at or before
  a given time, try an ordered index and a predecessor lookup instead of
  caching scan results. Derive the index from one source and count update costs.
- **Construct the invariant.** Validate a new snapshot before publication
  and prevent mutation through aliases. Retain checks at new trust boundaries
  or where a later transition can invalidate the result.

If the conflict remains, identify the trade-off; do not promise a free gain.

## Compare what consumers actually get

Moving work does not automatically preserve a guarantee. For material choices,
a row per disputed property can expose the difference; omit the matrix when
one sentence suffices.

| Property and scope | Current → proposed mechanism | Preconditions, timing and failure | Evidence / negative control | Change and residual risk |
| --- | --- | --- | --- | --- |
| Reject records with a checksum mismatch | Check each read → nightly scan | Bytes can change after the scan | Introduce a mismatch after a clean scan; read before the next one | Weaker: the read can now return the altered record |

Compare observable behaviour under the same conditions, including relevant
failure and threat models. Mark each property preserved, strengthened,
weakened, lost, conditional on changed assumptions, or unknown. Matching
normal outputs is insufficient. A material change of conditions changes the
contract; do not make that change or waive a guarantee without authorisation.

Compare total cost at the same workload and service level. Weight read and
write costs by frequency; check latency limits separately. Account for work
shifted to computation, memory, storage, recovery, maintenance or diagnostics.
A faster read is not a system-wide result.

Keep an unverified guarantee unknown and the decision conditional. Use
`inquiry-discipline.md` to isolate the decisive question, `verification-discipline.md`
for the smallest representative check, pass criterion and negative control,
and `architecture-decisions.md` for cost and reversibility. Distinguish planned
checks from results. Recommend the smallest sufficient design, including the
current one when justified. Name the observation that could reverse it.

## Decision labels

Optional shorthand: `KEEP`, `SIMPLIFY`, `REPLACE`, `CONSOLIDATE`, `RELOCATE`
(work), `REMOVE_CANDIDATE` (not permission to delete), `STRENGTHEN`,
`RESEARCH` (specific check needed) or `UNKNOWN` (insufficient evidence).

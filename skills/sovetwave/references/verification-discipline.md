# Verification discipline

Use this reference when a diagnosis, review, incident, or design decision must
be separated from a plausible story. It adds a verification layer; it does not
replace language, library, or repository contracts.

## Build the evidence chain

Record the chain explicitly:

```text
finding
→ artifact check
→ mechanism
→ required conditions
→ strongest plausible disconfirmation
→ smallest discriminating check
→ evidence status
```

Start with the observed finding and the artifact that contains it. Explain the
mechanism only as far as the artifact and known contract support it. List the
conditions required for the consequence; an unstated condition remains
unknown. Then state the strongest plausible observation that would make the
current explanation false, followed by the cheapest check that distinguishes
the explanations.

Use one of these evidence statuses:

- `investigation target` — a plausible lead requiring a discriminating check;
- `contract-dependent` — the result depends on a missing or unresolved contract;
- `confirmed` — the evidence establishes the violated rule on the stated path;
- `not reproduced` — the check did not reproduce the finding under its stated setup;
- `disproved` — the proposed explanation is contradicted by the check;
- `not checked` — no relevant verification was run.

Do not promote a suspicion to a confirmed defect merely because its consequence
would be severe. Before increasing confidence, look for the condition under
which the proposed explanation would be false. A passing build, a successful
demo, or a test that exercises another property is not evidence for the missing
property.

## Choose the smallest useful check

Prefer a local reproducer for a local defect, a focused contract test for an
interface property, and a process-level or end-to-end check only when the
route, ownership, and delivery semantics are established. Preserve the exact
command, configuration, input, and relevant output. A check that was not run is
`not checked`, never successful by implication.

For a bounded architecture spike, record both the decision threshold and the
artifact disposition: delete the exploratory code, or promote it after a
separate review. A failed storage experiment does not by itself prove a service
boundary; measure topology concerns separately.

For an unresolved diagnosis, end with the smallest next check that can change
the evidence status. If the relevant property is already established by
sufficient contract or observation, state that boundary and stop.

For an unresolved diagnosis, a discriminating check must use an established
boundary, failure condition, or contract. If the actual limit is unknown,
name the property to discover first; do not invent a concrete threshold,
constant, or protocol rule merely to make the test look specific.

For an explicitly hypothetical case or a user-supplied premise, accept the
stated artifact facts as premises unless they conflict with available evidence;
do not demand repository access merely to replay the premise.

## Debug one discrepancy

For an unexplained failure, capture the failing input, conditions and
frequency. Compare a working control where possible. Trace the first
observable divergence back to the earliest demonstrated invariant breach;
the last error or stack frame may only report a symptom. Predict what would
distinguish competing explanations. Vary one relevant factor at a time or
state which effects cannot be separated.

Do not stack speculative fixes. If a probe fails, isolate its effects before
testing another hypothesis. Where safe and practical, check that the focused
regression fails for the expected reason on the original implementation and
passes on the candidate under comparable conditions. Do not replay a harmful
operation or disturb another person's changes to obtain that comparison.
Stop at the requested evidence boundary or when no authorised discriminating
check remains. Report what is unresolved; containment is not proof of cause.

## Diagnostic handoff

Lead with the result, affected scope and evidence status. Keep material
negative results, skipped checks and uncertainty visible even in a short
summary. Add an engineering explanation where it changes the decision:
location, mechanism, competing explanation and why the proposed correction
or next check addresses it.

For reproducible review, point to the exact run or artifact with its
revision, command, options, inputs and relevant output. Retain needed full
logs and traces unchanged in authorised storage; link to them instead of
pasting repeats. Keep sensitive originals restricted and mark any shared
redacted excerpt as a derivative. Never imply missing or truncated material
was saved. These layers need not be separate documents.

## Architecture claims and source entailment

Keep the evidence type separate from the existing evidence status. A source
reference, an authored architecture relationship, and a runtime observation
can each support a `confirmed`, `contract-dependent`, or `not checked` finding,
but they do not establish the same property:

- **source existence** establishes that a named file, revision, symbol, or
  range is present;
- **source entailment** establishes only the static claim that the cited
  content actually supports;
- **authored relationship** establishes what a diagram, document, or
  architecture model declares within its stated scope;
- **observed runtime behavior** establishes what occurred in the observed
  revision, configuration, input, and execution path.

For a material claim about an available repository, identify a reproducible
source: the revision, repository-relative path, and relevant line range or
another equally precise artifact. Check both that the source exists and that
its content entails the claim. A caller invoking `StorageAdapter::enqueue()`
does not by itself establish the adapter's backend, actual I/O, state owner, or
the later runtime sequence. Conversely, a runtime trace is not required to
confirm a static declaration, dependency, or call that the source establishes.

Do not attribute uncommitted working-tree changes to a named commit. If the
working tree differs from the cited revision, describe the source as a dirty
working tree or provide a separate diff. If source access is unavailable, keep
the claim conditional and do not invent paths, revisions, or line numbers.

Require this precision only when it changes a material conclusion. A
hypothetical greenfield recommendation or an incidental statement does not
need ceremonial line citations.

## Production validation and specialized fast paths

Debug validation establishes what was checked in that debug configuration; it
does not establish a production input contract. Removing runtime validation is
sound only when malformed input is excluded by an independently enforced
boundary. For external, brokered, or network data, establish the producer and
schema/version boundary, framing or validation gate, drift detection, and the
allowed failure mode before treating a fast path as safe. A stable staging
sample or a collection of debug assertions is not a substitute for that
boundary.

When a specialized implementation relies on known ordering, fixed sizes, or a
single schema, record the validity scope and the condition that invalidates it.
Use the cheapest authoritative gate before the specialization and reject or
fall back explicitly when that gate cannot establish the invariant.

## Benchmark semantic parity

A performance comparison is evidence about the compared contracts, not just the
reported number. Before calling one implementation a faster version of another,
establish that both provide the required semantics under the stated workload.
If one implementation assumes an exact schema, skips validation, narrows the
input regime, weakens durability, or changes accuracy, state the traded-away
semantics and report the result as performance under a narrower contract. Do not
turn a faster measurement into a same-contract claim by implication.

Compare equivalent inputs and builds, including instrumentation, warm-up
and repetitions when material. Report dispersion or tails when they can
change the decision; a single timing is not a stable speedup.

## Negative results and branch closure

A negative result retains the scope of the tested configuration or
intervention. A canonical or reference implementation can establish fidelity
of the particular method it implements, but does not by itself establish
representativeness of the whole family. Promote a failed variant to a failed
method family only when the tested intervention represents the claimed family
scope or multiple independent mechanisms close the material recovery paths.

Before closing a research or design branch, record what is being rejected and
the strongest observation that would show the closure is premature. Check the
cheapest material disconfirmation: a faithful reference, an aligned objective
and operating condition, an independent mechanism, or an upstream-state
comparison that distinguishes new information from duplicated encoding. If
the check is unavailable, narrow the claim and mark the closure unverified;
do not turn the absence of more experiments into evidence that the family is
exhausted.

## Executable documentation and consumer paths

When a README, runbook, example, command, or configuration describes a path that
another person is expected to execute, that documented path is its own contract.
A project build, an internal unit test, or a successful installation does not by
itself establish that the documented consumer can follow the path successfully.
Execute the documented form, or verify the same boundary through a checked
consumer fixture, and keep the observed result separate from the documentation's
claim.

When runnable documentation duplicates tested code or commands, prefer one
normative source of truth and a generated or mechanically synchronized
presentation. If two copies must remain, check their drift explicitly; do not
silently choose whichever copy looks newer.

For a derived or generated artifact, perform both checks when they are relevant:

1. **freshness** — the artifact is reproducible or current relative to its named
   source of truth;
2. **function** — the artifact satisfies the property for which a consumer uses
   it.

One check does not substitute for the other. A generated file may compile while
being stale, and a fresh file may still fail its documented consumer path.

## Multi-sink mutations and declared boundaries

When automation claims to update several files, fields, URLs, versions, or other
obligatory sinks together, verify mutation completeness: identify the expected
mutation set, observe the intended value in every required sink, and check the
cross-artifact invariant afterward. A zero exit status or a changed subset does
not establish that the synchronization contract was fulfilled.

When a project declares a minimum compiler, runtime, platform, protocol, or API
compatibility boundary, verify the declared boundary itself when that check is
applicable. Passing on a newer environment establishes only that newer setup;
the minimum remains `not checked` until it is exercised or the claim is narrowed.

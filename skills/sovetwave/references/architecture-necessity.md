# Architectural necessity and sufficiency

Use this reference when an architectural review, refactoring proposal, or
technical-debt audit asks whether a mechanism is needed at all, whether its
guarantees are sufficient, or whether the same guarantees can be preserved by
a smaller design. Do not load it for routine code generation or a local bug
fix unless the task contains an architectural choice.

## Separate the guarantee from its mechanism

Name the desired property before defending the mechanism that currently
provides it. A useful chain is:

```text
required result
-> required guarantees
-> current mechanism and owner
-> assumptions and failure modes
-> alternative mechanism or deletion
-> discriminating check
```

The existence of a mechanism is not evidence that the mechanism is necessary.
Conversely, a shorter implementation is not sufficient if it drops a required
guarantee such as durability, isolation, compatibility, recovery, or ordering.
State which guarantees are preserved, weakened, strengthened, relocated, or
removed. Treat an unverified guarantee as `UNKNOWN`, not as a property of the
replacement.

## Classify complexity before removing it

- **Necessary complexity** is required by an established contract, invariant,
  failure mode, compatibility boundary, or measured operating constraint.
- **Accidental complexity** follows from the chosen representation or a
  duplicated mechanism and may be removed without losing a required property.
- **Insufficient complexity** is a design that appears simple but cannot supply
  an established guarantee. It needs strengthening or a different boundary,
  not praise for its small size.

Prefer the smallest sufficient design, not the smallest textual diff. Reuse an
existing language, operating-system, database, or library guarantee when it
actually covers the requirement; do not replace a proven boundary with a
comment, convention, or optimistic test.

## Bounded decision procedure

For a material architectural choice:

1. State the goal, constraints, non-goals, and the guarantee that must survive.
2. Locate the owner of that guarantee and the boundary that enforces it.
3. Identify the current mechanism, its assumptions, and its failure behavior.
4. Ask whether the mechanism can be removed, simplified, consolidated, or
   relocated while preserving the guarantee.
5. Compare only alternatives that differ in ownership, failure handling,
   compatibility, concurrency, deployment, or measured cost.
6. Choose one direction when the evidence is sufficient. Keep the choice
   conditional when a critical fact is unknown, and define the smallest spike
   and decision threshold that can resolve it.
7. Verify the preserved guarantee and a negative control for the failure mode.

Do not turn this into a mandatory checklist for every response. A local,
reversible decision may use only the relevant steps.

## Decision labels

Use a label when it clarifies an action or an audit finding:

`KEEP`, `SIMPLIFY`, `REPLACE`, `CONSOLIDATE`, `RELOCATE`, `REMOVE_CANDIDATE`,
`STRENGTHEN`, `RESEARCH`, or `UNKNOWN`.

`REMOVE_CANDIDATE` records a hypothesis for review; it is not permission to
delete the mechanism. `RESEARCH` and `UNKNOWN` must include the observation
that would change the decision. Do not present labels as a required response
format when they add no decision value.

## Evidence and scope

Source inspection can establish static ownership and relationships. A diagram
or a successful example does not prove complete call coverage, runtime reach,
durable persistence, or general performance. For a critical unknown, run a
bounded representative check and record the setup, threshold, and disposition
of any exploratory artifact. Keep project-specific examples in research notes;
this production rule is not tied to Agent Memory, MDBX, or any particular
database.

The method is an adaptation for software engineering, not a claim to implement
the complete TRIZ methodology. Preserve the distinction between an adopted
engineering rule and the source traditions that informed it.


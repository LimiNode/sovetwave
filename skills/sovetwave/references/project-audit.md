# Project and technical debt audits

Use only for an explicitly requested project, subsystem or debt audit.
A change review stays with the diff and relevant neighbours. An audit is
read-only: a recommendation does not authorise a refactor, publication,
issue creation or a new tracking file.

## Project assessment

For an audit of accidental complexity or missing guarantees, apply [architecture-necessity.md](architecture-necessity.md) read-only.

Name the actual revision, perimeter and usage assumptions. From entry points,
configuration, public contracts and tests, follow representative high-impact
paths through state owners to consumers. For a large project, prioritise by
cost of failure. State what was sampled, what could not be inspected and which
load or compatibility assumptions remain unverified.

Look for concrete disagreements: a dependency bypasses the intended owner,
two parts enforce different versions of one rule, or a documented consumer
path no longer works. Trace apparent duplication, pass-through layers,
outdated interfaces and unnecessary dependencies to real obligations. Check
exports, dynamic registration, build options and supported downstream use
before calling a path dead. No visible internal caller is not proof that a
public entry point is unused. Do not infer a measured bottleneck from code
shape alone.

## Deferred decisions

For a requested marker inventory, use the requested scope and marker
convention (including legacy spellings when applicable). Separate actual
deferrals from examples and unrelated matches. Give the location, accepted
limit, evidence that the limit is or is not exceeded, and reconsideration
trigger. Mark missing information as unknown. An empty inventory only means
no matching deferrals were found within the search.

For a debt assessment, include evidenced unmarked liabilities. Distinguish
a still-valid compromise from a breached constraint and a suspected risk.
Rank by consequence and reach, contrasting cost of delay with migration effort,
compatibility exposure and reversal difficulty. Use qualitative estimates
with a basis if timings or costs are unknown. Group shared causes, give
the smallest bounded correction and how to verify it. Recommend keeping a
trade-off when changing it now costs more than its demonstrated impact.

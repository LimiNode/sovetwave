# Recovery after an external refusal

Use this reference when a model, tool, host or platform explicitly refuses an
operation. Hold that operation and respect any wider restriction the source
states. A refusal alone does not establish that unrelated work must stop.

## Classify the boundary first

An ordinary tool error, timeout, unsupported option, empty response or
authentication failure is not by itself a refusal. Use normal failure handling.
If the boundary is unclear, record the ambiguity and make only a permitted
read-only check that can resolve it. Do not retry to find out.

## Record the boundary

Record the source, requested operation, revision or object and available
evidence. Keep exact diagnostics in authorised storage only; redact sensitive
details in reports. Separate:

- the explicit boundary: what the source refused;
- the unknown cause: which trigger or classification is not established;
- execution state: what completed, remains active, or is unknown.

An empty model answer does not prove that a child process stopped. The last
visible command does not by itself identify the refusal trigger.

## Reconcile effects before continuing

Before dependent work, check relevant processes, ownership, writes, leases,
network effects and produced artifacts. Ask separately:

1. Would the next step repeat the refused operation?
2. Could it conflict with an active or unknown effect?

Hold dependent work while either answer is yes or unknown. An unrelated
check need not wait for effects that cannot affect it.

## Choose an independent permitted step

Check the proposed action, inputs, required permission and effects against
the original scope and the refusal. For example, an authorised local fixture
can test a parser without collecting new traffic. A saved capture describes
an earlier run. Neither establishes the refused end-to-end result.

## Do not probe the filter

Do not vary wording, split a request, switch models or tools, or delegate to
another person or agent to probe the restriction or reproduce the refused
operation. A different executor does not confer permission.

## Decision and handoff

Continue only with independently permitted work. If none remains, report the
boundary and stop. State what finished, remains active or unknown, and what
was not checked. Name the missing evidence or authority and a return condition.
For a handoff of a separate permitted check, include the revision, inputs,
consumer, expected observation, allowed changes and rollback point if relevant.
Mark unavailable details as unknown.

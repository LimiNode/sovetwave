# v0.5.0-beta.5 release readiness

Status: `draft` / readiness review only  
Prepared: `2026-12-18`

Candidate `main`: `ab6748d841ed3108352e9319273857303b614555`.
Integration PRs: #80 and #82. PR #82 added the architectural-necessity
methodology and was merged after its exact-head checks passed.

Included functional PR heads:

- #76 `be4862863bc79e59f6362e7fd7863fd05d2d2a42`;
- #77 `72a6752fdfeab8b59719af633911985a8f64d7ac`;
- #78 `347d19882409c7e2634dbcaa2355ea7a5c87bc51`;
- #79 corrective head `cbb199f081b230365f18967c05e2e4e4b2c28b88`;
- #82 `06ab09933395256883f5afb07cd8f2219d42ba69`.

PR #72 remains research-only and is not included.

## Decision

`GO` for release-readiness review after the exact candidate checks below pass.
Tag creation and GitHub Release publication require a separate authorization.

Beta.5 adds contextual Russian computing vocabulary, code-economy and
completion guidance, project-audit routing, architectural-necessity guidance,
and opt-in OpenCode installation.
The installer rejects overlapping targets before writing, rejects PowerShell
reparse-point paths and POSIX symlink replacement leaves, and attempts rollback
after handled replacement failures. Multi-target installation is not claimed to
be atomic or crash-safe.

## Qualification evidence

The original candidate was checked before integration on PR #80. PR #82 was
then checked at exact head by CI
(`https://github.com/LimiNode/sovetwave/actions/runs/50222307055`) before merge.
The integrated candidate is qualified by the checks listed below and its
post-merge CI.

Observed local results on the qualified candidate:

| Check | Result |
| --- | --- |
| Skill metadata and release-independent validation | PASS |
| Skill Creator quick validation | PASS |
| Evaluation registry | `35 suites / 350 cases` |
| Voice-card selector | deterministic 2-card result |
| Behavioral harness | `124 tests`, OK |
| Experiment readiness / fixtures / executable oracle / host guard | `12/12`, `11/11`, `7/7`, `20/20` |
| Full pytest | `227 passed, 41 subtests passed` |
| PowerShell installer smoke | PASS |
| POSIX installer smoke | PASS |
| `git diff --check` | PASS |

Targeted installer checks also covered XDG configuration, relative and
absolute paths, equal and nested targets, existing Claude style files,
junction/reparse paths where the host permits them, POSIX symlink targets, and
the fallback path when `realpath -m` is unavailable. The supported response to
an unavailable Windows symbolic-link privilege is an explicit skipped check;
the exact-head Windows CI remains authoritative for the platform smoke suite.

The beta.4-to-beta.5 upgrade was reproduced from the published
`v0.5.0-beta.4` tree. A beta.4 installation was created in a disposable
directory and upgraded with the candidate installer using `-Force`. The
resulting 42 skill files matched the beta.5 source tree byte-for-byte, with no
missing or extra files; the installed Claude output style also matched its
source byte-for-byte. This check is local and uses isolated temporary targets;
it does not modify a user installation.

The local OpenCode `v2.6.3` binary was inspected and its archive checksum
matched the published asset. It was not available as the normal `opencode`
command in `PATH`; no model request or server-backed discovery assertion was
made. Therefore this report verifies file installation and documents host
discovery as `not checked`.

## Production payload

The selected production archive is built from the exact candidate tree with:

```text
git archive --format=zip --output=sovetwave-v0.5.0-beta.5.zip HEAD \
  .claude-plugin skills/sovetwave output-styles install.ps1 install.sh \
  LICENSE README.md CHANGELOG.md docs/sovetwave-cover.png
```

It must contain exactly 52 tracked files (directory entries are not counted),
including 43 under `skills/sovetwave/`, and no top-level `research/`, `evals/`,
`tests/`, or `scripts/` directories, nor build, temporary, cache, or worktree
material. The `skills/sovetwave/scripts/` directory is part of the production
skill and is intentionally included. The archive will be rebuilt from the
exact final release candidate after qualification; its checksum is recorded
in the final release report, not inferred from an earlier PR head.

## Limitations

No model-backed evaluations were run for beta.5. Fixture counts and offline
tests establish repository contracts and exercised installer paths; they do
not establish general agent-quality improvement. OpenCode discovery by the
actual host remains unverified in this environment. Published beta.3 and
beta.4 are not modified.

Publication remains a separate owner decision after this Draft PR receives
exact-head CI and the archive checksum is verified.

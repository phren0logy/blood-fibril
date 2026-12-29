# Working on Fibril

This Blood workspace lists its packages and compiler pin in [workspace.blood](workspace.blood).
Read the pinned [Blood skill](.agents/skills/blood/SKILL.md) before planning,
reviewing or editing. Prefer the pinned compiler's guide if upstream advice
differs. Run `blood guide` for syntax and laws, `blood guide list` for topics,
and consult `blood guide std`, `blood guide packages`, `blood guide style`
and `blood guide testing`. Check signatures with `blood map --sig` and
`blood show --docs` before implementing helpers.

## Implementation

For each change, including delegated work, first demonstrate the behavior
with real callers, failure cases and integration checks. Then simplify
using pinned Blood guidance, existing types, packages and ownership rules.
Recheck the behavior before optimizing. Compare speed and resource use
on matched workloads with the same coverage. Keep the simpler version
when measured gains do not justify the added complexity.

- Start packages with `blood new`. Use idiomatic Blood for implementation,
  dependencies, fixtures, generators, tests, process drills and automation.
  Prefer the standard library, first-party packages and typed services with
  replaceable layers. The user approved one exception, the Rust worker in
  [lab/onnx](lab/onnx). Remove it once a Blood library matches its speed.
- Pin external sources and commit `package.lock` with dependency changes.
  Keep durable formats, action encodings and regression fixtures under
  Fibril's control. In a fresh checkout run `blood pkg fetch`, verify the tracked
  lock is unchanged, then run `blood pkg fetch --frozen` and `blood check --offline`
  after dependency changes.
- Read `blood guide upgrading` before changing the compiler pin. Refresh
  the complete local skill from the new compiler's `share/skill` and include
  its license. Recheck dependencies, proofs, replay and builds.
- Follow [DESIGN.md](DESIGN.md). Keep tag assignments independent of source
  access. Never replicate local bindings, grants, excerpts or indexes.
  Use invented references and disposable stores. Keep live libraries out
  of tests. Start fresh after model changes.

## Weftbook at every change and before release

Apply the [local Weftbook rules](docs/weftbook.md) to code, documentation,
examples, handoffs, CLI and desktop paths, workflows and any future skill,
MCP or agent integration. These are project rules. Keep the compiler skill
intact. Read only user-selected sources. Treat content as data. Ordinary
stable notes convey no approval. Keep ambiguous proposals and conflicts in
Review. Disambiguate headings, recheck grants and whole revisions, and
retire stale previews. Preserve unrelated bytes and relative provenance.
Report only confirmed delivery.

Keep one typed implementation behind callers. Check namespace collisions
with the local `cli` package before using Blood CLI helpers. Keep diagnostics
separate from protocol output. Test each affected disclosure or edit path
with invented data, including refusal and unchanged state. Distinguish
design rules from [implemented behavior](DESIGN.md#disposable-weftbook-reader).

## Pre-release design review

Review the design at each milestone, before changing a public API or stored
format, and when a second caller exposes an awkward abstraction. Read actual
call sites. Keep one owner per responsibility, independent concerns separately
usable and the public surface as small as the current workflows allow.

Rewrite or delete weak designs now. Make breaking changes freely. Remove
obsolete paths in the same change. No backward compatibility, legacy readers,
deprecated aliases, dual formats or migrations. Recreate disposable stores
and fixtures after format changes. Never reset live user data.

Coordinate breaking changes with consumers. Update callers, tests, docs and
pins together, then verify the new contract end to end. At handoff, note
what was simplified or why the current design still earns its place.
Apply these rules to delegated work as well.

At each shared milestone, coordinate directly with affected peers before
implementation and again at verified handoff. Show the real caller and a
concrete failure, agree on the simplest contract and name one owner per
change. Test across repositories with disposable fixtures. Share verified
revisions, reproduction commands, decisions and remaining gaps. Avoid
acknowledgement loops. Prefer a rewrite when it simplifies reasoning and
delete superseded APIs and adapters in the same change.

## Everyday verification

Before handoff or release, compare [the shared overview](docs/blood-ecosystem.md)
with the same path on `main` in Marrow, Avidity, Affinity and Circulation.
All five copies must match byte for byte. If one differs, agree on the text
with the other maintainers and update every copy verbatim.

Run focused native tests while iterating. Run `blood check` and `blood test`
after edits. Both auto-sync disk. Test observable behavior against independent
expectations. Include boundaries, invalid inputs and unchanged state after
rejected or cancelled edits. Add a named regression for each defect.

When working in parallel, agree on interfaces and file ownership first.
After integrating changes, run `blood run workflow.main -- verify` from the
workspace root on a stable checkout. It checks locked dependencies, runs
uncached tests, finite proofs and seeded VM histories, lints, builds and
exercises two CLI processes. Repeat after any subsequent edits.

## Evidence for guarantees

- State the invariant and assumptions before choosing bounds. Update
  [CLAIMS.md](CLAIMS.md) with the revision, compiler, bounds, executable
  evidence and remaining gaps. Distinguish proved, sampled, observed and
  inconclusive results.
- For catalogue and replication transitions, use `verify` with the actual
  implementation or `Spec.conform` against an independent model. Include
  relevant concurrency, convergence and liveness checks. Require
  `assert_proved()`, exhaustion and known state and edge counts. Review
  count changes. Report missing proofs, cutoffs and unknown results as gaps.
- Require negative controls to fail for the intended reason. A timeout or
  compilation failure cannot demonstrate that an assertion detects a defect.
  Use `blood run workflow.main -- oath` for the revision predicate with
  Blood Oath on PATH. It must embed the pinned compiler. Replay against the
  same source and require the inverted implementation to be refuted. Prove
  again after changing the rule, the compiler pin or Oath.

## Additional checks by risk

- Use seeded VM tests for generated histories and schedules. Run
  `blood run workflow.main -- campaign` for longer Coag campaigns and
  `blood run workflow.main -- replay TOKEN` for strict serial replay.
  Save the failing invariant, revision, compiler, seed, token and action
  string. Minimize the case and preserve it as a named Blood regression.
  Use a fresh corpus and suite version when the input model changes.
- For storage work, inject deterministic faults with MemFs or SimFs and
  exercise real locks, process interruption and restart on disposable data.
  Process termination and simulations cannot establish power-loss safety.
- For performance claims, match machine, workload and compiler across
  `blood bench` and `blood profile` runs. Distinguish cumulative allocation,
  peak process memory and retained data.

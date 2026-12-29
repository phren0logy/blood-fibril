# Fibril

Fibril is an experimental local catalogue written in
[Blood](https://github.com/anomalyco/blood). Tag a file, URL or saved draft
and find it alongside related items, even when the original is unavailable.
For passage search, choose the Markdown files Fibril may read. A tag never
grants access. Revoking access leaves the tags intact.

Use invented data and private disposable directories. **Desktop installations
are for testing only.** A [Wayland focus issue (Blood #11641)](docs/wayland-keyboard-loss.md)
blocks general release. The CLI works without a window.

## Where other projects fit

The [catalogue package](fibril/package.blood) pins Avidity for word search
and Circulation for the operation journal. Blood fetches both libraries.
You can use the catalogue offline without a running peer or a Marrow
installation. Marrow can register a saved draft by reference through
the [editor API](docs/editor-api.md).

Local model search needs a separately built [worker](lab/README.md) and
downloaded model files. For now that worker is written in Rust and uses
ONNX Runtime. A slower Blood worker using Affinity and Avidity is the reference.
The [online worker](online/package.blood) contacts a configured service
only on request. See [how the Blood projects fit together](docs/blood-ecosystem.md).

## Quick start

From the workspace root, use [Blood 0.0.26](workspace.blood) and Clang 16+
for a fresh checkout. Stop if the fetch changes the tracked lock. The build
uses `--opt 1` to avoid the Clang 23.1.5 vectorization bug.

```sh
blood pkg fetch
git diff --exit-code HEAD -- package.lock
blood pkg fetch --frozen
blood check --offline
blood build cli.main --opt 1 -o blood-fibril
./blood-fibril
```

Enter one line at a time. This session needs no notes or model.

```text
create 0 file local - contractor-42
preview create-tag 1 0 home/kitchen
confirm
find home
preview remove 2 0 home/kitchen
cancel
get 0
quit
```

`find home` returns `#0 file [home/kitchen]`. Cancelling the removal leaves
the tag on file 0 at revision 2. Direct edits apply immediately. Use
`preview` and check the proposed edit before `confirm`. On a stale revision,
read the current state and review a fresh preview. Quitting discards the
in-memory catalogue.

**Exit 5 means the interactive session refused at least one command.**
Later commands can still run and accepted changes to a local store persist.
Inspect replies and read back the affected items before retrying. Never
replay the whole session. See [all exit codes](docs/weftbook.md#refusals-and-exit-status)
and the [process test](workflow/refusal.blood).

## Choose a workflow

- [Catalogue and search](docs/cli.md) covers saved stores, tag edits and
  individual grants. Type `kitchen` in a new session to see how revocation
  closes a preview while keeping the tag. `collection DIR` selects a root
  without scanning it. `allow ID RELATIVE.md` grants one file. `revoke ID`
  drops that grant and `revoke` clears the collection.
- [Weftbook](docs/weftbook.md) explains source checks, review and handoffs.
  Current means searchable. Report explicit approval separately. Keep
  drafts and unresolved conflicts out of current answers.
- [Marrow and the picker](docs/picker.md) explains how to tag an already
  saved draft. Check the selected name, then use **Ctrl+Enter** on Linux
  or **Command+Return** on macOS. Plain Enter never attaches. If tagging
  fails, [reconcile the original reference](docs/editor-api.md#recovery-and-privacy)
  and retry only tagging. The same chooser runs [in a terminal](docs/picker.md#in-a-terminal),
  where **Ctrl+S** attaches. A [phone version](docs/mobile.md) is an early trial.
- [Search options](docs/picker.md#choose-a-search-method) are words, a local
  model, an online service, or local and online together. Words is always
  available and stays in process. The others are experimental, need setup and
  run only on request in the read-only desktop and terminal pickers. Online search sends your words
  and up to eight tagged passages to the service you name.
  `rerank-demo` uses fixed vectors.
- [Offline replication](docs/cli.md#try-offline-replication) demonstrates
  a Circulation retry with invented catalogues.

## Verification

Run from the workspace root. The [workflow](workflow/main.blood) uses
disposable fixtures. The [claims ledger](CLAIMS.md) records proof
bounds, assumptions, sampled results and remaining gaps.

| Command | Scope |
| --- | --- |
| `blood run workflow.main -- verify` | Locked dependencies, check, uncached tests including finite proofs and a short Coag campaign, lint, build, CLI recovery and editor process tests |
| `blood run workflow.main -- campaign` | 512 sampled histories, seed 42, one worker, local corpus and ledger |
| `blood run workflow.main -- replay TOKEN` | Strict serial replay of a Coag token from this suite |
| `blood run workflow.main -- oath` | Separate revision contract proof, certificate replay and a deliberately inverted comparison |

The extended campaign stores disposable data in `.coag/fibril-history-v2/`.
Keep the seed, token, failure identity, action string, source revision,
compiler and lock together. Replay before minimizing. Add a named regression
using the shortest reproducer and independent expected results. Use a new
suite name and corpus after changing the model or action encoding.
For a passing replay example, run
`blood run workflow.main -- replay bt1_17_fibril-history-v2_42_z28`.

The optional Oath command requires [Blood Oath](https://github.com/komplexkonjugat/blood-oath)
on PATH. Version 0.7.3 embeds Blood 0.0.25. Its result leaves the pinned
0.0.26 build formally unproved by Oath. The verifier runs separately from
the default workflow and uses a disposable certificate directory.

See [the design](DESIGN.md) for storage assumptions and open work.

## License

[MIT](LICENSE) © 2026 Andrew Nanton

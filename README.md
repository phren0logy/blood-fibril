# Fibril

Fibril is an experimental local tag catalogue and search tool written in
[Blood](https://github.com/anomalyco/blood). The goal is to find related
files, links and drafts in one picker while their original apps keep control
of the content.

See [how the phren0logy Blood projects fit together](docs/blood-ecosystem.md) for the
planned integrations. Fibril already uses Circulation in its offline demo.

## Try the in-memory catalogue

From the workspace root with Blood 0.0.26 and Clang, run `blood run fibril.main`.
Type `demo` to search an isolated fixture for `home`. The unavailable PDF,
supplier URL and saved draft appear once each. The app object tagged
`homework` stays out. The executable uses standard I/O, OS randomness
for the session writer ID and filesystem access for explicitly selected notes.

Start with an empty session and enter one command per line.

```text
create 0 file local - contractor-42
create 1 url web - https://supplier.invalid
create 2 draft editor alice draft-7
assign 3 0 home/kitchen
assign 4 1 home/kitchen
assign 5 2 home/kitchen
alias 6 home/kitchen kitchen
find home
preview remove 7 0 kitchen
cancel
get 0
quit
```

- Use the displayed revision after each edit verb. Only changes advance it.
  Direct edits apply immediately. Prefix an edit with `preview` to stage it,
  then `confirm` or `cancel`. If another edit changes the revision, inspect
  the catalogue and submit a new edit. Confirmation never retries automatically.
- `create REV KIND NAMESPACE ACCOUNT KEY` accepts `file`, `url`, `draft` or
  `app`. Use `-` for no account and a stable owner key for files. The same
  tuple returns the same session ID. Enter the number without the displayed
  `#`. Arguments are space-separated single tokens.
- `assign REV ID TAG` creates missing tags. `remove REV ID TAG` removes one
  assignment. `alias REV TAG ALIAS` adds a spelling for an existing tag.
  `find PATH` resolves exact aliases and matches case-sensitive canonical
  paths at slash boundaries. `get ID` lists one reference and its tags.
- `help` lists commands. EOF or `quit` discards the entire session.

## Try scoped passage search

Type `kitchen` for the complete four-step trial in a disposable memory
filesystem. The contractor note first matches without a tag. The kitchen
filter excludes it until assignment. Revoking access discards a delayed
reply and closes the preview. All four references remain tagged.

The standalone build uses a [scripted ranker](fibril/ranker.blood) for
known fixtures. It reports an unavailable ranker for unsupported inputs.
For actual lexical search, use the verified Avidity snapshot package
directory with the same compiler. From the workspace root run

```sh
blood run workflow.main -- joint ../blood-avidity/.blood/lexical-v1/avidity
.blood/fibril-avidity
```

The joint workflow checks three file hashes, builds and tests in a temporary
workspace and keeps only the verified binary. The snapshot is unpublished.
The default workspace has no local Avidity dependency.

For a manual trial, use an invented UTF-8 file `quote.md` in a disposable
directory. Give it a heading `# Kitchen` and the next line
`The contractor pays to move the sink.` Substitute the absolute directory
below and begin with an empty session.

```text
create 0 file local - note
collection /absolute/path/to/notes
allow 0 quote.md
search - move the sink
assign 1 0 home/kitchen
search home move the sink
show 1
start home move the sink
revoke
finish 7
find home
```

Use the generation printed by `start` for `finish`. This simulates delayed
delivery. `abort` cancels a search. `show` uses the displayed passage number.
Selecting a directory never scans it. Each `allow` binds one file reference
and authorizes reading the named note. Use `revoke` before rebinding.
Changes to a granted note invalidate the collection on the next check.
Use only trusted disposable directories. See [source limits](DESIGN.md#source-and-handoff-rules).

## Try offline replication

Type `history` to inspect the current session's operations. Type `exchange`
to run two separate invented catalogues through the pinned
[Circulation](https://github.com/phren0logy/blood-circulation) library.
The first device sends a file reference and one tag. The second receives
an unbound reference, retries the batch and sends a new assignment back.

```text
received 2, retry 0
left: #0 file laptop - local-key [home/kitchen, private, quotes]
right: #1 file (unbound) [home/kitchen, quotes]
```

The demo never shares your session. There is no networking or persistence.
See the [replay rules and assumptions](DESIGN.md#circulation-prototype).

## Verification

Run from the workspace root. The [claims ledger](CLAIMS.md) records proof
bounds, assumptions, sampled results and remaining gaps.

| Command | Scope |
| --- | --- |
| `blood run workflow.main -- verify` | Locked dependencies, check, uncached tests including finite proofs and a short Coag campaign, lint, build and two CLI processes |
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

## Roadmap

The [design and implementation handoff](DESIGN.md) describes the next steps
of pinning a published Avidity revision, testing durable catalogue
persistence and a keyboard-accessible picker.

## License

[MIT](LICENSE) © 2026 Andrew Nanton

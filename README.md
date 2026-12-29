# Fibril

Fibril is an experimental local tag catalogue and search tool written in
[Blood](https://github.com/anomalyco/blood). The goal is to find related
files, links and drafts in one picker while their original apps keep control
of the content.

See [how the phren0logy Blood projects fit together](docs/blood-ecosystem.md) for the
planned integrations. Fibril already uses Circulation in its offline demo.

Follow the [Weftbook rules](docs/weftbook.md) for scoped reading, review,
agent use and handoffs.

## First checkout

Populate the Blood 0.0.26 package cache and verify the tracked lock.
A fresh checkout can reuse cached provenance receipts. With an empty cache,
an ordinary fetch collects the receipts needed by frozen verification.

```sh
blood pkg fetch
git diff --exit-code HEAD -- package.lock
blood pkg fetch --frozen
blood check --offline
```

## Try the in-memory catalogue

From the workspace root with Blood 0.0.26 and Clang, run `blood run cli.main`.
Type `demo` to search an isolated fixture for `home`. The unavailable PDF,
supplier URL and saved draft appear once each. The app object tagged
`homework` stays out. The executable uses standard I/O, OS randomness
for the session writer ID and filesystem access for explicitly selected notes.

Start with an empty session and enter one command per line.

```text
create 0 file local - contractor-42
create 1 url web - https://supplier.invalid
create 2 draft editor alice draft-7
create-tag 3 0 home/kitchen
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
- `create-tag REV ID TAG` creates and attaches a new tag. `assign REV ID TAG`
  requires an existing tag or alias. `remove REV ID TAG` removes one
  assignment. `alias REV TAG ALIAS` adds a spelling for an existing tag.
  `find PATH` resolves exact aliases and matches case-sensitive canonical
  paths at slash boundaries. Use `get ID` to inspect the local binding.
- `help` lists commands. EOF or `quit` discards the default memory-only session.
  The exit status is 5 if any command was refused, even if later ones worked.
  See [refusals and exit status](docs/weftbook.md#refusals-and-exit-status).
- `rename REV TAG NAME` preserves the ID and old spelling. `merge REV TAG SURVIVOR`
  keeps the survivor's ID and combines assignments. Both accept aliases.
  Child paths stay unchanged. Use `preview merge 7 kitchen home` followed
  by `confirm` or `cancel` when reviewing an edit. Both tags must exist.

## Reopen a local catalogue

Choose an existing private directory for disposable data. Use an absolute
path with no symbolic links. After building, initialize once and open it
with the second command each time.

```sh
./blood-fibril --init /absolute/path/to/disposable-directory
./blood-fibril --store /absolute/path/to/disposable-directory
```

Each changed edit replaces `catalogue.fibril` before reporting success.
Local handles, bindings, tags and the writer ID survive a restart. Pending
edits, source grants, excerpts and previews do not. Select notes again
after reopening. The file contains **plaintext** reference metadata.
Keep the directory private. Never copy a writer's file to another device
or remove the lock sentinel while the store is in use.

Idle sessions leave the writer lock free. Each write reloads under the lock
and checks its revision. On contention retry after reviewing current state.
Initialization refuses an existing file,
and opening refuses a missing or invalid file (code 4). On an uncertain
save, reopen and check the revision before retrying. The current format is
experimental, limited to 16 MiB and has no migration or backup recovery.
The rename and merge checkpoint uses `fibril-2`. Initialize a fresh,
disposable directory for it. Older images are refused and left intact.

## Tag a saved draft

After saving in the editor, use `blood-fibril --api DIR` with one JSON
request on stdin. See the [editor API](docs/editor-api.md) for registration,
tag IDs and recovery after a lost reply. Retry tagging alone. The editor
keeps the draft content and native tags.

## Browse tags and search on Linux

Build `blood build desktop.main -o fibril-picker` with Blood UI's native
headers, wgpu-native and a Wayland renderer. Run `./fibril-picker DIR`
with an absolute catalogue directory. Press Ctrl+K. Use arrows and Enter
to browse a tag or type a query and press Enter.

| Input | Results |
| --- | --- |
| Empty | All tag names |
| `#home` | Tagged references including descendants such as `home/kitchen` |
| `#home sink` | Those references plus matches in allowed notes in that scope |
| `sink` | Matches across all notes explicitly allowed for this window |

To grant access to two Markdown files, use their local file handles from
the catalogue and their paths relative to a collection directory.

```sh
./fibril-picker "$DIR" --notes "$NOTES" 0 first.md 1 second.md
```

Opening a catalogue alone grants no file access. The picker never requests
draft contents. Ctrl+R revokes all note access even during composition.
Open excerpts are checked again on each window poll, including idle polls.
A changed source or catalogue clears the preview. Reopen to
grant access again or review a changed catalogue.

Page Up and Page Down move six rows. Enter on a passage opens its source
excerpt. Escape returns to results, then to editing, then closes the window.
Browse mode writes nothing to the catalogue or standard output.

## Keyboard tag picker on Linux

With Blood UI's native headers, wgpu-native and a Wayland renderer available,
build `blood build desktop.main -o fibril-picker`. Run
`./fibril-picker DIR DRAFT_ID` using the absolute store directory and the
catalogue ID returned by registration. Press Ctrl+K and wait for the search
field. If the start prompt stays visible, press Ctrl+K again. A keyboard
that first connects after the window opens can lose its first keystroke.
The picker ignores typing and navigation until it receives Ctrl+K.
If the attachment window or query field loses focus, including a click
outside the field, Ctrl+K resumes the existing query.
Review the displayed name, press Down to select it again, then Ctrl+Enter.
Escape cancels at the resume prompt. A valid shorter name can be a
different tag, so check the canonical name before attaching.

Type a case-sensitive prefix of a tag or alias. Check the canonical name
beside ▷ and press Down to select it (▶). Exact matches take priority
until you navigate. Losing focus resets navigation. Within one focused
session editing keeps the highlighted tag if it still matches,
but always requires a fresh selection, even for an exact name or alias.
When the keyboard reports text composition, finish or cancel it before
selecting again. Ctrl+Enter during composition cannot attach the previous tag.

Rows, alias hints and the attachment confirmation show invisible characters
such as zero-width space and narrow no-break space as `\u{200b}` and
`\u{202f}`. A literal backslash appears as `\\`. Type the original prefix
to search. These display escapes do not change names or tag IDs.

Use arrows to select, Page Up and Page Down to move six rows, or Ctrl
with Page Up or Page Down to jump to the first or last match. Check the
canonical name beside Ctrl+Enter, then press Ctrl+Enter to attach it.
Plain Enter never attaches a tag. Escape cancels. Home and End edit the query.
Only unassigned tags appear. A changed catalogue requires a new selection.
The CLI continues to work without a window or native graphics runtime.
On macOS use Command in place of Ctrl for these shortcuts. Plain Up and
Down navigate the list, including repeats. Modified arrows remain available to the editor.

After the normal verification workflow builds the CLI, run
`blood run workflow.main -- desktop "$PWD/fibril-picker"` on Linux with
Sway, wtype, Foot and the renderer available. The trial creates a private
headless compositor, keyboard and catalogue. It uses no global shortcuts.
Run `blood run workflow.main -- hotplug "$PWD/fibril-picker"` to test ten
pairs of new keyboards with and without the activation shortcut.
Without activation, the draft must stay untagged at revision 5. Immediate
activation must attach exactly café/Δ at revision 6. Cancellation in this
second case fails the trial even if no incorrect tag was written.

## Try scoped passage search

Type `kitchen` for the complete four-step trial in a disposable memory
filesystem. The contractor note first matches without a tag. The kitchen
filter excludes it until assignment. Revoking access discards a delayed
reply and closes the preview. All four references remain tagged.

The [ranker](fibril/ranker.blood) calls the pinned [Avidity lexical library](https://github.com/phren0logy/blood-avidity/tree/bd86cf8c4894df9bdda2b35075192be83ad6556f/avidity)
in process. It scores distinct whole query terms with ASCII case folding.
Only authorized passages within the chosen tag scope reach Avidity.
Lexical matches can appear even when no source answers the question.
Shared leaders and ties across the display limit are flagged. Type `more`
to show up to ten new passages after rechecking grants, revision and the
previous ranking. Earlier passage numbers remain available through `show`.

### Try supplied-vector reranking

Type `rerank-demo` for an isolated example using invented cabinet quotes
and fixed token vectors. Avidity retrieves four lexical candidates from the
authorized scope and reranks all four before showing two pages of two.
The signed MaxSim score sums the best document-token match for each query
token. Higher scores come first, then ascending passage ID on ties. Zero
and negative scores remain eligible. Scores describe these supplied
vectors only. The demo never loads a model or reads your notes. Ordinary
searches remain lexical.

For a manual trial, use an invented UTF-8 file `quote.md` in a disposable
directory. Give it a heading `# Kitchen` and the next line
`The contractor pays to move the sink.` Substitute the absolute directory
below and begin with an empty session.

```text
create 0 file local - note
collection /absolute/path/to/notes
allow 0 quote.md
search-all move the sink
create-tag 1 0 home/kitchen
search home move the sink
show 1
start home move the sink
revoke
finish 11
find home
```

Use the generation printed by `start` for `finish`. This simulates delayed
delivery. `search TAG QUERY` and `start TAG QUERY` always take a literal
tag, including `-`. Only `search-all QUERY` and `start-all QUERY` search
all allowed notes. `cancel` and `abort` discard pending edits, searches
and passage previews and report which were present. Rows show at most
160 bytes of each passage. Use `show NUMBER` to inspect full local evidence.
Selecting a directory never scans it. Each `allow` binds one file reference
and authorizes reading the named note. Use `revoke ID` to drop one grant or `revoke` to clear the collection.
Either discards all pending search results and previews. Rebind explicitly.
Changing a note clears pending evidence and removes that grant on the next
check. Allow it again explicitly. Losing the collection revokes all grants.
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

The demo never shares or persists your session. There is no networking.
See the [replay rules and assumptions](DESIGN.md#circulation-prototype).

## Verification

Run from the workspace root. The [claims ledger](CLAIMS.md) records proof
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

## Roadmap

The [design and implementation handoff](DESIGN.md) describes the next steps
for grouped search results and desktop integration.

## License

[MIT](LICENSE) © 2026 Andrew Nanton

## Optional local search in the read-only picker

Build the optional worker separately with Blood 0.0.26. Use only a trusted
local executable. It receives the query and every eligible passage in the
specified tag scope and runs with your user permissions. The worker needs
the [pre-provisioned local assets](lab/README.md). No download is performed.

```sh
(cd lab && blood pkg fetch --frozen && blood build worker.main --opt 1 --symbols --offline -o "$PWD/local-search")
./fibril-picker "$DIR" --worker "$PWD/lab/local-search" --notes "$NOTES" 0 first.md 1 second.md
```

Press Ctrl+K, type `#home where can I borrow a novel?` and press Ctrl+Enter.
This searches one to eight granted current passages, with a 4096-byte
UTF-8 input limit including IDs and delimiters. The optional worker uses
Affinity’s Unicode 9 normalization for both roles. Rebuild the worker and
picker together.

Within a request the worker encodes byte-identical document inputs once.
Each passage keeps its ID and source range. Query encoding stays separate.
No embedding is reused across requests.
The picker passes only `HOME` and `BLOOD_THREADS=4` to the
worker to limit concurrent CPU work. Original Markdown spelling and byte
ranges are preserved. Oversize requests and
truncated encodings fail as a whole. Use Enter for lexical search, including
while the worker is busy or after a failed model request. The picker stops
the worker after 180 seconds and discards partial results. A valid request
can exceed that deadline. Escape stops the worker. Editing, composing,
leaving the window and Ctrl+R also cancel it. Enter on a result previews it.
The picker starts no worker on a lexical miss.

## Disposable Weftbook editor trial

A file stays in Review when any directory in its path is named `Proposals`,
including the selected collection root or an ancestor. Matching ignores
ASCII case. Even `status: approved` cannot override that rule. Lists and
quoted front matter values also keep a note in Review. The reader accepts
[plain flat properties](DESIGN.md#disposable-weftbook-reader).
Start front matter on the first line. Fenced code and literal copies of
the reader’s link or heading annotations also keep the whole file in Review.

Use a fresh, trusted copy of [the invented inputs](integration/weftbook).
Start with Decision.md, Pond.md and sources/pond-received.json only.
Reserve Proposal.md for Marrow. Keep the original copy and all actual user
profiles out of the trial. From this checkout with Blood 0.0.26 run

```sh
blood build cli.main -o blood-fibril
blood run workflow.main -- weftbook "$vault" before
blood run workflow.main -- weftbook "$vault" watch
```

Set `vault` to the disposable vault's absolute directory. Wait for Ready,
then change only “The morning survey is pending.” to “The morning survey is
scheduled for Friday.” in Decision.md. Save and press Enter in the waiting
terminal. The open CLI must refuse its old preview and a fresh CLI must
show the Friday revision. Run the independent after check before creating
a proposal.

```sh
blood run workflow.main -- weftbook "$vault" after
```

Review and publish the separate [draft](integration/weftbook/Proposal.md)
through Marrow into the vault root. Preserve the final newline. Run the
following check there and again with the absolute path of the moved vault.

```sh
blood run workflow.main -- weftbook "$vault" proposal
```

The checks require exact bytes before and after each read, including the
relative JSON source. Only the trial reads that explicit JSON file. The
picker leaves JSON references unopened. A missing or partial proposal fails
the proposal phase. Recheck editor settings before accepting any difference.

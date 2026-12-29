# Desktop picker

**For testing only.** Use a [private disposable catalogue](cli.md#reopen-a-local-catalogue)
and invented files. The desktop pair installed for testing on 2026-12-29
was Marrow `a507205` and Fibril picker `0d8de63`. The Linux tests did not
exercise [keyboard loss without leave](wayland-keyboard-loss.md). The Mac
installation checks stopped before opening a window. Marrow separately reported
one offscreen Mac pair test on 2026-12-29, using test builds of the same
revisions. Cancel, stale refusal and retry passed. It did not use the installed
apps, a visible window, physical keys or an input method. General release is on hold.

For Linux, build from the workspace root with Blood 0.0.26, Blood UI's native
headers, wgpu-native and a Wayland renderer. Set `DIR` to the absolute
catalogue directory. Choose one mode per launch.

```sh
blood build desktop.main --opt 1 -o fibril-picker
```

| Action | Linux | macOS |
| --- | --- | --- |
| Start or resume in the picker | Ctrl+K | Command+K |
| Attach a selected tag in a draft window | Ctrl+Enter | Command+Return |
| Search by words or preview a passage in a browse window | Enter | Return |
| Revoke all note access in a browse window | Ctrl+R | Command+R |
| Run the chosen model or online search in a configured browse window | Ctrl+Enter | Command+Return |
| Change between local, online and both, when both are set up | Ctrl+T | Command+T |

## Attach a tag to a saved draft

In [Marrow Quick Capture](https://github.com/phren0logy/blood-marrow/blob/a507205327d8747996253240dfdda8d3e6ac47c0/desktop/document.blood),
Ctrl+Enter on Linux or Command+Return on macOS saves to the Inbox.
With tagging enabled, Marrow then passes Fibril a stable reference.
To open the same chooser directly, use
`./fibril-picker "$DIR" "$DRAFT_ID"`. Use the opaque ID from
[registration](editor-api.md#example-with-an-invented-profile), including
the colon. A Marrow draft number or a CLI file handle will not work.

1. Activate the picker with Ctrl+K or Command+K. Wait for the field. If the
   start prompt remains, repeat the shortcut. Never type ahead.
2. Type a case-sensitive prefix of an unassigned tag or alias. Check the
   canonical name beside ▷. Press Down to select it (▶). Further arrows
   move the selection. Page Up and Page Down move six rows. Add Ctrl or
   Command to jump to the first or last match. Home and End edit the query.
3. **Wait for the selected name to appear beside the attachment shortcut.**
   Keystrokes can arrive before the next repaint. A shorter name can be a
   different tag. If unsure, press Escape to cancel. Plain Enter never
   attaches. Confirm the displayed name with Ctrl+Enter or Command+Return
   (shown as Cmd+Enter).

After any edit or input composition, select again. If the window or
query field loses focus, activate again and review the retained query.
If a keyboard disconnects or text looks wrong, cancel and reopen.
A changed catalogue requires a fresh selection.

Exact names and aliases take priority until you navigate. An edit can keep
the highlight while clearing selection. The picker escapes some invisible
characters such as zero-width space (`\u{200b}`) and literal backslashes
(`\\`). Search with the original text. [Lookalikes remain possible](../CLAIMS.md#lookalike-attachment-names--sampled-headless).

Cancellation leaves the draft saved. After a lost reply, [check membership
on the same draft](editor-api.md#picker-interaction) before retrying tagging.

## Browse without writing

Run `./fibril-picker "$DIR"` and activate the field. Opening a catalogue
grants no note access. To include two files in this window, set `NOTES` to
the absolute collection directory. Substitute the chosen catalogue file
handles and their collection-relative paths.

```sh
./fibril-picker "$DIR" --notes "$NOTES" 0 first.md 1 second.md
```

| Input | Results |
| --- | --- |
| Empty | All tag names |
| `#home` | Tagged references including descendants such as `home/kitchen` |
| `#home sink` | Those references plus matches in allowed notes in that scope |
| `sink` | Matches across all notes explicitly allowed for this window |

Use arrows to navigate and Enter to browse a tag, search or preview a
passage. Escape backs out or closes the window. Open excerpts are checked
on idle polls too. A changed source or catalogue clears the preview.
Revoke all note access with Ctrl+R or Command+R, even during composition.
Reopen and choose files again to renew access. Browse mode writes nothing
to the catalogue or standard output.

## Choose a search method

| Method | Set up with | Run with | Where note text goes |
| --- | --- | --- | --- |
| Words | Nothing | Enter | Stays in the picker |
| Local model | `--worker` | Ctrl+Enter | A program on this computer |
| Online | `--online` | Ctrl+Enter | The service you name |
| Local + online | Both options | Ctrl+Enter | Both |

With both set up, the picker starts on Local. Ctrl+T changes the method while
no search is running. Every method checks grants and sources again before
showing results. If a model or service fails, press Enter to search by words.

## Online search

**Use invented notes only for now.** Blood describes its own encryption code as
early, unaudited and not for production. The service can also keep what it
receives. Tags, file names, handles and passage numbers are not sent, but the
words you type after the tag and the full text of the passages are.

Fibril has no default service and no code for any one company, except that
Gemini has a format of its own. Pick the format the service documents. Set
`FORMAT`, `URL` and `MODEL`, and put the key in `FIBRIL_ONLINE_KEY`.

| `FORMAT` | What is sent | How results are ordered |
| --- | --- | --- |
| [`rerank`](../online/rerank.blood) | Query and passages together | The service scores each passage against the query |
| [`embeddings`](../online/embed.blood) | One list, query first, in OpenAI's format | Fibril compares the returned vectors |
| `embeddings-roles` | The same, plus `input_type`. The query goes first, then the passages | Fibril compares the returned vectors |
| `gemini` | One batch, with Google's search prefixes | Fibril compares the returned vectors |

| Service | `FORMAT` | `URL` | Example `MODEL` | Checked with the real service |
| --- | --- | --- | --- | --- |
| [Cohere](https://docs.cohere.com/reference/rerank) | `rerank` | `https://api.cohere.com/v2/rerank` | `rerank-v5.0-pro` | Yes |
| [Cohere, OpenAI format](https://docs.cohere.com/docs/compatibility-api) | `embeddings` | `https://api.cohere.com/compatibility/v1/embeddings` | `embed-v5.0-fast` | Yes, one request |
| [OpenAI](https://developers.openai.com/api/docs/guides/embeddings) | `embeddings` | `https://api.openai.com/v1/embeddings` | `text-embedding-3-small` | No |
| [Ollama](https://docs.ollama.com/openai) on this computer | `embeddings` | `http://127.0.0.1:11434/v1/embeddings` | One you installed | No |
| [Perplexity](https://docs.perplexity.ai/docs/embeddings/quickstart) | `embeddings-roles` | `https://api.perplexity.ai/v1/embeddings` | `pplx-embed-v2-context-0.6b` | No |
| [Voyage](https://docs.voyageai.com/reference/embeddings-api) | `embeddings-roles` | `https://api.voyageai.com/v1/embeddings` | `voyage-4` | No |
| [Gemini](https://aistudio.google.com/docs/embeddings) | `gemini` | `https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-2:batchEmbedContents` | `models/gemini-embedding-2` | No |

Other services that follow one of these formats need no change to Fibril.
Prefer `rerank` where a service offers it: it reads the question and passage
together. Embeddings are recomputed for every search and never saved.

```sh
blood build online.main --opt 1 -o online-search
./fibril-picker "$DIR" --online "$PWD/online-search" "$FORMAT" "$URL" "$MODEL" --notes "$NOTES" 0 first.md
```

Add `--worker` before `--notes` to have all four methods. The picker shows
the host before you search. The address must be `https://` with a lowercase
host, a path and no user name, query or fragment. Plain `http://127.0.0.1` is
allowed for a server on this computer. An `https://` server on a private
network address is refused. The key goes only to the online worker
and never on a command line.

Each request sends one to eight granted passages from the tag, up to 4096
bytes, exactly as for the local model. Each new key press sends each text once.
Holding the keys sends nothing more, and a new method must appear on screen
before it can run. The worker follows no redirect and never retries. A reply
that omits, repeats or invents a passage is refused whole. Run alone, the
worker says why it failed: `Connection` when no reply arrived, or `Status` with
the service's own code, such as 401 for a bad key. The picker shows only that
the search failed. It waits up to 60 seconds. Escape stops the wait
but cannot take back text that was already sent.

**Local + online** runs the local model first. If it fails, or the notes or
access change meanwhile, nothing is sent. Each result shows its place in both
lists, such as `local 1 · online 3`. The lowest total comes first. Neither
method counts for more, and scores from different models are never compared.
If either search fails there is no combined result. In one [trial of 20
questions](../CLAIMS.md#harder-search-comparison-on-c95d6fb--sampled) it found
nothing that either model method alone did not.

## Optional local search

The picker calls this “Local model” and labels its results “Local MaxSim”.
This experiment ranks the complete eligible pool in a chosen tag scope,
not just the lexical matches.
Affinity encodes the query and passages. Avidity ranks the supplied vectors
with MaxSim. Independent validation of the CPU model remains open. The
[separate worker](../lab/README.md) needs pre-provisioned assets. It runs
with your user permissions and receives the query, passage IDs and text
over stdin. Use only a trusted executable and approved inputs.

```sh
(cd lab && blood pkg fetch --frozen && blood build worker.main --opt 1 --symbols --offline -o "$PWD/local-search")
./fibril-picker "$DIR" --worker "$PWD/lab/local-search" --notes "$NOTES" 0 first.md 1 second.md
```

Activate the field, type `#home where can I borrow a novel?` and press
Ctrl+Enter or Command+Return.
This searches one to eight granted current passages, with a 4096-byte
UTF-8 input limit including IDs and delimiters. A lone carriage return in a
passage is refused. Nothing is shortened to fit. The optional worker uses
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
A lexical miss never starts the worker. See the [request checks](../fibril/semantic.blood)
and [cancellation tests](../desktop/polling_tests.blood).

## Linux process checks

After the normal verification workflow builds the CLI, run
`blood run workflow.main -- desktop "$PWD/fibril-picker"` on Linux with
Sway, wtype, Foot and the renderer available. The trial creates a private
headless compositor, keyboard and catalogue. It uses no global shortcuts.
Run `blood run workflow.main -- hotplug "$PWD/fibril-picker"` to test ten
pairs of new keyboards with and without the activation shortcut.
Without activation, the draft must stay untagged at revision 5. Immediate
activation must attach exactly café/Δ at revision 6. Cancellation in this
second case fails the trial even if no incorrect tag was written.

Earlier pickers, including `90baa57`, attached with plain Enter. After rolling
back to one, use the guide saved with it.

Run `blood run workflow.main -- desktop-online "$PICKER" "$ONLINE" "$PROBE"`
with absolute paths to the picker, the online worker and `probe.main` built in
`lab`. It counts the requests that reach a server on this computer after Enter,
Ctrl+Enter, Ctrl+T then Ctrl+Enter, and Ctrl+Enter held for 1.5 seconds.

See [the process checks](../workflow/seat.blood) and [historical results](../CLAIMS.md#desktop-and-retrieval-evidence).
Initial keyboard arrival and loss of an already focused keyboard are separate cases.

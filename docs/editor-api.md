# Editor API v1

Follow the [Weftbook rules](weftbook.md) for agent callers. An editor
request can change tags without granting access to any source.

Save the draft in the editor first. Keep the returned immutable draft ID and
the stable ID of its owning profile. **Retry only tagging.** Fibril cannot
save a draft or retrieve its content.

Run `blood-fibril --api DIR` against an [initialized private store](../README.md#reopen-a-local-catalogue).
Write one UTF-8 JSON object (at most 16 KiB) to stdin and close it. Read one
JSON object followed by a newline on stdout. Exit 0 means `ok`, exit 1 means
a reported failure. Treat missing, truncated or unrecognized replies as an
unknown outcome. Never infer success from an exit code alone.

## Example with an invented profile

Each request and the reply below it are a separate invocation. Read the
current revision before registering a saved draft.

```json
{"version":1,"op":"capabilities"}
{"version":1,"code":"ok","revision":0,"objects":[],"capabilities":["register","get","find","create_tag","assign","remove","resolve_tag"]}
```

Use a persistent, unique, opaque profile token for `account`. Marrow can
encode a saved numeric ID as decimal text for `key`. All three tokens are
case-sensitive and each matches `[A-Za-z0-9._-]{1,256}`. Never reuse a
profile token after resetting its ID sequence.

```json
{"version":1,"op":"register","revision":0,"app":"marrow","account":"profile-a","key":"7"}
{"version":1,"code":"ok","revision":1,"objects":[{"id":"31:1","kind":"draft","tags":[]}],"capabilities":[]}
```

Keep IDs as opaque strings scoped to this store. To create a new tag and
attach it in one edit, send the draft's catalogue ID and observed revision.

```json
{"version":1,"op":"create_tag","revision":1,"id":"31:1","name":"home/kitchen"}
{"version":1,"code":"ok","revision":2,"objects":[{"id":"31:1","kind":"draft","tags":[{"id":"31:2","name":"home/kitchen"}]}],"capabilities":[]}
```

If this reply is lost, repeating the edit with revision 1 returns
`{"version":1,"code":"stale","revision":2,"objects":[],"capabilities":[]}`.
Read back the draft before deciding whether another edit is needed.

```json
{"version":1,"op":"get","id":"31:1"}
{"version":1,"code":"ok","revision":2,"objects":[{"id":"31:1","kind":"draft","tags":[{"id":"31:2","name":"home/kitchen"}]}],"capabilities":[]}
```

Other request shapes, one per invocation, are

```json
{"version":1,"op":"find","name":"home"}
{"version":1,"op":"remove","revision":2,"id":"31:1","tag":"31:2"}
{"version":1,"op":"assign","revision":3,"id":"31:1","tag":"31:2"}
```

To recover a tag after removing its last assignment, resolve its exact
canonical name or alias. Only this successful operation adds a `tag` field.
An unknown name returns `unknown_tag`. Creation requires explicit user intent.

```json
{"version":1,"op":"resolve_tag","name":"home/kitchen"}
{"version":1,"code":"ok","revision":3,"objects":[],"capabilities":[],"tag":{"id":"31:2","name":"home/kitchen"}}
```

`find` returns matching references across object kinds, including descendants
at slash boundaries. Names are nonempty paths of up to 256 bytes with no
empty components, ASCII whitespace or ASCII controls. Use returned tag IDs
for existing tags. An unchanged membership leaves the revision unchanged.

## Recovery and privacy

- Repeat a lost registration with exactly the same tuple and revision.
  An existing binding resolves without a write even at an old revision.
  New registrations and all tag edits require the current store revision
  (an unsigned 32-bit integer).
- A past or future edit revision returns `stale`. An exact revision at the
  unsigned maximum returns `revision_exhausted`. Stop editing that store.
  Even an unrelated change invalidates the selection.
- `write_failed` means replacement was refused before publication.
  `read_back` means replacement occurred but durability is uncertain.
  For a lost reply or uncertain outcome, read the original object by ID.
  For assignment or removal compare the exact tag ID. This establishes
  current membership only. Another writer could have changed it or undone
  the edit. Never replay automatically with a newer revision.
- After a lost creation reply, `resolve_tag` can find a candidate. A name
  alone cannot establish identity or authorship. Review the ID and current
  membership before any new edit, especially after a merge or rename.
- For `name_taken`, `retired_tag`, `unknown_tag` or `unknown_object`, refresh
  the selection. Never substitute a similarly named tag or a different draft.
  For `busy`, retry after the active transaction finishes. For `store_error`,
  check the chosen store. Never reinitialize it automatically.
- `invalid_request` includes unexpected, missing or duplicate fields.
  Errors have empty arrays. A zero revision on failure can mean no snapshot
  was available. Obtain a successful read before a new edit.
- Send no text, title, path, URL, native tags or grants as draft metadata.
  Bindings persist locally in plaintext. Replies expose only catalogue IDs,
  kinds and tag metadata. Tag names themselves can be sensitive. This
  interface assumes a trusted local caller with access to the whole store.

## Picker interaction

The separate picker prints `ok` on success (exit 0) or a transaction code
on failure (exit 1). Dismissal prints `cancelled` (exit 2). Invalid arguments
also exit 2 without that reply. An unavailable draft or window exits 3.
Treat missing replies after launch as uncertain.
Marrow shows “Saved locally” before launch and keeps the invoking control,
profile and saved ID. The chooser waits for Ctrl+K in its own window
before focusing the query. Never synthesize activation in the launcher.
On macOS use Command for the Ctrl shortcuts here. When the window or
query field loses focus, the chooser keeps the query
and disarms attachment. Ctrl+K resumes. Require fresh navigation before
Ctrl+Enter can attach, even when the query already identifies one tag.
Down selects the suggested canonical tag. Further arrows move the selection.
Any edit clears confirmation, including an exact alias. Ctrl+Enter is the
only attachment shortcut. It applies the selected canonical tag. Queued
keys can confirm before the next repaint. Plain Enter never writes. IME preedit clears selection. Both commit and
cancellation require selecting again. Space types normally in the field. Escape closes
the innermost action without writing a tag. A changed target or
revision requires fresh review.

On return, restore the invoking control only if the user has not switched
elsewhere. Show “Saved locally · Tagging cancelled” or “Saved locally ·
Tagging failed” as appropriate. Offer a tagging retry after failure and
reconcile uncertain results first. Never target whichever draft now has focus.

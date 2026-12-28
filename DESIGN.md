# Fibril design and implementation handoff

**Proposed design.** Today the executable demonstrates slash-boundary matching
over three strings. The first deliverable is a working catalogue in one CLI
session. It must run before Avidity is available.

Fibril is a local, keyboard-first successor to [Heddly](https://github.com/phren0logy/heddly).
It answers two questions in one picker. **Tagged** shows relationships the user
chose. **Passages** shows evidence from material the user allowed Fibril to
read. Losing the entire search index must leave every chosen relationship intact.

## A session worth building

A user tags a contractor's PDF, a supplier URL and a saved draft with
`home/kitchen`. They also select a collection of Markdown notes for local
search. An untagged note says “The contractor pays to move the sink.”

1. Find `home` offline. Show all three references, including the unavailable
   PDF. Exclude objects tagged only with `homework`. Leave the URL unopened.
2. Search for “move the sink” without a tag filter. Show the note, section,
   excerpt and match reason. The PDF contributes no text.
3. Apply `home/kitchen`. Keep the three references and show zero passages.
   Assign that tag to the note and repeat. Show one note with both reasons.
4. Start another search and revoke collection access before it finishes.
   Discard the late result and invalidate open previews. All four references
   remain searchable by tag.

Use invented data. Run the same scenario first with a scripted response and
later with Avidity's lexical ranker. Only the second run demonstrates retrieval.

## Ownership and permissions

| Owner | Responsibilities |
| --- | --- |
| Fibril | Catalogue, commands, device-local bindings and grants, source selection, evidence checks, picker and preview |
| Avidity | In-process Blood library that ranks the supplied passages. All derived state is disposable. |
| Editors, browsers and file system | Content, native tags, saves, approval, opening targets and recovery |
| Weftbook | Documented Markdown conventions for provenance, lifecycle and return context. Ordinary Markdown remains usable in Obsidian. |
| Circulation, if adopted | Exchange of explicitly selected catalogue operations. Fibril defines how those operations affect the catalogue. |

Saving a reference, reading content, disclosing an excerpt and replicating
metadata each require a separate decision. A saved draft ID conveys no database
access. A URL never triggers a background fetch. Keep local roots, bindings,
grants, excerpts and derived indexes off the replication path.

The editor saves first and passes a stable reference. A failed tagging request
can retry against that reference without repeating the save. A missing target
stays in the catalogue until explicitly removed. Native tags remain independent.

## Catalogue rules

- Give each object an opaque ID. Resolve external keys by kind, owning namespace,
  account where applicable and stable owner key. Keep a file's current path in
  a local binding. A title, matching bytes or a reused path alone cannot prove
  identity. Hold ambiguous moves and recycled keys for review.
- Give each tag a stable ID, canonical name and aliases. Store assignments as
  unique object/tag pairs. Repeated assignment is harmless. Removing one pair
  leaves other assignments intact.
- Start with case-sensitive names and nonempty slash-separated segments.
  Reject empty queries. Resolve aliases to IDs and match canonical paths at
  whole-segment boundaries. Return each object once in stable ID order.
- Rename preserves the ID and old spelling. Reject ambiguous name collisions.
  Merge redirects the retired ID to the survivor, unions assignments and
  resolves late assignments through the redirect. Preserve child paths.
  Neither operation implicitly rewrites a subtree.
- Freeze the selected target and expected catalogue revision when editing.
  Validate the whole change before applying it. A stale revision requires
  refresh and confirmation. Cancellation and rejected edits change nothing.
  Start with one catalogue-wide revision and measure unnecessary retries.

## Parallel development with Avidity

Agree on these **v1 value semantics** before coupling the builds. The table
describes the proposed boundary. Blood type names and package layout can
settle when the first integration compiles.

| Direction | Values |
| --- | --- |
| Fibril to Avidity | Query text, positive result limit and a list of unique request-local passage IDs with text |
| Avidity to Fibril | Ordered hits with passage ID, score and match reason, or an explicit failure |
| Retained by Fibril | Request generation, grant and catalogue revisions, object mapping, source locators, provenance and lifecycle |

Fibril determines eligible objects **before ranking**, intersects them with
the tag filter and supplies only eligible passages. An empty scope returns
zero hits. The ranker needs no filesystem, network or application capabilities.
It cannot create an assignment. Start with lexical matches. Use descending
score and ascending passage ID for ties within one request. Scores have no
meaning across requests.

Fibril binds each response to its originating request. Ignore cancelled or
superseded responses. Reject malformed batches including unknown IDs, repeated
IDs or excess hits. Recheck current access, membership, source revision and
location before display and again before preview. Drop stale evidence and
offer refresh. Distinguish an unavailable ranker from a successful empty
result. Keep Tagged functional in either case.

### Shared acceptance examples

Use these literal values independently in both repositories. Keep the expected
outcomes hand-written. No shared build or model downloads are required.

| Case | Input | Expected observation |
| --- | --- | --- |
| Lexical | Query `sink`, limit 2, `p1` = `sink`, `p2` = `tile` | Only `p1`, with a lexical reason |
| Tie | Query `sink`, limit 1, `p3` and `p1` both contain only `sink`, supplied in that order | Only `p1` |
| Filter | Only `p2` belongs to the requested tag | Fibril supplies only `p2`. Avidity returns no hits for `sink`. |
| Invalid response | Script returns `p1` for the filtered request | Fibril displays no passage and reports an invalid response |
| Revocation | Delay the lexical response until access is withdrawn | No excerpt appears, even if a later request reuses `p1` |

Fibril's test double records inputs and returns canned hits or failures.
Avidity owns tokenization, ranking tests and retrieval quality. Once both
sides pass their cases, pin a compatible Blood dependency and run the session
above through the real library. Keep the double for fault injection. Defer
embeddings until measured against lexical search on fixed questions.

## Source and handoff rules

Begin with one explicitly selected Markdown collection. Exclude private
subtrees and refuse links escaping the selected root. Retain collection ID,
relative path, SHA-256 of the original bytes and a precise byte range for each
passage. Include the heading for display. Duplicate headings must still lead
to the correct passage.

Ordinary unmarked notes can supply current evidence. This conveys no human
approval. Keep proposals marked `status: draft`, missing markers in
`Proposals/`, malformed metadata and conflict copies in **Review**. Separate
superseded material from current decisions. Preserve contradictory evidence
with attribution.

**Gather** previews only explicitly selected evidence for manual transfer.
Show the task, constraints, source references, revisions, gaps and intended
return destination. Require disclosure permission for excerpts. The user
controls copying and delivery. Recheck returned work against current sources
before accepting it in the owning editor. Revocation cannot recall a copy
already shared.

## Implementation order

1. **Next thread — in-memory catalogue.** Start in `fibril/main.blood`.
   Retain the existing matching regression. Separate pure catalogue transitions
   from CLI I/O. Add create, assign, remove assignment, get and find in one
   process. Exercise four reference kinds, multiple tags, duplicate operations,
   aliases, account isolation, stale edits and cancellation. Demonstrate step 1
   of the session with no external state.
2. **Scoped search.** Add the scripted ranker and remaining session steps,
   then a disposable Markdown collection. Test duplicate headings, excluded
   paths, changed files and a proposal missing its marker. Integrate Avidity
   when ready. Catalogue work can continue independently.
3. **Persistence and app integration.** Evaluate Blood's `bsqlite` with
   atomic edits, restart, interrupted writes and concurrent clients. Exercise
   rename and merge across restarts. Use [Heddly's process API](https://github.com/phren0logy/heddly/blob/cf0a18234c72e40829770033c46b265235dfc3d3/docs/app-integration.md)
   as a behavioral reference. Advertise only supported capabilities. Keep
   paths, URLs and snippets out of reference-only replies.
4. **Picker.** Reuse the command layer in a keyboard-accessible Linux UI.
   Test a Dashtext save and tag round trip with invented objects, including
   an unavailable picker and a changed selection. Record platform gaps.
5. **Optional replication.** Exercise two disposable offline catalogues with
   duplicate names, concurrent add/remove, post-merge assignments and reordered
   deliveries. Decide conflict semantics before enabling any exchange.

Keep `blood-fibril` isolated from live libraries, global shortcuts and existing
Heddly stores. Start fresh after model changes. Any rollout or existing-data
transition requires a separate decision.

## Verification

Use Blood for implementation, dependencies, fixtures, tests and automation.
Start new projects with `blood new`. Read the pinned Blood skill before coding
and consult `blood guide upgrading` before changing the workspace pin.

Write named regressions with independent expected results. Use Blood
`verify` on small operation sequences to check assignment uniqueness and
unchanged state after rejected edits. Use Blood Oath for supported contracts
with a compatible compiler, replay proofs and check negative examples. Use
Coag for longer campaigns against disposable stores. Reduce failures to
named tests that run without the campaign tooling.

Run from the repository root before handing off work.

```sh
blood check
blood test
blood run workflow.main -- verify
```

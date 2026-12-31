# Fibril

Fibril is an experimental local tag catalogue written in [Blood](https://github.com/anomalyco/blood).
Its library lets an editor or command line tool group files, web addresses
and saved drafts under one tag. It stores references so you can find related
items even when the originals are unavailable.

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/media/fibril.png">
  <img src="docs/media/fibril.gif" width="900" alt="A radio checklist and a draft share a tag. Only the tag travels to the laptop.">
</picture>

[Open the silent GIF (31 seconds, 4.3 MiB)](docs/media/fibril.gif?raw=true)

In the tour, search for `#radio/field spare batteries` to find a
checklist passage alongside a tagged draft. Close the notes and both items
stay listed, but the passage disappears. **A tag never grants read access.**
You choose which Markdown files Fibril may search, one at a time.

To [carry a tag to another device](docs/picker.md#carry-a-tag-to-another-device),
you move the file yourself and review it before accepting it. The notes,
drafts and list of tagged items stay behind. The tour uses invented notes
and two catalogues on one computer to show both devices.

**Use invented data and private disposable folders only.** Start with the
command line program. The desktop window is for testing. A
[Linux keyboard problem (Blood #11641)](docs/wayland-keyboard-loss.md) blocks
its general release.

## Quick start

This builds the command line program and tags one invented file. It needs no
notes, no model and no other project installed.

You need Blood and the Clang C compiler, version 16 or later, to build Fibril,
but not to run the finished program. Follow Blood's
[setup steps](https://github.com/anomalyco/blood#get-started). Both workspaces pin
Blood 0.0.27. On POSIX, install it with `blood toolchain install 0.0.27`
and check `blood --version` inside the checkout. The first
`blood` command downloads the packages Fibril uses. Each step runs only if the
one before it worked, so a change reported by `git diff` stops the build.

```sh
git clone https://github.com/phren0logy/blood-fibril.git &&
cd blood-fibril &&
blood pkg fetch &&
git diff --exit-code HEAD -- package.lock &&
blood pkg fetch --frozen &&
blood check --offline &&
blood build cli.main --opt 1 -o build/fibril &&
./build/fibril
```

`--opt 1` avoids a bug in Clang 23.1.5. The last command prints a list of
commands and starts a session that lives only in memory. Enter one line at a
time.

```text
create 0 file local - contractor-42
preview create-tag 1 0 home/kitchen
confirm
find home
preview remove 3 0 home/kitchen
cancel
get 0
quit
```

The first line adds a reference to an invented file. `local` names where it is
kept, `-` means no account and `contractor-42` is a name you make up for it.
Fibril does not look for a real file. The number after each edit
command is the catalogue's current revision, shown as `rev`. It stops you from
editing a version you have not seen. The other `0` is the entry's ID.

`find home` prints `#0 file [home/kitchen]`, because `home` includes everything
below it. Cancelling the removal keeps the tag, so `get 0` prints
`#0 file local - contractor-42 [home/kitchen]`. Quitting discards the catalogue.
To keep one on disk, see [Reopen a local catalogue](docs/cli.md#reopen-a-local-catalogue).

- An edit without `preview` applies at once. With `preview`, check it and then
  `confirm` or `cancel`.
- If the revision is out of date, look at the current state and try a new edit.
- Type `kitchen` in a new session for a guided example of note search. It shows
  that taking access away closes an open passage and keeps the tag.

**Exit status 5 means Fibril refused at least one command.** Commands after it
still ran, and saved edits stay saved. Read the affected entries back before
retrying. Never replay the whole session. See
[all exit codes](docs/weftbook.md#refusals-and-exit-status) and the
[process test](workflow/refusal.blood).

## What Fibril stores and shares

| Information | What happens to it |
| --- | --- |
| Tags and references | Kept in memory, or in a folder you choose with [`--store`](docs/cli.md#reopen-a-local-catalogue). The file is not encrypted. |
| Permission to read a note | Lasts for one session. You choose files again next time. |
| Text of allowed notes | Read when you search or preview. Not saved in the catalogue. |
| Your search words and passages | Stay in Fibril for word search. The optional methods below send them to another program or service. |

## Choose a workflow

- **[Tag and search from the command line](docs/cli.md).** Save a catalogue,
  edit tags and allow notes. `collection DIR` chooses a folder without reading
  it. `allow ID RELATIVE.md` allows one file. `revoke ID` ends that access and
  `revoke` ends all of it.
- **[Use the desktop or terminal picker](docs/picker.md).** The picker chooses a
  tag for a saved draft, browses the catalogue, or [carries a tag to another
  device](docs/picker.md#carry-a-tag-to-another-device). To
  attach a tag, check its full name, then press **Ctrl+Enter** on Linux or
  **Command+Return** on macOS. Plain Enter never attaches. [In a terminal](docs/picker.md#in-a-terminal)
  the key is **Ctrl+S**. Another program can [open it for one job](docs/picker.md#from-another-program):
  carry one draft's tag, or review one named file. A [phone version](docs/mobile.md) is an early trial.
- **[Connect an editor](docs/editor-api.md).** Another program can register a
  saved draft and change its tags by exchanging JSON. If tagging fails,
  [check the same draft first](docs/editor-api.md#recovery-and-privacy) and retry
  only the tag.
- **[Carry tags to another device](docs/cli.md#carry-tags-to-another-device).**
  Name the tags, or pick one in the picker. Review them, and move one file yourself. The other device shows
  what would change before you accept. Nothing is sent on its own.

### Search methods

[Word search](docs/picker.md#choose-a-search-method) is always available and
needs no setup. The others are experimental. They run only when you ask, in the
desktop and terminal pickers.

| Method | What you add | Where your words and passages go |
| --- | --- | --- |
| Words | Nothing | They stay in Fibril |
| Local model | A [separate program](lab/README.md) and about 600 MB of model files | That program, on your computer |
| Online | The [online program](online/package.blood) and a service account | The service you name |
| Local and online | Both | Both |

Online search sends your words and up to eight tagged passages. Use invented
notes only. Blood's encryption code has not been audited.

The recommended local program is written in Rust and uses ONNX Runtime, a
library for running models. A slower Blood version is the reference. Type
`rerank-demo` in the command line program to see model-style ranking with fixed
invented numbers and no model.

A search result shows that a passage matched. It does not show that someone
approved what it says. Fibril keeps notes marked as drafts or proposals, and
conflict copies it recognizes, out of current results. It cannot detect every
conflict. These rules come from Weftbook, a separate set of rules for shared
notes. Its repository needs permission to open, so the
[parts Fibril follows are written here](docs/weftbook.md).

## Where other projects fit

You do not need to install any of these yourself.

- **Required, downloaded by the build.** The [catalogue package](fibril/package.blood)
  uses [Avidity](https://github.com/phren0logy/blood-avidity), a library that
  ranks passages by shared words, and
  [Circulation](https://github.com/phren0logy/blood-circulation), a library that
  keeps the history of edits so that copies can be compared. Both run inside
  Fibril, offline.
- **Optional.** [Marrow](https://github.com/phren0logy/blood-marrow) is a
  scratchpad that can pass Fibril a reference to a saved draft, and open the
  picker to carry that draft's tag. It never sends the draft's text for tagging.
- **Optional.** [Affinity](https://github.com/phren0logy/blood-affinity) runs a
  language model. Only the slower Blood program for local search uses it.

See [how the five Blood projects fit together](docs/blood-ecosystem.md).

## Verification

Run from the workspace root. The [workflow](workflow/main.blood) uses
disposable data. The [claims ledger](CLAIMS.md) records what each check covers
and what remains open.

These commands, and some tests, start `blood` again. If your default Blood is
another version, the inner command picks that one and stops with a package lock
error. Put the pinned version first for the whole terminal session:

```sh
export PATH="$HOME/.blood/toolchains/v0.0.27:$PATH"
```

| Command | Scope |
| --- | --- |
| `blood run workflow.main -- verify` | Everything needed before a change is finished: locked downloads, checks, all tests, small proofs, random edit histories, style, builds, and recovery tests of the real programs |
| `blood run workflow.main -- campaign` | 512 longer random edit histories, from seed 42 |
| `blood run workflow.main -- replay TOKEN` | Repeats one failed history exactly |
| `blood run workflow.main -- oath` | A separate proof of the revision rule, with a deliberately wrong version that must fail |

When a random history fails, Blood prints a token that starts with `bt1_`. Put it in
quotes, because it contains spaces. Replay it before changing anything, then add a named
test with the shortest version and an answer worked out independently.

The optional Oath command needs [Blood Oath](https://github.com/komplexkonjugat/blood-oath),
a proof checker, on your path. Use [version 0.7.5](https://github.com/komplexkonjugat/blood-oath/releases/tag/v0.7.5),
which contains Blood 0.0.27. The command fails if Oath and the `blood` on your path are
different versions, so set the path above first. It proves [one comparison](CLAIMS.md#revision-rule--proved-by-blood-oath),
runs separately and uses a disposable folder.

See [the design](DESIGN.md) for storage assumptions and open work.

## License

[MIT](LICENSE) © 2026 Andrew Nanton

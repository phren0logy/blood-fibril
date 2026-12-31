# Fibril handoff

Read the installed compiler skill and the [Fibril development guide](.agents/skills/fibril-blood/SKILL.md) as described in [AGENTS.md](AGENTS.md).

Where the work stands on 2026-12-30. Read [AGENTS.md](AGENTS.md) for the rules,
[DESIGN.md](DESIGN.md) for how it fits together and [CLAIMS.md](CLAIMS.md) for the
evidence. Update this page at each handoff and remove what is finished.

## State

- All work is on `main`. There are no open branches or pull requests.
- The newest installed code is `35f9276`. It changes only two refusal messages since `c086200`. The phone
  screens have changed since then. The installed programs do not contain them.
- It uses Blood 0.0.27, Avidity `92f407c`, Affinity `26dbdc8` (in `lab`) and Circulation
  `969b4e2`. The root and `lab` both pin Blood 0.0.27.
- `verify` last passed on 2026-12-30 with 246 tests. `campaign` passed 512 random histories.
- `35f9276` is [installed for testing](docs/picker.md#what-has-been-tested) on beefmarchy and the Mac. Strix still
  has `c086200`, because other work filled the machine on 2026-12-30. Retry when its coordinator says it is quiet.
  The general release is on hold until the user lifts it.

## Stopped on 2026-12-30 so beefmarchy could restart

- **Simulator check of `718a638`** (a missed tap on a phone list). It runs on the Mac without beefmarchy and saves
  `REPORT.md` in `~/.local/state/blood-fibril/ios-attach-718a638` there. Read it, then update
  [the claim](CLAIMS.md#nested-commands-and-a-trial-of-blood-0028). Do not call the fix confirmed before that.
- **Independent review of the same guard.** Cancelled before it reported. Start it again: look for other touch
  sequences that leave an earlier choice active, or that wrongly drop a good one.

## Finished most recently

- **Clearer refusals.** A tag file from another version is no longer [called damaged](CLAIMS.md#tag-files-from-another-version) when Fibril can tell.
- **Revision proof on Blood 0.0.27.** [Oath 0.7.5](CLAIMS.md#revision-rule--proved-by-blood-oath) proved the rule and refuted the wrong version.
- **Blood 0.0.28 tried in a copy.** [The tests and Linux trials passed](CLAIMS.md#nested-commands-and-a-trial-of-blood-0028) and nothing was adopted.
- **Blood 0.0.27.** Its silent changes were [checked](CLAIMS.md#blood-0027). Coag did not
  compile, so Blood's own seeded tests replaced it.
- **Released tag files.** `fibril-picker DIR --receive FILE [BLAKE3]` shows and accepts only the
  file whose digest was approved. Marrow `aa09650` uses it after a Circulation release. Releasing
  a file never accepts its tags. See [the contract](docs/picker.md#from-another-program).
- **Input methods on Linux.** The build needs [extra headers](docs/picker.md#build-and-use-the-window).
  `install-check` refuses a picker without them.

## Before the next change

1. Put the pinned Blood first on [`PATH`](README.md#verification), then confirm `blood --version`
   matches each workspace pin. Otherwise the commands below stop with a package lock error.
2. Run `blood pkg fetch --frozen`, then `blood run workflow.main -- verify`.
3. For a test install, build with `--opt 1` after `verify`, because `verify` leaves a slower
   command in `build/`. Then follow [Test installs](AGENTS.md#test-installs).
4. Compare hashes only between builds from the same Clang version. Prefer 23.1.8 or newer.
   The Linux builds installed now used 23.1.5 at `--opt 1`.
5. Other Blood projects run the same workflow commands on these machines. Stop your own run by
   process ID, never by name.

## Waiting on the user

- **Whether to move to Blood 0.0.28.** It adds the glide and leaves the stretch. A tap during a glide could use the wrong tag.
  The [first fix missed the gaps between rows](CLAIMS.md#nested-commands-and-a-trial-of-blood-0028). The second is
  tested here and still needs its simulator run.
- **A short trial on a real iPhone**, with invented notes. Recommended now, because touch and the
  on-screen keyboard have never been tested on a phone.
- **A test of Gemini or Perplexity search** with a real key. Only Cohere has been checked.
- **A report to Blood** that the phone screen [stretches briefly](CLAIMS.md#one-picker-on-three-kinds-of-screen-on-17cc838-plus-this-change) while the keyboard
  moves. Nothing may be posted there without approval, including a fix for #11641.

## Open gaps

- Blood [#11641](docs/wayland-keyboard-loss.md) is still open. The Linux window can miss the loss of a keyboard.
- No Mac picker window, live desktop, real graphics card or hand-operated input method has been tested.
- Outside the picker, `fibril --accept` checks a 48-bit code and takes no digest. Programs should use the picker.

## Possible next work

- Carry and accept tags on the phone.
- Port a saved Mac test that drives the real picker without showing a window.

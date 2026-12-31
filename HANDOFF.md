# Fibril handoff

Read the installed compiler skill and the [Fibril development guide](.agents/skills/fibril-blood/SKILL.md) as described in [AGENTS.md](AGENTS.md).

Where the work stands on 2026-12-29. Read [AGENTS.md](AGENTS.md) for the rules,
[DESIGN.md](DESIGN.md) for how it fits together and [CLAIMS.md](CLAIMS.md) for the
evidence. Update this page at each handoff and remove what is finished.

## State

- All work is on `main`. There are no open branches or pull requests.
- The code in the test builds is `c086200`. Later commits change documentation and one test.
- It uses Blood 0.0.27, Avidity `92f407c`, Affinity `26dbdc8` (in `lab`) and Circulation
  `969b4e2`. The root and `lab` both pin Blood 0.0.27.
- `verify` last passed with 244 tests. `campaign` passed 512 random histories.
- `c086200` is [installed for testing](docs/picker.md#what-has-been-tested) on beefmarchy, Strix and
  the Mac. The general release is on hold until the user lifts it.

## Restart after the shutdown of beefmarchy

Work stopped cleanly on 2026-12-29. Nothing is half done, no build or install is running, and no
helper is active on Strix or the Mac.

1. Run `git fetch` and `git status`. `main` should match `origin/main`.
2. Follow [Before the next change](#before-the-next-change). Nothing needs reinstalling.
3. The first Linux picker build is slower, because its temporary build cache is lost.

## Finished most recently

- **Blood 0.0.27.** Its silent changes were [checked](CLAIMS.md#blood-0027). Coag did not
  compile, so Blood's own seeded tests replaced it.
- **Released tag files.** `fibril-picker DIR --receive FILE [BLAKE3]` shows and accepts only the
  file whose digest was approved. Marrow `aa09650` uses it after a Circulation release. Releasing
  a file never accepts its tags. See [the contract](docs/picker.md#from-another-program).
- **Input methods on Linux.** The build needs [extra headers](docs/picker.md#build-and-use-the-window).
  `install-check` refuses a picker without them.

## Before the next change

1. Confirm `blood --version` matches each workspace pin as described in [AGENTS.md](AGENTS.md).
2. Run `blood pkg fetch --frozen`, then `blood run workflow.main -- verify`.
3. For a test install, build with `--opt 1` after `verify`, because `verify` leaves a slower
   command in `build/`. Then follow [Test installs](AGENTS.md#test-installs).
4. Compare hashes only between builds from the same Clang version. Prefer 23.1.8 or newer.
   The Linux builds installed now used 23.1.5 at `--opt 1`.
5. Other Blood projects run the same workflow commands on these machines. Stop your own run by
   process ID, never by name.

## Waiting on the user

- **A short trial on a real iPhone**, with invented notes. Recommended now, because touch and the
  on-screen keyboard have never been tested on a phone.
- **A test of Gemini or Perplexity search** with a real key. Only Cohere has been checked.
- **A report to Blood** that the phone screen [stretches briefly](CLAIMS.md#one-picker-on-three-kinds-of-screen-on-17cc838-plus-this-change) while the keyboard
  moves. Nothing may be posted there without approval, including a fix for #11641.

## Open gaps

- Blood Oath has no release for 0.0.27, so the revision proof has not been repeated.
- Blood [#11641](docs/wayland-keyboard-loss.md) is still open. The Linux window can miss the loss of a keyboard.
- No Mac picker window, live desktop, real graphics card or hand-operated input method has been tested.
- Outside the picker, `fibril --accept` checks a 48-bit code and takes no digest. Programs should use the picker.

## Possible next work

- Carry and accept tags on the phone.
- Say "made by a different version" when a tag file is refused, instead of "damaged".
- Port a saved Mac test that drives the real picker without showing a window.

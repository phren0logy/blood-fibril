# Optional local search workers

Fibril is a local catalogue that can search notes you allow. Its ordinary
search matches words and needs nothing from this folder. A **worker** here is a
separate program that uses a language model to match by meaning. It runs on
your own computer. Fibril starts it only when you ask, and sends it your
question and the permitted passages.

Use the [ONNX worker](#onnx-worker) for searching. Keep the
[Blood worker](#blood-worker) as the reference its scores are checked against.
Both read the same request and print a reply in the same format, so either can be
passed to the picker's `--worker`. Scores differ slightly, and close results can
change places. The later sections record past trials and debugging
steps. You do not need them to search.

## ONNX worker

[This worker](onnx/src/main.rs) is Rust, a stopgap until a Blood library can
run the model as fast. It runs a third-party 8-bit conversion of the same MIT
licensed model on ONNX Runtime. It needs about 600 MB of disk for the model and
580 to 650 MB of memory during a search. Run these commands from this directory. On
a Mac the build also needs Apple's command line tools. The
downloads are the only step that contacts Hugging Face.

```sh
FROM=https://huggingface.co/nynefold/pplx-embed-v2-late-0.6b-ONNX/resolve/3256b8e267521ff0ea01c32477483fb46af73819
TO="$HOME/.cache/blood-fibril/pplx-late-int8-3256b8e"
mkdir -p "$TO"
curl -fL "$FROM/tokenizer.json" -o "$TO/tokenizer.json"
curl -fL "$FROM/e8-w8-rtn-a4/model.onnx" -o "$TO/model.onnx"
curl -fL "$FROM/e8-w8-rtn-a4/model.onnx.data" -o "$TO/model.onnx.data"
(cd onnx && cargo test --release --locked -- --include-ignored && cargo build --release --locked)
```

The first build also downloads a prebuilt ONNX Runtime through the `ort`
crate. The finished worker makes no network requests. It checks the SHA-256
of all three model files on every search and refuses any other bytes. This
catches damage and mix-ups. It does not protect against a program that can
already change your files.

It refuses a repeated passage ID, a reserved model token or text with nothing
to score. It exits 4 if the question or a note has too many tokens for the model, and
2 if the whole request is over 4096 bytes. Messages never quote notes. See the
[measurements](../CLAIMS.md#faster-local-worker-on-9d131e8-plus-this-change--observed).

## Blood worker

The [worker manifest](worker/package.blood) pins Affinity 26dbdc8 and
Avidity 92f407c. Run these with the pinned Blood release from this directory.

```sh
blood pkg fetch --frozen
blood check --offline
blood test
blood build worker.main --opt 1 --symbols --offline -o "$PWD/local-search"
```

The tests use synthetic rows and require no model files. Follow the
[picker instructions](../docs/picker.md#optional-local-search)
for explicit grants, with `lab/local-search` as the worker. The [worker](worker/main.blood) reads `tokenizer.json`,
`1_Dense/model.safetensors` and `model.safetensors` from
`~/.cache/blood-affinity/7bba8e7cf2075dec747fa8557f41eb90e70361ed`.
There is no automatic download. The [standalone
measurement](../CLAIMS.md#distinct-document-worker-on-9440e29-plus-the-lab-pin)
covers one request. Keep the deadline and lexical fallback.

## Historical scoped CPU trial

The frozen disposable test uses the invented notes, prompts and borrowed embedding
views from [Avidity's joint trial](https://github.com/phren0logy/blood-avidity/tree/ba49a0683927d5c9e6aa9f878628477019a38299/lab/interop).
It exercises a separate, explicitly requested search over a bounded pool.
A lexical miss never starts inference. The normal workspace has no model
dependency. The current picker can launch the separately built worker above
only on explicit request. The historical trial below uses a different worker.

### Reproduce the historical trial

This trial ran on Blood 0.0.26 and has not been repeated on another version.
Use fresh disposable copies of Fibril and Avidity. Check out Avidity
`ba49a0683927d5c9e6aa9f878628477019a38299`. Its joint workspace pins
Affinity `1678ff154814ccca0fce9e22df198182f50bb532` and Avidity
`bd86cf8c4894df9bdda2b35075192be83ad6556f`. Use the existing, locally
provisioned model cache described by that trial. The worker reads only
the tokenizer, dense and base files under
`~/.cache/blood-affinity/7bba8e7cf2075dec747fa8557f41eb90e70361ed`.
It does not download assets.

1. In Fibril's root and Avidity's `lab/interop`, run `blood pkg fetch`,
   check `git diff --exit-code HEAD -- package.lock`, then run
   `blood pkg fetch --frozen` and `blood check --offline`.
2. In the disposable interop workspace copy [cpu.blood](cpu.blood) into
   `joint/`. Rename the three `*_tests.blood` files there to `*.blood`
   so the worker can use the fixture helpers. In `joint/package.blood`
   rename `test_deps` to `deps` and set `caps` to
   `[.Fs, .Env, .Stdio, .Clock]`. Move the disposable lock aside, run
   `blood pkg lock`, and confirm the only differences are removal of
   three `test_only` flags. Run `blood pkg fetch`, `blood pkg fetch --frozen`,
   `blood check --offline` and `blood build joint.main -o "$PWD/worker"`.
3. In the disposable Fibril copy, add `.Process` to `test_caps` in
   `fibril/package.blood` and copy [scoped_tests.blood](scoped_tests.blood)
   into `fibril/`. Run from the Fibril root with the worker's absolute path.

```sh
FIBRIL_CPU=/absolute/path/to/worker BLOOD_NO_VERDICT_CACHE=1 \
  blood test -k 'optional CPU scope' --show-output
```

This case sends the exact fixed question and two authorized
passages. It reports when model loading finishes. The parent checks that
lexical search completes while the child is live, aborts the first child
and lets the second finish. One result is checked against three independent
copies of the original session. Only the still-authorized copy may display
it. Neither revocation nor supersession can advance the old cursor. These
are simulated intervening actions in the parent and actual CPU inference
in a separate process. No user notes, network service or runtime model
installation are involved.

## Received pond acceptance

The [recorded run](../CLAIMS.md#five-project-pond-acceptance) used the same
worker and original pins. The worker accepts exactly two frozen input
batches. The delivery case uses the recovered Circulation output, never a
reconstructed note. The explicit approval below is scoped to the three
invented files in a disposable directory. For a future authorized run, use
the same setup above and select just this test.

```sh
FIBRIL_DELIVERY=/absolute/path/to/recovered-output \
FIBRIL_APPROVE=garage,pond,orchard \
FIBRIL_CPU=/absolute/path/to/worker BLOOD_NO_VERDICT_CACHE=1 \
  blood test -k 'delivered pond' --show-output
```

Without that approval the test stops before worker launch. A changed
envelope also stops the test. The local query and opaque passage IDs with
their text travel over stdin. Only the load signal and ranked IDs with
scores come back. Fibril validates the result against its scoped request
and checks local authority before rendering. The worker has filesystem
access for the model and is a trusted lab process, not a sandbox.

## Picker confirmation probe

Use only a private disposable checkout and private invented stores. The
[probe](picker_trace.blood) records typed text and stable identifiers.
Keep it out of installations and live profiles.

Copy `lab/picker_trace.blood` into `fibril/` in the disposable checkout.
In `desktop/main.blood`, directly after `let code = fibril.attach(source, i)`
and before writing the reply, insert the following line.

```blood
fibril.trace_attempt(source, i, p.query, code)?
```

For the original `90baa57` investigation the first argument is `p.source`,
matching the attach call there. Build with the private renderer and
`blood build desktop.main -o diagnostic-picker`. The invocation and stdout
stay the same. Each completed confirmation appends a JSON line to
`STORE/picker-trace` with query, draft ID, tag ID, canonical name, displayed
revision and transaction code. Cancellation writes no row. Compare the
selected ID with the editor API readback before interpreting a failed
path lookup. A missing row is inconclusive if the process was interrupted
or writing the trace failed after the transaction.

To check the trace in the [desktop process trial](../docs/picker.md#linux-process-checks),
insert this in `workflow/seat.blood` just before the line that calls
`first_key(host, binary, .Existing)`. Cancelling adds no row. The refused stale
attempt names `kitchen/a`, because losing focus clears the choice and one Down
arrow then selects the first match.

```blood
    let expected = ""
    for (tag, name, revision, code) in [("4", "kitchen/a", 5u32, "stale"), ("5", "kitchen/b", 6u32, "ok")] {
        expected.push("{\"query\":\"kitchen\",\"draft\":\"$id\",\"tag\":\"${id.replace(":1", ":$tag")}\",\"name\":\"$name\",\"revision\":$revision,\"code\":\"$code\"}\n")
    }
    let trace = std.sys.Fs.read_text("$dir/picker-trace")?
    if trace != expected { std.sys.Stdio.eprintln(trace); return false }
```

# Fibril

Fibril is an experimental local tag catalogue and search tool written in
[Blood](https://github.com/anomalyco/blood). The goal is to find related
files, links and drafts in one picker while their original apps keep control
of the content.

## Try the demo

Use Blood 0.0.26 and Clang from the workspace root.

```sh
blood run fibril.main
```

The demo searches three built-in tags for `home`. It prints `home` and
`home/kitchen` and excludes `homework`. It reads no personal files and
stores no data.

To check, run uncached tests, lint and build the executable, run

```sh
blood run workflow.main -- verify
./blood-fibril
```

## Roadmap

See the [design and implementation handoff](DESIGN.md) for the first CLI session,
the Avidity interface and acceptance tests.

1. Associate tags with stable references to files, URLs, drafts and app objects.
2. Add Avidity, an internal Blood library for searching explicitly selected
   Markdown collections. Tagging a reference alone must never grant read access.
3. Add a durable local catalogue and a keyboard-accessible picker.

These features are planned. The current executable only demonstrates tag matching.

## License

[MIT](LICENSE) © 2026 Andrew Nanton

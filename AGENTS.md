This is a Blood workspace (`workspace.blood` lists member packages).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

Use Blood for all new code, tests, dependencies and automation. Start packages
with `blood new`. Read the pinned compiler's Blood skill before editing code.
Check the standard library and first-party packages first. Consult
`blood guide upgrading` before changing the toolchain pin.

Run `blood run workflow.main -- verify` from the workspace root before finishing.
Use invented fixtures and disposable data. Keep source access separate from
tag assignments. Add named regressions and independent expected results.
Use verify for finite models, Blood Oath for supported contracts and Coag for
extended campaigns when compatible with the project compiler.

# Probe Corpus

Each directory is one self-contained semantic question. `case.json` is the
source of truth for language mode, top module, tool profiles, repetition, and
the question being investigated. Results are generated under
`results/latest/cases/<case-id>/`.

Case IDs use `<area>_<number>_<short-name>`. A source case should be reduced
until it contains only the logic required to expose or control the behavior
under investigation.

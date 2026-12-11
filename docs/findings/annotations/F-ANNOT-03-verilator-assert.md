# F-ANNOT-03: Verilator Assertion-Checked Pragmas

ID: F-ANNOT-03
Title: Verilator --assert turns false full_case and parallel_case claims into runtime failures
Category: annotations and simulation
Language mode: IEEE 1364-2005

## Minimal cases

- `annot_08_full_case_assert`
- `annot_09_parallel_case_assert`

Both cases use `--assert`.

## Observed results

Without `--assert`, Verilator ignores these directives as behavioral
annotations. With `--assert`:

- `full_case` with `select=2`: assertion failed because a non-match was found.
- `parallel_case` with `select=3`: assertion failed because multiple matches
  were found.

Verilator emitted `$stop` followed by `Aborting...` and exited with signal 6.
Icarus, which ignores the directive, produced X for the recovered full case
and first-match `1` for the overlapping parallel case.

## Classification and confidence

Classification: explicitly enabled assertion semantics.
Confidence: L3.

## Lean implication

The same source pragma can mean:

- A synthesis don't-care assumption.
- A simulation assertion obligation when a tool option enables it.

The tool profile needs both options.

## Raw evidence

`results/latest/cases/annot_08_full_case_assert/`
`results/latest/cases/annot_09_parallel_case_assert/`

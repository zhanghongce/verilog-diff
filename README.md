# Verilog Cross-Tool Semantics Exploration

This repository studies observable differences between Yosys, Icarus Verilog,
and Verilator and organizes the findings for a future Lean model.

## Baseline

- IEEE 1364-2005 probes by default
- Yosys 0.51+46
- Icarus Verilog 11.0
- Verilator 4.038
- Lean 4.35.0

See [project_scope.md](project_scope.md) and [project_plan.md](project_plan.md)
for the charter and execution plan.

## Run probes

```sh
./harness/run_case val_01_literal_sizing
./harness/run_category values
./harness/run_all
./harness/compare.py
```

`run_all` starts a clean run and writes `results/latest/manifest.json`,
`results/latest/index.json`, raw logs, and compact elaboration artifacts.

## Baseline A results

The completed initial corpus contains 110 probes. Results in
`results/latest/index.json` are reproducible from the case identifiers and
recorded tool versions. Key differences include:

- Four-state Icarus values versus Verilator's two-state-zero variable view.
- Timed Icarus delays versus ignored Verilator delays.
- Deferred Icarus nonblocking updates versus immediate Verilator initial-block
  behavior.
- X, last-driver, and first-driver interpretations of conflicting continuous
  drivers.
- Yosys sign-extension of some unsized based literals that Icarus and Verilator
  zero-extend.
- A Verilator-specific 16-bit result for unsigned unary-minus followed by
  power.
- First-driver, last-driver, Boolean-OR-like tri-state, and four-state X
  behavior for multiple drivers.
- Last-wins agreement for repeated assignments within one process versus
  divergent cross-process nonblocking updates.
- Function/task differences in static-local persistence, recursion support,
  unassigned outputs, nonblocking outputs, task delay, and actual-argument
  evaluation order.
- Declaration-order differences for implicit nets, `default_nettype none`,
  duplicate declarations, procedural inference, and non-ANSI port order.
- Loop support differences for runtime bounds, `while` in always blocks,
  named-block disable, SystemVerilog loop controls, and timed `forever` loops.
- Synthesis annotation differences for `full_case`, `parallel_case`,
  `translate_off`, blackbox modules, and Verilator lint controls.
- Distinct out-of-range indexing, tri-state, arithmetic edge-case, and
  front-end-subset behavior.

Read the cross-tool analysis in [docs/report.md](docs/report.md) and the
structured records in [docs/findings](docs/findings).

The conservative tested three-tool subset is summarized in
[docs/common-subset.md](docs/common-subset.md).

## Subset checker

Check provided RTL and get mismatch-risk explanations:

```sh
./tools/check_subset design.v --top top_module --tools
```

See [docs/subset-checker.md](docs/subset-checker.md) for verdicts, JSON output,
rule categories, and known limitations.

The Lean scaffold is in
[lean/VerilogSemantics.lean](lean/VerilogSemantics.lean) and builds with:

```sh
cd lean
lake build
```

# F-FUNC-04: Recursive Automatic Functions

ID: F-FUNC-04
Title: Icarus computes recursive factorial, Verilator rejects recursion, and Yosys eval crashes
Category: functions
Language mode: IEEE 1364-2005

## Minimal case

`func_04_recursive_automatic` computes `factorial(5)` with an automatic
recursive function.

## Observed results

- Icarus: accepted and produced `0078` (`120`).
- Verilator: rejected with `Unsupported: Recursive function or task call`.
- Yosys `eval`: emitted "Deep recursion in AST simplifier" and exited with
  signal 11 (`SIGSEGV`).

## Classification and confidence

Classification: unsupported-feature and tool-crash divergence.
Confidence: L3.

## Lean implication

Recursive callables require a real call stack or an explicit recursion
relation. Inlining every callable is not a valid common semantic assumption.

## Raw evidence

`results/latest/cases/func_04_recursive_automatic/`

# F-TASK-06: Recursive Automatic Tasks

ID: F-TASK-06
Title: Icarus computes a recursive task factorial while Verilator rejects recursion
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`task_07_recursive_automatic`

## Observed results

- Icarus: accepted and returned `0078` for `5!`.
- Verilator: rejected with `Unsupported: Recursive function or task call`.

## Classification and confidence

Classification: unsupported-feature divergence.
Confidence: L3.

## Lean implication

Tasks require reentrant automatic invocation frames and a recursion relation
for profiles that support recursion.

## Raw evidence

`results/latest/cases/task_07_recursive_automatic/`

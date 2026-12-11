# F-TASK-07: Actual-Argument Evaluation Order

ID: F-TASK-07
Title: Icarus evaluates side-effecting task actuals left-to-right while Verilator evaluates right-to-left
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`task_08_argument_order`

Two arguments call a function that increments a global counter. The counter is
zero before the call.

## Observed results

| Tool | First argument | Second argument | Final counter |
|---|---:|---:|---:|
| Icarus | 01 | 02 | 02 |
| Verilator | 02 | 01 | 02 |

Both tools were deterministic across five runs.

## Classification and confidence

Classification: argument-evaluation-order divergence; the language may permit
either order for side-effecting actuals.
Confidence: L3.

## Lean implication

Argument evaluation should produce an ordered trace relation. Purity
assumptions can collapse the order, but side-effecting actuals require it.

## Raw evidence

`results/latest/cases/task_08_argument_order/`

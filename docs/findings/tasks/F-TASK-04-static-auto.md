# F-TASK-04: Static and Automatic Task Locals

ID: F-TASK-04
Title: Static task locals persist in Icarus but reset in Verilator
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`task_05_static_automatic`

## Observed results

| Call | Icarus static | Verilator static | Icarus automatic | Verilator automatic |
|---|---:|---:|---:|---:|
| 1 | 01 | 01 | 01 | 01 |
| 2 | 02 | 01 | 01 | 01 |
| 3 | 03 | 01 | - | - |

This matches the function-local result: Icarus preserves static locals while
Verilator reinitializes them per call in this probe.

## Classification and confidence

Classification: callable-local lifetime difference.
Confidence: L3.

## Lean implication

Task state must distinguish static storage from an automatic invocation frame.

## Raw evidence

`results/latest/cases/task_05_static_automatic/`

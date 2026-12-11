# F-TASK-05: Delayed Tasks

ID: F-TASK-05
Title: Delayed task copy-out observes time 5 in Icarus and time 0 in Verilator
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`task_06_delay`

The task executes `#5`, assigns its output, and returns `$time`.

## Observed results

| Tool | Output | Task completion time |
|---|---:|---:|
| Icarus | `06` | 5 |
| Verilator | `06` | 0 |

The data value agrees, but the task's timing semantics do not.

## Classification and confidence

Classification: delay-erasure difference.
Confidence: L3.

## Lean implication

Task execution is time-parameterized in the general semantics. It cannot be
represented as an atomic effect when delays are enabled.

## Raw evidence

`results/latest/cases/task_06_delay/`

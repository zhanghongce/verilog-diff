# F-TASK-02: Unassigned Task Outputs

ID: F-TASK-02
Title: Unassigned output arguments leave the actual unchanged in some Icarus cases but become zero in Verilator
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`corpus/task_03_unassigned_output/sources/tb.v`

One task never assigns its output. A second assigns only under a false
condition.

## Observed results

| Case | Icarus | Verilator |
|---|---:|---:|
| Output never assigned, actual initially `5A` | `5A` | `00` |
| Conditional assignment not taken, actual initially `5A` | `XX` | `00` |

Icarus made a distinction between an entirely absent output assignment and an
output-assignment process that did not execute. The root cause requires a
smaller lowering-level probe.

Verilator's two-state output produced zero in both cases.

## Classification and confidence

Classification: task-output copy behavior and value-domain difference.
Confidence: L3 for observations; L1 for root cause.

## Lean implication

Task output initialization and copy-back conditions need explicit semantics.
"No assignment" cannot always mean X or unchanged without a profile rule.

## Raw evidence

`results/latest/cases/task_03_unassigned_output/`

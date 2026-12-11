# F-TASK-08: Synthesizable Signed Task Arguments

ID: F-TASK-08
Title: A simple combinational task is accepted by all three tools with matching signed extension
Category: tasks and synthesis
Language mode: IEEE 1364-2005

## Minimal case

`task_09_synth_signed_args`

The same 4-bit `8` is passed to a signed task argument and an unsigned task
argument, each writing an 8-bit output.

## Observed results

All three tools produced:

| Output | Value |
|---|---:|
| signed task result | `F8` |
| unsigned task result | `08` |

Yosys accepted and evaluated the tasks in combinational `always @*` logic.

## Classification and confidence

Classification: agreement for a synthesizable callable subset.
Confidence: L3.

## Lean implication

A useful common callable core can be built first around non-recursive,
non-delayed tasks with local input/output copies, then extended with static
state and timing.

## Raw evidence

`results/latest/cases/task_09_synth_signed_args/`

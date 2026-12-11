# F-TASK-01: Input, Output, Inout, and Aliased Arguments

ID: F-TASK-01
Title: Basic task argument copy-in and copy-out behavior agrees
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

`corpus/task_01_copy_semantics/sources/tb.v`

## Observed results

Icarus and Verilator agreed:

| Call pattern | Result |
|---|---|
| input 5, output initially 0 | output 6 |
| inout 5 | actual becomes 6 |
| same actual as input and output | actual becomes 6 |
| same actual for input and first output, plus separate second output | first 6, second 7 |

The same actual used as input and output is copied in before the call and
copied out after the call, preserving call-time input semantics.

## Classification and confidence

Classification: agreement.
Confidence: L3.

## Lean implication

Task calls need explicit argument modes, call-time input snapshots, and
return-time output copies. A simple reference-passing model is incorrect.

## Raw evidence

`results/latest/cases/task_01_copy_semantics/`

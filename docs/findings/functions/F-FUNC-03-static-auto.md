# F-FUNC-03: Static and Automatic Function Locals

ID: F-FUNC-03
Title: Verilator resets static function locals on every call while Icarus preserves them
Category: functions
Language mode: IEEE 1364-2005

## Minimal case

`corpus/func_03_static_auto_locals/sources/tb.v`

The static function initializes its local on call 1 and increments it on calls
2 and 3. The automatic function is initialized on every call.

## Observed results

| Call | Icarus static | Verilator static | Icarus automatic | Verilator automatic |
|---|---:|---:|---:|---:|
| 1 | 01 | 01 | 01 | 01 |
| 2 | 02 | 01 | 01 | 01 |
| 3 | 03 | 01 | - | - |

Icarus preserves the static local across calls. Verilator reinitializes it for
each call in this probe. Both tools reset the automatic local.

## Classification and confidence

Classification: callable-local lifetime difference.
Confidence: L3.

## Lean implication

Function state cannot be represented only as a pure input-to-output map.
Static locals require process-global state; automatic locals require a fresh
invocation frame.

## Raw evidence

`results/latest/cases/func_03_static_auto_locals/`

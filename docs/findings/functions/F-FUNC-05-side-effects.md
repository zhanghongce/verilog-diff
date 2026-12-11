# F-FUNC-05: Function Global Side Effects

ID: F-FUNC-05
Title: Icarus and Verilator agree on a function that updates a module global
Category: functions
Language mode: IEEE 1364-2005

## Minimal case

The function increments module register `state` and returns the new value.

## Observed results

Both simulators produced:

```text
first=01 second=02 state=02
```

The function has a dummy input only because Icarus rejects zero-input
functions.

## Classification and confidence

Classification: agreement.
Confidence: L2 for the two native simulators.

## Lean implication

If side-effecting functions are retained in scope, function evaluation needs
effects on module state. A pure expression model is insufficient.

## Raw evidence

`results/latest/cases/func_06_global_side_effect/`
